import 'dart:developer' as developer;
import 'dart:io';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/classification_result.dart';
import 'classifier_provider.dart';

part 'classification_controller.g.dart';

@Riverpod(keepAlive: true)
class ClassificationController extends _$ClassificationController {
  @override
  FutureOr<ClassificationResult?> build() {
    return null;
  }

  Future<void> classify({required File image, String? contextText}) async {
    developer.log('Starting classification...', name: 'ClassificationController');
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final service = ref.read(classifierProvider);
      developer.log('Calling service.classify...', name: 'ClassificationController');
      final result = await service.classify(image, userContext: contextText);
      developer.log('Classification successful!', name: 'ClassificationController');
      return result;
    });
  }
}
