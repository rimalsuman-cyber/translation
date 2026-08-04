import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/routes/app_routes.dart';
import '../../models/ocr_language.dart';
import '../../providers/home_view_model.dart';
import '../../providers/ocr_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/feature_action_button.dart';
import '../../widgets/glass_panel.dart';

class OcrScreen extends ConsumerWidget {
  const OcrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final languageState = ref.watch(homeViewModelProvider);
    final state = ref.watch(ocrViewModelProvider);
    final viewModel = ref.read(ocrViewModelProvider.notifier);

    return AppScreenScaffold(
      title: 'OCR',
      subtitle: 'Camera, gallery, crop, text extraction, and translation',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 880;
          final preview = _ImagePreview(state: state);
          final results = _OcrResults(
            state: state,
            targetLanguageName: languageState.targetLanguage.name,
          );

          return Column(
            children: [
              Expanded(
                child: isWide
                    ? Row(
                        children: [
                          Expanded(child: preview),
                          const SizedBox(width: 16),
                          Expanded(child: results),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: preview),
                          const SizedBox(height: 16),
                          Expanded(child: results),
                        ],
                      ),
              ),
              const SizedBox(height: 16),
              GlassPanel(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    DropdownButton<OcrLanguage>(
                      value: state.language,
                      underline: const SizedBox.shrink(),
                      items: OcrLanguage.values
                          .map(
                            (language) => DropdownMenuItem(
                              value: language,
                              child: Text(language.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (language) {
                        if (language != null) {
                          viewModel.selectLanguage(language);
                        }
                      },
                    ),
                    FeatureActionButton(
                      icon: Icons.camera_alt_rounded,
                      label: 'Camera',
                      onPressed: viewModel.pickCamera,
                    ),
                    FeatureActionButton(
                      icon: Icons.photo_library_rounded,
                      label: 'Gallery',
                      onPressed: viewModel.pickGallery,
                    ),
                    FeatureActionButton(
                      icon: Icons.crop_rounded,
                      label: 'Crop',
                      onPressed: viewModel.cropSelectedImage,
                    ),
                    FeatureActionButton(
                      icon: Icons.document_scanner_rounded,
                      label: 'Extract text',
                      onPressed: viewModel.extractText,
                    ),
                    FeatureActionButton(
                      icon: Icons.translate,
                      label: 'Translate',
                      onPressed: () => viewModel.translateExtractedText(
                        targetLanguageCode:
                            languageState.targetLanguage.code,
                      ),
                    ),
                    FeatureActionButton(
                      icon: Icons.open_in_new_rounded,
                      label: 'Open Translate',
                      onPressed: () {
                        viewModel.sendToTranslatePage();
                        Navigator.pushNamed(context, AppRoutes.translate);
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  const _ImagePreview({required this.state});

  final OcrViewState state;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.secondary.withOpacity(0.45)),
              ),
              child: state.image == null
                  ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.document_scanner_rounded,
                          color: AppColors.secondary,
                          size: 74,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Choose camera or gallery',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: FutureBuilder<Uint8List>(
                        future: state.image!.readAsBytes(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }
                          return Image.memory(
                            snapshot.data!,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
            ),
          ),
          if (state.isProcessing)
            const Align(
              alignment: Alignment.topRight,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
        ],
      ),
    );
  }
}

class _OcrResults extends StatelessWidget {
  const _OcrResults({
    required this.state,
    required this.targetLanguageName,
  });

  final OcrViewState state;
  final String targetLanguageName;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      child: ListView(
        children: [
          Text('Recognized text', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          if (state.errorMessage != null)
            Text(
              state.errorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentRed),
            )
          else if (state.result == null)
            Text(
              'Text blocks will appear here after extraction.',
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: AppColors.mutedText),
            )
          else ...[
            SelectableText(
              state.result!.text,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 18),
            Text(
              'Highlighted blocks',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 10),
            for (final block in state.result!.blocks) ...[
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.secondary.withOpacity(0.38),
                  ),
                ),
                child: Text(block.text),
              ),
            ],
          ],
          if (state.isTranslating) ...[
            const SizedBox(height: 18),
            const LinearProgressIndicator(),
          ],
          if (state.translation != null) ...[
            const SizedBox(height: 22),
            Text(
              'Translation to $targetLanguageName',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            SelectableText(
              state.translation!.translatedText,
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ],
        ],
      ),
    );
  }
}
