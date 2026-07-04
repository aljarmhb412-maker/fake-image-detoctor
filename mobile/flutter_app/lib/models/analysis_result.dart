import 'package:flutter/material.dart';  // ← لأيقونات Icons
import '../config/app_config.dart';            // ← لـ AppConfig
import '../utils/constants.dart';        // ← لـ AppStrings

class AnalysisResult {
  final String prediction;
  final double confidence;
  final double rawScore;
  final String modelUsed;
  final Map<String, dynamic>? imageInfo;
  final String? error;

  AnalysisResult({
    required this.prediction,
    required this.confidence,
    required this.rawScore,
    required this.modelUsed,
    this.imageInfo,
    this.error,
  });

  factory AnalysisResult.fromJson(Map<String, dynamic> json) {
    return AnalysisResult(
      prediction: json['prediction'] ?? 'unknown',
      confidence: (json['confidence'] ?? 0.0).toDouble(),
      rawScore: (json['raw_score'] ?? 0.0).toDouble(),
      modelUsed: json['model_used'] ?? 'unknown',
      imageInfo: json['image_info'],
      error: json['error'],
    );
  }

  factory AnalysisResult.error(String errorMessage) {
    return AnalysisResult(
      prediction: 'error',
      confidence: 0.0,
      rawScore: 0.0,
      modelUsed: 'none',
      error: errorMessage,
    );
  }

  bool get isReal => prediction == 'fake';
  bool get isFake => prediction == 'real';
  bool get hasError => error != null;
  
  String get confidencePercentage => '${(confidence * 100).toStringAsFixed(1)}%';
  String get rawScorePercentage => '${(rawScore * 100).toStringAsFixed(1)}%';

  String get resultText {
    if (hasError) return AppStrings.analysisError;
    return isReal ? AppStrings.realImageText : AppStrings.fakeImageText;
  }

  String get resultDescription {
    if (hasError) return error!;
    return isReal 
       ? 'The image has been analyzed and no signs of manipulation were found'
       : 'Signs indicate that the image has been altered using AI'
;
  }

  Color get resultColor {
    if (hasError) return AppConfig.errorColor;
    return isReal ? AppConfig.successColor : AppConfig.warningColor;
  }

  IconData get resultIcon {
    if (hasError) return Icons.error_outline;
    return isReal ? Icons.check_circle : Icons.warning;
  }

  String get modelTypeText {
    return modelUsed == 'real' ? 'Real Model' : 'Experimental Model';
  }
}