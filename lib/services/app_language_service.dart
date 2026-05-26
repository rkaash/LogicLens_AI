import 'package:flutter/material.dart';

class AppLanguageService {
  // ValueNotifier containing the current selected language code ('en', 'ms', 'zh', 'ta')
  static final ValueNotifier<String> currentLanguage = ValueNotifier<String>('en');

  static final Map<String, Map<String, String>> _translations = {
    'en': {
      // HomeScreen
      'good_morning': 'Good Morning',
      'good_afternoon': 'Good Afternoon',
      'good_evening': 'Good Evening',
      'todays_mission': "TODAY'S MISSION",
      'solve_3_problems': 'Solve 3 word\nproblems',
      'done_1_3': '1/3 done',
      'pts_to_go': '+ 60 pts to go',
      'add_question': 'Add a question',
      'example_questions': 'Example Questions',
      'new_tag_count': '3 new',
      'pins_sample_title': 'The Pin Collectors',
      'pins_sample_sub': 'Word problem · 3 parts',
      'pencil_boxes_title': 'Pencil Boxes',
      'pencil_boxes_sub': 'Multiply + subtract',
      'spending_rm50_title': 'Spending RM50',
      'spending_rm50_sub': 'Decimals + subtract',

      // QuestionInputScreen
      'step_1_5': 'Step 1 / 6',
      'add_question_desc': 'Snap it from your worksheet, or type it in yourself.',
      'take_picture_title': 'Take a picture',
      'take_picture_sub': "We'll read the question for you",
      'type_in_title': 'Type it in',
      'type_in_sub': "Best if there's no clear print",
      'recent_captures': 'RECENT CAPTURES',
      'tip_title': 'Tip: ',
      'tip_desc': 'A picture is fastest — just hold steady and frame the words.',
      'upload_image': 'Upload Image',
      'or_write_it_out': 'Or, write it out',
      'type_question_title': 'Type question',
      'type_question_desc': 'Manually enter the text of your math problem',
      'loading_ocr': 'Cikgu Bee is reading...',
      'loading_ocr_desc': 'Analyzing the math symbols and text in your file.',
      'ocr_failed': "Oops! Couldn't read it",
      'ocr_failed_desc': 'Cikgu Bee had trouble scanning this image. Please make sure the words are clear, or type the question manually.',
      'cancel': 'Cancel',
      'type_manually': 'Type Manually',
      'add_question_sheet': 'Add your question',
      'choose_load_method': 'Choose how you want to load your math problem.',
      'open_camera': 'Open Camera',
      'open_camera_sub': 'Snap a fresh photo of your worksheet',
      'choose_photo': 'Choose Photo',
      'choose_photo_sub': 'Select an image from your photo gallery',
      'choose_file': 'Choose from File',
      'choose_file_sub': 'Pick an image or PDF document',

      // TypeQuestionScreen
      'type_your_question': 'Type your question',
      'type_question_help': 'Type or paste your math word problem below. Cikgu Bee will help you solve it!',
      'your_word_problem': 'YOUR WORD PROBLEM',
      'clear': 'Clear',
      'type_placeholder': 'E.g., A shopkeeper had 3 boxes of toys...',
      'math_focus': 'Math focus',
      'characters': 'characters',
      'cikgu_bee_label': 'Cikgu Bee: ',
      'type_question_tip': 'Include all math numbers and clearly state what you want to find!',
      'translate_next': 'Looks good — translate next',
      'analyze_question': 'Analyze Question',

      // AIReaderScreen
      'verify_question': 'Verify Question',
      'verify_desc': 'Review the scanned text from your file. Tap the pencil icon if you need to fix or type anything!',
      'scanned_text_label': 'QUESTION TEXT',
      'looks_good': 'Looks good to me!',
      'retake_photo': 'Retake Photo',
      'double_check': 'Double Check',
      'tap_the': 'Tap the ',
      'missing_word_tip': ' below if I missed any word.',
      'did_we_read_right': 'Did we read it right?',
      'cikgu_bee_says': 'CIKGU BEE SAYS',
      'cikgu_bee_ocr_tip': 'I scanned your question! Make sure the numbers and question goals are correct. ',
      'tap_edit': 'Tap Edit',
      'auto_scanned': 'Auto-scanned',
      'editing_mode': 'Editing Mode',
      'enter_problem_hint': 'Enter the math word problem...',
      'retake': 'Retake',
      'edit_text': 'Edit text',
      'done_editing': 'Done editing',

      // LanguageSelectionScreen
      'step_2_5': 'Step 2 / 6',
      'choose_language': 'Choose Language',
      'choose_language_desc': 'Choose the language of your word problem. Cikgu Bee will teach you in this language!',
      'problem_preview': 'PROBLEM PREVIEW',
      'looks_good_proceed': 'Looks good, proceed',
      'analyzing_translating': 'Analyzing & translating...',
      'preparing_breakdown': 'Cikgu Bee is preparing your step-by-step breakdown.',
      'failed_to_solve': 'Failed to solve',
      'gemini_format_error': 'AI Solver responded in an incorrect format. Please retry.',
      'gemini_connect_error': 'Could not connect to the backend server. Make sure the server is running on port 5000.',
      'retry_solving': 'Retry Solving',
      'read_in_your_lang': 'Read in your language',
      'pick_lang_desc': 'Pick a language. You can switch any time.',
      'showing_in': 'SHOWING IN ',
      'listen_aloud': 'Listen aloud',
      'auto_translated': 'Auto-translated',
      'got_it_breakdown': "Got it — let's break it down",

      // UnderstandGivenScreen
      'step_3_5': 'Step 3 / 6',
      'understand_given': 'Understand Given',
      'understand_given_desc': 'Find the numbers and facts the question tells you. Here are the items Cikgu Bee extracted:',
      'i_understand_next': 'I understand, next',
      'whats_given': "What's given?",
      'your_givens': 'YOUR GIVENS',
      'key_words_found': 'KEY WORDS & CONCEPTS FOUND',
      'next_whats_missing': "Next: What's missing?",
      'well_done_all_givens': "Sensational! You matched all the given facts! 🐝🎉",
      'drag_facts_desc': "Drag the numbers at the bottom into the correct fact boxes!",
      'correct_drag': "Outstanding! You got it right! 🌟",
      'incorrect_drag': "Hmm, that number doesn't match this fact. Try again!",

      // UnderstandMissingScreen
      'step_4_5': 'Step 4 / 6',
      'understand_missing': 'Understand Missing',
      'understand_missing_desc': 'Before we get the final answer, what intermediate step or missing detail do we need to find first?',
      'interactive_quiz': 'Interactive Quiz',
      'select_missing': 'Select the correct missing statement:',
      'check_answer': 'Check Answer',
      'correct_quiz': 'Correct! Awesome job.',
      'incorrect_quiz': 'Not quite! Try again.',
      'next_step': 'Next step',
      'whats_missing': "What's missing?",
      'whats_missing_desc': 'What number do we not know yet but we need to find on the way?',
      'single_step_desc': "This problem can be solved in a single step! We don't need any intermediate numbers.",
      'fast_solve_desc': "Great! Simple problems are fast to solve. Tap Next to find what we are looking for!",
      'hint_lock_title': 'Hints unlock after you try once',
      'hint_lock_desc': 'Give it a go — Cikgu Bee is watching.',
      'correct_answer_label': 'CORRECT ANSWER!',
      'cikgu_bee_hint_label': "CIKGU BEE'S HINT",
      'correct_quiz_desc': "Awesome job! You found the hidden step correctly. Now let's see what the final question is.",
      'incorrect_quiz_desc': "Not quite. Think about what we must calculate first before we can subtract. We need to find the total items starting out!",
      'try_again': 'Try Again',
      'next_what_to_find': 'Next: What to find?',
      'continue_btn': 'Continue',
      'missing_opt_groups': 'The number of groups or friends mentioned',
      'missing_opt_final': 'The final total result of the problem',

      // UnderstandFindingScreen
      'step_5_5': 'Step 5 / 6',
      'understand_finding': 'Understand Finding',
      'understand_finding_desc': 'Now, what is the final goal? What does the question ask us to find in the end?',
      'lets_solve': "Let's Solve It!",
      'whats_finding': "What are we finding?",
      'primary_target_goal': 'Our primary target goal for this math problem:',
      'target_goal_tag': 'TARGET GOAL',
      'word_bank_tag': 'WORD BANK',
      'mascot_solved_next': "Great! Now let's see how to\nsolve it.",
      'show_me_method': 'Show me the method',
      'select_correct_finding': 'Select the correct goal statement below:',
      'correct_finding': 'Exactly! You successfully identified our target math goal! 🐝✨',
      'incorrect_finding': 'Not quite! That was a distraction. Look at the last question sentence again!',
      'finding_hint': 'Think: What does the question sentence ask you to compute?',
      'finding_celebration': 'Sensational! You are now a Master Math Decoder! 🏆🐝',
      'step_6_6': 'Step 6 / 6',
      'draw_diagram': 'Draw a Diagram (Model)',
      'draw_diagram_desc': 'Drag numbers to complete the bar segments, then calculate the final bracket value!',
      'diagram_celebration': 'Incredible! You completed the Bar Model and solved the calculation successfully! 🐝📊',
      'pool_numbers': 'Number Pool',
      'bracket_value_input': "What is the value of the '?' bracket?",

      // SolveMethodScreen
      'solve_workflow': 'Solve Workflow',
      'solve_workflow_desc': 'Arrange the math blocks in the correct logical order to solve the problem step-by-step!',
      'check_sequence': 'Check Sequence',
      'reset': 'Reset',
      'correct_seq': 'Correct Sequence! Beautifully Done 🎉',
      'solved_desc': 'Check out the step-by-step workflow solution Cikgu Bee calculated for you!',
      'step': 'Step',
      'expression': 'Expression',
      'result': 'Result',
      'keep_learning': 'Keep Learning!',
      'incorrect_seq': 'Incorrect sequence. Check the hints below or reset to try again!',
      'solve_sequence_game': 'Solve Sequence Game',
      'arrange_solving_blocks': 'Arrange the solving blocks',
      'solve_sequence_desc': 'Drag the steps up and down using the drag handles on the right so they flow in the correct sequence!',
      'correct_seq_feedback': 'Sensational! You placed every step in the perfect order!',
      'incorrect_seq_feedback': 'Almost! Some steps are out of sequence. Try reordering them!',
      'woohoo': 'Woohoo!',
      'solved_entire_puzzle': 'You solved the entire puzzle!',
      'final_math_answer_label': 'FINAL MATH ANSWER',
      'back_to_home': 'Back to Home',
      'correct_label': 'CORRECT!',
      // Math solver dynamic fields translations
      'add': 'Addition',
      'subtract': 'Subtraction',
      'multiply': 'Multiplication',
      'divide': 'Division',
      'you_got_it': 'You got it!',
      'next_question': 'Next question',
      'submit_answer': 'Submit Answer',
      'stars': 'Stars',
      'xp': 'XP',
      'streak': 'Streak',
      'operators': 'OPERATORS',
      'numbers': 'NUMBERS',
      'drag_op_number': 'DRAG OPERATOR, THEN NUMBER',
      'left': 'left',
      'replay_method': 'Replay the method',
      'use_bar_pro': 'You used the bar method like a pro.',
      'question_completed': 'QUESTION COMPLETED SUCCESSFULLY',
      'recall_question': 'Recall the Question',
      'drop_success': 'Superb! Number {value} dropped perfectly! 🐝🎯',
      'drop_fail': 'Oops! That number doesn\'t fit here. Keep trying! 🐝💡',
      'equation_success': 'Wow! Excellent job! You formed the equation perfectly! 🐝🎉',
      'equation_fail': 'Almost! Check the operator and the result, then try again! 🐝💡',
      'formula_incorrect': 'Almost! That calculation formula isn\'t correct. Check your operator and math result and try again!',
    },
    'ms': {
      // HomeScreen
      'good_morning': 'Selamat Pagi',
      'good_afternoon': 'Selamat Tengah Hari',
      'good_evening': 'Selamat Petang',
      'todays_mission': 'MISI HARI INI',
      'solve_3_problems': 'Selesaikan 3\nsoalan bercerita',
      'done_1_3': '1/3 selesai',
      'pts_to_go': '+ 60 mata lagi',
      'add_question': 'Tambah soalan',
      'example_questions': 'Contoh Soalan',
      'new_tag_count': '3 baharu',
      'pins_sample_title': 'Pengumpul Pin',
      'pins_sample_sub': 'Soalan bercerita · 3 bahagian',
      'pencil_boxes_title': 'Kotak Pensel',
      'pencil_boxes_sub': 'Darab + tolak',
      'spending_rm50_title': 'Berbelanja RM50',
      'spending_rm50_sub': 'Perpuluhan + tolak',

      // QuestionInputScreen
      'step_1_5': 'Langkah 1 / 6',
      'add_question_desc': 'Ambil foto lembaran kerja dari telefon atau tulis sendiri.',
      'take_picture_title': 'Ambil foto',
      'take_picture_sub': 'Kami akan membaca soalan untuk anda',
      'type_in_title': 'Tulis sendiri',
      'type_in_sub': 'Terbaik jika cetakan tidak jelas',
      'recent_captures': 'TANGKAPAN TERBARU',
      'tip_title': 'Tip: ',
      'tip_desc': 'Foto adalah paling cepat — pegang telefon dengan stabil dan selaraskan perkataan.',
      'upload_image': 'Muat Naik Imej',
      'or_write_it_out': 'Atau, tulis sendiri',
      'type_question_title': 'Tulis soalan',
      'type_question_desc': 'Masukkan teks soalan matematik anda secara manual',
      'loading_ocr': 'Cikgu Bee sedang membaca...',
      'loading_ocr_desc': 'Menganalisis simbol matematik dan teks dalam fail anda.',
      'ocr_failed': 'Alamak! Tidak dapat dibaca',
      'ocr_failed_desc': 'Cikgu Bee menghadapi masalah mengimbas imej ini. Sila pastikan perkataan jelas, atau tulis soalan secara manual.',
      'cancel': 'Batal',
      'type_manually': 'Tulis Manual',
      'add_question_sheet': 'Tambah soalan anda',
      'choose_load_method': 'Pilih cara untuk memuatkan soalan matematik anda.',
      'open_camera': 'Buka Kamera',
      'open_camera_sub': 'Ambil foto baharu lembaran kerja anda',
      'choose_photo': 'Pilih Foto',
      'choose_photo_sub': 'Pilih imej dari galeri foto anda',
      'choose_file': 'Pilih dari Fail',
      'choose_file_sub': 'Pilih imej atau dokumen PDF',

      // TypeQuestionScreen
      'type_your_question': 'Tulis soalan anda',
      'type_question_help': 'Tulis atau tampal soalan matematik anda di bawah. Cikgu Bee akan membantu menyelesaikannya!',
      'your_word_problem': 'SOALAN MATEMATIK ANDA',
      'clear': 'Padam',
      'type_placeholder': 'Cth., Seorang pekedai mempunyai 3 kotak mainan...',
      'math_focus': 'Fokus matematik',
      'characters': 'aksara',
      'cikgu_bee_label': 'Cikgu Bee: ',
      'type_question_tip': 'Sertakan semua nombor matematik dan jelaskan apa yang anda ingin cari!',
      'translate_next': 'Kelihatan baik — terjemah seterusnya',
      'analyze_question': 'Analisis Soalan',

      // AIReaderScreen
      'verify_question': 'Sahkan Soalan',
      'verify_desc': 'Semak teks yang diimbas dari fail anda. Ketik ikon pensel jika anda perlu membetulkan atau menulis apa-apa!',
      'scanned_text_label': 'TEKS SOALAN',
      'looks_good': 'Kelihatan baik bagi saya!',
      'retake_photo': 'Ambil Semula Foto',
      'double_check': 'Semak Semula',
      'tap_the': 'Ketik ',
      'missing_word_tip': ' di bawah jika saya terlepas sebarang perkataan.',
      'did_we_read_right': 'Adakah kami membacanya dengan betul?',
      'cikgu_bee_says': 'CIKGU BEE BERKATA',
      'cikgu_bee_ocr_tip': 'Saya telah mengimbas soalan anda! Pastikan nombor dan matlamat soalan adalah betul. ',
      'tap_edit': 'Ketik Edit',
      'auto_scanned': 'Diimbas automatik',
      'editing_mode': 'Mod Mengedit',
      'enter_problem_hint': 'Masukkan soalan matematik...',
      'retake': 'Ambil semula',
      'edit_text': 'Edit teks',
      'done_editing': 'Selesai mengedit',

      // LanguageSelectionScreen
      'step_2_5': 'Langkah 2 / 6',
      'choose_language': 'Pilih Bahasa',
      'choose_language_desc': 'Pilih bahasa untuk soalan bercerita anda. Cikgu Bee akan mengajar anda dalam bahasa ini!',
      'problem_preview': 'PRATINJAU MASALAH',
      'looks_good_proceed': 'Kelihatan baik, teruskan',
      'analyzing_translating': 'Menganalisis & menterjemah...',
      'preparing_breakdown': 'Cikgu Bee sedang menyediakan pecahan langkah demi langkah anda.',
      'failed_to_solve': 'Gagal menyelesaikan',
      'gemini_format_error': 'Solver AI memberi respons dalam format yang salah. Sila cuba lagi.',
      'gemini_connect_error': 'Tidak dapat menyambung ke pelayan backend. Pastikan pelayan sedang berjalan pada port 5000.',
      'retry_solving': 'Cuba Lagi Menyelesaikan',
      'read_in_your_lang': 'Baca dalam bahasa anda',
      'pick_lang_desc': 'Pilih bahasa. Anda boleh bertukar pada bila-bila masa.',
      'showing_in': 'DITUNJUKKAN DALAM ',
      'listen_aloud': 'Dengar kuat',
      'auto_translated': 'Diterjemah automatik',
      'got_it_breakdown': 'Faham — mari kita pecahkan',

      // UnderstandGivenScreen
      'step_3_5': 'Langkah 3 / 6',
      'understand_given': 'Fahami Yang Diberi',
      'understand_given_desc': 'Cari nombor dan fakta yang diberikan oleh soalan. Berikut adalah perkara yang diekstrak oleh Cikgu Bee:',
      'i_understand_next': 'Saya faham, seterusnya',
      'whats_given': 'Apakah yang diberi?',
      'your_givens': 'FAKTA YANG DIBERI',
      'key_words_found': 'KATA KUNCI & KONSEP DITEMUI',
      'next_whats_missing': 'Seterusnya: Apakah yang hilang?',
      'well_done_all_givens': "Luar biasa! Anda berjaya mencocokkan semua fakta! 🐝🎉",
      'drag_facts_desc': "Seret nombor yang sepadan ke dalam kotak fakta yang kosong!",
      'correct_drag': "Cemerlang! Anda mencocokkannya dengan betul! 🌟",
      'incorrect_drag': "Hmm, nombor itu tidak sepadan dengan fakta ini. Cuba lagi!",

      // UnderstandMissingScreen
      'step_4_5': 'Langkah 4 / 6',
      'understand_missing': 'Fahami Yang Hilang',
      'understand_missing_desc': 'Sebelum kita mendapat jawapan akhir, apakah langkah pertengahan atau perincian yang hilang yang perlu kita cari dahulu?',
      'interactive_quiz': 'Kuiz Interaktif',
      'select_missing': 'Pilih pernyataan hilang yang betul:',
      'check_answer': 'Semak Jawapan',
      'correct_quiz': 'Betul! Syabas.',
      'incorrect_quiz': 'Kurang tepat! Cuba lagi.',
      'next_step': 'Langkah seterusnya',
      'whats_missing': 'Apakah yang hilang?',
      'whats_missing_desc': 'Apakah nombor yang kita belum tahu tetapi perlu dicari terlebih dahulu?',
      'single_step_desc': 'Masalah ini boleh diselesaikan dalam satu langkah! Kita tidak memerlukan sebarang nombor perantara.',
      'fast_solve_desc': 'Hebat! Masalah mudah cepat diselesaikan. Ketik Seterusnya untuk mencari apa yang kita cari!',
      'hint_lock_title': 'Petunjuk terbuka selepas anda mencuba sekali',
      'hint_lock_desc': 'Cuba dulu — Cikgu Bee sedang memerhatikan.',
      'correct_answer_label': 'JAWAPAN BETUL!',
      'cikgu_bee_hint_label': 'PETUNJUK CIKGU BEE',
      'correct_quiz_desc': 'Syabas! Anda menemui langkah tersembunyi dengan betul. Sekarang mari kita lihat soalan terakhir.',
      'incorrect_quiz_desc': 'Kurang tepat. Fikirkan tentang apa yang mesti kita kira terlebih dahulu sebelum kita boleh menolak. Kita perlu mencari jumlah barangan pada permulaannya!',
      'try_again': 'Cuba Lagi',
      'next_what_to_find': 'Seterusnya: Apakah yang dicari?',
      'continue_btn': 'Teruskan',
      'missing_opt_groups': 'Bilangan kumpulan atau rakan yang dinyatakan',
      'missing_opt_final': 'Hasil keseluruhan akhir masalah tersebut',

      // UnderstandFindingScreen
      'step_5_5': 'Langkah 5 / 6',
      'understand_finding': 'Fahami Yang Dicari',
      'understand_finding_desc': 'Sekarang, apakah matlamat akhir? Apakah yang diminta oleh soalan untuk kita cari pada akhirnya?',
      'lets_solve': 'Mari Selesaikannya!',
      'whats_finding': 'Apakah yang kita cari?',
      'primary_target_goal': 'Matlamat utama kami untuk masalah matematik ini:',
      'target_goal_tag': 'MATALAMAT UTAMA',
      'word_bank_tag': 'BANK PERKATAAN',
      'mascot_solved_next': 'Hebat! Sekarang mari kita lihat cara\nmenyelesaikannya.',
      'show_me_method': 'Tunjukkan saya kaedahnya',
      'select_correct_finding': 'Pilih pernyataan matlamat yang betul di bawah:',
      'correct_finding': 'Tepat sekali! Anda berjaya mengenal pasti matlamat matematik sasaran kita! 🐝✨',
      'incorrect_finding': 'Kurang tepat! Itu hanyalah gangguan. Lihat semula ayat soalan terakhir!',
      'finding_hint': 'Fikirkan: Apakah soalan tersebut meminta anda untuk mengira?',
      'finding_celebration': 'Luar biasa! Anda kini seorang Dekoder Matematik Pakar! 🏆🐝',
      'step_6_6': 'Langkah 6 / 6',
      'draw_diagram': 'Lukis Rajah (Model)',
      'draw_diagram_desc': 'Tarik nombor untuk melengkapkan segmen bar dan selesaikan nilai kurungan terakhir!',
      'diagram_celebration': 'Luar biasa! Anda berjaya melengkapkan Model Bar dan menyelesaikan pengiraan! 🐝📊',
      'pool_numbers': 'Kolam Nombor',
      'bracket_value_input': "Apakah nilai untuk kurungan '?'?",

      // SolveMethodScreen
      'solve_workflow': 'Aliran Kerja Penyelesaian',
      'solve_workflow_desc': 'Susun blok matematik dalam susunan logik yang betul untuk menyelesaikan soalan langkah demi langkah!',
      'check_sequence': 'Semak Susunan',
      'reset': 'Set Semula',
      'correct_seq': 'Susunan Betul! Syabas 🎉',
      'solved_desc': 'Lihat penyelesaian aliran kerja langkah demi langkah yang dikira oleh Cikgu Bee untuk anda!',
      'step': 'Langkah',
      'expression': 'Ungkapan',
      'result': 'Keputusan',
      'keep_learning': 'Terus Belajar!',
      'incorrect_seq': 'Susunan salah. Semak petunjuk di bawah atau set semula untuk cuba lagi!',
      'solve_sequence_game': 'Permainan Susunan Penyelesaian',
      'arrange_solving_blocks': 'Susun blok penyelesaian',
      'solve_sequence_desc': 'Seret langkah ke atas dan ke bawah menggunakan pemegang seret di sebelah kanan supaya ia mengalir dalam susunan yang betul!',
      'correct_seq_feedback': 'Luar biasa! Anda meletakkan setiap langkah dalam susunan yang sempurna!',
      'incorrect_seq_feedback': 'Hampir tepat! Beberapa langkah tersasar dari susunan. Cuba susun semula!',
      'woohoo': 'Woohoo!',
      'solved_entire_puzzle': 'Anda berjaya menyelesaikan keseluruhan teka-teki!',
      'final_math_answer_label': 'JAWAPAN MATEMATIK AKHIR',
      'back_to_home': 'Kembali ke Laman Utama',
      'correct_label': 'BETUL!',
      // Math solver dynamic fields translations
      'add': 'Penambahan',
      'subtract': 'Penolakan',
      'multiply': 'Pendaraban',
      'divide': 'Pembahagian',
      'you_got_it': 'Anda berjaya!',
      'next_question': 'Soalan seterusnya',
      'submit_answer': 'Hantar Jawapan',
      'stars': 'Bintang',
      'xp': 'XP',
      'streak': 'Rentetan',
      'operators': 'OPERATOR',
      'numbers': 'NOMBOR',
      'drag_op_number': 'SERET OPERATOR, KEMUDIAN NOMBOR',
      'left': 'tinggal',
      'replay_method': 'Main semula kaedah',
      'use_bar_pro': 'Anda menggunakan kaedah bar seperti seorang pakar.',
      'question_completed': 'SOALAN BERJAYA DISELESAIKAN',
      'recall_question': 'Ingat Semula Soalan',
      'drop_success': 'Hebat! Nombor {value} diletakkan dengan sempurna! 🐝🎯',
      'drop_fail': 'Alamak! Nombor itu tidak sesuai di sini. Cuba lagi! 🐝💡',
      'equation_success': 'Wah! Syabas! Anda membina persamaan dengan sempurna! 🐝🎉',
      'equation_fail': 'Hampir tepat! Semak operator dan keputusan, kemudian cuba lagi! 🐝💡',
      'formula_incorrect': 'Hampir tepat! Formula pengiraan itu tidak betul. Semak operator dan hasil matematik anda dan cuba lagi!',
    },
    'zh': {
      // HomeScreen
      'good_morning': '早上好',
      'good_afternoon': '下午好',
      'good_evening': '晚上好',
      'todays_mission': '今日任务',
      'solve_3_problems': '解决3道应用题',
      'done_1_3': '已完成 1/3',
      'pts_to_go': '还差 60 分',
      'add_question': '添加问题',
      'example_questions': '示例问题',
      'new_tag_count': '3 个新',
      'pins_sample_title': '收集别针',
      'pins_sample_sub': '应用题 · 3个步骤',
      'pencil_boxes_title': '铅笔盒',
      'pencil_boxes_sub': '乘法 + 减法',
      'spending_rm50_title': '消费 RM50',
      'spending_rm50_sub': '小数 + 减法',

      // QuestionInputScreen
      'step_1_5': '第 1 / 6 步',
      'add_question_desc': '拍摄工作表，或选择手动输入。',
      'take_picture_title': '拍摄照片',
      'take_picture_sub': '我们会为您读取问题',
      'type_in_title': '手动输入',
      'type_in_sub': '字迹不清晰时最适用',
      'recent_captures': '最近捕获',
      'tip_title': '提示：',
      'tip_desc': '拍照最快 — 保持稳定并对准文字。',
      'upload_image': '上传图片',
      'or_write_it_out': '或者，手动输入',
      'type_question_title': '输入问题',
      'type_question_desc': '手动输入数学题的文本',
      'loading_ocr': '小蜜蜂老师正在阅读...',
      'loading_ocr_desc': '正在分析文件中的数学符号和文本。',
      'ocr_failed': '哎呀！无法读取',
      'ocr_failed_desc': '小蜜蜂老师扫描此图像时遇到麻烦。请确保字迹清晰，或手动输入问题。',
      'cancel': '取消',
      'type_manually': '手动输入',
      'add_question_sheet': '添加您的问题',
      'choose_load_method': '选择如何加载您的数学题。',
      'open_camera': '打开相机',
      'open_camera_sub': '拍摄工作表的新照片',
      'choose_photo': '选择照片',
      'choose_photo_sub': '从您的相册选择一张图片',
      'choose_file': '从文件选择',
      'choose_file_sub': '选择一张图片或 PDF 文档',

      // TypeQuestionScreen
      'type_your_question': '输入您的问题',
      'type_question_help': '在下方输入或粘贴您的数学应用题。小蜜蜂老师会帮您解决！',
      'your_word_problem': '您的数学题',
      'clear': '清除',
      'type_placeholder': '例如：一个店主有 3 盒玩具...',
      'math_focus': '数学焦点',
      'characters': '字符',
      'cikgu_bee_label': '小蜜蜂老师：',
      'type_question_tip': '包含所有数学数字，并清楚地说明您要寻找什么！',
      'translate_next': '很好 — 下一步翻译',
      'analyze_question': '分析问题',

      // AIReaderScreen
      'verify_question': '验证问题',
      'verify_desc': '检查从文件中扫描的文本。如果需要修改或输入任何内容，请点击画笔图标！',
      'scanned_text_label': '问题文本',
      'looks_good': '看起来不错！',
      'retake_photo': '重新拍照',
      'double_check': '仔细检查',
      'tap_the': '点击下方 ',
      'missing_word_tip': ' 如果我漏掉了任何字眼。',
      'did_we_read_right': '我们读对了吗？',
      'cikgu_bee_says': '小蜜蜂老师说',
      'cikgu_bee_ocr_tip': '我扫描了您的问题！确保数字和求解目标是正确的。 ',
      'tap_edit': '点击编辑',
      'auto_scanned': '自动扫描',
      'editing_mode': '编辑模式',
      'enter_problem_hint': '输入数学应用题...',
      'retake': '重新拍照',
      'edit_text': '编辑文本',
      'done_editing': '完成编辑',

      // LanguageSelectionScreen
      'step_2_5': '第 2 / 6 步',
      'choose_language': '选择语言',
      'choose_language_desc': '选择应用题的语言。小蜜蜂老师会用这种语言教你！',
      'problem_preview': '问题预览',
      'looks_good_proceed': '很好，继续',
      'analyzing_translating': '正在分析和翻译...',
      'preparing_breakdown': '小蜜蜂老师正在为您准备逐步拆解。',
      'failed_to_solve': '无法解题',
      'gemini_format_error': 'AI 解题器响应格式错误。请重试。',
      'gemini_connect_error': '无法连接到后端服务器。请确保服务器在端口 5000 上运行。',
      'retry_solving': '重新尝试解题',
      'read_in_your_lang': '用您的语言阅读',
      'pick_lang_desc': '选择一种语言。您可以随时切换。',
      'showing_in': '显示语言：',
      'listen_aloud': '朗读朗听',
      'auto_translated': '自动翻译',
      'got_it_breakdown': '明白了 — 让我们来拆解吧',

      // UnderstandGivenScreen
      'step_3_5': '第 3 / 6 步',
      'understand_given': '理解已知条件',
      'understand_given_desc': '找出问题告诉你的数字和事实。以下是小蜜蜂老师提取的项：',
      'i_understand_next': '我懂了，下一步',
      'whats_given': '已知条件是什么？',
      'your_givens': '您的已知条件',
      'key_words_found': '找到的关键词和概念',
      'next_whats_missing': '下一步：未知数是什么？',
      'well_done_all_givens': "太棒了！你正确匹配了所有已知条件！ 🐝🎉",
      'drag_facts_desc': "将相匹配的数字拖入空白的条件框中！",
      'correct_drag': "非常棒！匹配正确！ 🌟",
      'incorrect_drag': "嗯，这个数字好像不匹配这个条件。再试一次吧！",

      // UnderstandMissingScreen
      'step_4_5': '第 4 / 6 步',
      'understand_missing': '理解未知数',
      'understand_missing_desc': '在我们得到最终答案之前，我们需要先找到什么中间步骤或缺失的细节？',
      'interactive_quiz': '互动问答',
      'select_missing': '选择正确的未知陈述：',
      'check_answer': '检查答案',
      'correct_quiz': '正确！做得好。',
      'incorrect_quiz': '不对哦！再试一次。',
      'next_step': '下一步',
      'whats_missing': '未知数是什么？',
      'whats_missing_desc': '有什么数字是我们还不知道但需要在解题过程中先求出来的？',
      'single_step_desc': '这个问题只需一步即可解决！我们不需要任何中间数字。',
      'fast_solve_desc': '太棒了！简单的题目解起来非常快。点击下一步来寻找我们的目标吧！',
      'hint_lock_title': '尝试一次后即可解锁提示',
      'hint_lock_desc': '试一试吧 — 小蜜蜂老师正在看着呢。',
      'correct_answer_label': '正确答案！',
      'cikgu_bee_hint_label': '小蜜蜂老师的提示',
      'correct_quiz_desc': '做得太好了！您正确找到了隐藏的步骤。现在让我们看看最终的问题是什么。',
      'incorrect_quiz_desc': '不完全对。想一想在减法之前我们必须先计算什么。我们需要先求出开始时的总数！',
      'try_again': '再试一次',
      'next_what_to_find': '下一步：求解目标是什么？',
      'continue_btn': '继续',
      'missing_opt_groups': '提到的组或朋友的数量',
      'missing_opt_final': '问题的最终总结果',

      // UnderstandFindingScreen
      'step_5_5': '第 5 / 6 步',
      'understand_finding': '理解求解目标',
      'understand_finding_desc': '现在，最终目标是什么？问题最后要求我们寻找什么？',
      'lets_solve': '让我们开始解题吧！',
      'whats_finding': '我们在寻找什么？',
      'primary_target_goal': '这个数学题我们的主要目标是：',
      'target_goal_tag': '求解目标',
      'word_bank_tag': '词汇银行',
      'mascot_solved_next': '太棒了！现在让我们来看看如何\n解决它。',
      'show_me_method': '向我展示解题方法',
      'select_correct_finding': '选择下方正确的最终目标陈述：',
      'correct_finding': '完全正确！你成功找到了我们的目标数学问题！ 🐝✨',
      'incorrect_finding': '不完全正确！这只是一个干扰项。请再次查看问题的最后一个问句！',
      'finding_hint': '想一想：问题句要求你计算什么？',
      'finding_celebration': '太棒了！你现在是数学解码大师！ 🏆🐝',
      'step_6_6': '第 6 / 6 步',
      'draw_diagram': '画图解题（模型）',
      'draw_diagram_desc': '拖拽数字以完成条形图段并求解最后的括号值！',
      'diagram_celebration': '太不可思议了！你成功完成了条形图模型并解决了计算！ 🐝📊',
      'pool_numbers': '数字池',
      'bracket_value_input': "‘?’ 括号的值是多少？",

      // SolveMethodScreen
      'solve_workflow': '解题流程',
      'solve_workflow_desc': '将数学步骤块按正确的逻辑顺序排列，逐步解决问题！',
      'check_sequence': '检查顺序',
      'reset': '重置',
      'correct_seq': '顺序正确！太棒了 🎉',
      'solved_desc': '看看小蜜蜂老师为您计算的逐步解题流程！',
      'step': '第',
      'expression': '算式',
      'result': '结果',
      'keep_learning': '继续学习！',
      'incorrect_seq': '顺序不正确。查看下方的提示或重置后再试一次！',
      'solve_sequence_game': '排列解题步骤游戏',
      'arrange_solving_blocks': '排列解题步骤块',
      'solve_sequence_desc': '使用右侧的拖拽手柄上下拖动步骤，使它们流向正确的顺序！',
      'correct_seq_feedback': '太棒了！您把每一个步骤都放在了完美的顺序上！',
      'incorrect_seq_feedback': '差一点点！有些步骤的顺序不对。尝试重新排列它们吧！',
      'woohoo': '喔呼！',
      'solved_entire_puzzle': '您解开了整个谜题！',
      'final_math_answer_label': '最终数学答案',
      'back_to_home': '返回主页',
      'correct_label': '正确！',
      // Math solver dynamic fields translations
                                                      'add': '加法',
      'subtract': '减法',
      'multiply': '乘法',
      'divide': '除法',
      'you_got_it': '你做到了！',
      'next_question': '下一题',
      'submit_answer': '提交答案',
      'stars': '星星',
      'xp': 'XP',
      'streak': '连续天数',
      'operators': '运算符',
      'numbers': '数字',
      'drag_op_number': '拖拽运算符，然后拖拽数字',
      'left': '剩余',
      'replay_method': '重新玩此方法',
      'use_bar_pro': '您像专业人士一样使用了条形方法。',
      'question_completed': '问题已成功解决',
      'recall_question': '回忆题目',
      'drop_success': '太棒了！数字 {value} 拖放成功！ 🐝🎯',
      'drop_fail': '糟糕！这个数字不适合放在这里。继续努力！ 🐝💡',
      'equation_success': '哇！太棒了！你完美地列出了方程式！ 🐝🎉',
      'equation_fail': '非常接近！检查运算符和结果，然后再试一次！ 🐝💡',
      'formula_incorrect': '非常接近！该计算公式不正确。检查你的运算符和数学结果，然后再试一次！',
    },
    'ta': {
      // HomeScreen
      'good_morning': 'காலை வணக்கம்',
      'good_afternoon': 'மதிய வணக்கம்',
      'good_evening': 'மாலை வணக்கம்',
      'todays_mission': 'இன்றைய பணி',
      'solve_3_problems': '3 கணக்குகளைத்\nதீர்க்கவும்',
      'done_1_3': '1/3 முடிந்தது',
      'pts_to_go': '+ 60 புள்ளிகள்',
      'add_question': 'கேள்வியைச் சேர்க்க',
      'example_questions': 'உதாரணக் கேள்விகள்',
      'new_tag_count': '3 புதியது',
      'pins_sample_title': 'பின்கள் சேகரிப்பாளர்கள்',
      'pins_sample_sub': 'வார்த்தை கணக்கு · 3 பாகங்கள்',
      'pencil_boxes_title': 'பென்சில் பெட்டிகள்',
      'pencil_boxes_sub': 'பெருக்கல் + கழித்தல்',
      'spending_rm50_title': 'RM50 செலவு',
      'spending_rm50_sub': 'தசமங்கள் + கழித்தல்',

      // QuestionInputScreen
      'step_1_5': 'படி 1 / 6',
      'add_question_desc': 'உங்கள் பணித்தாளில் இருந்து எடுக்கவும் அல்லது கைமுறையாக எழுதவும்.',
      'take_picture_title': 'புகைப்படம் எடுங்கள்',
      'take_picture_sub': 'உங்களுக்காக கேள்வியை நாங்கள் படிப்போம்',
      'type_in_title': 'தட்டச்சு செய்யவும்',
      'type_in_sub': 'அச்சு தெளிவாக இல்லை என்றால் சிறந்தது',
      'recent_captures': 'சமீபத்திய பிடிப்புகள்',
      'tip_title': 'உதவிக்குறிப்பு: ',
      'tip_desc': 'புகைப்படம் மிக வேகமாக இருக்கும் — நிலையாகப் பிடித்து வார்த்தைகளை சட்டகத்தில் அமைக்கவும்.',
      'upload_image': 'படத்தைப் பதிவேற்றவும்',
      'or_write_it_out': 'அல்லது, அதை எழுதுங்கள்',
      'type_question_title': 'கேள்வியைத் தட்டச்சு செய்க',
      'type_question_desc': 'உங்கள் கணித கணக்கின் உரையை கைமுறையாக உள்ளிடவும்',
      'loading_ocr': 'சிக்வூ பீ படிக்கிறார்...',
      'loading_ocr_desc': 'உங்கள் கோப்பில் உள்ள கணித சின்னங்கள் மற்றும் உரையை பகுப்பாய்வு செய்கிறது.',
      'ocr_failed': 'அடடா! படிக்க முடியவில்லை',
      'ocr_failed_desc': 'இந்த படத்தை ஸ்கேன் செய்வதில் சிக்வூ பீக்கு சிக்கல் ஏற்பட்டது. தயவுசெய்து வார்த்தைகள் தெளிவாக இருப்பதை உறுதி செய்யவும் அல்லது கைமுறையாக தட்டச்சு செய்யவும்.',
      'cancel': 'ரத்து செய்',
      'type_manually': 'கைமுறையாக தட்டச்சு செய்',
      'add_question_sheet': 'உங்கள் கேள்வியைச் சேர்க்கவும்',
      'choose_load_method': 'உங்கள் கணித கணக்கை எவ்வாறு ஏற்ற வேண்டும் என்பதைத் தேர்வுசெய்க.',
      'open_camera': 'கேமராவைத் திறக்கவும்',
      'open_camera_sub': 'உங்கள் பணித்தாளின் புதிய புகைப்படத்தை எடுக்கவும்',
      'choose_photo': 'புகைப்படத்தைத் தேர்ந்தெடுக்கவும்',
      'choose_photo_sub': 'உங்கள் புகைப்பட தொகுப்பிலிருந்து ஒரு படத்தைத் தேர்ந்தெடுக்கவும்',
      'choose_file': 'கோப்பிலிருந்து தேர்ந்தெடுக்கவும்',
      'choose_file_sub': 'ஒரு படம் அல்லது PDF ஆவணத்தைத் தேர்ந்தெடுக்கவும்',

      // TypeQuestionScreen
      'type_your_question': 'உங்கள் கேள்வியைத் தட்டச்சு செய்க',
      'type_question_help': 'உங்கள் கணிதக் கணக்கை கீழே தட்டச்சு செய்யவும் அல்லது ஒட்டவும். சிக்வூ பீ அதைத் தீர்க்க உதவுவார்!',
      'your_word_problem': 'உங்கள் கணிதக் கணக்கு',
      'clear': 'துடைக்கவும்',
      'type_placeholder': 'எ.கா., ஒரு கடைக்காரரிடம் 3 பெட்டிகள் பொம்மைகள் இருந்தன...',
      'math_focus': 'கணிதக் கவனம்',
      'characters': 'எழுத்துக்கள்',
      'cikgu_bee_label': 'சிக்வூ பீ: ',
      'type_question_tip': 'அனைத்து கணித எண்களையும் சேர்த்து, நீங்கள் என்ன கண்டுபிடிக்க விரும்புகிறீர்கள் என்பதை தெளிவாகக் கூறவும்!',
      'translate_next': 'நன்றாக இருக்கிறது — அடுத்து மொழிபெயர்க்கவும்',
      'analyze_question': 'கேள்வியை பகுப்பாய்வு செய்க',

      // AIReaderScreen
      'verify_question': 'கேள்வியை சரிபார்க்கவும்',
      'verify_desc': 'உங்கள் கோப்பிலிருந்து ஸ்கேன் செய்யப்பட்ட உரையை மதிப்பாய்வு செய்யவும். நீங்கள் எதையும் சரிசெய்ய அல்லது தட்டச்சு செய்ய வேண்டுமானால் பென்சில் ஐகானைத் தட்டவும்!',
      'scanned_text_label': 'கேள்வி உரை',
      'looks_good': 'எனக்கு நன்றாகத் தெரிகிறது!',
      'retake_photo': 'புகைப்படத்தை மீண்டும் எடுக்கவும்',
      'double_check': 'இருமுறை சரிபார்க்கவும்',
      'tap_the': 'தட்டவும் ',
      'missing_word_tip': ' நான் ஏதேனும் வார்த்தையை தவறவிட்டால் கீழே.',
      'did_we_read_right': 'நாங்கள் சரியாகப் படித்தோமா?',
      'cikgu_bee_says': 'சிக்வூ பீ கூறுகிறார்',
      'cikgu_bee_ocr_tip': 'உங்கள் கேள்வியை நான் ஸ்கேன் செய்தேன்! எண்களும் கேள்வி இலக்குகளும் சரியாக இருப்பதை உறுதிப்படுத்தவும். ',
      'tap_edit': 'திருத்து என்பதைத் தட்டவும்',
      'auto_scanned': 'தானியங்கி ஸ்கேன்',
      'editing_mode': 'திருத்தும் முறை',
      'enter_problem_hint': 'கணித வார்த்தை கணக்கை உள்ளிடவும்...',
      'retake': 'மீண்டும் எடுக்கவும்',
      'edit_text': 'உரையைத் திருத்து',
      'done_editing': 'திருத்தம் முடிந்தது',

      // LanguageSelectionScreen
      'step_2_5': 'படி 2 / 6',
      'choose_language': 'மொழியைத் தேர்ந்தெடுக்கவும்',
      'choose_language_desc': 'உங்கள் வார்த்தை கணக்கின் மொழியைத் தேர்ந்தெடுக்கவும். சிக்வூ பீ இந்த மொழியில் உங்களுக்கு கற்பிப்பார்!',
      'problem_preview': 'கணக்கு முன்னோட்டம்',
      'looks_good_proceed': 'நன்றாக இருக்கிறது, தொடரவும்',
      'analyzing_translating': 'பகுப்பாய்வு மற்றும் மொழிபெயர்ப்பு...',
      'preparing_breakdown': 'சிக்வூ பீ உங்கள் படிப்படியான முறிவை தயார் செய்கிறார்.',
      'failed_to_solve': 'தீர்க்க முடியவில்லை',
      'gemini_format_error': 'AI தீர்வு தவறான வடிவத்தில் பதிலளித்தது. மீண்டும் முயற்சிக்கவும்.',
      'gemini_connect_error': 'பின்தளத்தில் சேவையகத்துடன் இணைக்க முடியவில்லை. சேவையகம் போர்ட் 5000 இல் இயங்குவதை உறுதிசெய்யவும்.',
      'retry_solving': 'மீண்டும் தீர்க்க முயற்சிக்கவும்',
      'read_in_your_lang': 'உங்கள் மொழியில் படிக்கவும்',
      'pick_lang_desc': 'ஒரு மொழியைத் தேர்வு செய்யவும். நீங்கள் எப்போது வேண்டுமானாலும் மாற்றிக்கொள்ளலாம்.',
      'showing_in': 'காண்பிக்கப்படுகிறது ',
      'listen_aloud': 'உரக்கக் கேளுங்கள்',
      'auto_translated': 'தானியங்கி மொழிபெயர்ப்பு',
      'got_it_breakdown': 'புரிந்தது — அதை உடைப்போம்',

      // UnderstandGivenScreen
      'step_3_5': 'படி 3 / 6',
      'understand_given': 'கொடுக்கப்பட்டதை புரிந்து கொள்ளுங்கள்',
      'understand_given_desc': 'கேள்வி உங்களுக்குச் சொல்லும் எண்கள் மற்றும் உண்மைகளைக் கண்டறியவும். சிக்வூ பீ பிரித்தெடுத்த உருப்படிகள் இங்கே:',
      'i_understand_next': 'எனக்கு புரிகிறது, அடுத்தது',
      'whats_given': 'கொடுக்கப்பட்டது என்ன?',
      'your_givens': 'உங்களுக்கு வழங்கப்பட்டவை',
      'key_words_found': 'கண்டறியப்பட்ட முக்கிய வார்த்தைகள் & கருத்துக்கள்',
      'next_whats_missing': 'அடுத்து: விடுபட்டது என்ன?',
      'well_done_all_givens': "அருமை! கொடுக்கப்பட்ட அனைத்து விவரங்களையும் சரியாகப் பொருத்திவிட்டீர்கள்! 🐝🎉",
      'drag_facts_desc': "பொருந்தக்கூடிய எண்களை வெற்று பெட்டிகளுக்குள் இழுக்கவும்!",
      'correct_drag': "சிறப்பு! நீங்கள் அதை சரியாக பொருத்தினீர்கள்! 🌟",
      'incorrect_drag': "ஹ்ம்ம், அந்த எண் இந்த விபரத்திற்கு பொருந்தவில்லை. மீண்டும் முயற்சிக்கவும்!",

      // UnderstandMissingScreen
      'step_4_5': 'படி 4 / 6',
      'understand_missing': 'விடுபட்டதை புரிந்து கொள்ளுங்கள்',
      'understand_missing_desc': 'இறுதிப் பதிலைப் பெறுவதற்கு முன், முதலில் நாம் என்ன இடைநிலை படி அல்லது விடுபட்ட விவரத்தைக் கண்டறிய வேண்டும்?',
      'interactive_quiz': 'ஊடாடும் வினாடி வினா',
      'select_missing': 'சரியான விடுபட்ட அறிக்கையைத் தேர்ந்தெடுக்கவும்:',
      'check_answer': 'பதிலைச் சரிபார்க்கவும்',
      'correct_quiz': 'சரி! அருமையான வேலை.',
      'incorrect_quiz': 'சரியில்லை! மீண்டும் முயற்சிக்கவும்.',
      'next_step': 'அடுத்த படி',
      'whats_missing': 'விடுபட்டது என்ன?',
      'whats_missing_desc': 'நாம் இன்னும் அறியாத ஆனால் வழியில் கண்டுபிடிக்க வேண்டிய எண் என்ன?',
      'single_step_desc': 'இந்த கணக்கை ஒரே படியில் தீர்க்க முடியும்! நமக்கு எந்த இடைநிலை எண்களும் தேவையில்லை.',
      'fast_solve_desc': 'அருமை! எளிய கணக்குகள் விரைவாக தீர்க்கப்படும். நாம் தேடுவதைக் கண்டறிய அடுத்து என்பதைத் தட்டவும்!',
      'hint_lock_title': 'நீங்கள் ஒரு முறை முயற்சித்த பிறகு குறிப்புகள் திறக்கப்படும்',
      'hint_lock_desc': 'முயற்சி செய்து பாருங்கள் — சிக்வூ பீ பார்த்துக் கொண்டிருக்கிறார்.',
      'correct_answer_label': 'சரியான பதில்!',
      'cikgu_bee_hint_label': 'சிக்வூ பீயின் குறிப்பு',
      'correct_quiz_desc': 'அருமையான வேலை! மறைக்கப்பட்ட படியை நீங்கள் சரியாகக் கண்டுபிடித்துள்ளீர்கள். இப்போது இறுதி கேள்வி என்னவென்று பார்ப்போம்.',
      'incorrect_quiz_desc': 'சரியில்லை. நாம் கழிப்பதற்கு முன் முதலில் எதைக் கணக்கிட வேண்டும் என்று சிந்தியுங்கள். ஆரம்பத்தில் இருந்த மொத்தப் பொருட்களைக் கண்டறிய வேண்டும்!',
      'try_again': 'மீண்டும் முயற்சி செய்',
      'next_what_to_find': 'அடுத்து: என்ன கண்டுபிடிக்க வேண்டும்?',
      'continue_btn': 'தொடரவும்',
      'missing_opt_groups': 'குறிப்பிடப்பட்ட குழுக்கள் அல்லது நண்பர்களின் எண்ணிக்கை',
      'missing_opt_final': 'பிரச்சினையின் இறுதி மொத்த முடிவு',

      // UnderstandFindingScreen
      'step_5_5': 'படி 5 / 6',
      'understand_finding': 'கண்டறிதலை புரிந்து கொள்ளுங்கள்',
      'understand_finding_desc': 'இப்போது, ​​இறுதி இலமை என்ன? கேள்வி இறுதியில் நம்மை என்ன கண்டுபிடிக்கச் சொல்கிறது?',
      'lets_solve': 'இதை தீர்ப்போம்!',
      'whats_finding': 'நாம் எதைக் கண்டுபிடிக்கிறோம்?',
      'primary_target_goal': 'இந்த கணிதக் கணக்கிற்கான நமது முதன்மை இலக்கு:',
      'target_goal_tag': 'இலக்கு',
      'word_bank_tag': 'வார்த்தை வங்கி',
      'mascot_solved_next': 'அருமை! இப்போது அதை எப்படி\nதீர்ப்பது என்று பார்ப்போம்.',
      'show_me_method': 'முறையை எனக்குக் காட்டுங்கள்',
      'select_correct_finding': 'கீழே உள்ள சரியான இலக்கு கூற்றைத் தேர்ந்தெடுக்கவும்:',
      'correct_finding': 'அப்படியே! எங்களது கணித இலக்கை நீங்கள் வெற்றிகரமாகக் கண்டறிந்துவிட்டீர்கள்! 🐝✨',
      'incorrect_finding': 'அப்படியே இல்லை! அது ஒரு கவனச்சிதறல். கணக்கின் கடைசி கேள்வி வாக்கியத்தை மீண்டும் பார்க்கவும்!',
      'finding_hint': 'சிந்தியுங்கள்: கேள்வி வாக்கியம் உங்களை எதைக் கணக்கிடச் சொல்கிறது?',
      'finding_celebration': 'பிரமாதம்! நீங்கள் இப்போது கணித குறியீட்டு மாஸ்டர்! 🏆🐝',
      'step_6_6': 'படி 6 / 6',
      'draw_diagram': 'படம் வரைதல் (மாதிரி)',
      'draw_diagram_desc': 'பட்டிப் பிரிவுகளை நிறைவு செய்ய எண்களை இழுத்து இறுதி அடைப்புக்குறி மதிப்பதை தீர்க்கவும்!',
      'diagram_celebration': 'அற்புதம்! நீங்கள் பட்டி மாதிரியை நிறைவு செய்து கணக்கீட்டை வெற்றிகரமாகத் தீர்த்துவிட்டீர்கள்! 🐝📊',
      'pool_numbers': 'எண் குளம்',
      'bracket_value_input': "'?' அடைப்புக்குறியின் மதிப்பு என்ன?",

      // SolveMethodScreen
      'solve_workflow': 'பணிப்பாய்வு தீர்க்கவும்',
      'solve_workflow_desc': 'கணக்கை படிப்படியாக தீர்க்க கணித தொகுதிகளை சரியான தர்க்க வரிசையில் ஒழுங்கமைக்கவும்!',
      'check_sequence': 'வரிசையைச் சரிபார்க்கவும்',
      'reset': 'மீட்டமைக்கவும்',
      'correct_seq': 'சரியான வரிசை! அழகாக முடிந்தது 🎉',
      'solved_desc': 'சிக்வூ பீ உங்களுக்காக கணக்கிட்ட படிப்படியான பணிப்பாய்வு தீர்வை பாருங்கள்!',
      'step': 'படி',
      'expression': 'கோவை',
      'result': 'விடை',
      'keep_learning': 'தொடர்ந்து கற்றுக்கொள்ளுங்கள்!',
      'incorrect_seq': 'தவறான வரிசை. கீழே உள்ள குறிப்புகளைச் சரிபார்க்கவும் அல்லது மீண்டும் முயற்சிக்க மீட்டமைக்கவும்!',
      'solve_sequence_game': 'வரிசையைத் தீர்க்கும் விளையாட்டு',
      'arrange_solving_blocks': 'தீர்வுத் தொகுதிகளை ஒழுங்கமைக்கவும்',
      'solve_sequence_desc': 'வலதுபுறத்தில் உள்ள இழுவை கைப்பிடிகளைப் பயன்படுத்தி படிகளை மேலும் கீழும் இழுக்கவும், இதனால் அவை சரியான வரிசையில் பாயும்!',
      'correct_seq_feedback': 'அருமை! நீங்கள் ஒவ்வொரு படியையும் சரியான வரிசையில் அமைத்துள்ளீர்கள்!',
      'incorrect_seq_feedback': 'மிகவும் நெருங்கிவிட்டீர்கள்! சில படிகள் வரிசை இல்லாமல் உள்ளன. அவற்றை மீண்டும் ஒழுங்கமைக்க முயற்சிக்கவும்!',
      'woohoo': 'வூஹூ!',
      'solved_entire_puzzle': 'நீங்கள் முழு புதிரையும் தீர்த்துவிட்டீர்கள்!',
      'final_math_answer_label': 'இறுதி கணித விடை',
      'correct_label': 'சரி!',
      // Math solver dynamic fields translations
                                                      'add': 'கூட்டல்',
      'subtract': 'கழித்தல்',
      'multiply': 'பெருக்கல்',
      'divide': 'வகுத்தல்',
      'you_got_it': 'சாதித்துவிட்டீர்கள்!',
      'next_question': 'அடுத்த கேள்வி',
      'submit_answer': 'பதிலைச் சமர்ப்பிக்கவும்',
      'stars': 'நட்சத்திரங்கள்',
      'xp': 'XP',
      'streak': 'தொடர் சாதனை',
      'operators': 'இயக்கிகள்',
      'numbers': 'எண்கள்',
      'drag_op_number': 'இயக்கியை இழுக்கவும், பின்னர் எண்ணை இழுக்கவும்',
      'left': 'மீதமுள்ளது',
      'back_to_home': 'முகப்புப் பக்கத்திற்குத் திரும்பு',
      'replay_method': 'மீண்டும் விளையாடு',
      'use_bar_pro': 'நீங்கள் பார் முறையை ஒரு நிபுணரைப் போல பயன்படுத்தினீர்கள்.',
      'question_completed': 'கேள்வி வெற்றிகரமாக முடிக்கப்பட்டது',
      'recall_question': 'கேள்வியை நினைவு கூருங்கள்',
      'drop_success': 'அருமை! எண் {value} கச்சிதமாக பொருத்தப்பட்டது! 🐝🎯',
      'drop_fail': 'அடடா! அந்த எண் இங்கு பொருந்தாது. மீண்டும் முயற்சிக்கவும்! 🐝💡',
      'equation_success': 'ஆஹா! சிறந்த வேலை! நீங்கள் சமன்பாட்டை கச்சிதமாக உருவாக்கினீர்கள்! 🐝🎉',
      'equation_fail': 'கிட்டத்தட்ட நெருங்கிவிட்டது! இயக்கி மற்றும் முடிவைச் சரிபார்த்து, மீண்டும் முயற்சிக்கவும்! 🐝💡',
      'formula_incorrect': 'கிட்டத்தட்ட நெருங்கிவிட்டது! அந்த கணக்கீட்டு சூத்திரம் சரியல்ல. உங்கள் இயக்கி மற்றும் கணித முடிவைச் சரிபார்த்து, மீண்டும் முயற்சிக்கவும்!',
    },
  };

  static Map<String, Map<String, String>> _dynamicTranslations = {};

  static void registerDynamicTranslations(Map<String, Map<String, String>> translations) {
    _dynamicTranslations = translations;
  }

  // Helper static translation getter
  static String translate(String key, [String? targetLang]) {
    final lang = targetLang ?? currentLanguage.value;
    return _translations[lang]?[key] ?? _translations['en']?[key] ?? key;
  }

  // Translates dynamic math statement texts by matching templates on the fly
  static String translateDynamicAnalysis(String text, [String? targetLang]) {
    final lang = targetLang ?? currentLanguage.value;
    final cleanText = text.trim();

    // Check if we have registered dynamic translations for this exact text in this language (with trim / case-insensitive fallbacks)
    if (_dynamicTranslations.containsKey(lang)) {
      final langMap = _dynamicTranslations[lang]!;
      if (langMap.containsKey(cleanText)) {
        return langMap[cleanText]!;
      }
      for (final key in langMap.keys) {
        if (key.trim().toLowerCase() == cleanText.toLowerCase()) {
          return langMap[key]!;
        }
      }
    }

    // 1. Direct dictionary match first
    final direct = translate(text, targetLang);
    if (direct != text) return direct;

    // 2. Otherwise, check for dynamic template matches
    String resultText = text;

    if (lang == 'ms') {
      resultText = resultText
          .replaceAll('groups/containers', 'kumpulan/bekas')
          .replaceAll('in each group', 'dalam setiap kumpulan')
          .replaceAll('removed/given away', 'dikeluarkan/diberikan')
          .replaceAll('Total ', 'Jumlah ')
          .replaceAll(' in all groups', ' dalam semua kumpulan')
          .replaceAll('Final amount of ', 'Jumlah akhir ')
          .replaceAll(' left', ' yang tinggal')
          .replaceAll('First value: ', 'Nilai pertama: ')
          .replaceAll('Second value: ', 'Nilai kedua: ')
          .replaceAll('The difference between values', 'Perbezaan antara nilai')
          .replaceAll('The total sum', 'Jumlah keseluruhan')
          .replaceAll('Subtract the second number from the first.', 'Tolak nombor kedua daripada yang pertama.')
          .replaceAll('Add the two numbers together.', 'Tambah kedua-dua nombor bersama-sama.');
    } else if (lang == 'zh') {
      resultText = resultText
          .replaceAll('groups/containers', '组/容器')
          .replaceAll('in each group', '每组中')
          .replaceAll('removed/given away', '移去/送出')
          .replaceAll('Total ', '所有组中的')
          .replaceAll(' in all groups', '总数')
          .replaceAll('Final amount of ', '最终剩下的')
          .replaceAll(' left', '数量')
          .replaceAll('First value: ', '第一个值：')
          .replaceAll('Second value: ', '第二个值：')
          .replaceAll('The difference between values', '两个值之间的差')
          .replaceAll('The total sum', '总和')
          .replaceAll('Subtract the second number from the first.', '从第一个数中减去第二个数。')
          .replaceAll('Add the two numbers together.', '将两个数相加。');
    } else if (lang == 'ta') {
      resultText = resultText
          .replaceAll('groups/containers', 'குழுக்கள்/கொள்கலன்கள்')
          .replaceAll('in each group', 'ஒவ்வொரு குழுவிலும்')
          .replaceAll('removed/given away', 'அகற்றப்பட்டது/கொடுக்கப்பட்டது')
          .replaceAll('Total ', 'மொத்த ')
          .replaceAll(' in all groups', ' அனைத்து குழுக்களிலும்')
          .replaceAll('Final amount of ', 'மீதமுள்ள இறுதி அளவு ')
          .replaceAll(' left', '')
          .replaceAll('First value: ', 'முதல் மதிப்பு: ')
          .replaceAll('Second value: ', 'இரண்டாவது மதிப்பு: ')
          .replaceAll('The difference between values', 'மதிப்புகளுக்கு இடையிலான வேறுபாடு')
          .replaceAll('The total sum', 'மொத்த தொகை')
          .replaceAll('Subtract the second number from the first.', 'முதல் எண்ணிலிருந்து இரண்டாவது எண்ணைக் கழிக்கவும்.')
          .replaceAll('Add the two numbers together.', 'இரு எண்களையும் கூட்டவும்.');
    }

    return resultText;
  }

  // Set the global language code ('en', 'ms', 'zh', 'ta')
  static void setLanguage(String langCode) {
    if (_translations.containsKey(langCode)) {
      currentLanguage.value = langCode;
    }
  }

  // Child-friendly language selection picker to be placed anywhere
  static Widget buildLanguagePicker(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: currentLanguage,
      builder: (context, langCode, _) {
        return PopupMenuButton<String>(
          initialValue: langCode,
          onSelected: (String code) {
            setLanguage(code);
          },
          itemBuilder: (BuildContext context) => [
            const PopupMenuItem<String>(
              value: 'en',
              child: Row(
                children: [
                  Text("🇬🇧 "),
                  SizedBox(width: 8),
                  Text("English"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ms',
              child: Row(
                children: [
                  Text("🇲🇾 "),
                  SizedBox(width: 8),
                  Text("Melayu"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'zh',
              child: Row(
                children: [
                  Text("🇨🇳 "),
                  SizedBox(width: 8),
                  Text("中文"),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'ta',
              child: Row(
                children: [
                  Text("🇮🇳 "),
                  SizedBox(width: 8),
                  Text("தமிழ்"),
                ],
              ),
            ),
          ],
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFB74D).withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.language, color: Color(0xFFE65100), size: 14),
                const SizedBox(width: 4),
                Text(
                  langCode == 'en'
                      ? 'EN'
                      : langCode == 'ms'
                          ? 'BM'
                          : langCode == 'zh'
                              ? '中文'
                              : 'தமிழ்',
                  style: const TextStyle(
                    color: Color(0xFFE65100),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_drop_down, color: Color(0xFFE65100), size: 14),
              ],
            ),
          ),
        );
      },
    );
  }
}
