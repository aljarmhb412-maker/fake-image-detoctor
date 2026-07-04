import 'package:flutter/material.dart';
class AppConfig {
  // عناوين الخادم لمحاكي أندرويد
  static const List<String> serverUrls = [
    'http://10.0.2.2:5000',       // ← هذا للمحاكي أندرويد
    'http://localhost:5000',
    'http://127.0.0.1:5000',
    'http://localhost:3000',
    'http://192.168.1.35:5000',

  ];

  // إعدادات التطبيق
 static const String appName = 'DeepFake Image Detector';
static const String appDescription = 'An intelligent tool to detect images altered using AI';

  // الألوان
  static const primaryColor = Color.fromARGB(255, 94, 105, 114);
  static const successColor = Colors.green;
  static const warningColor = Colors.orange;
  static const errorColor = Colors.red;
  
  // النصوص
 static const String realImageText = 'Real Image';
 static const String fakeImageText = 'Fake Image';
 static const String analyzingText = 'Analyzing...';
 static const String selectImageText = 'Select an image for analysis';

}