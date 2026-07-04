import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../services/api_service.dart';
import '../models/analysis_result.dart';
import '../widgets/image_picker_widget.dart';
import '../widgets/result_card.dart';
import '../widgets/loading_widget.dart';
import '../utils/constants.dart';
import '../config/app_config.dart'; 
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  File? _selectedImage;
  bool _isLoading = false;
  bool _serverConnected = false;
  AnalysisResult? _analysisResult;

  @override
  void initState() {
    super.initState();
    _checkServerConnection();
  }

  Future<void> _checkServerConnection() async {
    final connected = await ApiService.checkServerHealth();
    setState(() {
      _serverConnected = connected;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: source);

      if (pickedFile != null) {
        final file = File(pickedFile.path);
        
        // التحقق من حجم الصورة
        if (await file.length() > AppConstants.maxImageSize) {
          _showError(AppStrings.imageSizeError);
          return;
        }

        setState(() {
          _selectedImage = file;
          _analysisResult = null;
        });
      }
    } catch (e) {
      _showError('Error selecting the image:$e');
    }
  }

  Future<void> _analyzeImage() async {
    if (_selectedImage == null) return;

    setState(() {
      _isLoading = true;
      _analysisResult = null;
    });

    try {
      final result = await ApiService.analyzeImage(_selectedImage!);
      
      setState(() {
        _analysisResult = result;
      });

      if (!result.hasError) {
        // الانتقال لشاشة النتائج إذا كان التحليل ناجحاً
        if (!mounted) return;
        
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ResultScreen(
              image: _selectedImage!,
              result: result,
            ),
          ),
        );
      }
    } catch (e) {
      setState(() {
        _analysisResult = AnalysisResult.error('Unexpected error:$e');
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _clearImage() {
    setState(() {
      _selectedImage = null;
      _analysisResult = null;
    });
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConfig.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _retryAnalysis() {
    _analyzeImage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appTitle),
        centerTitle: true,
        backgroundColor: AppConfig.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _checkServerConnection,
            tooltip: 'Connection Check',
          ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading && _analysisResult == null,
        message: AppStrings.analyzingText,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.defaultPadding),
          child: Column(
            children: [
              // مؤشر حالة الخادم
              _buildServerStatus(),
              
              const SizedBox(height: 24),
              
              // عنوان التطبيق
              _buildAppHeader(),
              
              const SizedBox(height: 32),
              
              // عرض النتيجة إذا كانت موجودة
              if (_analysisResult != null && _analysisResult!.hasError) ...[
                ResultCard(
                  result: _analysisResult!,
                  onRetry: _retryAnalysis,
                  onNewAnalysis: _clearImage,
                ),
                const SizedBox(height: 24),
              ],
              
              // اختيار الصورة
              ImagePickerWidget(
                selectedImage: _selectedImage,
                onImagePicked: _pickImage,
                onImageCleared: _clearImage,
                isLoading: _isLoading,
              ),
              
              const SizedBox(height: 24),
              
              // زر التحليل
              if (_selectedImage != null && _analysisResult == null)
                _buildAnalyzeButton(),
              
              const SizedBox(height: 32),
              
              // معلومات عن التطبيق
              _buildInfoSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServerStatus() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _serverConnected ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
        border: Border.all(
          color: _serverConnected ? Colors.green : Colors.red,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _serverConnected ? Icons.check_circle : Icons.error,
            color: _serverConnected ? Colors.green : Colors.red,
          ),
          const SizedBox(width: 8),
          Text(
            _serverConnected ? AppStrings.serverConnected : AppStrings.serverDisconnected,
            style: TextStyle(
              color: _serverConnected ? Colors.green : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (!_serverConnected) ...[
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _checkServerConnection,
              child: const Icon(
                Icons.refresh,
                size: 16,
                color: Colors.red,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAppHeader() {
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: AppConfig.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.psychology,
            size: 40,
            color: AppConfig.primaryColor,
          ),
        ),
        const SizedBox(height: 16),
        const Text(
          AppStrings.appTitle,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppConfig.primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          AppStrings.appSubtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildAnalyzeButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isLoading ? null : _analyzeImage,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConfig.primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
          ),
        ),
        child: _isLoading
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(AppStrings.analyzingText),
                ],
              )
            : const Text(
                AppStrings.analyzeButton,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            AppStrings.howItWorks,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppConfig.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoItem(Icons.search, 'Pattern Analysis', 'The system analyzes patterns and fine details in the image'),
          _buildInfoItem(Icons.psychology, 'Advanced Neural Network', 'Uses an advanced CNN model to detect distortions and abnormal patterns'),
          _buildInfoItem(Icons.flash_on, 'Instant Results', 'The user receives the analysis result within seconds'),
          ],

      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppConfig.primaryColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}