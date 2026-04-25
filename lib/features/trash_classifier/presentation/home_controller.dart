import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../providers/classification_controller.dart';
import 'home_state.dart';

part 'home_controller.g.dart';

@riverpod
class HomeController extends _$HomeController {
  @override
  HomeState build() {
    return HomeState();
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (image != null) {
      state = state.copyWith(image: image);
    }
  }

  Future<void> captureImage() async {
    final picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 80,
    );
    if (image != null) {
      state = state.copyWith(image: image);
    }
  }

  void setImage(XFile? image) {
    if (image != null) {
      state = state.copyWith(image: image);
    }
  }

  void updateContext(String value) {
    state = state.copyWith(contextText: value);
  }

  Future<void> classify() async {
    if (state.image == null) return;

    state = state.copyWith(isLoading: true);

    try {
      final imageBytes = await state.image!.readAsBytes();
      await ref
          .read(classificationControllerProvider.notifier)
          .classify(
            image: imageBytes,
            text: state.contextText,
          );
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }
}
