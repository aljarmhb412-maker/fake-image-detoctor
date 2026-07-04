class AppConstants {
  static const double defaultPadding = 16.0;
  static const double defaultBorderRadius = 12.0;
  static const double cardBorderRadius = 16.0;
  static const double buttonHeight = 56.0;

  static const Duration animationDuration =
      Duration(milliseconds: 300);

  static const List<String> supportedImageFormats = [
    'jpg',
    'jpeg',
    'png'
  ];

  // الحد الأقصى لحجم الصورة (10 ميغابايت)
  static const int maxImageSize = 10 * 1024 * 1024;
}

class AppStrings {
  static const String appTitle = 'Fake Image Detector';
  static const String appSubtitle =
      'An intelligent tool for detecting manipulated images using AI';

  static const String analyzeButton = 'Analyze Image';
  static const String changeImageButton = 'Change Image';
  static const String newAnalysisButton = 'New Analysis';
  static const String retryButton = 'Retry';

  static const String serverConnected = 'Server Connected';
  static const String serverDisconnected = 'Server Disconnected';

  static const String howItWorks = 'How Does It Work?';
  static const String technicalDetails = 'Technical Details';
  static const String confidenceLevel = 'Confidence Level';

  static const String analysisResult = 'Analysis Result';
  static const String analysisError = 'Analysis Error';

  static const String realImageText = 'The image is real';
  static const String fakeImageText = 'The image is fake';

  static const String analyzingText = 'Analyzing...';

  static const String connectionError =
      'Failed to connect to the server';

  static const String imageSizeError =
      'Image size is too large';

  static const String imageFormatError =
      'Unsupported image format';

  static const String selectImageText =
      'Select an image to analyze';

  static const String selectFromCamera = 'Camera';
  static const String selectFromGallery = 'Gallery';
}

class ApiEndpoints {
  // مسار تحليل الصورة
  static const String analyze = '/analyze';

  // مسار التحقق من حالة الخادم
  static const String health = '/health';

  // مسار حالة النموذج
  static const String modelStatus = '/model-status';
}
