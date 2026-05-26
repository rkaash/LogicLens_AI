// ============================================================
//  trainingEngine.js
//  Loads the example library and picks the best-matching
//  heuristic for an incoming question, then builds the
//  few-shot block that gets injected into the AI prompt.
//
//  This is how LogicLens "learns" new question types:
//  you ADD a JSON file under /training and it is picked up
//  automatically. No fine-tuning, no GPU, no retraining.
// ============================================================

const fs = require('fs');
const path = require('path');

const TRAINING_DIR = path.join(__dirname, 'training');

// Load every *.json file in /training once at startup.
function loadTrainingLibrary() {
  const library = [];
  try {
    const files = fs.readdirSync(TRAINING_DIR).filter(f => f.endsWith('.json'));
    for (const file of files) {
      try {
        const raw = fs.readFileSync(path.join(TRAINING_DIR, file), 'utf8');
        const data = JSON.parse(raw);
        if (data && Array.isArray(data.examples)) {
          library.push(data);
          console.log(`[training] Loaded "${data.heuristic}" with ${data.examples.length} example(s).`);
        }
      } catch (e) {
        console.warn(`[training] Skipped ${file}: ${e.message}`);
      }
    }
  } catch (e) {
    console.warn(`[training] No training directory found: ${e.message}`);
  }
  return library;
}

const LIBRARY = loadTrainingLibrary();

// Score each heuristic by counting keyword hits in the question.
// Returns the best heuristic object, or null if nothing scores.
function classifyHeuristic(questionText) {
  const q = (questionText || '').toLowerCase();
  let best = null;
  let bestScore = 0;

  for (const heuristic of LIBRARY) {
    let score = 0;
    const keywords = heuristic.match_keywords || [];
    for (const kw of keywords) {
      if (q.includes(kw.toLowerCase())) score += 1;
    }

    // Structural boosts that disambiguate the three comparison heuristics.
    const hasConcreteFirstTotal = /\bhas\s+\d{2,4}\b/.test(q) || /\bhad\s+\d{2,4}\b/.test(q);
    const sameNumber = q.includes('same number') || q.includes('same as');

    if (heuristic.heuristic === 'heuristic2_equalize' && sameNumber) score += 2;
    if (heuristic.heuristic === 'heuristic3_chained' && hasConcreteFirstTotal && q.includes('more than')) score += 2;
    if (heuristic.heuristic === 'heuristic1_comparison' && q.includes('more than') && q.includes('fewer') && !hasConcreteFirstTotal) score += 2;

    if (score > bestScore) {
      bestScore = score;
      best = heuristic;
    }
  }

  if (best) console.log(`[training] Classified question as "${best.heuristic}" (score ${bestScore}).`);
  return best;
}

// Build a few-shot text block from the matched heuristic's examples.
// This is appended to the main prompt so the model copies the pattern.
function buildFewShotBlock(questionText) {
  const heuristic = classifyHeuristic(questionText);
  if (!heuristic) return '';

  let block = `\n\nIMPORTANT — This question matches the "${heuristic.heuristic}" pattern.\n`;
  block += `${heuristic.description}\n`;
  block += `Follow the SAME bar-model structure, segment layout, is_empty flags, comparison brackets, and workflow style shown in these gold-standard worked examples. Adapt names and numbers to the new question, but keep the method identical:\n\n`;

  heuristic.examples.forEach((ex, i) => {
    block += `--- GOLD EXAMPLE ${i + 1} ---\n`;
    block += `Question: ${ex.question}\n`;
    block += `Correct analysis (JSON):\n${JSON.stringify(ex.gold_output, null, 2)}\n\n`;
  });

  block += `Now produce the SAME quality of structured output for the new question, matching this pattern exactly.\n`;
  return block;
}

module.exports = { classifyHeuristic, buildFewShotBlock, LIBRARY };
