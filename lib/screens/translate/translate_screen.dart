import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/speech_recognition_locale.dart';
import '../../models/text_to_speech_voice.dart';
import '../../providers/home_view_model.dart';
import '../../providers/speech_providers.dart';
import '../../providers/text_to_speech_providers.dart';
import '../../providers/translation_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/feature_action_button.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/language_chip.dart';

class TranslateScreen extends ConsumerWidget {
  const TranslateScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(homeViewModelProvider);
    final viewModel = ref.read(homeViewModelProvider.notifier);
    final translateState = ref.watch(translateViewModelProvider);
    final translateViewModel = ref.read(translateViewModelProvider.notifier);
    final speechState = ref.watch(speechViewModelProvider);
    final speechViewModel = ref.read(speechViewModelProvider.notifier);
    final ttsState = ref.watch(textToSpeechViewModelProvider);
    final ttsViewModel = ref.read(textToSpeechViewModelProvider.notifier);

    if (speechState.locales.isEmpty && !speechState.isLoadingLocales) {
      Future.microtask(speechViewModel.loadLocales);
    }
    if (ttsState.voices.isEmpty && !ttsState.isLoadingVoices) {
      Future.microtask(ttsViewModel.loadVoices);
    }

    ref.listen(translateViewModelProvider, (previous, next) {
      final didReceiveTranslation =
          previous?.translatedText != next.translatedText &&
              next.translatedText.trim().isNotEmpty &&
              !next.isLoading;
      if (didReceiveTranslation && ttsState.autoPlay) {
        ttsViewModel.speak(
          text: next.translatedText,
          languageCode: state.targetLanguage.code,
        );
      }
    });

    return AppScreenScaffold(
      title: 'Translate',
      subtitle: 'Free translation with optional Google Cloud support',
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 840;
          final source = _TranslationPane(
            title: 'Text to translate',
            language: state.sourceLanguage.name,
            hint: 'Paste or type text here...',
            text: translateState.inputText,
            onChanged: translateViewModel.updateInput,
            onTranslate: () => translateViewModel.translate(
              sourceLanguageCode: state.sourceLanguage.code,
              targetLanguageCode: state.targetLanguage.code,
            ),
            onClear: translateViewModel.clear,
            isLoading: translateState.isLoading,
            isListening: speechState.isListening,
            isPaused: speechState.isPaused,
            speechErrorMessage: speechState.errorMessage,
            detectedSpokenLanguageCode: speechState.detectedLanguageCode,
            selectedLocaleId: speechState.selectedLocaleId,
            speechLocales: speechState.locales,
            onSpeechLocaleChanged: speechViewModel.selectLocale,
            onMicrophone: speechState.isListening
                ? speechViewModel.pause
                : speechState.isPaused
                    ? speechViewModel.resume
                    : speechViewModel.start,
            onStopSpeech: speechViewModel.stop,
          );
          final target = _TranslationPane(
            title: 'AI translation',
            language: state.targetLanguage.name,
            hint: 'Translated text will appear here',
            text: translateState.translatedText,
            isReadOnly: true,
            isLoading: translateState.isLoading,
            errorMessage: translateState.errorMessage,
            detectedLanguageCode:
                translateState.response?.detectedLanguage?.languageCode,
            ttsErrorMessage: ttsState.errorMessage,
            ttsVoices: ttsState.voices,
            selectedVoiceId: ttsState.selectedVoiceId,
            targetLanguageCode: state.targetLanguage.code,
            speed: ttsState.speed,
            pitch: ttsState.pitch,
            volume: ttsState.volume,
            autoPlay: ttsState.autoPlay,
            isSpeaking: ttsState.isSpeaking,
            isOfflineVoiceAvailable: ttsState.isOfflineVoiceAvailable,
            onVoiceChanged: ttsViewModel.selectVoice,
            onSpeedChanged: ttsViewModel.updateSpeed,
            onPitchChanged: ttsViewModel.updatePitch,
            onVolumeChanged: ttsViewModel.updateVolume,
            onAutoPlayChanged: ttsViewModel.toggleAutoPlay,
            onSpeak: () => ttsViewModel.speak(
              text: translateState.translatedText,
              languageCode: state.targetLanguage.code,
            ),
            onReplay: ttsViewModel.replay,
            onStopTts: ttsViewModel.stop,
            onFavorite: () => translateViewModel.saveCurrentAsFavorite(
              targetLanguageCode: state.targetLanguage.code,
            ),
          );
          final swap = IconButton.filled(
            tooltip: 'Swap Languages',
            onPressed: viewModel.swapLanguages,
            icon: const Icon(Icons.swap_horiz_rounded),
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(child: source),
                const SizedBox(width: 18),
                swap,
                const SizedBox(width: 18),
                Expanded(child: target),
              ],
            );
          }

          return Column(
            children: [
              Expanded(child: source),
              const SizedBox(height: 14),
              swap,
              const SizedBox(height: 14),
              Expanded(child: target),
            ],
          );
        },
      ),
    );
  }
}

class _TranslationPane extends StatefulWidget {
  const _TranslationPane({
    required this.title,
    required this.language,
    required this.hint,
    this.text = '',
    this.onChanged,
    this.onTranslate,
    this.onClear,
    this.isReadOnly = false,
    this.isLoading = false,
    this.errorMessage,
    this.detectedLanguageCode,
    this.isListening = false,
    this.isPaused = false,
    this.speechErrorMessage,
    this.detectedSpokenLanguageCode,
    this.selectedLocaleId,
    this.speechLocales = const [],
    this.onSpeechLocaleChanged,
    this.onMicrophone,
    this.onStopSpeech,
    this.ttsErrorMessage,
    this.ttsVoices = const [],
    this.selectedVoiceId,
    this.targetLanguageCode,
    this.speed = 0.5,
    this.pitch = 1,
    this.volume = 1,
    this.autoPlay = false,
    this.isSpeaking = false,
    this.isOfflineVoiceAvailable = false,
    this.onVoiceChanged,
    this.onSpeedChanged,
    this.onPitchChanged,
    this.onVolumeChanged,
    this.onAutoPlayChanged,
    this.onSpeak,
    this.onReplay,
    this.onStopTts,
    this.onFavorite,
  });

  final String title;
  final String language;
  final String hint;
  final String text;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTranslate;
  final VoidCallback? onClear;
  final bool isReadOnly;
  final bool isLoading;
  final String? errorMessage;
  final String? detectedLanguageCode;
  final bool isListening;
  final bool isPaused;
  final String? speechErrorMessage;
  final String? detectedSpokenLanguageCode;
  final String? selectedLocaleId;
  final List<SpeechRecognitionLocale> speechLocales;
  final ValueChanged<String?>? onSpeechLocaleChanged;
  final VoidCallback? onMicrophone;
  final VoidCallback? onStopSpeech;
  final String? ttsErrorMessage;
  final List<TextToSpeechVoice> ttsVoices;
  final String? selectedVoiceId;
  final String? targetLanguageCode;
  final double speed;
  final double pitch;
  final double volume;
  final bool autoPlay;
  final bool isSpeaking;
  final bool isOfflineVoiceAvailable;
  final ValueChanged<String?>? onVoiceChanged;
  final ValueChanged<double>? onSpeedChanged;
  final ValueChanged<double>? onPitchChanged;
  final ValueChanged<double>? onVolumeChanged;
  final ValueChanged<bool>? onAutoPlayChanged;
  final VoidCallback? onSpeak;
  final VoidCallback? onReplay;
  final VoidCallback? onStopTts;
  final VoidCallback? onFavorite;

  @override
  State<_TranslationPane> createState() => _TranslationPaneState();
}

class _TranslationPaneState extends State<_TranslationPane> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.text);
  }

  @override
  void didUpdateWidget(covariant _TranslationPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.text,
        selection: TextSelection.collapsed(offset: widget.text.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final compatibleVoices = widget.ttsVoices
        .where(
          (voice) =>
              widget.targetLanguageCode == null ||
              voice.locale
                  .toLowerCase()
                  .startsWith(widget.targetLanguageCode!.toLowerCase()),
        )
        .toList(growable: false);
    final selectedVoiceId =
        compatibleVoices.any((voice) => voice.id == widget.selectedVoiceId)
            ? widget.selectedVoiceId
            : null;

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              LanguageChip(label: widget.language),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Stack(
              children: [
                TextField(
                  controller: _controller,
                  readOnly: widget.isReadOnly,
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  onChanged: widget.onChanged,
                  style: Theme.of(context).textTheme.headlineSmall,
                  decoration: InputDecoration(
                    hintText: widget.hint,
                    border: InputBorder.none,
                  ),
                ),
                if (widget.isLoading)
                  const Align(
                    alignment: Alignment.topRight,
                    child: SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    ),
                  ),
              ],
            ),
          ),
          if (widget.errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              widget.errorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentRed),
            ),
          ],
          if (widget.detectedLanguageCode != null) ...[
            const SizedBox(height: 10),
            Text(
              'Detected source: ${widget.detectedLanguageCode}',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentGreen),
            ),
          ],
          if (widget.speechErrorMessage != null && !widget.isReadOnly) ...[
            const SizedBox(height: 10),
            Text(
              widget.speechErrorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentRed),
            ),
          ],
          if (widget.ttsErrorMessage != null && widget.isReadOnly) ...[
            const SizedBox(height: 10),
            Text(
              widget.ttsErrorMessage!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentRed),
            ),
          ],
          if (widget.isReadOnly && widget.isOfflineVoiceAvailable) ...[
            const SizedBox(height: 10),
            Text(
              'Offline voice available',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentGreen),
            ),
          ],
          const SizedBox(height: 18),
          if (!widget.isReadOnly) ...[
            DropdownButtonFormField<String>(
              value: widget.selectedLocaleId,
              hint: const Text('Auto detect spoken language'),
              decoration: const InputDecoration(border: InputBorder.none),
              items: widget.speechLocales
                  .map(
                    (locale) => DropdownMenuItem<String>(
                      value: locale.id,
                      child: Text(locale.name),
                    ),
                  )
                  .toList(growable: false),
              onChanged: widget.onSpeechLocaleChanged,
            ),
            if (widget.detectedSpokenLanguageCode != null) ...[
              const SizedBox(height: 6),
              Text(
                'Detected speech: ${widget.detectedSpokenLanguageCode}',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: AppColors.accentGreen),
              ),
            ],
            const SizedBox(height: 12),
          ],
          if (widget.isReadOnly) ...[
            DropdownButtonFormField<String>(
              value: selectedVoiceId,
              hint: const Text('Natural system voice'),
              decoration: const InputDecoration(border: InputBorder.none),
              items: compatibleVoices
                  .map(
                    (voice) => DropdownMenuItem<String>(
                      value: voice.id,
                      child: Text(_voiceLabel(voice)),
                    ),
                  )
                  .toList(growable: false),
              onChanged: widget.onVoiceChanged,
            ),
            _ControlSlider(
              label: 'Speed',
              value: widget.speed,
              min: 0.1,
              max: 1,
              onChanged: widget.onSpeedChanged,
            ),
            _ControlSlider(
              label: 'Pitch',
              value: widget.pitch,
              min: 0.5,
              max: 2,
              onChanged: widget.onPitchChanged,
            ),
            _ControlSlider(
              label: 'Volume',
              value: widget.volume,
              min: 0,
              max: 1,
              onChanged: widget.onVolumeChanged,
            ),
            SwitchListTile(
              value: widget.autoPlay,
              onChanged: widget.onAutoPlayChanged,
              contentPadding: EdgeInsets.zero,
              title: const Text('Auto play translation'),
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FeatureActionButton(
                icon: Icons.translate,
                label: 'Translate',
                onPressed:
                    widget.isReadOnly || widget.isLoading ? null : widget.onTranslate,
              ),
              const FeatureActionButton(icon: Icons.content_copy, label: 'Copy'),
              const FeatureActionButton(icon: Icons.content_paste, label: 'Paste'),
              FeatureActionButton(
                icon: Icons.clear_rounded,
                label: 'Clear',
                onPressed: widget.isReadOnly ? null : widget.onClear,
              ),
              FeatureActionButton(
                icon: Icons.volume_up_rounded,
                label: 'Speak',
                onPressed: widget.isReadOnly ? widget.onSpeak : null,
              ),
              if (widget.isReadOnly)
                FeatureActionButton(
                  icon: Icons.replay_rounded,
                  label: 'Replay',
                  onPressed: widget.onReplay,
                ),
              if (widget.isReadOnly)
                FeatureActionButton(
                  icon: Icons.stop_rounded,
                  label: 'Stop',
                  onPressed: widget.onStopTts,
                  isEnabled: widget.isSpeaking,
                ),
              if (!widget.isReadOnly)
                _MicrophoneActionButton(
                  isListening: widget.isListening,
                  isPaused: widget.isPaused,
                  onPressed: widget.onMicrophone,
                ),
              if (!widget.isReadOnly)
                FeatureActionButton(
                  icon: Icons.stop_rounded,
                  label: 'Stop',
                  onPressed: widget.isListening || widget.isPaused
                      ? widget.onStopSpeech
                      : null,
                  isEnabled: widget.isListening || widget.isPaused,
                )
              else
                const FeatureActionButton(
                  icon: Icons.mic_rounded,
                  label: 'Microphone',
                ),
              FeatureActionButton(
                icon: Icons.favorite_rounded,
                label: 'Favorite',
                onPressed: widget.isReadOnly ? widget.onFavorite : null,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String _voiceLabel(TextToSpeechVoice voice) {
  final gender = voice.gender == null ? '' : ' - ${voice.gender}';
  final offline = voice.isOfflineAvailable ? ' - offline' : '';
  return '${voice.name} (${voice.locale})$gender$offline';
}

class _ControlSlider extends StatelessWidget {
  const _ControlSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 72,
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _MicrophoneActionButton extends StatefulWidget {
  const _MicrophoneActionButton({
    required this.isListening,
    required this.isPaused,
    this.onPressed,
  });

  final bool isListening;
  final bool isPaused;
  final VoidCallback? onPressed;

  @override
  State<_MicrophoneActionButton> createState() => _MicrophoneActionButtonState();
}

class _MicrophoneActionButtonState extends State<_MicrophoneActionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.92,
      upperBound: 1.08,
    );
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant _MicrophoneActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimation();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncAnimation() {
    if (widget.isListening) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.isListening
        ? 'Pause'
        : widget.isPaused
            ? 'Resume'
            : 'Microphone';
    final icon = widget.isListening
        ? Icons.pause_rounded
        : widget.isPaused
            ? Icons.play_arrow_rounded
            : Icons.mic_rounded;

    return ScaleTransition(
      scale: _controller,
      child: FeatureActionButton(
        icon: icon,
        label: label,
        onPressed: widget.onPressed,
      ),
    );
  }
}
