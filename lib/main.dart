import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import 'features/trash_classifier/presentation/home_controller.dart';
import 'features/trash_classifier/presentation/home_state.dart';
import 'features/trash_classifier/presentation/camera_screen.dart';
import 'providers/classification_controller.dart';
import 'models/classification_result.dart';
import 'widgets/result_card.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bali Trash Classifier',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.teal,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeControllerProvider);
    final controller = ref.read(homeControllerProvider.notifier);

    // Listen to classification results
    ref.listen<AsyncValue<ClassificationResult?>>(
      classificationControllerProvider,
      (previous, next) {
        next.when(
          data: (result) {
            if (result != null) {
              _showResultDialog(context, result);
            }
          },
          error: (error, stack) {
            _showErrorDialog(context, error);
          },
          loading: () => null,
        );
      },
    );

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          'Bali Trash Classifier',
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _buildHeader(context),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildImagePicker(context, state, controller),
                  const Gap(24),
                  _buildContextInput(context, state, controller),
                  const Gap(32),
                  _buildClassifyButton(context, state, controller),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Text(
            'Sort your waste the Bali way',
            style: GoogleFonts.outfit(
              fontSize: 18,
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          ),
          const Gap(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBadge('Organik', Colors.green),
              const Gap(8),
              _buildBadge('Non-Organik', Colors.orange),
              const Gap(8),
              _buildBadge('Residu', Colors.red),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: GoogleFonts.outfit(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildImagePicker(
    BuildContext context,
    HomeState state,
    HomeController controller,
  ) {
    return GestureDetector(
      onTap: () => _showImageSourceSheet(context, controller),
      child: Container(
        height: 250,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(24),
        ),
        clipBehavior: Clip.antiAlias,
        child: state.image != null
            ? (kIsWeb
                ? Image.network(state.image!.path, fit: BoxFit.cover)
                : Image.file(File(state.image!.path), fit: BoxFit.cover))
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 64,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const Gap(12),
                  Text(
                    'Pick a photo of the waste',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showImageSourceSheet(BuildContext context, HomeController controller) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Image Source',
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Gap(16),
              ListTile(
                leading: const Icon(Icons.camera_alt_rounded),
                title: Text('Take Photo', style: GoogleFonts.outfit()),
                onTap: () async {
                  Navigator.pop(context);
                  if (!kIsWeb &&
                      (Platform.isWindows ||
                          Platform.isMacOS ||
                          Platform.isLinux)) {
                    final XFile? image = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const CameraScreen(),
                      ),
                    );
                    controller.setImage(image);
                  } else {
                    controller.captureImage();
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_rounded),
                title: Text('Choose from Gallery', style: GoogleFonts.outfit()),
                onTap: () {
                  Navigator.pop(context);
                  controller.pickImage();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContextInput(
    BuildContext context,
    HomeState state,
    HomeController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Additional Context (Optional)',
          style: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const Gap(8),
        TextField(
          onChanged: controller.updateContext,
          decoration: InputDecoration(
            hintText: 'e.g., this is from a food delivery packet...',
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
          maxLines: 2,
        ),
      ],
    );
  }

  Widget _buildClassifyButton(
    BuildContext context,
    HomeState state,
    HomeController controller,
  ) {
    return ElevatedButton(
      onPressed: state.image != null && !state.isLoading
          ? controller.classify
          : null,
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: state.isLoading
          ? const CircularProgressIndicator()
          : Text(
              'Klasifikasi',
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
  }
}

// --- Private Helpers ---

void _showResultDialog(BuildContext context, ClassificationResult result) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        'Classification Result',
        style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
      ),
      content: ResultCard(result: result),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

void _showErrorDialog(BuildContext context, Object error) {
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Error'),
      content: Text(_humanizeError(error)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

String _humanizeError(Object error) {
  final message = error.toString().toLowerCase();
  if (message.contains('api_key')) {
    return 'API key is missing or invalid. Check your .env file.';
  }
  if (message.contains('network')) {
    return 'Network error. Please check your internet connection.';
  }
  if (message.contains('unimplemented')) {
    return 'Feature not implemented yet.';
  }
  return 'Something went wrong: $error';
}
