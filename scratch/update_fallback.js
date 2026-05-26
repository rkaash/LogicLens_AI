const fs = require('fs');
const path = require('path');

const targetFilePath = path.join(__dirname, '..', 'backend', 'index.js');
let content = fs.readFileSync(targetFilePath, 'utf8');

const startMarker = 'function fallbackSolve(questionText) {';
const startIndex = content.indexOf(startMarker);

const endMarker = 'function callOpenAI(';
const endIndex = content.indexOf(endMarker);

if (startIndex === -1 || endIndex === -1) {
  console.error("Markers not found! startIndex:", startIndex, "endIndex:", endIndex);
  process.exit(1);
}

const commentMarker = '// ----------------------------------------------------';
const lastCommentIndex = content.lastIndexOf(commentMarker, endIndex);
if (lastCommentIndex === -1 || lastCommentIndex < startIndex) {
  console.error("Comment marker not found!");
  process.exit(1);
}

const partBefore = content.substring(0, startIndex);
const partAfter = content.substring(lastCommentIndex);

const newFallbackSolve = `function fallbackSolve(questionText) {
  const normalized = questionText.toLowerCase();
  const numberRegex = /\\d+/g;
  const numbers = (questionText.match(numberRegex) || []).map(Number);
  let solved;

  const localMasterDict = { ms: {}, zh: {}, ta: {} };
  function addTrans(en, ms, zh, ta) {
    localMasterDict.ms[en] = ms;
    localMasterDict.zh[en] = zh;
    localMasterDict.ta[en] = ta;
  }

  // Extract entities
  const honorificRegex = /(Mrs\\s+[A-Z][a-z]+|Mr\\s+[A-Z][a-z]+|Mdm\\s+[A-Z][a-z]+|Miss\\s+[A-Z][a-z]+)/g;
  const honorifics = questionText.match(honorificRegex) || [];
  const labeledEntityRegex = /(Shop\\s+[A-Z]\\b|Stall\\s+[A-Z]\\b|Theatre\\s+[A-Z]\\b|Box\\s+[A-Z]\\b|Room\\s+[A-Z]\\b|Group\\s+[A-Z]\\b)/gi;
  const labeledEntities = questionText.match(labeledEntityRegex) || [];
  const colorBoxRegex = /(red\\s+box|blue\\s+box|green\\s+box|yellow\\s+box)/gi;
  const colorBoxes = questionText.match(colorBoxRegex) || [];
  const candidateNames = [];
  const stopWords = new Set(["how", "many", "after", "in", "she", "he", "it", "they", "if", "then", "when", "the", "this", "there", "what", "where", "how", "who", "whom", "whose", "which", "why"]);
  questionText.split(/\\s+/).forEach(w => {
    const cleanWord = w.replace(/[.,\\/#!$%\\^&\\*;:{}=\\-_\\x60~()?"']/g, "");
    if (cleanWord && /^[A-Z][a-zA-Z]*$/.test(cleanWord) && !stopWords.has(cleanWord.toLowerCase())) {
      candidateNames.push(cleanWord);
    }
  });
  const rawEntities = [...honorifics, ...labeledEntities, ...colorBoxes, ...candidateNames];
  const seen = new Set();
  const entities = [];
  for (const ent of rawEntities) {
    const nEnt = ent.toLowerCase();
    if (!seen.has(nEnt)) {
      seen.add(nEnt);
      entities.push(ent);
    }
  }
  while (entities.length < 3) {
    if (entities.length === 0) entities.push("Entity A");
    else if (entities.length === 1) entities.push("Entity B");
    else if (entities.length === 2) entities.push("Entity C");
  }

  // Extract unit
  let unit = "items";
  const blacklist = new Set(["more", "fewer", "less", "than", "to", "at", "so", "in", "on", "of", "the", "after", "before", "each", "altogether", "had", "has", "have", "was", "were", "did", "does", "is", "are"]);
  const wordsAndPunct = questionText.split(/\\s+/);
  for (let i = 0; i < wordsAndPunct.length; i++) {
    const w = wordsAndPunct[i].replace(/[.,\\/#!$%\\^&\\*;:{}=\\-_\\x60~()?"']/g, "");
    if (w.match(/^\\d+$/) && i + 1 < wordsAndPunct.length) {
      let candidate = [];
      for (let j = 1; j <= 3; j++) {
        if (i + j < wordsAndPunct.length) {
          const nextW = wordsAndPunct[i+j].replace(/[.,\\/#!$%\\^&\\*;:{}=\\-_\\x60~()?"']/g, "").toLowerCase();
          if (nextW && !blacklist.has(nextW) && nextW.length > 1) {
            candidate.push(nextW);
          } else {
            break;
          }
        }
      }
      if (candidate.length > 0) {
        unit = candidate.join(" ");
        break;
      }
    }
  }

  const unitDict = {
    ms: { "pins": "pin", "cookies": "biskut", "seats": "tempat duduk", "durians": "durian", "beads": "manik", "ice cream sticks": "batang aiskrim", "dresses": "pakaian", "apples": "epal", "pears": "pir", "oranges": "oren", "books": "buku", "pencils": "pensil", "toys": "mainan", "sweets": "gula-gula", "toothpicks": "pencungkil gigi", "items": "item" },
    zh: { "pins": "别针", "cookies": "饼干", "seats": "座位", "durians": "榴莲", "beads": "珠子", "ice cream sticks": "冰淇淋棒", "dresses": "连衣裙", "apples": "苹果", "pears": "梨", "oranges": "橘子", "books": "书", "pencils": "铅笔", "toys": "玩具", "sweets": "糖果", "toothpicks": "牙签", "items": "物品" },
    ta: { "pins": "பின்கள்", "cookies": "குக்கீகள்", "seats": "இருக்கைகள்", "durians": "துரியன்கள்", "beads": "மணிகள்", "ice cream sticks": "ஐஸ்கிரீம் குச்சிகள்", "dresses": "ஆடைகள்", "apples": "ஆப்பிள்கள்", "pears": "பேரிக்காய்கள்", "oranges": "ஆரஞ்சுகள்", "books": "புத்தகங்கள்", "pencils": "பென்சில்கள்", "toys": "பொம்மைகள்", "sweets": "மிட்டாய்கள்", "toothpicks": "பற்குச்சிகள்", "items": "பொருட்கள்" }
  };
  const unit_ms = unitDict.ms[unit] || unitDict.ms[unit.replace(/s$/, "")] || unit;
  const unit_zh = unitDict.zh[unit] || unitDict.zh[unit.replace(/s$/, "")] || unit;
  const unit_ta = unitDict.ta[unit] || unitDict.ta[unit.replace(/s$/, "")] || unit;

  // Classify heuristic
  const matched = classifyHeuristic(questionText);
  let heuristic = matched ? matched.heuristic : '';
  if (!heuristic) {
    if (numbers.length >= 3) {
      const maxVal = Math.max(...numbers);
      const minVals = numbers.filter(n => n !== maxVal);
      if (maxVal > 100 && minVals.every(n => n < maxVal / 2)) {
        heuristic = 'heuristic3_chained';
      } else {
        heuristic = 'heuristic1_comparison';
      }
    } else if (numbers.length === 2) {
      if (normalized.includes('same number') || normalized.includes('same as') || normalized.includes('equal')) {
        heuristic = 'heuristic2_equalize';
      } else {
        const isSub = normalized.includes('left') || normalized.includes('lose') || normalized.includes('give') || normalized.includes('subtract') || normalized.includes('remain') || normalized.includes('different') || normalized.includes('away') || normalized.includes('sold');
        heuristic = isSub ? 'subtraction_basic' : 'addition_basic';
      }
    } else {
      heuristic = 'addition_basic';
    }
  }

  // 1. Chained Comparison
  if (heuristic === 'heuristic3_chained' && numbers.length >= 3) {
    const val1 = numbers[0];
    const val2 = numbers[1];
    const val3 = numbers[2];
    const ent1 = entities[0];
    const ent2 = entities[1];
    const ent3 = entities[2];

    const sentences = questionText.split(/[.!?]+/);
    let comp1Direction = "more";
    let comp2Direction = "more";
    sentences.forEach(s => {
      if (s.includes(String(val2))) {
        if (s.toLowerCase().includes("fewer") || s.toLowerCase().includes("less")) comp1Direction = "fewer";
      }
      if (s.includes(String(val3))) {
        if (s.toLowerCase().includes("fewer") || s.toLowerCase().includes("less")) comp2Direction = "fewer";
      }
    });

    const valEnt2 = (comp1Direction === "more") ? (val1 - val2) : (val1 + val2);
    const valEnt3 = (comp2Direction === "more") ? (valEnt2 + val3) : (valEnt2 - val3);

    const givenFact1 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${ent1} has\`;
    const givenFact2 = \`\${ent1}'s \${comp1Direction} \${unit} compared to \${ent2}\`;
    const givenFact3 = \`\${ent3}'s \${comp2Direction} \${unit} compared to \${ent2}\`;
    const missingStep = \`How many \${unit} \${ent2} has (\${ent1} \${comp1Direction === "more" ? "minus" : "plus"} \${val2})\`;
    const findingStep = \`How many \${unit} \${ent3} has\`;
    const finalAns = \`\${valEnt3} \${unit}\`;
    const solutionLabel = \`\${ent3}'s \${unit}\`;
    const answerSentence = \`\${ent3} has \${valEnt3} \${unit}.\`;

    addTrans(givenFact1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki \${ent1}\`, \`\${ent1}拥有的\${unit_zh}\`, \`\${ent1} வைத்துள்ள \${unit_ta}\`);
    addTrans(givenFact2, \`\${comp1Direction === "more" ? "Kelebihan" : "Kekurangan"} \${unit_ms} \${ent1} berbanding \${ent2}\`, \`\${ent1}比\${ent2}\${comp1Direction === "more" ? "多" : "少"}的\${unit_zh}\`, \`\${ent2} உடன் ஒப்பிடும்போது \${ent1} இன் \${comp1Direction === "more" ? "கூடுதல்" : "குறைவான"} \${unit_ta}\`);
    addTrans(givenFact3, \`\${comp2Direction === "more" ? "Kelebihan" : "Kekurangan"} \${unit_ms} \${ent3} berbanding \${ent2}\`, \`\${ent3}比\${ent2}\${comp2Direction === "more" ? "多" : "少"}的\${unit_zh}\`, \`\${ent2} உடன் ஒப்பிடும்போது \${ent3} இன் \${comp2Direction === "more" ? "கூடுதல்" : "குறைவான"} \${unit_ta}\`);
    addTrans(missingStep, \`Bilangan \${unit_ms} yang dimiliki \${ent2} (\${ent1} \${comp1Direction === "more" ? "tolak" : "tambah"} \${val2})\`, \`\${ent2}拥有的\${unit_zh}数量 (\${ent1} \${comp1Direction === "more" ? "减去" : "加上"} \${val2})\`, \`\${ent2} வைத்துள்ள \${unit_ta} எண்ணிக்கை (\${ent1} \${comp1Direction === "more" ? "கழித்தல்" : "கூட்டல்"} \${val2})\`);
    addTrans(\`How many \${unit} \${ent1} and \${ent3} have together\`, \`Jumlah \${unit_ms} yang dimiliki oleh \${ent1} dan \${ent3} bersama-sama\`, \`\${ent1}和\${ent3}总共拥有的\${unit_zh}\`, \`\${ent1} மற்றும் \${ent3} இணைந்து வைத்துள்ள மொத்த \${unit_ta}\`);
    addTrans(\`How many \${unit} \${ent1} gave to \${ent2}\`, \`Bilangan \${unit_ms} yang diberikan oleh \${ent1} kepada \${ent2}\`, \`\${ent1}给\${ent2}的\${unit_zh}数量\`, \`\${ent1} \${ent2} க்கு கொடுத்த \${unit_ta} எண்ணிக்கை\`);
    addTrans(findingStep, \`Bilangan \${unit_ms} yang dimiliki oleh \${ent3}\`, \`\${ent3}拥有的\${unit_zh}数量\`, \`\${ent3} வைத்துள்ள \${unit_ta} எண்ணிக்கை\`);
    addTrans(\`How many \${unit} \${ent2} has\`, \`Bilangan \${unit_ms} yang dimiliki oleh \${ent2}\`, \`\${ent2}拥有的\${unit_zh}数量\`, \`\${ent2} வைத்துள்ள \${unit_ta} எண்ணிக்கை\`);
    addTrans(\`How many more \${unit} \${ent1} has than \${ent3}\`, \`Berapakah \${unit_ms} lebih yang dimiliki oleh \${ent1} berbanding \${ent3}\`, \`\${ent1}比\${ent3}多多少个\${unit_zh}\`, \`\${ent3} ஐ விட \${ent1} எத்தனை \${unit_ta} அதிகமாக வைத்துள்ளார்\`);
    addTrans(\`\${ent1} has \${val2} \${comp1Direction} than \${ent2}, so \${comp1Direction === "more" ? "subtract" : "add"} to find \${ent2}'s amount first.\`, \`\${ent1} mempunyai \${val2} \${unit_ms} \${comp1Direction === "more" ? "lebih" : "kurang"} daripada \${ent2}, jadi \${comp1Direction === "more" ? "tolak" : "tambah"} untuk mencari jumlah \${ent2} terlebih dahulu.\`, \`\${ent1}比\${ent2}\${comp1Direction === "more" ? "多" : "少"}\${val2}个，因此先\${comp1Direction === "more" ? "减去" : "加上"}\${val2}求出\${ent2}的数量。\`, \`\${ent2} ஐ விட \${ent1} \${val2} \${comp1Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார், எனவே முதலில் \${ent2} இன் அளவைக் கண்டறிய \${comp1Direction === "more" ? "கழிக்கவும்" : "கூட்டவும்"}.\`);
    addTrans(\`\${ent3} has \${val3} \${comp2Direction} than \${ent2}, so \${comp2Direction === "more" ? "add" : "subtract"} \${val3} \${comp2Direction === "more" ? "to" : "from"} \${ent2}'s amount.\`, \`\${ent3} mempunyai \${val3} \${unit_ms} \${comp2Direction === "more" ? "lebih" : "kurang"} daripada \${ent2}, jadi \${comp2Direction === "more" ? "tambah" : "tolak"} \${val3} \${comp2Direction === "more" ? "kepada" : "daripada"} jumlah \${ent2}.\`, \`\${ent3}比\${ent2}\${comp2Direction === "more" ? "多" : "少"}\${val3}个，因此在\${ent2}的数量上\${comp2Direction === "more" ? "加上" : "减去"}\${val3}。\`, \`\${ent2} ஐ விட \${ent3} \${val3} \${comp2Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார், எனவே \${ent2} இன் அளவோடு \${val3} ஐ \${comp2Direction === "more" ? "கூட்டவும்" : "கழிக்கவும்"}.\`);
    addTrans(finalAns, \`\${valEnt3} \${unit_ms}\`, \`\${valEnt3}个\${unit_zh}\`, \`\${valEnt3} \${unit_ta}\`);
    addTrans(solutionLabel, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} \${ent3}\`, \`\${ent3}的\${unit_zh}\`, \`\${ent3} இன் \${unit_ta}\`);
    addTrans(answerSentence, \`\${ent3} mempunyai \${valEnt3} \${unit_ms}.\`, \`\${ent3} mempunyai \${valEnt3} \${unit_ms}.\`, \`\${ent3} இடம் \${valEnt3} \${unit_ta} உள்ளன.\`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: \`\${ent1} mempunyai \${val1} \${unit_ms}. Ia mempunyai \${val2} \${unit_ms} \${comp1Direction === "more" ? "lebih" : "kurang"} daripada \${ent2}. \${ent3} mempunyai \${val3} \${unit_ms} \${comp2Direction === "more" ? "lebih" : "kurang"} daripada \${ent2}. Berapakah \${unit_ms} yang dimiliki oleh \${ent3}?\`,
        zh: \`\${ent1}有\${val1}个\${unit_zh}。它比\${ent2}\${comp1Direction === "more" ? "多" : "少"}\${val2}个\${unit_zh}。\${ent3}比\${ent2}\${comp2Direction === "more" ? "多" : "少"}\${val3}个\${unit_zh}。\${ent3}有多少个\${unit_zh}？\`,
        ta: \`\${ent1} இடம் \${val1} \${unit_ta} உள்ளன. அது \${ent2} ஐ விட \${val2} \${unit_ta} \${comp1Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார். \${ent3} \${ent2} ஐ விட \${val3} \${unit_ta} \${comp2Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார். \${ent3} எத்தனை \${unit_ta} களைக் கொண்டுள்ளார்?\`
      },
      analysis: {
        original_question: questionText,
        given: [
          { fact: givenFact1, value: String(val1) },
          { fact: givenFact2, value: String(val2) },
          { fact: givenFact3, value: String(val3) }
        ],
        missing: [missingStep],
        missing_options: [
          missingStep,
          \`How many \${unit} \${ent1} and \${ent3} have together\`,
          \`How many \${unit} \${ent1} gave to \${ent2}\`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          \`How many \${unit} \${ent2} has\`,
          \`How many more \${unit} \${ent1} has than \${ent3}\`
        ],
        operation_needed: [comp1Direction === "more" ? "subtraction" : "addition", comp2Direction === "more" ? "addition" : "subtraction"],
        workflow: [
          {
            step: 1,
            operation: comp1Direction === "more" ? "subtract" : "add",
            expression: \`\${val1} \${comp1Direction === "more" ? "-" : "+"} \${val2}\`,
            explanation: \`\${ent1} has \${val2} \${comp1Direction} than \${ent2}, so \${comp1Direction === "more" ? "subtract" : "add"} to find \${ent2}'s amount first.\`,
            result: String(valEnt2)
          },
          {
            step: 2,
            operation: comp2Direction === "more" ? "add" : "subtract",
            expression: \`\${valEnt2} \${comp2Direction === "more" ? "+" : "-"} \${val3}\`,
            explanation: \`\${ent3} has \${val3} \${comp2Direction} than \${ent2}, so \${comp2Direction === "more" ? "add" : "subtract"} \${val3} \${comp2Direction === "more" ? "to" : "from"} \${ent2}'s amount.\`,
            result: String(valEnt3)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: ent2, segments: [{ value: \`\${ent2}'s \${unit}\`, is_empty: false }] },
            { label: ent1, segments: [{ value: \`\${ent2}'s \${unit}\`, is_empty: false }, { value: String(val2), is_empty: true }] },
            { label: ent3, segments: [{ value: \`\${ent2}'s \${unit}\`, is_empty: true }, { value: String(val3), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 2,
            target_segment_indices: [0, 1],
            value: String(valEnt3)
          },
          solution: {
            label: solutionLabel,
            expression: \`\${valEnt2} \${comp2Direction === "more" ? "+" : "-"} \${val3}\`,
            result: String(valEnt3),
            answer_sentence: answerSentence
          }
        }
      }
    };
  }
  // 2. Heuristic 1: Comparison
  else if (heuristic === 'heuristic1_comparison' && numbers.length >= 2) {
    const val1 = numbers[0];
    const val2 = numbers[1];
    const ent1 = entities[0];
    const ent2 = entities[1];
    const ent3 = entities[2];

    const sentences = questionText.split(/[.!?]+/);
    let comp1Direction = "more";
    let comp2Direction = "fewer";
    sentences.forEach(s => {
      if (s.includes(String(val1))) {
        if (s.toLowerCase().includes("fewer") || s.toLowerCase().includes("less")) comp1Direction = "fewer";
      }
      if (s.includes(String(val2))) {
        if (s.toLowerCase().includes("fewer") || s.toLowerCase().includes("less")) comp2Direction = "fewer";
      }
    });

    const isComp1More = comp1Direction === "more";
    const isComp2More = comp2Direction === "more";
    const result = (isComp1More !== isComp2More) ? (val1 + val2) : Math.abs(val1 - val2);

    let entSmall = ent3, entMid = ent2, entLarge = ent1;
    let gapSmall = val2, gapLarge = val1;
    if (!isComp1More && isComp2More) {
      entSmall = ent1; entMid = ent2; entLarge = ent3;
      gapSmall = val1; gapLarge = val2;
    }

    const givenFact1 = \`\${ent1}'s extra \${unit} compared to \${ent2}\`;
    const givenFact2 = \`\${ent3}'s fewer \${unit} compared to \${ent2}\`;
    const missingStep = \`The gap from \${entSmall} up to \${entMid}, plus the gap from \${entMid} up to \${entLarge}\`;
    const findingStep = \`How many more \${unit} \${entLarge} has than \${entSmall}\`;
    const finalAns = \`\${result} \${unit}\`;
    const solutionLabel = \`\${entLarge}'s extra \${unit} than \${entSmall}\`;
    const answerSentence = \`\${entLarge} has \${result} more \${unit} than \${entSmall}.\`;

    addTrans(givenFact1, \`\${comp1Direction === "more" ? "Kelebihan" : "Kekurangan"} \${unit_ms} \${ent1} berbanding \${ent2}\`, \`\${ent1}比\${ent2}\${comp1Direction === "more" ? "多" : "少"}的\${unit_zh}\`, \`\${ent2} உடன் ஒப்பிடும்போது \${ent1} இன் \${comp1Direction === "more" ? "கூடுதல்" : "குறைவான"} \${unit_ta}\`);
    addTrans(givenFact2, \`\${comp2Direction === "more" ? "Kelebihan" : "Kekurangan"} \${unit_ms} \${ent3} berbanding \${ent2}\`, \`\${ent3}比\${ent2}\${comp2Direction === "more" ? "多" : "少"}的\${unit_zh}\`, \`\${ent2} உடன் ஒப்பிடும்போது \${ent3} இன் \${comp2Direction === "more" ? "கூடுதல்" : "குறைவான"} \${unit_ta}\`);
    addTrans(missingStep, \`Jurang dari \${entSmall} ke \${entMid}, ditambah jurang dari \${entMid} ke \${entLarge}\`, \`从\${entSmall}到\${entMid}的差距，加上从\${entMid}到\${entLarge}的差距\`, \`\${entSmall} இலிருந்து \${entMid} வரையான இடைவெளி, அத்துடன் \${entMid} இலிருந்து \${entLarge} வரையான இடைவெளி\`);
    addTrans(\`The total number of \${unit} \${entMid} has\`, \`Jumlah bilangan \${unit_ms} yang dimiliki oleh \${entMid}\`, \`\${entMid}拥有的\${unit_zh}总数\`, \`\${entMid} வைத்துள்ள மொத்த \${unit_ta} எண்ணிக்கை\`);
    addTrans(\`The number of \${unit} \${entSmall} gives to \${entLarge}\`, \`Bilangan \${unit_ms} yang diberikan oleh \${entSmall} kepada \${entLarge}\`, \`\${entSmall}给\${entLarge}的\${unit_zh}数量\`, \`\${entSmall} \${entLarge} க்கு கொடுத்த \${unit_ta} எண்ணிக்கை\`);
    addTrans(findingStep, \`Berapakah lebih \${unit_ms} \${entLarge} ada berbanding \${entSmall}\`, \`\${entLarge}比\${entSmall}多多少个\${unit_zh}\`, \`\${entSmall} ஐ விட \${entLarge} எத்தனை \${unit_ta} அதிகமாக வைத்துள்ளார்\`);
    addTrans(\`How many \${unit} \${entMid} has in total\`, \`Berapakah jumlah \${unit_ms} yang dimiliki oleh \${entMid}\`, \`\${entMid}拥有的\${unit_zh}总数\`, \`\${entMid} வைத்துள்ள மொத்த \${unit_ta} எண்ணிக்கை\`);
    addTrans(\`How many fewer \${unit} \${entSmall} has than \${entMid}\`, \`Berapakah kurang \${unit_ms} yang dimiliki oleh \${entSmall} berbanding \${entMid}\`, \`\${entMid} ஐ விட \${entSmall} எத்தனை \${unit_ta} குறைவாக வைத்துள்ளார்\`, \`\${entSmall} ஐ விட \${entMid} எத்தனை \${unit_ta} குறைவாக வைத்துள்ளார்\`);
    addTrans(\`\${entSmall} is \${gapSmall} below \${entMid} and \${entLarge} is \${gapLarge} above \${entMid}, so add both gaps.\`, \`\${entSmall} adalah \${gapSmall} di bawah \${entMid} dan \${entLarge} adalah \${gapLarge} di atas \${entMid}, jadi tambah kedua-dua jurang.\`, \`\${entSmall}比\${entMid}少\${gapSmall}，而\${entLarge}比\${entMid}多\${gapLarge}，因此将两个差距相加。\`, \`\${entSmall} \${entMid} ஐ விட \${gapSmall} குறைவாகவும் \${entLarge} \${entMid} ஐ விட \${gapLarge} அதிகமாகவும் உள்ளார், எனவே இரண்டு இடைவெளிகளையும் கூட்டவும்.\`);
    addTrans(finalAns, \`\${result} \${unit_ms}\`, \`\${result}个\${unit_zh}\`, \`\${result} \${unit_ta}\`);
    addTrans(solutionLabel, \`Kelebihan \${unit_ms} \${entLarge} daripada \${entSmall}\`, \`\${entLarge}比\${entSmall}多的\${unit_zh}\`, \`\${entSmall} ஐ விட \${entLarge} இன் கூடுதல் \${unit_ta}\`);
    addTrans(answerSentence, \`\${entLarge} mempunyai \${result} lebih \${unit_ms} daripada \${entSmall}.\`, \`\${entLarge}比\${entSmall}多 \${result} 个\${unit_zh}。\`, \`\${entSmall} ஐ விட \${entLarge} இடம் \${result} \${unit_ta} அதிகமாக உள்ளன.\`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: \`\${ent1} mempunyai \${val1} \${unit_ms} lebih daripada \${ent2}. \${ent3} mempunyai \${val2} \${unit_ms} kurang daripada \${ent2}. Berapakah \${unit_ms} lebih yang dimiliki oleh \${ent1} berbanding \${ent3}?\`,
        zh: \`\${ent1}比\${ent2}多\${val1}个\${unit_zh}。\${ent3}比\${ent2}少\${val2}个\${unit_zh}。\${ent1}比\${ent3}多多少个\${unit_zh}？\`,
        ta: \`\${ent2} ஐ விட \${ent1} \${val1} \${unit_ta} அதிகமாக வைத்துள்ளார். \${ent2} ஐ விட \${ent3} \${val2} \${unit_ta} குறைவாக வைத்துள்ளார். \${ent3} ஐ விட \${ent1} எத்தனை \${unit_ta} அதிகமாக வைத்துள்ளார்?\`
      },
      analysis: {
        original_question: questionText,
        given: [
          { fact: givenFact1, value: String(val1) },
          { fact: givenFact2, value: String(val2) }
        ],
        missing: [missingStep],
        missing_options: [
          missingStep,
          \`The total number of \${unit} \${entMid} has\`,
          \`The number of \${unit} \${entSmall} gives to \${entLarge}\`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          \`How many \${unit} \${entMid} has in total\`,
          \`How many fewer \${unit} \${entSmall} has than \${entMid}\`
        ],
        operation_needed: ["addition"],
        workflow: [
          {
            step: 1,
            operation: "add",
            expression: \`\${gapSmall} + \${gapLarge}\`,
            explanation: \`\${entSmall} is \${gapSmall} below \${entMid} and \${entLarge} is \${gapLarge} above \${entMid}, so add both gaps.\`,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: entSmall, segments: [{ value: \`\${entSmall}'s \${unit}\`, is_empty: false }] },
            { label: entMid, segments: [{ value: \`\${entSmall}'s \${unit}\`, is_empty: false }, { value: String(gapSmall), is_empty: true }] },
            { label: entLarge, segments: [{ value: \`\${entSmall}'s \${unit}\`, is_empty: false }, { value: String(gapSmall), is_empty: true }, { value: String(gapLarge), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 2,
            target_segment_indices: [1, 2],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: \`\${gapSmall} + \${gapLarge}\`,
            result: String(result),
            answer_sentence: answerSentence
          }
        }
      }
    };
  }
  // 3. Heuristic 2: Equalize
  else if (heuristic === 'heuristic2_equalize' && numbers.length >= 2) {
    const val1 = numbers[0];
    const val2 = numbers[1];
    const ent1 = entities[0];
    const ent2 = entities[1];

    const minVal = Math.min(val1, val2);
    const maxVal = Math.max(val1, val2);
    const entMin = (val1 === minVal) ? ent1 : ent2;
    const entMax = (val1 === minVal) ? ent2 : ent1;
    const result = maxVal - minVal;

    const givenFact1 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMin} has now\`;
    const givenFact2 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMax} has\`;
    const missingStep = \`The gap between \${entMin}'s \${minVal} \${unit} and \${entMax}'s \${maxVal} \${unit}\`;
    const missingStepExplanation = \`Subtract \${entMin}'s amount from \${entMax}'s amount to find the missing gap.\`;
    const findingStep = \`How many \${unit} \${entMin} must buy to match \${entMax}\`;

    const finalAns = \`\${result} \${unit}\`;
    const solutionLabel = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMin} must buy\`;
    const answerSentence = \`\${entMin} must buy \${result} \${unit}.\`;

    addTrans(givenFact1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki \${entMin} sekarang\`, \`\${entMin}现在拥有的\${unit_zh}\`, \`\${entMin} இப்போது வைத்துள்ள \${unit_ta}\`);
    addTrans(givenFact2, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki \${entMax}\`, \`\${entMax}拥有的\${unit_zh}\`, \`\${entMax} வைத்துள்ள \${unit_ta}\`);
    addTrans(missingStep, \`Jurang antara \${minVal} \${unit_ms} \${entMin} dan \${maxVal} \${unit_ms} \${entMax}\`, \`\${entMin}的\${minVal}个与\${entMax}的\${maxVal}个之间的差距\`, \`\${entMin} இன் \${minVal} \${unit_ta} மற்றும் \${entMax} இன் \${maxVal} \${unit_ta} ஆகியவற்றுக்கு இடையேயான இடைவெளி\`);
    addTrans(missingStepExplanation, \`Tolak jumlah \${entMin} daripada jumlah \${entMax} untuk mencari jurang yang hilang.\`, \`从\${entMax}的数量中减去\${entMin}的数量以找出差距。\`, \`இடைவெளியைக் கண்டறிய \${entMax} இன் அளவிலிருந்து \${entMin} இன் அளவைக் கழிக்கவும்.\`);
    addTrans(findingStep, \`Berapakah \${unit_ms} yang mesti dibeli oleh \${entMin} untuk menyamai \${entMax}\`, \`\${entMin}必须购买多少个\${unit_zh}才能与\${entMax}相同\`, \`\${entMax} உடன் பொருந்துவதற்கு \${entMin} எத்தனை \${unit_ta} வாங்க வேண்டும்\`);
    addTrans(\`The total \${unit} both have together\`, \`Jumlah keseluruhan \${unit_ms} yang dimiliki oleh kedua-duanya sekali\`, \`两者总共拥有的\${unit_zh}\`, \`இருவரும் இணைந்து வைத்துள்ள மொத்த \${unit_ta}\`);
    addTrans(\`The number of \${unit} \${entMax} must give away\`, \`Bilangan \${unit_ms} yang mesti diberikan oleh \${entMax}\`, \`\${entMax}必须给出的\${unit_zh}数量\`, \`\${entMax} கொடுக்க வேண்டிய \${unit_ta} எண்ணிக்கை\`);
    addTrans(\`The total \${unit} they have altogether\`, \`Jumlah keseluruhan \${unit_ms} yang mereka miliki bersama\`, \`他们总共拥有的\${unit_zh}\`, \`அவர்கள் இருவரும் இணைந்து வைத்துள்ள மொத்த \${unit_ta}\`);
    addTrans(\`How many \${unit} \${entMax} has\`, \`Berapakah \${unit_ms} yang dimiliki oleh \${entMax}\`, \`\${entMax} எத்தனை \${unit_ta} வைத்துள்ளார்\`, \`\${entMax} வைத்துள்ள \${unit_ta}\`);
    addTrans(finalAns, \`\${result} \${unit_ms}\`, \`\${result}个\${unit_zh}\`, \`\${result} \${unit_ta}\`);
    addTrans(solutionLabel, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dibeli oleh \${entMin}\`, \`\${entMin}必须购买的\${unit_zh}\`, \`\${entMin} வாங்க வேண்டிய \${unit_ta}\`);
    addTrans(answerSentence, \`\${entMin} mesti membeli \${result} \${unit_ms}.\`, \`\${entMin} must buy \${result} \${unit_ms}.\`, \`\${entMin} \${result} \${unit_ta} வாங்க வேண்டும்.\`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: \`\${entMin} mempunyai \${minVal} \${unit_ms}. \${entMax} mempunyai \${maxVal} \${unit_ms}. Berapakah \${unit_ms} yang mesti dibeli oleh \${entMin} supaya dia mempunyai jumlah \${unit_ms} yang sama dengan \${entMax}?\`,
        zh: \`\${entMin}有\${minVal}个\${unit_zh}。\${entMax}有\${maxVal}个\${unit_zh}。\${entMin}必须购买多少个\${unit_zh}才能和\${entMax}有相同数量的\${unit_zh}？\`,
        ta: \`\${entMin} இடம் \${minVal} \${unit_ta} உள்ளன. \${entMax} இடம் \${maxVal} \${unit_ta} உள்ளன. \${entMax} இன் அதே எண்ணிக்கையிலான \${unit_ta} களைப் பெற \${entMin} எத்தனை \${unit_ta} களை வாங்க வேண்டும்?\`
      },
      analysis: {
        original_question: questionText,
        given: [
          { fact: givenFact1, value: String(minVal) },
          { fact: givenFact2, value: String(maxVal) }
        ],
        missing: [missingStep],
        missing_options: [
          missingStep,
          \`The total \${unit} both have together\`,
          \`The number of \${unit} \${entMax} must give away\`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          \`The total \${unit} they have altogether\`,
          \`How many \${unit} \${entMax} has\`
        ],
        operation_needed: ["subtraction"],
        workflow: [
          {
            step: 1,
            operation: "subtract",
            expression: \`\${maxVal} - \${minVal}\`,
            explanation: missingStepExplanation,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: entMin, segments: [{ value: String(minVal), is_empty: false }] },
            { label: entMax, segments: [{ value: String(minVal), is_empty: false }, { value: String(result), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 1,
            target_segment_indices: [1],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: \`\${maxVal} - \${minVal}\`,
            result: String(result),
            answer_sentence: answerSentence
          }
        }
      }
    };
  }
  // 4. Addition Basic
  else if (heuristic === 'addition_basic' && numbers.length >= 2) {
    const val1 = numbers[0];
    const val2 = numbers[1];
    const ent1 = entities[0];
    const ent2 = entities[1];
    const result = val1 + val2;

    const givenFact1 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${ent1} had\`;
    const givenFact2 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${ent2} sold\`;
    const missingStep = \`The amount \${ent2} had after selling, which equals \${ent1}'s \${val1}\`;
    const missingStepExplanation = \`After selling \${val2}, \${ent2} matched \${ent1}'s \${val1}, so add the \${val2} back to find the starting amount.\`;
    const findingStep = \`How many \${unit} \${ent2} had at first\`;

    const finalAns = \`\${result} \${unit}\`;
    const barLabel1 = \`\${ent1} \${unit}\`;
    const solutionLabel = \`\${ent2} \${unit} at first\`;
    const answerSentence = \`\${ent2} had \${result} \${unit} at first.\`;

    addTrans(givenFact1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh \${ent1}\`, \`\${ent1}拥有的\${unit_zh}\`, \`\${ent1} வைத்துள்ள \${unit_ta}\`);
    addTrans(givenFact2, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dijual oleh \${ent2}\`, \`\${ent2}卖出的\${unit_zh}\`, \`\${ent2} விற்ற \${unit_ta}\`);
    addTrans(missingStep, \`Jumlah \${unit_ms} \${ent2} selepas menjual, yang menyamai \${val1} \${ent1}\`, \`\${ent2}出售后的数量，等于\${ent1}的\${val1}\`, \`விற்ற பிறகு \${ent2} வைத்துள்ள அளவு, இது \${ent1} இன் \${val1} க்கு சமம்\`);
    addTrans(missingStepExplanation, \`Selepas menjual \${val2}, \${ent2} menyamai \${val1} \${ent1}, jadi tambah kembali \${val2} untuk mencari jumlah permulaan.\`, \`出售\${val2}后，\${ent2}与\${ent1}的\${val1}相同，因此将\${val2}加回以求出初始数量。\`, \`\${val2} ஐ விற்ற பிறகு \${ent2} \${ent1} இன் \${val1} உடன் பொருந்தியது, எனவே தொடக்க அளவைக் கண்டறிய \${val2} ஐ மீண்டும் கூட்டவும்.\`);
    addTrans(findingStep, \`Berapakah \${unit_ms} yang dimiliki oleh \${ent2} pada mulanya\`, \`\${ent2}起初有多少个\${unit_zh}\`, \`\${ent2} முதலில் எத்தனை \${unit_ta} வை வைத்திருந்தார்\`);
    addTrans(\`The total \${unit} both sold\`, \`Jumlah keseluruhan \${unit_ms} yang dijual oleh kedua-duanya sekali\`, \`两者总共卖出的\${unit_zh}\`, \`இருவரும் விற்ற மொத்த \${unit_ta}\`);
    addTrans(\`The \${unit} \${ent1} bought\`, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dibeli oleh \${ent1}\`, \`\${ent1}购买的\${unit_zh}\`, \`\${ent1} வாங்கிய \${unit_ta}\`);
    addTrans(\`How many \${unit} \${ent1} had at first\`, \`Berapakah \${unit_ms} yang dimiliki oleh \${ent1} pada mulanya\`, \`\${ent1}起初有多少个\${unit_zh}\`, \`\${ent1} முதலில் எத்தனை \${unit_ta} களைக் கொண்டிருந்தார்\`);
    addTrans(\`How many \${unit} were sold altogether\`, \`Berapakah jumlah keseluruhan \${unit_ms} yang dijual\`, \`总共卖出了多少个\${unit_zh}\`, \`மொத்தமாக எத்தனை \${unit_ta} விற்கப்பட்டன\`);
    addTrans(finalAns, \`\${result} \${unit_ms}\`, \`\${result}个\${unit_zh}\`, \`\${result} \${unit_ta}\`);
    addTrans(barLabel1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} \${ent1}\`, \`\${ent1}的\${unit_zh}\`, \`\${ent1} இன் \${unit_ta}\`);
    addTrans(solutionLabel, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} \${ent2} pada mulanya\`, \`\${ent2}起初的\${unit_zh}\`, \`\${ent2} இன் ஆரம்ப \${unit_ta}\`);
    addTrans(answerSentence, \`\${ent2} mempunyai \${result} \${unit_ms} pada mulanya.\`, \`\${ent2}起初有 \${result} 个\${unit_zh}。\`, \`\${ent2} முதலில் \${result} \${unit_ta} வை வைத்திருந்தார்.\`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: \`\${ent1} mempunyai \${val1} \${unit_ms}. Selepas \${ent2} menjual \${val2} \${unit_ms}, ia mempunyai jumlah \${unit_ms} yang sama dengan \${ent1}. Berapakah \${unit_ms} yang dimiliki oleh \${ent2} pada mulanya?\`,
        zh: \`\${ent1}有\${val1}个\${unit_zh}。在\${ent2}卖出\${val2}个\${unit_zh}后，它拥有的\${unit_zh}数量和\${ent1}一样。\${ent2}起初有多少个\${unit_zh}？\`,
        ta: \`\${ent1} இடம் \${val1} \${unit_ta} உள்ளன. \${ent2} \${val2} \${unit_ta} களை விற்ற பிறகு, அது \${ent1} இன் அதே எண்ணிக்கையிலான \${unit_ta} களைக் கொண்டிருந்தது. \${ent2} முதலில் எத்தனை \${unit_ta} களைக் கொண்டிருந்தார்?\`
      },
      analysis: {
        original_question: questionText,
        given: [
          { fact: givenFact1, value: String(val1) },
          { fact: givenFact2, value: String(val2) }
        ],
        missing: [missingStep],
        missing_options: [
          missingStep,
          \`The total \${unit} both sold\`,
          \`The \${unit} \${ent1} bought\`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          \`How many \${unit} \${ent1} had at first\`,
          \`How many \${unit} were sold altogether\`
        ],
        operation_needed: ["addition"],
        workflow: [
          {
            step: 1,
            operation: "add",
            expression: \`\${val1} + \${val2}\`,
            explanation: missingStepExplanation,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: ent1, segments: [{ value: barLabel1, is_empty: false }] },
            { label: \`\${ent2} (at first)\`, segments: [{ value: barLabel1, is_empty: false }, { value: String(val2), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 1,
            target_segment_indices: [0, 1],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: \`\${val1} + \${val2}\`,
            result: String(result),
            answer_sentence: answerSentence
          }
        }
      }
    };
  }
  // 5. Subtraction Basic
  else if (heuristic === 'subtraction_basic' && numbers.length >= 2) {
    const val1 = numbers[0];
    const val2 = numbers[1];
    const ent1 = entities[0];
    const ent2 = entities[1];

    const maxVal = Math.max(val1, val2);
    const minVal = Math.min(val1, val2);
    const entMax = (val1 === maxVal) ? ent1 : ent2;
    const entMin = (val1 === maxVal) ? ent2 : ent1;
    const result = maxVal - minVal;

    const givenFact1 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMin} has\`;
    const givenFact2 = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMax} has\`;
    const missingStep = \`The gap between \${entMax}'s \${maxVal} \${unit} and \${entMin}'s \${minVal} \${unit}\`;
    const missingStepExplanation = \`Subtract \${entMin}'s amount from \${entMax}'s amount to find how many \${entMax} must sell.\`;
    const findingStep = \`How many \${unit} \${entMax} must sell to match \${entMin}\`;

    const finalAns = \`\${result} \${unit}\`;
    const barLabel1 = \`\${entMin} \${unit}\`;
    const solutionLabel = \`\${unit.charAt(0).toUpperCase() + unit.slice(1)} \${entMax} must sell\`;
    const answerSentence = \`\${entMax} must sell \${result} \${unit}.\`;

    addTrans(givenFact1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh \${entMin}\`, \`\${entMin}拥有的\${unit_zh}\`, \`\${entMin} வைத்துள்ள \${unit_ta}\`);
    addTrans(givenFact2, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh \${entMax}\`, \`\${entMax}拥有的\${unit_zh}\`, \`\${entMax} வைத்துள்ள \${unit_ta}\`);
    addTrans(missingStep, \`Jurang antara \${maxVal} \${unit_ms} \${entMax} dan \${minVal} \${unit_ms} \${entMin}\`, \`\${entMax}的\${maxVal}个与\${entMin}的\${minVal}个之间的差距\`, \`\${entMax} இன் \${maxVal} \${unit_ta} மற்றும் \${entMin} இன் \${minVal} \${unit_ta} ஆகியவற்றுக்கு இடையேயான இடைவெளி\`);
    addTrans(missingStepExplanation, \`Tolak jumlah \${entMin} daripada jumlah \${entMax} untuk mencari berapa banyak yang mesti dijual oleh \${entMax}.\`, \`从\${entMax}的数量中减去\${entMin}的数量以找出\${entMax}必须卖出多少。\`, \`\${entMax} எவ்வளவு விற்க வேண்டும் என்பதைக் கண்டறிய \${entMax} இன் அளவிலிருந்து \${entMin} இன் அளவைக் கழிக்கவும்.\`);
    addTrans(findingStep, \`Berapakah \${unit_ms} yang mesti dijual oleh \${entMax} untuk menyamai \${entMin}\`, \`\${entMax}必须卖出多少个\${unit_zh}才能与\${entMin}相同\`, \`\${entMin} உடன் பொருந்துவதற்கு \${entMax} எத்தனை \${unit_ta} விற்க வேண்டும்\`);
    addTrans(\`The total \${unit} both have together\`, \`Jumlah keseluruhan \${unit_ms} yang dimiliki oleh kedua-duanya sekali\`, \`两者总共拥有的\${unit_zh}\`, \`இருவரும் இணைந்து வைத்துள்ள மொத்த \${unit_ta}\`);
    addTrans(\`The \${unit} \${entMin} must buy\`, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dibeli oleh \${entMin}\`, \`\${entMin}必须购买的\${unit_zh}\`, \`\${entMin} வாங்க வேண்டிய \${unit_ta}\`);
    addTrans(\`How many \${unit} both have together\`, \`Berapakah jumlah keseluruhan \${unit_ms} yang dimiliki oleh kedua-duanya sekali\`, \`两者总共拥有的\${unit_zh}\`, \`இருவரும் இணைந்து வைத்துள்ள மொத்த \${unit_ta}\`);
    addTrans(\`How many \${unit} \${entMin} must sell\`, \`Berapakah \${unit_ms} yang mesti dijual oleh \${entMin}\`, \`\${entMin} எத்தனை \${unit_ta} விற்க வேண்டும்\`, \`\${entMin} விற்க வேண்டிய \${unit_ta}\`);
    addTrans(finalAns, \`\${result} \${unit_ms}\`, \`\${result}个\${unit_zh}\`, \`\${result} \${unit_ta}\`);
    addTrans(barLabel1, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} \${entMin}\`, \`\${entMin}的\${unit_zh}\`, \`\${entMin} இன் \${unit_ta}\`);
    addTrans(solutionLabel, \`\${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dijual oleh \${entMax}\`, \`\${entMax} must sell\`, \`\${entMax} விற்க வேண்டிய \${unit_ta}\`);
    addTrans(answerSentence, \`\${entMax} mesti menjual \${result} \${unit_ms}.\`, \`\${entMax} must sell \${result} \${unit_ms}.\`, \`\${entMax} \${result} \${unit_ta} விற்க வேண்டும்.\`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: \`\${entMin} mempunyai \${minVal} \${unit_ms}. \${entMax} mempunyai \${maxVal} \${unit_ms}. Berapakah \${unit_ms} yang mesti dijual oleh \${entMax} supaya kedua-duanya mempunyai jumlah \${unit_ms} yang sama?\`,
        zh: \`\${entMin}有\${minVal}个\${unit_zh}。\${entMax}有\${maxVal}个\${unit_zh}。\${entMax}必须卖出多少个\${unit_zh}才能让两者的\${unit_zh}数量相同？\`,
        ta: \`\${entMin} இடம் \${minVal} \${unit_ta} உள்ளன. \${entMax} இடம் \${maxVal} \${unit_ta} உள்ளன. இருவரிடமும் ஒரே எண்ணிக்கையிலான \${unit_ta} களைப் பெற \${entMax} எத்தனை \${unit_ta} களை விற்க வேண்டும்?\`
      },
      analysis: {
        original_question: questionText,
        given: [
          { fact: givenFact1, value: String(minVal) },
          { fact: givenFact2, value: String(maxVal) }
        ],
        missing: [missingStep],
        missing_options: [
          missingStep,
          \`The total \${unit} both have together\`,
          \`The \${unit} \${entMin} must buy\`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          \`How many \${unit} both have together\`,
          \`How many \${unit} \${entMin} must sell\`
        ],
        operation_needed: ["subtraction"],
        workflow: [
          {
            step: 1,
            operation: "subtract",
            expression: \`\${maxVal} - \${minVal}\`,
            explanation: missingStepExplanation,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: entMin, segments: [{ value: barLabel1, is_empty: false }] },
            { label: entMax, segments: [{ value: barLabel1, is_empty: false }, { value: String(result), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 1,
            target_segment_indices: [1],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: \`\${maxVal} - \${minVal}\`,
            result: String(result),
            answer_sentence: answerSentence
          }
        }
      }
    };
  }

  // Safe fallback if not matched
  if (!solved) {
    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: "Sila masukkan soalan matematik sekolah rendah yang sah!",
        zh: "请输入有效的初级数学应用题！",
        ta: "செல்லுபடியாகும் தொடக்கப் பள்ளி கணித வார்த்தைப் பிரச்சினையை உள்ளிடவும்!"
      },
      analysis: {
        original_question: questionText,
        given: [],
        missing: ["Valid primary math question"],
        missing_options: ["Valid primary math question", "More information", "A clear question sentence"],
        finding: "A solvable problem statement",
        finding_options: ["A solvable problem statement", "Clear numbers and entities", "Valid question structure"],
        operation_needed: [],
        workflow: [
          {
            step: 1,
            operation: "none",
            expression: "0",
            explanation: "Please enter a valid primary math word problem!",
            result: "0"
          }
        ],
        final_answer: "0",
        bar_model: {
          bars: [
            {
              label: "No Data",
              segments: [{ value: "0", is_empty: true }]
            }
          ],
          comparison: {
            target_bar_index: 0,
            target_segment_indices: [0],
            value: "0"
          },
          solution: {
            label: "No Solution",
            expression: "0",
            result: "0",
            answer_sentence: "Please enter a valid primary math word problem!"
          }
        }
      }
    };
  }

  Object.assign(masterDict.ms, localMasterDict.ms);
  Object.assign(masterDict.zh, localMasterDict.zh);
  Object.assign(masterDict.ta, localMasterDict.ta);

  const itemDict = {
    ms: { pins: "pin", books: "buku", pencils: "pensil", toys: "mainan", sweets: "gula-gula", apples: "epal", items: "item" },
    zh: { pins: "别针", books: "书", pencils: "铅笔", toys: "玩具", sweets: "糖果", apples: "苹果", items: "物品" },
    ta: { pins: "பின்கள்", books: "புத்தகங்கள்", pencils: "பென்சில்கள்", toys: "பொம்மைகள்", sweets: "மிட்டாய்கள்", apples: "ஆப்பிள்", items: "பொருட்கள்" }
  };

  const analysisTranslations = { en: {}, ms: {}, zh: {}, ta: {} };

  function extractStrings(node) {
    if (typeof node === 'string') {
      if (node.trim() && isNaN(node)) {
        analysisTranslations.en[node] = node;

        if (masterDict.ms[node]) {
          analysisTranslations.ms[node] = masterDict.ms[node];
        } else {
          const msItem = itemDict.ms[item] || item;
          analysisTranslations.ms[node] = node
            .replaceAll('Total ' + item + ' in all groups', 'Jumlah ' + msItem + ' dalam semua kumpulan')
            .replaceAll('Number of ' + item + ' in each group', 'Bilangan ' + msItem + ' dalam setiap kumpulan')
            .replaceAll('Number of ' + item + ' removed/given away', 'Bilangan ' + msItem + ' dikeluarkan/diberikan')
            .replaceAll('Final amount of ' + item + ' left', 'Jumlah akhir ' + msItem + ' yang tinggal')
            .replaceAll('Find the total number of ' + item + ' in all groups first.', 'Cari jumlah bilangan ' + msItem + ' dalam semua kumpulan terlebih dahulu.')
            .replaceAll('Subtract the ' + item + ' that were taken away.', 'Tolak ' + msItem + ' yang telah diambil.')
            .replaceAll('There are ' + finalResult + ' ' + item + ' left.', 'Terdapat ' + finalResult + ' ' + msItem + ' yang tinggal.')
            .replaceAll('Total ' + item, 'Jumlah ' + msItem)
            .replaceAll('Remaining amount', 'Jumlah baki')
            .replaceAll('Removed', 'Dikeluarkan')
            .replaceAll('Remaining', 'Baki');
        }

        if (masterDict.zh[node]) {
          analysisTranslations.zh[node] = masterDict.zh[node];
        } else {
          const zhItem = itemDict.zh[item] || item;
          analysisTranslations.zh[node] = node
            .replaceAll('Total ' + item + ' in all groups', '所有组中的' + zhItem + '总数')
            .replaceAll('Number of ' + item + ' in each group', '每组中' + zhItem + '数量')
            .replaceAll('Number of ' + item + ' removed/given away', '移去/送出' + zhItem + '数量')
            .replaceAll('Final amount of ' + item + ' left', '最终剩下的' + zhItem + '数量')
            .replaceAll('Find the total number of ' + item + ' in all groups first.', '先求出所有组中的' + zhItem + '总数。')
            .replaceAll('Subtract the ' + item + ' that were taken away.', '减去拿走的' + zhItem + '。')
            .replaceAll('There are ' + finalResult + ' ' + item + ' left.', '还剩 ' + finalResult + ' 个' + zhItem + '。')
            .replaceAll('Total ' + item, zhItem + '总数')
            .replaceAll('Remaining amount', '剩余数量')
            .replaceAll('Removed', '已拿走')
            .replaceAll('Remaining', '剩余');
        }

        if (masterDict.ta[node]) {
          analysisTranslations.ta[node] = masterDict.ta[node];
        } else {
          const taItem = itemDict.ta[item] || item;
          analysisTranslations.ta[node] = node
            .replaceAll('Total ' + item + ' in all groups', 'அனைத்து குழுக்களிலும் உள்ள மொத்த ' + taItem)
            .replaceAll('Number of ' + item + ' in each group', 'ஒவ்வொரு குழுவிலும் உள்ள ' + taItem + ' எண்ணிக்கை')
            .replaceAll('Number of ' + item + ' removed/given away', 'எடுத்துச் செல்லப்பட்ட/கொடுக்கப்பட்ட ' + taItem + ' எண்ணிக்கை')
            .replaceAll('Final amount of ' + item + ' left', 'மீதமுள்ள இறுதி ' + taItem + ' அளவு')
            .replaceAll('Find the total number of ' + item + ' in all groups first.', 'முதலில் அனைத்து குழுக்களிலும் உள்ள மொத்த ' + taItem + ' எண்ணிக்கையைக் கண்டறியவும்.')
            .replaceAll('Subtract the ' + item + ' that were taken away.', 'எடுத்துச் செல்லப்பட்ட ' + taItem + 'களைக் கழிக்கவும்.')
            .replaceAll('There are ' + finalResult + ' ' + item + ' left.', 'மீதி ' + finalResult + ' ' + taItem + ' உள்ளன.')
            .replaceAll('Total ' + item, 'மொத்த ' + taItem)
            .replaceAll('Remaining amount', 'மீதமுள்ள அளவு')
            .replaceAll('Removed', 'அகற்றப்பட்டது')
            .replaceAll('Remaining', 'மீதமுள்ளது');
        }
      }
    } else if (Array.isArray(node)) {
      node.forEach(extractStrings);
    } else if (node && typeof node === 'object') {
      Object.keys(node).forEach(key => {
        if (key !== 'operation') {
          extractStrings(node[key]);
        }
      });
    }
  }

  let item = "items";
  let finalResult = 0;
  if (solved.analysis && solved.analysis.bar_model && solved.analysis.bar_model.solution) {
    finalResult = parseInt(solved.analysis.bar_model.solution.result, 10) || 0;
  }
  const matchedRegex = questionText.match(/\\d+/g);
  if (matchedRegex && matchedRegex.length >= 3) {
    const words = questionText.split(' ');
    for (let i = 0; i < words.length; i++) {
      if (words[i].match(/\\d+/) && i + 1 < words.length) {
        const candidate = words[i+1].replace(/[.,\\/#!$%\\^&\\*;:{}=\\-_\\x60~()]/g,"");
        if (candidate.length > 2 && !['trays', 'boxes', 'each', 'of', 'and', 'the', 'has'].includes(candidate.toLowerCase())) {
          item = candidate.toLowerCase();
          break;
        }
      }
    }
  }

  extractStrings(solved.analysis);
  solved.analysis_translations = analysisTranslations;
  return solved;
}`;

const updatedContent = partBefore + newFallbackSolve + '\\n\\n' + partAfter;
fs.writeFileSync(targetFilePath, updatedContent, 'utf8');

console.log("SUCCESS");
