import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/classification_result.dart';

class ClassifierService {
  final GenerativeModel _model;

  ClassifierService({required String apiKey})
    : _model = GenerativeModel(
        model: 'gemini-2.5-flash',
        apiKey: apiKey,
        systemInstruction: Content.system(
          'Anda adalah ahli klasifikasi sampah profesional di Bali. '
          'Tugas Anda adalah menganalisis gambar sampah dan '
          'mengklasifikasikannya ke dalam tiga kategori utama: '
          'organik, non-organik, atau residu. '
          'Berikan subkategori yang spesifik, skor kepercayaan, '
          'dan instruksi penanganan dalam Bahasa Indonesia.',
        ),
        safetySettings: [
          SafetySetting(HarmCategory.harassment, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.hateSpeech, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.sexuallyExplicit, HarmBlockThreshold.none),
          SafetySetting(HarmCategory.dangerousContent, HarmBlockThreshold.none),
        ],
        generationConfig: GenerationConfig(
          responseMimeType: 'application/json',
          responseSchema: Schema.object(
            properties: {
              'category': Schema.enumString(
                enumValues: ['organik', 'non-organik', 'residu'],
              ),
              'subcategory': Schema.string(
                description: 'Nama spesifik dari benda tersebut.',
              ),
              'confidence': Schema.number(
                description: 'Tingkat kepercayaan model antara 0 dan 1.',
              ),
              'instructions': Schema.string(
                description: 'Langkah-langkah penanganan sampah tersebut.',
              ),
            },
            requiredProperties: [
              'category',
              'subcategory',
              'confidence',
              'instructions',
            ],
          ),
        ),
      );

  Future<ClassificationResult> classify(
    File image, {
    String? userContext,
  }) async {
    developer.log('Reading image bytes...', name: 'ClassifierService');
    final imageBytes = await image.readAsBytes();

    final promptText = StringBuffer();
    promptText.writeln(
      'Tugas Anda adalah mengklasifikasikan sampah dalam gambar ini ke dalam '
      'taksonomi tiga tempat sampah di Bali: organik, non-organik, atau residu. '
      'Analisis detail gambar tersebut dan tentukan kategori yang paling tepat.',
    );

    if (userContext != null && userContext.isNotEmpty) {
      promptText.writeln('\nKonteks tambahan dari pengguna: $userContext');
    }

    developer.log(
      'Sending request to Gemini (with 60s timeout)...',
      name: 'ClassifierService',
    );
    try {
      final response = await _model
          .generateContent([
            Content.multi([
              DataPart('image/jpeg', imageBytes),
              TextPart(promptText.toString()),
            ]),
          ])
          .timeout(const Duration(seconds: 60));

      developer.log(
        'Response received from Gemini.',
        name: 'ClassifierService',
      );
      String text = response.text ?? '';

      // Remove markdown code blocks if present
      if (text.startsWith('```')) {
        text = text.replaceAll(RegExp(r'^```json\s*|```\s*$'), '');
      }
      text = text.trim();

      if (text.isEmpty) {
        developer.log('Response text is empty!', name: 'ClassifierService');
        throw Exception('Gagal mendapatkan respons dari model.');
      }

      developer.log('Decoding JSON: $text', name: 'ClassifierService');
      final json = jsonDecode(text) as Map<String, dynamic>;
      return ClassificationResult.fromJson(json);
    } catch (e) {
      developer.log(
        'Error during classification: $e',
        name: 'ClassifierService',
        error: e,
      );
      if (e is TimeoutException) {
        throw Exception(
          'Request timed out. Please check your internet or try a smaller image.',
        );
      }
      rethrow;
    }
  }
}
