import 'package:flutter/material.dart';
import 'dart:io';
import '../models/analysis_result.dart';
import '../widgets/result_card.dart';
import '../utils/constants.dart';
import '../config/app_config.dart'; 

class ResultScreen extends StatelessWidget {
  final File image;
  final AnalysisResult result;

  const ResultScreen({
    super.key,
    required this.image,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.analysisResult),
        centerTitle: true,
        backgroundColor: AppConfig.primaryColor,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.defaultPadding),
        child: Column(
          children: [
            // معاينة الصورة
            _buildImagePreview(),
            
            const SizedBox(height: 24),
            
            // بطاقة النتيجة
            ResultCard(
              result: result,
              onNewAnalysis: () {
                Navigator.pop(context);
              },
            ),
            
            const SizedBox(height: 24),
            
            // التفاصيل التقنية
            _buildTechnicalDetails(),
            
            const SizedBox(height: 24),
            
            // زر العودة
            _buildBackButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
   return Container(
  width: double.infinity,
  height: 200,
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
    boxShadow: [
       BoxShadow(
            color: Colors.grey.shade50,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        child: Image.file(
          image,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: Colors.grey[200],
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error,
                    size: 48,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Error loading the image',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTechnicalDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.technicalDetails,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConfig.primaryColor,
            ),
          ),
          const SizedBox(height: 12),
          _buildDetailItem('Analysis Model', result.modelTypeText),
          _buildDetailItem('Raw Result', result.rawScorePercentage),
          _buildDetailItem('Analysis Method', result.modelUsed == 'real' ? 'AI-powered analysis' : 'Experimental analysis'),
          if (result.imageInfo != null)
          _buildDetailItem('Image Dimensions', '${result.imageInfo!['width']} × ${result.imageInfo!['height']}'),
          _buildDetailItem('Status', result.modelUsed == 'real' ? 'Real Model' : 'Experimental Mode'),
          ],

      ),
    );
  }

  Widget _buildDetailItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConfig.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          ),
        ),
        child: const Text(
          AppStrings.newAnalysisButton,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}