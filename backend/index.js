const express = require('express');
const cors = require('cors');
const multer = require('multer');
const https = require('https');
const fs = require('fs');
const path = require('path');
const { buildFewShotBlock, classifyHeuristic } = require('./trainingEngine');

const masterDict = {
  en: {},
  ms: {
    "Calvin's extra pins than Baoli": "Pin tambahan Calvin berbanding Baoli",
    "Ali's fewer pins than Baoli": "Pin berkurangan Ali berbanding Baoli",
    "Pins difference between Calvin and Ali": "Perbezaan pin antara Calvin dan Ali",
    "Total pins Baoli has": "Jumlah pin yang dimiliki Baoli",
    "Pins difference between Calvin and Baoli": "Perbezaan pin antara Calvin dan Baoli",
    "How many more pins Calvin has than Ali": "Berapakah pin lebih yang Calvin ada berbanding Ali",
    "Fewer pins Ali has": "Pin yang berkurangan dimiliki Ali",
    "Calvin's extra pins compared to Baoli": "Pin tambahan Calvin berbanding Baoli",
    "Ali's fewer pins compared to Baoli": "Pin berkurangan Ali berbanding Baoli",
    "The difference in pins between Baoli and Ali, then between Baoli and Calvin": "Perbezaan pin antara Baoli dan Ali, kemudian antara Baoli dan Calvin",
    "How many more pins does Calvin have than Ali": "Berapakah pin lebih yang Calvin ada berbanding Ali",
    "Calvin's extra pins than Ali": "Pin tambahan Calvin berbanding Ali",
    "Calvin has 60 more pins than Ali.": "Calvin mempunyai 60 pin lebih daripada Ali.",
    "First value": "Nilai pertama",
    "Second value": "Nilai kedua",
    "The difference between values": "Perbezaan antara nilai",
    "The total sum": "Jumlah hasil tambah",
    "Difference": "Perbezaan",
    "Sum": "Jumlah",
    "The difference is 10.": "Perbezaannya ialah 10.",
    "The sum is 10.": "Jumlahnya ialah 10.",
    "Valid primary math question": "Soalan matematik sekolah rendah yang sah",
    "More information": "Maklumat lanjut",
    "A clear question sentence": "Ayat soalan yang jelas",
    "A solvable problem statement": "Pernyataan masalah yang boleh diselesaikan",
    "Clear numbers and entities": "Nombor dan entiti yang jelas",
    "Valid question structure": "Struktur soalan yang sah",
    "Please enter a valid primary math word problem!": "Sila masukkan soalan matematik sekolah rendah yang sah!",
    "No Data": "Tiada Data",
    "No Solution": "Tiada Jalan Penyelesaian",
    "Remaining amount": "Jumlah baki",
    "Removed": "Dikeluarkan",
    "Remaining": "Baki"
  },
  zh: {
    "Calvin's extra pins than Baoli": "卡尔文比宝莉多的别针",
    "Ali's fewer pins than Baoli": "阿里比宝莉少的别针",
    "Pins difference between Calvin and Ali": "卡尔文和阿里之间的别针差额",
    "Total pins Baoli has": "宝莉拥有的别针总数",
    "Pins difference between Calvin and Baoli": "卡尔文和宝莉之间的别针差额",
    "How many more pins Calvin has than Ali": "卡尔文比阿里多多少个别针",
    "Fewer pins Ali has": "阿里较少的别针",
    "Calvin's extra pins compared to Baoli": "卡尔文比宝莉多的别针",
    "Ali's fewer pins compared to Baoli": "阿里比宝莉少的别针",
    "The difference in pins between Baoli and Ali, then between Baoli and Calvin": "宝莉和阿里之间的别针差额，以及宝莉和卡尔文之间的别针差额",
    "How many more pins does Calvin have than Ali": "卡尔文比阿里多多少个别针",
    "Calvin's extra pins than Ali": "卡尔文比阿里多的别针",
    "Calvin has 60 more pins than Ali.": "卡尔文比阿里多 60 个别针。",
    "First value": "第一个值",
    "Second value": "第二个值",
    "The difference between values": "数值之差",
    "The total sum": "总和",
    "Difference": "差额",
    "Sum": "和",
    "The difference is 10.": "差额是 10。",
    "The sum is 10.": "和是 10。",
    "Valid primary math question": "有效的初级数学问题",
    "More information": "更多信息",
    "A clear question sentence": "清晰的问句",
    "A solvable problem statement": "可解的问题陈述",
    "Clear numbers and entities": "清晰的数字和实体",
    "Valid question structure": "有效的问句结构",
    "Please enter a valid primary math word problem!": "请输入有效的初级数学应用题！",
    "No Data": "无数据",
    "No Solution": "无解决方案",
    "Remaining amount": "剩余数量",
    "Removed": "已移去",
    "Remaining": "剩余"
  },
  ta: {
    "Calvin's extra pins than Baoli": "பாலியை விட கால்வினின் கூடுதல் பின்கள்",
    "Ali's fewer pins than Baoli": "பாலியை விட அலியின் குறைவான பின்கள்",
    "Pins difference between Calvin and Ali": "கால்வினுக்கும் அலிக்கும் இடையிலான பின்கள் வித்தியாசம்",
    "Total pins Baoli has": "பாலி வைத்துள்ள மொத்த பின்கள்",
    "Pins difference between Calvin and Baoli": "கால்வினுக்கும் பாலிக்கும் இடையிலான பின்கள் வித்தியாசம்",
    "How many more pins Calvin has than Ali": "அலியை விட கால்வினிடம் எத்தனை பின்கள் அதிகமாக உள்ளன",
    "Fewer pins Ali has": "அலி வைத்துள்ள குறைவான பின்கள்",
    "Calvin's extra pins compared to Baoli": "பாலியை விட கால்வினின் கூடுதல் பின்கள்",
    "Ali's fewer pins compared to Baoli": "பாலியை விட அலியின் குறைவான பின்கள்",
    "The difference in pins between Baoli and Ali, then between Baoli and Calvin": "பாலி மற்றும் அலி இடையேயான பின்கள் வித்தியாசம், பின்னர் பாலி மற்றும் கால்வின் இடையே",
    "How many more pins does Calvin have than Ali": "அலியை விட கால்வினிடம் எத்தனை பின்கள் அதிகமாக உள்ளன",
    "Calvin's extra pins than Ali": "அலியை விட கால்வினின் கூடுதல் பின்கள்",
    "Calvin has 60 more pins than Ali.": "அலியை விட கால்வினிடம் 60 பின்கள் அதிகமாக உள்ளன.",
    "First value": "முதல் மதிப்பு",
    "Second value": "இரண்டாவது மதிப்பு",
    "The difference between values": "மதிப்புகளுக்கு இடையிலான வேறுபாடு",
    "The total sum": "மொத்த கூடுதல்",
    "Difference": "வித்தியாசம்",
    "Sum": "கூடுதல்",
    "The difference is 10.": "வித்தியாசம் 10 ஆகும்.",
    "The sum is 10.": "கூடுதல் 10 ஆகும்.",
    "Valid primary math question": "செல்லுபடியாகும் தொடக்க கணித கேள்வி",
    "More information": "கூடுதல் தகவல்",
    "A clear question sentence": "தெளிவான கேள்வி வாக்கியம்",
    "A solvable problem statement": "தீர்க்கக்கூடிய பிரச்சனை அறிக்கை",
    "Clear numbers and entities": "தெளிவான எண்கள் மற்றும் நிறுவனங்கள்",
    "Valid question structure": "செல்லுபடியாகும் கேள்வி அமைப்பு",
    "Please enter a valid primary math word problem!": "செல்லுபடியாகும் தொடக்கப் பள்ளி கணித வார்த்தைப் பிரச்சினையை உள்ளிடவும்!",
    "No Data": "தரவு இல்லை",
    "No Solution": "தீர்வு இல்லை",
    "Remaining amount": "மீதமுள்ள அளவு",
    "Removed": "அகற்றப்பட்டது",
    "Remaining": "மீதமுள்ளது"
  }
};

const app = express();
app.use(cors());
app.use(express.json());

// Set up multer for file uploads
const upload = multer({ dest: 'uploads/' });

// Read API Keys from environment or .env if exists
let GEMINI_API_KEY = process.env.GEMINI_API_KEY || '';
let OPENAI_API_KEY = process.env.OPENAI_API_KEY || '';

try {
  const envPaths = [
    path.join(__dirname, '.env'),
    path.join(__dirname, '..', '.env'),
    '.env'
  ];
  for (const envPath of envPaths) {
    if (fs.existsSync(envPath)) {
      const envContent = fs.readFileSync(envPath, 'utf8');
      
      const geminiMatch = envContent.match(/GEMINI_API_KEY\s*=\s*(.*)/);
      if (geminiMatch && geminiMatch[1] && !GEMINI_API_KEY) {
        GEMINI_API_KEY = geminiMatch[1].trim();
      }
      
      const openaiMatch = envContent.match(/OPENAI_API_KEY\s*=\s*(.*)/);
      if (openaiMatch && openaiMatch[1] && !OPENAI_API_KEY) {
        OPENAI_API_KEY = openaiMatch[1].trim();
      }
    }
  }
  console.log("Loaded API keys. Gemini Key Present:", !!GEMINI_API_KEY, "| OpenAI Key Present:", !!OPENAI_API_KEY);
} catch (err) {
  console.log("Error reading .env file:", err.message);
}

// ----------------------------------------------------
// SMART FALLBACK MATH PARSER AND DICTIONARY ENGINE
// ----------------------------------------------------
// This engine ensures that even if there is no internet or no API key,
// the app works flawlessly with realistic dynamic data for primary school questions!
function fallbackSolve(questionText) {
  const normalized = questionText.toLowerCase();
  const numberRegex = /\d+/g;
  const numbers = (questionText.match(numberRegex) || []).map(Number);
  let solved;

  const localMasterDict = { ms: {}, zh: {}, ta: {} };
  function addTrans(en, ms, zh, ta) {
    localMasterDict.ms[en] = ms;
    localMasterDict.zh[en] = zh;
    localMasterDict.ta[en] = ta;
  }

  // Extract entities
  const honorificRegex = /(Mrs\s+[A-Z][a-z]+|Mr\s+[A-Z][a-z]+|Mdm\s+[A-Z][a-z]+|Miss\s+[A-Z][a-z]+)/g;
  const honorifics = questionText.match(honorificRegex) || [];
  const labeledEntityRegex = /(Shop\s+[A-Z]\b|Stall\s+[A-Z]\b|Theatre\s+[A-Z]\b|Box\s+[A-Z]\b|Room\s+[A-Z]\b|Group\s+[A-Z]\b)/gi;
  const labeledEntities = questionText.match(labeledEntityRegex) || [];
  const colorBoxRegex = /(red\s+box|blue\s+box|green\s+box|yellow\s+box)/gi;
  const colorBoxes = questionText.match(colorBoxRegex) || [];
  const candidateNames = [];
  const stopWords = new Set(["how", "many", "after", "in", "she", "he", "it", "they", "if", "then", "when", "the", "this", "there", "what", "where", "how", "who", "whom", "whose", "which", "why"]);
  questionText.split(/\s+/).forEach(w => {
    const cleanWord = w.replace(/[.,\/#!$%\^&\*;:{}=\-_\x60~()?"']/g, "");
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
  const wordsAndPunct = questionText.split(/\s+/);
  for (let i = 0; i < wordsAndPunct.length; i++) {
    const w = wordsAndPunct[i].replace(/[.,\/#!$%\^&\*;:{}=\-_\x60~()?"']/g, "");
    if (w.match(/^\d+$/) && i + 1 < wordsAndPunct.length) {
      let candidate = [];
      for (let j = 1; j <= 3; j++) {
        if (i + j < wordsAndPunct.length) {
          const rawPrev = wordsAndPunct[i+j-1];
          if (/[.!?]$/.test(rawPrev)) {
            break;
          }
          const nextW = wordsAndPunct[i+j].replace(/[.,\/#!$%\^&\*;:{}=\-_\x60~()?"']/g, "").toLowerCase();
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

    const givenFact1 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${ent1} has`;
    const givenFact2 = `${ent1}'s ${comp1Direction} ${unit} compared to ${ent2}`;
    const givenFact3 = `${ent3}'s ${comp2Direction} ${unit} compared to ${ent2}`;
    const missingStep = `How many ${unit} ${ent2} has (${ent1} ${comp1Direction === "more" ? "minus" : "plus"} ${val2})`;
    const findingStep = `How many ${unit} ${ent3} has`;
    const finalAns = `${valEnt3} ${unit}`;
    const solutionLabel = `${ent3}'s ${unit}`;
    const answerSentence = `${ent3} has ${valEnt3} ${unit}.`;

    addTrans(givenFact1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki ${ent1}`, `${ent1}拥有的${unit_zh}`, `${ent1} வைத்துள்ள ${unit_ta}`);
    addTrans(givenFact2, `${comp1Direction === "more" ? "Kelebihan" : "Kekurangan"} ${unit_ms} ${ent1} berbanding ${ent2}`, `${ent1}比${ent2}${comp1Direction === "more" ? "多" : "少"}的${unit_zh}`, `${ent2} உடன் ஒப்பிடும்போது ${ent1} இன் ${comp1Direction === "more" ? "கூடுதல்" : "குறைவான"} ${unit_ta}`);
    addTrans(givenFact3, `${comp2Direction === "more" ? "Kelebihan" : "Kekurangan"} ${unit_ms} ${ent3} berbanding ${ent2}`, `${ent3}比${ent2}${comp2Direction === "more" ? "多" : "少"}的${unit_zh}`, `${ent2} உடன் ஒப்பிடும்போது ${ent3} இன் ${comp2Direction === "more" ? "கூடுதல்" : "குறைவான"} ${unit_ta}`);
    addTrans(missingStep, `Bilangan ${unit_ms} yang dimiliki ${ent2} (${ent1} ${comp1Direction === "more" ? "tolak" : "tambah"} ${val2})`, `${ent2}拥有的${unit_zh}数量 (${ent1} ${comp1Direction === "more" ? "减去" : "加上"} ${val2})`, `${ent2} வைத்துள்ள ${unit_ta} எண்ணிக்கை (${ent1} ${comp1Direction === "more" ? "கழித்தல்" : "கூட்டல்"} ${val2})`);
    addTrans(`How many ${unit} ${ent1} and ${ent3} have together`, `Jumlah ${unit_ms} yang dimiliki oleh ${ent1} dan ${ent3} bersama-sama`, `${ent1}和${ent3}总共拥有的${unit_zh}`, `${ent1} மற்றும் ${ent3} இணைந்து வைத்துள்ள மொத்த ${unit_ta}`);
    addTrans(`How many ${unit} ${ent1} gave to ${ent2}`, `Bilangan ${unit_ms} yang diberikan oleh ${ent1} kepada ${ent2}`, `${ent1}给${ent2}的${unit_zh}数量`, `${ent1} ${ent2} க்கு கொடுத்த ${unit_ta} எண்ணிக்கை`);
    addTrans(findingStep, `Bilangan ${unit_ms} yang dimiliki oleh ${ent3}`, `${ent3}拥有的${unit_zh}数量`, `${ent3} வைத்துள்ள ${unit_ta} எண்ணிக்கை`);
    addTrans(`How many ${unit} ${ent2} has`, `Bilangan ${unit_ms} yang dimiliki oleh ${ent2}`, `${ent2}拥有的${unit_zh}数量`, `${ent2} வைத்துள்ள ${unit_ta} எண்ணிக்கை`);
    addTrans(`How many more ${unit} ${ent1} has than ${ent3}`, `Berapakah ${unit_ms} lebih yang dimiliki oleh ${ent1} berbanding ${ent3}`, `${ent1}比${ent3}多多少个${unit_zh}`, `${ent3} ஐ விட ${ent1} எத்தனை ${unit_ta} அதிகமாக வைத்துள்ளார்`);
    addTrans(`${ent1} has ${val2} ${comp1Direction} than ${ent2}, so ${comp1Direction === "more" ? "subtract" : "add"} to find ${ent2}'s amount first.`, `${ent1} mempunyai ${val2} ${unit_ms} ${comp1Direction === "more" ? "lebih" : "kurang"} daripada ${ent2}, jadi ${comp1Direction === "more" ? "tolak" : "tambah"} untuk mencari jumlah ${ent2} terlebih dahulu.`, `${ent1}比${ent2}${comp1Direction === "more" ? "多" : "少"}${val2}个，因此先${comp1Direction === "more" ? "减去" : "加上"}${val2}求出${ent2}的数量。`, `${ent2} ஐ விட ${ent1} ${val2} ${comp1Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார், எனவே முதலில் ${ent2} இன் அளவைக் கண்டறிய ${comp1Direction === "more" ? "கழிக்கவும்" : "கூட்டவும்"}.`);
    addTrans(`${ent3} has ${val3} ${comp2Direction} than ${ent2}, so ${comp2Direction === "more" ? "add" : "subtract"} ${val3} ${comp2Direction === "more" ? "to" : "from"} ${ent2}'s amount.`, `${ent3} mempunyai ${val3} ${unit_ms} ${comp2Direction === "more" ? "lebih" : "kurang"} daripada ${ent2}, jadi ${comp2Direction === "more" ? "tambah" : "tolak"} ${val3} ${comp2Direction === "more" ? "kepada" : "daripada"} jumlah ${ent2}.`, `${ent3}比${ent2}${comp2Direction === "more" ? "多" : "少"}${val3}个，因此在${ent2}的数量上${comp2Direction === "more" ? "加上" : "减去"}${val3}。`, `${ent2} ஐ விட ${ent3} ${val3} ${comp2Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார், எனவே ${ent2} இன் அளவோடு ${val3} ஐ ${comp2Direction === "more" ? "கூட்டவும்" : "கழிக்கவும்"}.`);
    addTrans(finalAns, `${valEnt3} ${unit_ms}`, `${valEnt3}个${unit_zh}`, `${valEnt3} ${unit_ta}`);
    addTrans(solutionLabel, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} ${ent3}`, `${ent3}的${unit_zh}`, `${ent3} இன் ${unit_ta}`);
    addTrans(answerSentence, `${ent3} mempunyai ${valEnt3} ${unit_ms}.`, `${ent3} mempunyai ${valEnt3} ${unit_ms}.`, `${ent3} இடம் ${valEnt3} ${unit_ta} உள்ளன.`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: `${ent1} mempunyai ${val1} ${unit_ms}. Ia mempunyai ${val2} ${unit_ms} ${comp1Direction === "more" ? "lebih" : "kurang"} daripada ${ent2}. ${ent3} mempunyai ${val3} ${unit_ms} ${comp2Direction === "more" ? "lebih" : "kurang"} daripada ${ent2}. Berapakah ${unit_ms} yang dimiliki oleh ${ent3}?`,
        zh: `${ent1}有${val1}个${unit_zh}。它比${ent2}${comp1Direction === "more" ? "多" : "少"}${val2}个${unit_zh}。${ent3}比${ent2}${comp2Direction === "more" ? "多" : "少"}${val3}个${unit_zh}。${ent3}有多少个${unit_zh}？`,
        ta: `${ent1} இடம் ${val1} ${unit_ta} உள்ளன. அது ${ent2} ஐ விட ${val2} ${unit_ta} ${comp1Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார். ${ent3} ${ent2} ஐ விட ${val3} ${unit_ta} ${comp2Direction === "more" ? "அதிகமாக" : "குறைவாக"} வைத்துள்ளார். ${ent3} எத்தனை ${unit_ta} களைக் கொண்டுள்ளார்?`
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
          `How many ${unit} ${ent1} and ${ent3} have together`,
          `How many ${unit} ${ent1} gave to ${ent2}`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          `How many ${unit} ${ent2} has`,
          `How many more ${unit} ${ent1} has than ${ent3}`
        ],
        operation_needed: [comp1Direction === "more" ? "subtraction" : "addition", comp2Direction === "more" ? "addition" : "subtraction"],
        workflow: [
          {
            step: 1,
            operation: comp1Direction === "more" ? "subtract" : "add",
            expression: `${val1} ${comp1Direction === "more" ? "-" : "+"} ${val2}`,
            explanation: `${ent1} has ${val2} ${comp1Direction} than ${ent2}, so ${comp1Direction === "more" ? "subtract" : "add"} to find ${ent2}'s amount first.`,
            result: String(valEnt2)
          },
          {
            step: 2,
            operation: comp2Direction === "more" ? "add" : "subtract",
            expression: `${valEnt2} ${comp2Direction === "more" ? "+" : "-"} ${val3}`,
            explanation: `${ent3} has ${val3} ${comp2Direction} than ${ent2}, so ${comp2Direction === "more" ? "add" : "subtract"} ${val3} ${comp2Direction === "more" ? "to" : "from"} ${ent2}'s amount.`,
            result: String(valEnt3)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: ent2, segments: [{ value: `${ent2}'s ${unit}`, is_empty: false }] },
            { label: ent1, segments: [{ value: `${ent2}'s ${unit}`, is_empty: false }, { value: String(val2), is_empty: true }] },
            { label: ent3, segments: [{ value: `${ent2}'s ${unit}`, is_empty: true }, { value: String(val3), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 2,
            target_segment_indices: [0, 1],
            value: String(valEnt3)
          },
          solution: {
            label: solutionLabel,
            expression: `${valEnt2} ${comp2Direction === "more" ? "+" : "-"} ${val3}`,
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

    const givenFact1 = `${ent1}'s extra ${unit} compared to ${ent2}`;
    const givenFact2 = `${ent3}'s fewer ${unit} compared to ${ent2}`;
    const missingStep = `The gap from ${entSmall} up to ${entMid}, plus the gap from ${entMid} up to ${entLarge}`;
    const findingStep = `How many more ${unit} ${entLarge} has than ${entSmall}`;
    const finalAns = `${result} ${unit}`;
    const solutionLabel = `${entLarge}'s extra ${unit} than ${entSmall}`;
    const answerSentence = `${entLarge} has ${result} more ${unit} than ${entSmall}.`;

    addTrans(givenFact1, `${comp1Direction === "more" ? "Kelebihan" : "Kekurangan"} ${unit_ms} ${ent1} berbanding ${ent2}`, `${ent1}比${ent2}${comp1Direction === "more" ? "多" : "少"}的${unit_zh}`, `${ent2} உடன் ஒப்பிடும்போது ${ent1} இன் ${comp1Direction === "more" ? "கூடுதல்" : "குறைவான"} ${unit_ta}`);
    addTrans(givenFact2, `${comp2Direction === "more" ? "Kelebihan" : "Kekurangan"} ${unit_ms} ${ent3} berbanding ${ent2}`, `${ent3}比${ent2}${comp2Direction === "more" ? "多" : "少"}的${unit_zh}`, `${ent2} உடன் ஒப்பிடும்போது ${ent3} இன் ${comp2Direction === "more" ? "கூடுதல்" : "குறைவான"} ${unit_ta}`);
    addTrans(missingStep, `Jurang dari ${entSmall} ke ${entMid}, ditambah jurang dari ${entMid} ke ${entLarge}`, `从${entSmall}到${entMid}的差距，加上从${entMid}到${entLarge}的差距`, `${entSmall} இலிருந்து ${entMid} வரையான இடைவெளி, அத்துடன் ${entMid} இலிருந்து ${entLarge} வரையான இடைவெளி`);
    addTrans(`The total number of ${unit} ${entMid} has`, `Jumlah bilangan ${unit_ms} yang dimiliki oleh ${entMid}`, `${entMid}拥有的${unit_zh}总数`, `${entMid} வைத்துள்ள மொத்த ${unit_ta} எண்ணிக்கை`);
    addTrans(`The number of ${unit} ${entSmall} gives to ${entLarge}`, `Bilangan ${unit_ms} yang diberikan oleh ${entSmall} kepada ${entLarge}`, `${entSmall}给${entLarge}的${unit_zh}数量`, `${entSmall} ${entLarge} க்கு கொடுத்த ${unit_ta} எண்ணிக்கை`);
    addTrans(findingStep, `Berapakah lebih ${unit_ms} ${entLarge} ada berbanding ${entSmall}`, `${entLarge}比${entSmall}多多少个${unit_zh}`, `${entSmall} ஐ விட ${entLarge} எத்தனை ${unit_ta} அதிகமாக வைத்துள்ளார்`);
    addTrans(`How many ${unit} ${entMid} has in total`, `Berapakah jumlah ${unit_ms} yang dimiliki oleh ${entMid}`, `${entMid}拥有的${unit_zh}总数`, `${entMid} வைத்துள்ள மொத்த ${unit_ta} எண்ணிக்கை`);
    addTrans(`How many fewer ${unit} ${entSmall} has than ${entMid}`, `Berapakah kurang ${unit_ms} yang dimiliki oleh ${entSmall} berbanding ${entMid}`, `${entMid} ஐ விட ${entSmall} எத்தனை ${unit_ta} குறைவாக வைத்துள்ளார்`, `${entSmall} ஐ விட ${entMid} எத்தனை ${unit_ta} குறைவாக வைத்துள்ளார்`);
    addTrans(`${entSmall} is ${gapSmall} below ${entMid} and ${entLarge} is ${gapLarge} above ${entMid}, so add both gaps.`, `${entSmall} adalah ${gapSmall} di bawah ${entMid} dan ${entLarge} adalah ${gapLarge} di atas ${entMid}, jadi tambah kedua-dua jurang.`, `${entSmall}比${entMid}少${gapSmall}，而${entLarge}比${entMid}多${gapLarge}，因此将两个差距相加。`, `${entSmall} ${entMid} ஐ விட ${gapSmall} குறைவாகவும் ${entLarge} ${entMid} ஐ விட ${gapLarge} அதிகமாகவும் உள்ளார், எனவே இரண்டு இடைவெளிகளையும் கூட்டவும்.`);
    addTrans(finalAns, `${result} ${unit_ms}`, `${result}个${unit_zh}`, `${result} ${unit_ta}`);
    addTrans(solutionLabel, `Kelebihan ${unit_ms} ${entLarge} daripada ${entSmall}`, `${entLarge}比${entSmall}多的${unit_zh}`, `${entSmall} ஐ விட ${entLarge} இன் கூடுதல் ${unit_ta}`);
    addTrans(answerSentence, `${entLarge} mempunyai ${result} lebih ${unit_ms} daripada ${entSmall}.`, `${entLarge}比${entSmall}多 ${result} 个${unit_zh}。`, `${entSmall} ஐ விட ${entLarge} இடம் ${result} ${unit_ta} அதிகமாக உள்ளன.`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: `${ent1} mempunyai ${val1} ${unit_ms} lebih daripada ${ent2}. ${ent3} mempunyai ${val2} ${unit_ms} kurang daripada ${ent2}. Berapakah ${unit_ms} lebih yang dimiliki oleh ${ent1} berbanding ${ent3}?`,
        zh: `${ent1}比${ent2}多${val1}个${unit_zh}。${ent3}比${ent2}少${val2}个${unit_zh}。${ent1}比${ent3}多多少个${unit_zh}？`,
        ta: `${ent2} ஐ விட ${ent1} ${val1} ${unit_ta} அதிகமாக வைத்துள்ளார். ${ent2} ஐ விட ${ent3} ${val2} ${unit_ta} குறைவாக வைத்துள்ளார். ${ent3} ஐ விட ${ent1} எத்தனை ${unit_ta} அதிகமாக வைத்துள்ளார்?`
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
          `The total number of ${unit} ${entMid} has`,
          `The number of ${unit} ${entSmall} gives to ${entLarge}`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          `How many ${unit} ${entMid} has in total`,
          `How many fewer ${unit} ${entSmall} has than ${entMid}`
        ],
        operation_needed: ["addition"],
        workflow: [
          {
            step: 1,
            operation: "add",
            expression: `${gapSmall} + ${gapLarge}`,
            explanation: `${entSmall} is ${gapSmall} below ${entMid} and ${entLarge} is ${gapLarge} above ${entMid}, so add both gaps.`,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: entSmall, segments: [{ value: `${entSmall}'s ${unit}`, is_empty: false }] },
            { label: entMid, segments: [{ value: `${entSmall}'s ${unit}`, is_empty: false }, { value: String(gapSmall), is_empty: true }] },
            { label: entLarge, segments: [{ value: `${entSmall}'s ${unit}`, is_empty: false }, { value: String(gapSmall), is_empty: true }, { value: String(gapLarge), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 2,
            target_segment_indices: [1, 2],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: `${gapSmall} + ${gapLarge}`,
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

    const givenFact1 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMin} has now`;
    const givenFact2 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMax} has`;
    const missingStep = `The gap between ${entMin}'s ${minVal} ${unit} and ${entMax}'s ${maxVal} ${unit}`;
    const missingStepExplanation = `Subtract ${entMin}'s amount from ${entMax}'s amount to find the missing gap.`;
    const findingStep = `How many ${unit} ${entMin} must buy to match ${entMax}`;

    const finalAns = `${result} ${unit}`;
    const solutionLabel = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMin} must buy`;
    const answerSentence = `${entMin} must buy ${result} ${unit}.`;

    addTrans(givenFact1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki ${entMin} sekarang`, `${entMin}现在拥有的${unit_zh}`, `${entMin} இப்போது வைத்துள்ள ${unit_ta}`);
    addTrans(givenFact2, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki ${entMax}`, `${entMax}拥有的${unit_zh}`, `${entMax} வைத்துள்ள ${unit_ta}`);
    addTrans(missingStep, `Jurang antara ${minVal} ${unit_ms} ${entMin} dan ${maxVal} ${unit_ms} ${entMax}`, `${entMin}的${minVal}个与${entMax}的${maxVal}个之间的差距`, `${entMin} இன் ${minVal} ${unit_ta} மற்றும் ${entMax} இன் ${maxVal} ${unit_ta} ஆகியவற்றுக்கு இடையேயான இடைவெளி`);
    addTrans(missingStepExplanation, `Tolak jumlah ${entMin} daripada jumlah ${entMax} untuk mencari jurang yang hilang.`, `从${entMax}的数量中减去${entMin}的数量以找出差距。`, `இடைவெளியைக் கண்டறிய ${entMax} இன் அளவிலிருந்து ${entMin} இன் அளவைக் கழிக்கவும்.`);
    addTrans(findingStep, `Berapakah ${unit_ms} yang mesti dibeli oleh ${entMin} untuk menyamai ${entMax}`, `${entMin}必须购买多少个${unit_zh}才能与${entMax}相同`, `${entMax} உடன் பொருந்துவதற்கு ${entMin} எத்தனை ${unit_ta} வாங்க வேண்டும்`);
    addTrans(`The total ${unit} both have together`, `Jumlah keseluruhan ${unit_ms} yang dimiliki oleh kedua-duanya sekali`, `两者总共拥有的${unit_zh}`, `இருவரும் இணைந்து வைத்துள்ள மொத்த ${unit_ta}`);
    addTrans(`The number of ${unit} ${entMax} must give away`, `Bilangan ${unit_ms} yang mesti diberikan oleh ${entMax}`, `${entMax}必须给出的${unit_zh}数量`, `${entMax} கொடுக்க வேண்டிய ${unit_ta} எண்ணிக்கை`);
    addTrans(`The total ${unit} they have altogether`, `Jumlah keseluruhan ${unit_ms} yang mereka miliki bersama`, `他们总共拥有的${unit_zh}`, `அவர்கள் இருவரும் இணைந்து வைத்துள்ள மொத்த ${unit_ta}`);
    addTrans(`How many ${unit} ${entMax} has`, `Berapakah ${unit_ms} yang dimiliki oleh ${entMax}`, `${entMax} எத்தனை ${unit_ta} வைத்துள்ளார்`, `${entMax} வைத்துள்ள ${unit_ta}`);
    addTrans(finalAns, `${result} ${unit_ms}`, `${result}个${unit_zh}`, `${result} ${unit_ta}`);
    addTrans(solutionLabel, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dibeli oleh ${entMin}`, `${entMin}必须购买的${unit_zh}`, `${entMin} வாங்க வேண்டிய ${unit_ta}`);
    addTrans(answerSentence, `${entMin} mesti membeli ${result} ${unit_ms}.`, `${entMin} must buy ${result} ${unit_ms}.`, `${entMin} ${result} ${unit_ta} வாங்க வேண்டும்.`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: `${entMin} mempunyai ${minVal} ${unit_ms}. ${entMax} mempunyai ${maxVal} ${unit_ms}. Berapakah ${unit_ms} yang mesti dibeli oleh ${entMin} supaya dia mempunyai jumlah ${unit_ms} yang sama dengan ${entMax}?`,
        zh: `${entMin}有${minVal}个${unit_zh}。${entMax}有${maxVal}个${unit_zh}。${entMin}必须购买多少个${unit_zh}才能和${entMax}有相同数量的${unit_zh}？`,
        ta: `${entMin} இடம் ${minVal} ${unit_ta} உள்ளன. ${entMax} இடம் ${maxVal} ${unit_ta} உள்ளன. ${entMax} இன் அதே எண்ணிக்கையிலான ${unit_ta} களைப் பெற ${entMin} எத்தனை ${unit_ta} களை வாங்க வேண்டும்?`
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
          `The total ${unit} both have together`,
          `The number of ${unit} ${entMax} must give away`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          `The total ${unit} they have altogether`,
          `How many ${unit} ${entMax} has`
        ],
        operation_needed: ["subtraction"],
        workflow: [
          {
            step: 1,
            operation: "subtract",
            expression: `${maxVal} - ${minVal}`,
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
            expression: `${maxVal} - ${minVal}`,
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

    const givenFact1 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${ent1} had`;
    const givenFact2 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${ent2} sold`;
    const missingStep = `The amount ${ent2} had after selling, which equals ${ent1}'s ${val1}`;
    const missingStepExplanation = `After selling ${val2}, ${ent2} matched ${ent1}'s ${val1}, so add the ${val2} back to find the starting amount.`;
    const findingStep = `How many ${unit} ${ent2} had at first`;

    const finalAns = `${result} ${unit}`;
    const barLabel1 = `${ent1} ${unit}`;
    const solutionLabel = `${ent2} ${unit} at first`;
    const answerSentence = `${ent2} had ${result} ${unit} at first.`;

    addTrans(givenFact1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh ${ent1}`, `${ent1}拥有的${unit_zh}`, `${ent1} வைத்துள்ள ${unit_ta}`);
    addTrans(givenFact2, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dijual oleh ${ent2}`, `${ent2}卖出的${unit_zh}`, `${ent2} விற்ற ${unit_ta}`);
    addTrans(missingStep, `Jumlah ${unit_ms} ${ent2} selepas menjual, yang menyamai ${val1} ${ent1}`, `${ent2}出售后的数量，等于${ent1}的${val1}`, `விற்ற பிறகு ${ent2} வைத்துள்ள அளவு, இது ${ent1} இன் ${val1} க்கு சமம்`);
    addTrans(missingStepExplanation, `Selepas menjual ${val2}, ${ent2} menyamai ${val1} ${ent1}, jadi tambah kembali ${val2} untuk mencari jumlah permulaan.`, `出售${val2}后，${ent2}与${ent1}的${val1}相同，因此将${val2}加回以求出初始数量。`, `${val2} ஐ விற்ற பிறகு ${ent2} ${ent1} இன் ${val1} உடன் பொருந்தியது, எனவே தொடக்க அளவைக் கண்டறிய ${val2} ஐ மீண்டும் கூட்டவும்.`);
    addTrans(findingStep, `Berapakah ${unit_ms} yang dimiliki oleh ${ent2} pada mulanya`, `${ent2}起初有多少个${unit_zh}`, `${ent2} முதலில் எத்தனை ${unit_ta} வை வைத்திருந்தார்`);
    addTrans(`The total ${unit} both sold`, `Jumlah keseluruhan ${unit_ms} yang dijual oleh kedua-duanya sekali`, `两者总共卖出的${unit_zh}`, `இருவரும் விற்ற மொத்த ${unit_ta}`);
    addTrans(`The ${unit} ${ent1} bought`, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dibeli oleh ${ent1}`, `${ent1}购买的${unit_zh}`, `${ent1} வாங்கிய ${unit_ta}`);
    addTrans(`How many ${unit} ${ent1} had at first`, `Berapakah ${unit_ms} yang dimiliki oleh ${ent1} pada mulanya`, `${ent1}起初有多少个${unit_zh}`, `${ent1} முதலில் எத்தனை ${unit_ta} களைக் கொண்டிருந்தார்`);
    addTrans(`How many ${unit} were sold altogether`, `Berapakah jumlah keseluruhan ${unit_ms} yang dijual`, `总共卖出了多少个${unit_zh}`, `மொத்தமாக எத்தனை ${unit_ta} விற்கப்பட்டன`);
    addTrans(finalAns, `${result} ${unit_ms}`, `${result}个${unit_zh}`, `${result} ${unit_ta}`);
    addTrans(barLabel1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} ${ent1}`, `${ent1}的${unit_zh}`, `${ent1} இன் ${unit_ta}`);
    addTrans(solutionLabel, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} ${ent2} pada mulanya`, `${ent2}起初的${unit_zh}`, `${ent2} இன் ஆரம்ப ${unit_ta}`);
    addTrans(answerSentence, `${ent2} mempunyai ${result} ${unit_ms} pada mulanya.`, `${ent2}起初有 ${result} 个${unit_zh}。`, `${ent2} முதலில் ${result} ${unit_ta} வை வைத்திருந்தார்.`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: `${ent1} mempunyai ${val1} ${unit_ms}. Selepas ${ent2} menjual ${val2} ${unit_ms}, ia mempunyai jumlah ${unit_ms} yang sama dengan ${ent1}. Berapakah ${unit_ms} yang dimiliki oleh ${ent2} pada mulanya?`,
        zh: `${ent1}有${val1}个${unit_zh}。在${ent2}卖出${val2}个${unit_zh}后，它拥有的${unit_zh}数量和${ent1}一样。${ent2}起初有多少个${unit_zh}？`,
        ta: `${ent1} இடம் ${val1} ${unit_ta} உள்ளன. ${ent2} ${val2} ${unit_ta} களை விற்ற பிறகு, அது ${ent1} இன் அதே எண்ணிக்கையிலான ${unit_ta} களைக் கொண்டிருந்தது. ${ent2} முதலில் எத்தனை ${unit_ta} களைக் கொண்டிருந்தார்?`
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
          `The total ${unit} both sold`,
          `The ${unit} ${ent1} bought`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          `How many ${unit} ${ent1} had at first`,
          `How many ${unit} were sold altogether`
        ],
        operation_needed: ["addition"],
        workflow: [
          {
            step: 1,
            operation: "add",
            expression: `${val1} + ${val2}`,
            explanation: missingStepExplanation,
            result: String(result)
          }
        ],
        final_answer: finalAns,
        bar_model: {
          bars: [
            { label: ent1, segments: [{ value: barLabel1, is_empty: false }] },
            { label: `${ent2} (at first)`, segments: [{ value: barLabel1, is_empty: false }, { value: String(val2), is_empty: true }] }
          ],
          comparison: {
            target_bar_index: 1,
            target_segment_indices: [0, 1],
            value: String(result)
          },
          solution: {
            label: solutionLabel,
            expression: `${val1} + ${val2}`,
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

    const givenFact1 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMin} has`;
    const givenFact2 = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMax} has`;
    const missingStep = `The gap between ${entMax}'s ${maxVal} ${unit} and ${entMin}'s ${minVal} ${unit}`;
    const missingStepExplanation = `Subtract ${entMin}'s amount from ${entMax}'s amount to find how many ${entMax} must sell.`;
    const findingStep = `How many ${unit} ${entMax} must sell to match ${entMin}`;

    const finalAns = `${result} ${unit}`;
    const barLabel1 = `${entMin} ${unit}`;
    const solutionLabel = `${unit.charAt(0).toUpperCase() + unit.slice(1)} ${entMax} must sell`;
    const answerSentence = `${entMax} must sell ${result} ${unit}.`;

    addTrans(givenFact1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh ${entMin}`, `${entMin}拥有的${unit_zh}`, `${entMin} வைத்துள்ள ${unit_ta}`);
    addTrans(givenFact2, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang dimiliki oleh ${entMax}`, `${entMax}拥有的${unit_zh}`, `${entMax} வைத்துள்ள ${unit_ta}`);
    addTrans(missingStep, `Jurang antara ${maxVal} ${unit_ms} ${entMax} dan ${minVal} ${unit_ms} ${entMin}`, `${entMax}的${maxVal}个与${entMin}的${minVal}个之间的差距`, `${entMax} இன் ${maxVal} ${unit_ta} மற்றும் ${entMin} இன் ${minVal} ${unit_ta} ஆகியவற்றுக்கு இடையேயான இடைவெளி`);
    addTrans(missingStepExplanation, `Tolak jumlah ${entMin} daripada jumlah ${entMax} untuk mencari berapa banyak yang mesti dijual oleh ${entMax}.`, `从${entMax}的数量中减去${entMin}的数量以找出${entMax}必须卖出多少。`, `${entMax} எவ்வளவு விற்க வேண்டும் என்பதைக் கண்டறிய ${entMax} இன் அளவிலிருந்து ${entMin} இன் அளவைக் கழிக்கவும்.`);
    addTrans(findingStep, `Berapakah ${unit_ms} yang mesti dijual oleh ${entMax} untuk menyamai ${entMin}`, `${entMax}必须卖出多少个${unit_zh}才能与${entMin}相同`, `${entMin} உடன் பொருந்துவதற்கு ${entMax} எத்தனை ${unit_ta} விற்க வேண்டும்`);
    addTrans(`The total ${unit} both have together`, `Jumlah keseluruhan ${unit_ms} yang dimiliki oleh kedua-duanya sekali`, `两者总共拥有的${unit_zh}`, `இருவரும் இணைந்து வைத்துள்ள மொத்த ${unit_ta}`);
    addTrans(`The ${unit} ${entMin} must buy`, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dibeli oleh ${entMin}`, `${entMin}必须购买的${unit_zh}`, `${entMin} வாங்க வேண்டிய ${unit_ta}`);
    addTrans(`How many ${unit} both have together`, `Berapakah jumlah keseluruhan ${unit_ms} yang dimiliki oleh kedua-duanya sekali`, `两者总共拥有的${unit_zh}`, `இருவரும் இணைந்து வைத்துள்ள மொத்த ${unit_ta}`);
    addTrans(`How many ${unit} ${entMin} must sell`, `Berapakah ${unit_ms} yang mesti dijual oleh ${entMin}`, `${entMin} எத்தனை ${unit_ta} விற்க வேண்டும்`, `${entMin} விற்க வேண்டிய ${unit_ta}`);
    addTrans(finalAns, `${result} ${unit_ms}`, `${result}个${unit_zh}`, `${result} ${unit_ta}`);
    addTrans(barLabel1, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} ${entMin}`, `${entMin}的${unit_zh}`, `${entMin} இன் ${unit_ta}`);
    addTrans(solutionLabel, `${unit_ms.charAt(0).toUpperCase() + unit_ms.slice(1)} yang mesti dijual oleh ${entMax}`, `${entMax} must sell`, `${entMax} விற்க வேண்டிய ${unit_ta}`);
    addTrans(answerSentence, `${entMax} mesti menjual ${result} ${unit_ms}.`, `${entMax} must sell ${result} ${unit_ms}.`, `${entMax} ${result} ${unit_ta} விற்க வேண்டும்.`);

    solved = {
      ocr_text: questionText,
      translations: {
        en: questionText,
        ms: `${entMin} mempunyai ${minVal} ${unit_ms}. ${entMax} mempunyai ${maxVal} ${unit_ms}. Berapakah ${unit_ms} yang mesti dijual oleh ${entMax} supaya kedua-duanya mempunyai jumlah ${unit_ms} yang sama?`,
        zh: `${entMin}有${minVal}个${unit_zh}。${entMax}有${maxVal}个${unit_zh}。${entMax}必须卖出多少个${unit_zh}才能让两者的${unit_zh}数量相同？`,
        ta: `${entMin} இடம் ${minVal} ${unit_ta} உள்ளன. ${entMax} இடம் ${maxVal} ${unit_ta} உள்ளன. இருவரிடமும் ஒரே எண்ணிக்கையிலான ${unit_ta} களைப் பெற ${entMax} எத்தனை ${unit_ta} களை விற்க வேண்டும்?`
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
          `The total ${unit} both have together`,
          `The ${unit} ${entMin} must buy`
        ],
        finding: findingStep,
        finding_options: [
          findingStep,
          `How many ${unit} both have together`,
          `How many ${unit} ${entMin} must sell`
        ],
        operation_needed: ["subtraction"],
        workflow: [
          {
            step: 1,
            operation: "subtract",
            expression: `${maxVal} - ${minVal}`,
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
            expression: `${maxVal} - ${minVal}`,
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
  const matchedRegex = questionText.match(/\d+/g);
  if (matchedRegex && matchedRegex.length >= 3) {
    const words = questionText.split(' ');
    for (let i = 0; i < words.length; i++) {
      if (words[i].match(/\d+/) && i + 1 < words.length) {
        const candidate = words[i+1].replace(/[.,\/#!$%\^&\*;:{}=\-_\x60~()]/g,"");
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
}

// ----------------------------------------------------
function callOpenAI(contents, responseSchema, callback) {
  if (!OPENAI_API_KEY) {
    return callback(new Error("No API key configured (neither Gemini nor OpenAI is available)"));
  }

  console.log("Calling OpenAI API (gpt-4o-mini) as fallback...");

  // Convert Gemini contents structure to OpenAI messages structure
  const messages = [];
  try {
    for (const content of contents) {
      const role = content.role === 'model' ? 'assistant' : 'user';
      const openAiContent = [];
      
      if (content.parts) {
        for (const part of content.parts) {
          if (part.text) {
            openAiContent.push({ type: "text", text: part.text });
          } else if (part.inlineData) {
            openAiContent.push({
              type: "image_url",
              image_url: {
                url: `data:${part.inlineData.mimeType};base64,${part.inlineData.data}`
              }
            });
          }
        }
      }
      
      messages.push({ role, content: openAiContent });
    }
  } catch (err) {
    return callback(new Error("Failed to map Gemini request payload to OpenAI: " + err.message));
  }

  // Define a request function so we can retry without schema if OpenAI structure requirements fail
  function performRequest(useSchema) {
    const payload = {
      model: "gpt-4o-mini",
      messages: messages,
      response_format: (responseSchema && useSchema) ? {
        type: "json_schema",
        json_schema: {
          name: "math_response",
          schema: responseSchema
        }
      } : {
        type: "json_object"
      }
    };

    const dataString = JSON.stringify(payload);
    const options = {
      hostname: 'api.openai.com',
      port: 443,
      path: '/v1/chat/completions',
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'Content-Length': dataString.length,
        'Authorization': `Bearer ${OPENAI_API_KEY}`
      }
    };

    const req = https.request(options, (res) => {
      let responseData = '';
      res.on('data', (chunk) => {
        responseData += chunk;
      });

      res.on('end', () => {
        try {
          if (res.statusCode !== 200) {
            if (useSchema && responseSchema && (responseData.includes("schema") || responseData.includes("structure"))) {
              console.warn("OpenAI schema/structure rejection. Retrying in raw JSON mode...");
              return performRequest(false);
            }
            throw new Error(`OpenAI responded with status code ${res.statusCode}: ${responseData}`);
          }
          
          const parsed = JSON.parse(responseData);
          if (parsed.choices && parsed.choices[0] && parsed.choices[0].message && parsed.choices[0].message.content) {
            const textResponse = parsed.choices[0].message.content;
            const resultJson = JSON.parse(textResponse);
            callback(null, resultJson);
          } else {
            throw new Error("Invalid response format from OpenAI: " + JSON.stringify(parsed));
          }
        } catch (err) {
          callback(new Error("Failed to parse OpenAI response: " + err.message + "\nRaw: " + responseData));
        }
      });
    });

    req.on('error', (err) => {
      callback(err);
    });

    req.write(dataString);
    req.end();
  }

  performRequest(true);
}

function callGemini(contents, responseSchema, callback) {
  if (!GEMINI_API_KEY) {
    console.log("No Gemini API key. Attempting fallback to OpenAI...");
    return callOpenAI(contents, responseSchema, callback);
  }

  const payload = {
    contents: contents,
    generationConfig: responseSchema ? {
      responseMimeType: "application/json",
      responseSchema: responseSchema
    } : {
      responseMimeType: "application/json"
    }
  };

  const dataString = JSON.stringify(payload);
  const options = {
    hostname: 'generativelanguage.googleapis.com',
    port: 443,
    path: `/v1beta/models/gemini-2.5-flash:generateContent?key=${GEMINI_API_KEY}`,
    method: 'POST',
    headers: {
      'Content-Type': 'application/json',
      'Content-Length': dataString.length
    }
  };

  const req = https.request(options, (res) => {
    let responseData = '';
    res.on('data', (chunk) => {
      responseData += chunk;
    });

    res.on('end', () => {
      try {
        if (res.statusCode !== 200) {
          throw new Error(`Gemini responded with status code ${res.statusCode}: ${responseData}`);
        }
        
        const parsed = JSON.parse(responseData);
        if (parsed.candidates && parsed.candidates[0] && parsed.candidates[0].content && parsed.candidates[0].content.parts[0].text) {
          const textResponse = parsed.candidates[0].content.parts[0].text;
          const resultJson = JSON.parse(textResponse);
          callback(null, resultJson);
        } else {
          throw new Error("Invalid response format from Gemini: " + JSON.stringify(parsed));
        }
      } catch (err) {
        console.warn("Gemini call failed. Falling back to OpenAI...", err.message);
        callOpenAI(contents, responseSchema, callback);
      }
    });
  });

  req.on('error', (err) => {
    console.warn("Gemini connection error. Falling back to OpenAI...", err.message);
    callOpenAI(contents, responseSchema, callback);
  });

  req.write(dataString);
  req.end();
}

// ----------------------------------------------------
// ENDPOINTS
// ----------------------------------------------------

// 1. POST /api/read-question
// Accept image upload and extract the question text using AI vision/OCR
app.post('/api/read-question', upload.single('file'), (req, res) => {
  const file = req.file;
  if (!file) {
    return res.status(400).json({ error: "No file uploaded" });
  }

  console.log("Reading question from file:", file.originalname);

  if (!GEMINI_API_KEY) {
    // Return mock OCR based on filename or just the default
    setTimeout(() => {
      res.json({
        ocr_text: "Calvin has 35 more pins than Baoli. Ali has 25 fewer pins than Baoli. How many more pins does Calvin have than Ali?"
      });
      // Clean up uploaded file
      try { fs.unlinkSync(file.path); } catch (e) {}
    }, 1500);
    return;
  }

  try {
    const fileBuffer = fs.readFileSync(file.path);
    const base64Image = fileBuffer.toString('base64');
    let mimeType = file.mimetype || 'image/png';
    if (mimeType === 'application/octet-stream') {
      const ext = file.originalname.split('.').pop().toLowerCase();
      if (ext === 'png') mimeType = 'image/png';
      else if (ext === 'jpg' || ext === 'jpeg') mimeType = 'image/jpeg';
      else if (ext === 'webp') mimeType = 'image/webp';
      else if (ext === 'pdf') mimeType = 'application/pdf';
      else mimeType = 'image/png';
    }

    const contents = [
      {
        parts: [
          {
            text: "Extract only the primary school mathematics question text from this image. Do not add comments, labels, or formatting. If there are multiple, extract only the first clear one."
          },
          {
            inlineData: {
              mimeType: mimeType,
              data: base64Image
            }
          }
        ]
      }
    ];

    const schema = {
      type: "OBJECT",
      properties: {
        ocr_text: { type: "STRING" }
      },
      required: ["ocr_text"]
    };

    callGemini(contents, schema, (err, result) => {
      // Clean up file
      try { fs.unlinkSync(file.path); } catch (e) {}

      if (err) {
        console.error("Gemini OCR error:", err.message);
        console.log("Automatically falling back to mock OCR text due to API error!");
        return res.json({
          ocr_text: "Calvin has 35 more pins than Baoli. Ali has 25 fewer pins than Baoli. How many more pins does Calvin have than Ali?"
        });
      }
      res.json(result);
    });
  } catch (err) {
    console.error("OCR Handler error:", err);
    res.status(500).json({ error: "Server error in OCR" });
  }
});

// 2. POST /api/translate
// Translate question into English, Malay, Chinese, and Tamil
app.post('/api/translate', (req, res) => {
  const { question } = req.body;
  if (!question) {
    return res.status(400).json({ error: "No question text provided" });
  }

  if (!GEMINI_API_KEY) {
    const solved = fallbackSolve(question);
    return res.json(solved.translations);
  }

  const contents = [
    {
      parts: [
        {
          text: `Translate the following mathematics question into English (en), Bahasa Melayu (ms), Simplified Chinese (zh), and Tamil (ta). Return the result as a JSON object:
Question: "${question}"`
        }
      ]
    }
  ];

  const schema = {
    type: "OBJECT",
    properties: {
      en: { type: "STRING", description: "English translation" },
      ms: { type: "STRING", description: "Bahasa Melayu translation" },
      zh: { type: "STRING", description: "Simplified Chinese translation" },
      ta: { type: "STRING", description: "Tamil translation" }
    },
    required: ["en", "ms", "zh", "ta"]
  };

  callGemini(contents, schema, (err, result) => {
    if (err) {
      console.error("Gemini Translate error:", err.message);
      console.log("Automatically falling back to local translation parser due to API error!");
      const solved = fallbackSolve(question);
      return res.json(solved.translations);
    }
    res.json(result);
  });
});

// 3. POST /api/generate-workflow
// Generate workflow for question
app.post('/api/generate-workflow', (req, res) => {
  const { question } = req.body;
  if (!question) {
    return res.status(400).json({ error: "No question text provided" });
  }

  if (!GEMINI_API_KEY) {
    const solved = fallbackSolve(question);
    return res.json({
      workflow: solved.analysis.workflow,
      final_answer: solved.analysis.final_answer
    });
  }

  const contents = [
    {
      parts: [
        {
          text: `Generate a step-by-step mathematical solving workflow suitable for a primary school student. Keep it simple and direct. For each step, identify:
- step number (starting at 1)
- operation type (add | subtract | multiply | divide)
- mathematical expression (e.g. "25 + 35")
- child-friendly explanation (e.g. "Find Calvin's extra pins than Ali.")
- numeric result (e.g. "60")
Also provide the final answer as a friendly string (e.g., "60 pins").
Question: "${question}"`
        }
      ]
    }
  ];

  const schema = {
    type: "OBJECT",
    properties: {
      workflow: {
        type: "ARRAY",
        items: {
          type: "OBJECT",
          properties: {
            step: { type: "INTEGER" },
            operation: { type: "STRING" },
            expression: { type: "STRING" },
            explanation: { type: "STRING" },
            result: { type: "STRING" }
          },
          required: ["step", "operation", "expression", "explanation", "result"]
        }
      },
      final_answer: { type: "STRING" }
    },
    required: ["workflow", "final_answer"]
  };

  callGemini(contents, schema, (err, result) => {
    if (err) {
      console.error("Gemini Workflow error:", err.message);
      console.log("Automatically falling back to local workflow generator due to API error!");
      const solved = fallbackSolve(question);
      return res.json({
        workflow: solved.analysis.workflow,
        final_answer: solved.analysis.final_answer
      });
    }
    res.json(result);
  });
});

// 5. POST /api/solve-question
// Combined endpoint that returns OCR text (if image provided), translations, analysis, and workflow
app.post('/api/solve-question', upload.single('file'), (req, res) => {
  const file = req.file;
  let text = req.body.question || '';

  console.log("Solve-question requested. Image uploaded:", !!file, "Text:", text);

  // If there's a file, perform OCR first
  if (file) {
    if (!GEMINI_API_KEY) {
      // Fallback OCR
      text = "Calvin has 35 more pins than Baoli. Ali has 25 fewer pins than Baoli. How many more pins does Calvin have than Ali?";
      try { fs.unlinkSync(file.path); } catch (e) {}
      const solved = fallbackSolve(text);
      return res.json(solved);
    }

    try {
      const fileBuffer = fs.readFileSync(file.path);
      const base64Image = fileBuffer.toString('base64');
      let mimeType = file.mimetype || 'image/png';
      if (mimeType === 'application/octet-stream') {
        const ext = file.originalname.split('.').pop().toLowerCase();
        if (ext === 'png') mimeType = 'image/png';
        else if (ext === 'jpg' || ext === 'jpeg') mimeType = 'image/jpeg';
        else if (ext === 'webp') mimeType = 'image/webp';
        else if (ext === 'pdf') mimeType = 'application/pdf';
        else mimeType = 'image/png';
      }

      const ocrContents = [
        {
          parts: [
            { text: "Extract ONLY the mathematics word problem text from this image. Do not add styling or markdown." },
            { inlineData: { mimeType: mimeType, data: base64Image } }
          ]
        }
      ];

      const ocrSchema = {
        type: "OBJECT",
        properties: { ocr_text: { type: "STRING" } },
        required: ["ocr_text"]
      };

      callGemini(ocrContents, ocrSchema, (err, ocrResult) => {
        try { fs.unlinkSync(file.path); } catch (e) {}
        if (err) {
          console.error("Combined endpoint OCR stage failed:", err.message);
          console.log("Automatically falling back to local OCR parser due to API error!");
          const fallbackText = "Calvin has 35 more pins than Baoli. Ali has 25 fewer pins than Baoli. How many more pins does Calvin have than Ali?";
          return solveTextQuestion(fallbackText, res);
        }

        const extractedText = ocrResult.ocr_text;
        // Now solve using live Gemini
        solveTextQuestion(extractedText, res);
      });
    } catch (e) {
      try { fs.unlinkSync(file.path); } catch (err) {}
      return res.status(500).json({ error: "Server error during OCR extraction: " + e.message });
    }
  } else {
    // If no file but question text is provided
    if (!text) {
      return res.status(400).json({ error: "No question text or file provided" });
    }

    if (!GEMINI_API_KEY) {
      const solved = fallbackSolve(text);
      return res.json(solved);
    }

    solveTextQuestion(text, res);
  }
});

function solveTextQuestion(questionText, res) {
  const contents = [
    {
      parts: [
        {
          text: `You are an AI math tutor for primary school students. Analyze the following math word problem:
"${questionText}"
${buildFewShotBlock(questionText)}
 
Please perform five tasks:
1. Translate the math word problem into English (en), Bahasa Melayu (ms), Simplified Chinese (zh), and Tamil (ta).
2. Analyze the question and identify 'given' (explicit facts and numbers), 'missing' (the intermediate step or intermediate relationship the student needs to find or solve first before they can compute the final answer), and 'finding' (the final question goal).
   - For the 'missing' field: You MUST ALWAYS generate a child-friendly intermediate question or description (NEVER return 'None' or empty array, even for simple comparison questions!). For comparison problems like Calvin/Baoli/Ali or Shop X/Y/Z, the intermediate question MUST ask about the intermediate relation (e.g. 'Difference in pins between Baoli and Ali' or 'How many more books did Shop Y sell than Shop Z'). Return this as a list containing exactly 1 string inside 'missing'.
   - Generate exactly 3 child-friendly multiple-choice options for 'missing' (placed in 'missing_options'), where exactly one is correct (matching 'missing[0]') and the other two are highly plausible but incorrect distractors based on the math problem context.
   - Generate exactly 3 child-friendly multiple-choice options for 'finding' (placed in 'finding_options'), where exactly one is correct (matching 'finding') and the other two are highly plausible but incorrect distractors based on the math problem context.
   - For the 'given' facts, extract each as a structured object with two fields: 'fact' (the label or question describing the fact, e.g., 'Calvin\'s extra pins than Baoli') and 'value' (the corresponding number/value, e.g., '35'). Keep the 'fact' child-friendly and clear!
3. Generate a child-friendly visual bar diagram representation (bar model) under 'bar_model' for comparison or part-whole representation of the math word problem.
   Follow these strict rules to ensure correct drag-and-drop gameplay:
   - 'bars': List of 2 or 3 bars representing items/people/groups in the question (e.g. 'Ali', 'Baoli', 'Calvin'). Each bar has a 'label' (e.g. 'Calvin') and horizontal 'segments'.
   - A segment has a 'value' (number or string label) and 'is_empty' (boolean).
   - Base Segment Rule: The base block of each bar (usually the first segment, representing the referential amount or base label like "Ali's pins") MUST have 'is_empty: false' so that it is drawn statically and does not need to be dragged.
   - Numeric Segment Rule: The actual numeric values representing the differences or increases/decreases (e.g., "25", "35") MUST have 'is_empty: true'. This makes them blank/empty dropzones so the student is forced to drag and drop these numeric values from the Number Pool into the correct blank slots!
   - 'comparison': Representing the target bracket '?'. It MUST cover the specific blank/dropzone segment(s) representing the value to be solved (e.g., target_bar_index: 2, target_segment_indices: [1, 2]). The brace bracket '?' will be displayed directly below these blank boxes.
   - 'solution': An 'expression' (e.g. '25 + 35'), 'result' (e.g. '60'), and 'answer_sentence' (e.g. 'Calvin has 60 more pins than Ali.').
4. Generate a child-friendly step-by-step mathematical workflow solving the problem. Each step must have:
   - step number (starting at 1)
   - operation type (add | subtract | multiply | divide)
   - mathematical expression (e.g. "25 + 35")
   - child-friendly simple explanation (e.g. "Find Calvin's extra pins than Ali.")
   - numeric result (e.g. "60")
   Include the final answer as a friendly string (e.g., "60 pins").
5. Create a comprehensive translation dictionary under 'analysis_translations' with keys 'en', 'ms', 'zh', and 'ta'. For every single English string value that you generate inside the 'analysis' object (including given facts, missing/finding options, bar labels, segment values, step explanations, answer sentences, and final answers), map that exact English string to its translation in each of the four languages. This allows the frontend to dynamically translate all cards, options, and diagrams perfectly!

Return all of this strictly in JSON format matching this schema.`
        }
      ]
    }
  ];
 
  const schema = {
    type: "OBJECT",
    properties: {
      ocr_text: { type: "STRING", description: "Original question text" },
      translations: {
        type: "OBJECT",
        properties: {
          en: { type: "STRING" },
          ms: { type: "STRING" },
          zh: { type: "STRING" },
          ta: { type: "STRING" }
        },
        required: ["en", "ms", "zh", "ta"]
      },
      analysis: {
        type: "OBJECT",
        properties: {
          original_question: { type: "STRING" },
          given: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                fact: { type: "STRING", description: "The label or question about the fact, e.g., 'Number of trays baked'" },
                value: { type: "STRING", description: "The value or number associated with the fact, e.g., '5'" }
              },
              required: ["fact", "value"]
            },
            description: "List of facts/numbers given in the question, each containing a fact label/question and its value"
          },
          missing: { type: "ARRAY", items: { type: "STRING" } },
          missing_options: {
            type: "ARRAY",
            items: { type: "STRING" },
            description: "List of exactly 3 plausible child-friendly options for the intermediate step (missing), where one matches the first element in the missing array exactly"
          },
          finding: { type: "STRING" },
          finding_options: {
            type: "ARRAY",
            items: { type: "STRING" },
            description: "List of exactly 3 plausible child-friendly options for what we are finding, where one matches the finding field exactly"
          },
          operation_needed: { type: "ARRAY", items: { type: "STRING" } },
          bar_model: {
            type: "OBJECT",
            properties: {
              bars: {
                type: "ARRAY",
                items: {
                  type: "OBJECT",
                  properties: {
                    label: { type: "STRING", description: "Label/name of the bar, e.g. 'Calvin'" },
                    segments: {
                      type: "ARRAY",
                      items: {
                        type: "OBJECT",
                        properties: {
                          value: { type: "STRING", description: "Numeric value, e.g., '25'" },
                          is_empty: { type: "BOOLEAN", description: "Whether this block starts empty" }
                        },
                        required: ["value", "is_empty"]
                      }
                    }
                  },
                  required: ["label", "segments"]
                }
              },
              comparison: {
                type: "OBJECT",
                properties: {
                  target_bar_index: { type: "INTEGER" },
                  target_segment_indices: { type: "ARRAY", items: { type: "INTEGER" } },
                  value: { type: "STRING" }
                },
                required: ["target_bar_index", "target_segment_indices", "value"]
              },
              solution: {
                type: "OBJECT",
                properties: {
                  label: { type: "STRING" },
                  expression: { type: "STRING" },
                  result: { type: "STRING" },
                  answer_sentence: { type: "STRING" }
                },
                required: ["label", "expression", "result", "answer_sentence"]
              }
            },
            required: ["bars", "comparison", "solution"]
          },
          workflow: {
            type: "ARRAY",
            items: {
              type: "OBJECT",
              properties: {
                step: { type: "INTEGER" },
                operation: { type: "STRING" },
                expression: { type: "STRING" },
                explanation: { type: "STRING" },
                result: { type: "STRING" }
              },
              required: ["step", "operation", "expression", "explanation", "result"]
            }
          },
          final_answer: { type: "STRING" }
        },
        required: ["original_question", "given", "missing", "missing_options", "finding", "finding_options", "operation_needed", "bar_model", "workflow", "final_answer"]
      },
      analysis_translations: {
        type: "OBJECT",
        properties: {
          en: { type: "OBJECT", description: "English translation mapping" },
          ms: { type: "OBJECT", description: "Bahasa Melayu translation mapping" },
          zh: { type: "OBJECT", description: "Simplified Chinese translation mapping" },
          ta: { type: "OBJECT", description: "Tamil translation mapping" }
        },
        required: ["en", "ms", "zh", "ta"],
        description: "A comprehensive dictionary mapping every English string used inside the 'analysis' object to its translation in each of the four languages"
      }
    },
    required: ["ocr_text", "translations", "analysis", "analysis_translations"]
  };
 
  callGemini(contents, schema, (err, result) => {
    if (err) {
      console.error("Gemini solve-question text stage failed:", err.message);
      console.log("Automatically falling back to smart math parser due to API error!");
      const solved = fallbackSolve(questionText);
      return res.json(solved);
    }
    // Set the ocr_text to the correct value if Gemini left it empty
    if (!result.ocr_text) {
      result.ocr_text = questionText;
    }

    // Post-process: merge curated translations from masterDict to guarantee Tamil/Malay/Chinese accuracy
    if (result && result.analysis) {
      if (!result.analysis_translations) {
        result.analysis_translations = { en: {}, ms: {}, zh: {}, ta: {} };
      }
      const languages = ['en', 'ms', 'zh', 'ta'];
      languages.forEach(lang => {
        if (!result.analysis_translations[lang]) {
          result.analysis_translations[lang] = {};
        }
      });

      function extractAndMerge(node) {
        if (typeof node === 'string') {
          if (node.trim() && isNaN(node)) {
            // Ensure english keys exist and map to themselves
            result.analysis_translations.en[node] = node;

            // Merge/override from masterDict for other languages if key exists in masterDict
            languages.forEach(lang => {
              if (lang !== 'en' && masterDict[lang] && masterDict[lang][node]) {
                result.analysis_translations[lang][node] = masterDict[lang][node];
              }
            });
          }
        } else if (Array.isArray(node)) {
          node.forEach(extractAndMerge);
        } else if (node && typeof node === 'object') {
          Object.keys(node).forEach(key => {
            if (key !== 'operation') {
              extractAndMerge(node[key]);
            }
          });
        }
      }

      extractAndMerge(result.analysis);
    }

    res.json(result);
  });
}

const PORT = process.env.PORT || 5000;
app.listen(PORT, '0.0.0.0', () => {
  console.log(`LogicLens AI Backend server running on port ${PORT}`);
});

