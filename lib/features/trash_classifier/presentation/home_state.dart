import 'package:image_picker/image_picker.dart';

class HomeState {
  final XFile? image;
  final String contextText;
  final bool isLoading;

  HomeState({
    this.image,
    this.contextText = '',
    this.isLoading = false,
  });

  HomeState copyWith({
    XFile? image,
    String? contextText,
    bool? isLoading,
  }) {
    return HomeState(
      image: image ?? this.image,
      contextText: contextText ?? this.contextText,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
