import 'dart:developer' as developer;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../services/classifier.dart';

part 'classifier_provider.g.dart';

@riverpod
ClassifierService classifier(Ref ref) {
  final apiKey = dotenv.env['GEMINI_API_KEY']?.trim();
  if (apiKey == null || apiKey.isEmpty) {
    developer.log('API Key is missing!', name: 'classifierProvider');
    throw Exception('GEMINI_API_KEY not found in .env file');
  }
  developer.log('Classifier service initialized.', name: 'classifierProvider');
  return ClassifierService(apiKey: apiKey);
}
