import 'package:flutter/material.dart';
import '../models/analysis_result.dart';
import '../utils/constants.dart';

class ResultCard extends StatelessWidget {
  final AnalysisResult result;
  final VoidCallback? onRetry;
  final VoidCallback? onNewAnalysis;

  const ResultCard({
    super.key,
    required this.result,
    this.onRetry,
    this.onNewAnalysis,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              result.resultColor.withOpacity(0.1),
              result.resultColor.withOpacity(0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(AppConstants.cardBorderRadius),
          border: Border.all(
            color: result.resultColor.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          children: [
            // الأيقونة
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: result.resultColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                result.resultIcon,
                size: 40,
                color: result.resultColor,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // النص الرئيسي
            Text(
              result.resultText,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: result.resultColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // الوصف
            Text(
              result.resultDescription,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            // مستوى الثقة (إذا لم يكن هناك خطأ)
            if (!result.hasError) _buildConfidenceWidget(),
            
            const SizedBox(height: 20),
            
            // الأزرار
            if (onRetry != null || onNewAnalysis != null)
              _buildActionButtons(),
            
            const SizedBox(height: 8),
            
            // معلومات إضافية
            if (!result.hasError) _buildAdditionalInfo(),
          ],
        ),
      ),
    );
  }

  Widget _buildConfidenceWidget() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: result.resultColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: result.resultColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.psychology,
            size: 18,
            color: result.resultColor,
          ),
          const SizedBox(width: 8),
          Text(
            '${AppStrings.confidenceLevel}: ${result.confidencePercentage}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: result.resultColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        if (onRetry != null)
          Expanded(
            child: OutlinedButton(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: result.resultColor,
                side: BorderSide(color: result.resultColor),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(AppStrings.retryButton),
            ),
          ),
        
        if (onRetry != null && onNewAnalysis != null)
          const SizedBox(width: 12),
        
        if (onNewAnalysis != null)
          Expanded(
            child: ElevatedButton(
              onPressed: onNewAnalysis,
              style: ElevatedButton.styleFrom(
                backgroundColor: result.resultColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text(AppStrings.newAnalysisButton),
            ),
          ),
      ],
    );
  }

  Widget _buildAdditionalInfo() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '${AppStrings.technicalDetails}:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Model: ${result.modelTypeText}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          Text(
            'Raw Score: ${result.rawScorePercentage}',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          if (result.imageInfo != null) ...[
            Text(
              'Dimensions: ${result.imageInfo!['width']} × ${result.imageInfo!['height']}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ],
      ),
    );
  }
}