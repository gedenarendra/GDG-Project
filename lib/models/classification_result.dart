class ClassificationResult {
  final String category;
  final String subcategory;
  final double confidence;
  final String instructions;

  ClassificationResult({
    required this.category,
    required this.subcategory,
    required this.confidence,
    required this.instructions,
  });

  factory ClassificationResult.fromJson(Map<String, dynamic> json) {
    return ClassificationResult(
      category: json['category'] as String? ?? 'residu',
      subcategory: json['subcategory'] as String? ?? 'tidak diketahui',
      confidence: switch (json['confidence']) {
        num n => n.toDouble(),
        String s => double.tryParse(s) ?? 0.0,
        _ => 0.0,
      },
      instructions:
          json['instructions'] as String? ??
          'Silakan hubungi pihak terkait untuk penanganan lebih lanjut.',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'category': category,
      'subcategory': subcategory,
      'confidence': confidence,
      'instructions': instructions,
    };
  }
}
