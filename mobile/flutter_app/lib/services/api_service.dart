import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/analysis_result.dart';
import '../config/app_config.dart';
import '../utils/constants.dart';

class ApiService {
  static String _currentBaseUrl = AppConfig.serverUrls.first;
  
  static String get currentBaseUrl => _currentBaseUrl;

  static Future<AnalysisResult> analyzeImage(File imageFile) async {
    for (final baseUrl in AppConfig.serverUrls) {
      try {
        _currentBaseUrl = baseUrl;
        print('🔄 Attempting to connect to server: $baseUrl${ApiEndpoints.analyze}');
        
        var request = http.MultipartRequest(
          'POST', 
          Uri.parse('$baseUrl${ApiEndpoints.analyze}')
        );
        
        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            imageFile.path,
          ),
        );

        var response = await request.send();
        var responseData = await response.stream.bytesToString();
        
        print('📡 Server response: ${response.statusCode}');
        
        var jsonResponse = json.decode(responseData);

        if (response.statusCode == 200) {
          print('✅ Analysis successful');
          return AnalysisResult.fromJson(jsonResponse);
        } else {
          print('❌ Analysis failed: ${jsonResponse['error']}');
          return AnalysisResult.error(jsonResponse['error'] ?? 'Failed to analyze the image');
        }
      } catch (e) {
        print('💥 Error connecting to $baseUrl: $e');
        continue;
      }
    }
    
    return AnalysisResult.error(AppStrings.connectionError);
  }

  static Future<bool> checkServerHealth() async {
    for (final baseUrl in AppConfig.serverUrls) {
      try {
        final response = await http.get(
          Uri.parse('$baseUrl${ApiEndpoints.health}'),
          headers: {'Connection': 'close'},
        ).timeout(const Duration(seconds: 5));
        
        if (response.statusCode == 200) {
          _currentBaseUrl = baseUrl;
          return true;
        }
      } catch (e) {
        print('❌ Failed to connect to $baseUrl: $e');
        continue;
      }
    }
    return false;
  }

  static Future<Map<String, dynamic>?> getModelStatus() async {
    try {
      final response = await http.get(
        Uri.parse('$_currentBaseUrl${ApiEndpoints.modelStatus}'),
      ).timeout(const Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      print('❌ Failed to get model status: $e');
    }
    return null;
  }
}
