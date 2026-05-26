import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/solve_question_response.dart';
import '../models/translation_model.dart';
import '../models/question_analysis_model.dart';
import '../models/math_workflow_model.dart';
import 'file_picker_service.dart';

class ApiService {
  static String baseUrl = _determineBaseUrl();

  static void setBaseUrl(String newUrl) {
    if (!newUrl.startsWith("http://") && !newUrl.startsWith("https://")) {
      baseUrl = "http://$newUrl";
    } else {
      baseUrl = newUrl;
    }
  }

  static String _determineBaseUrl() {
    if (kIsWeb) {
      return 'http://localhost:5000';
    }
    try {
      if (Platform.isAndroid) {
        return 'http://192.168.1.104:5000'; // Connected to laptop WiFi
      }
    } catch (_) {}
    return 'http://localhost:5000';
  }

  /// OCR Endpoint: Accept image/file upload and extract the question text
  static Future<String> readQuestion(SelectedFile file) async {
    try {
      final uri = Uri.parse('$baseUrl/api/read-question');
      final request = http.MultipartRequest('POST', uri);
      
      request.files.add(http.MultipartFile.fromBytes(
        'file',
        file.bytes,
        filename: file.name,
      ));
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['ocr_text'] ?? '';
      } else {
        throw Exception("Server responded with code ${response.statusCode}: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error in readQuestion: $e");
      rethrow;
    }
  }

  /// Translate Endpoint: Translate question into English, Malay, Chinese, and Tamil
  static Future<TranslationModel> translate(String questionText) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/translate'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'question': questionText}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return TranslationModel.fromJson(data);
      } else {
        throw Exception("Translation failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error in translate: $e");
      rethrow;
    }
  }

  /// Analyze Question Endpoint: Analyze given, missing, and finding facts
  static Future<QuestionAnalysisModel> analyzeQuestion(String questionText) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/analyze-question'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'question': questionText}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return QuestionAnalysisModel.fromJson(data);
      } else {
        throw Exception("Analysis failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error in analyzeQuestion: $e");
      rethrow;
    }
  }

  /// Generate Math Workflow Endpoint: Generate steps and final answer
  static Future<MathWorkflowModel> generateWorkflow(String questionText) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/api/generate-workflow'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'question': questionText}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return MathWorkflowModel.fromJson(data);
      } else {
        throw Exception("Workflow generation failed: ${response.body}");
      }
    } catch (e) {
      debugPrint("Error in generateWorkflow: $e");
      rethrow;
    }
  }

  /// Combined Endpoint: Solves everything (OCR text, translations, analysis, workflow) in one go
  static Future<SolveQuestionResponse> solveQuestion({String? question, SelectedFile? file}) async {
    try {
      final uri = Uri.parse('$baseUrl/api/solve-question');
      
      if (file != null) {
        final request = http.MultipartRequest('POST', uri);
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          file.bytes,
          filename: file.name,
        ));
        if (question != null) {
          request.fields['question'] = question;
        }
        
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          return SolveQuestionResponse.fromJson(data);
        } else {
          throw Exception("Combined solve failed: ${response.body}");
        }
      } else {
        final response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: json.encode({'question': question}),
        );
        
        if (response.statusCode == 200) {
          final data = json.decode(response.body);
          return SolveQuestionResponse.fromJson(data);
        } else {
          throw Exception("Combined solve failed: ${response.body}");
        }
      }
    } catch (e) {
      debugPrint("Error in solveQuestion: $e");
      rethrow;
    }
  }
}
