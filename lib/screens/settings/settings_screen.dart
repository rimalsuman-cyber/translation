import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/supported_languages.dart';
import '../../models/app_settings.dart';
import '../../models/language.dart';
import '../../models/text_to_speech_voice.dart';
import '../../providers/settings_providers.dart';
import '../../providers/text_to_speech_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/feature_action_button.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/shimmer_loading.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(settingsViewModelProvider);
    final viewModel = ref.read(settingsViewModelProvider.notifier);
    final ttsState = ref.watch(textToSpeechViewModelProvider);
    final ttsViewModel = ref.read(textToSpeechViewModelProvider.notifier);

    if (ttsState.voices.isEmpty && !ttsState.isLoadingVoices) {
      Future.microtask(ttsViewModel.loadVoices);
    }

    final settings = state.settings;

    return AppScreenScaffold(
      title: 'Settings',
      subtitle: 'Languages, voice, privacy, and local data',
      actions: [
        IconButton.filledTonal(
          tooltip: 'Backup',
          onPressed: viewModel.backup,
          icon: const Icon(Icons.backup_rounded),
        ),
        const SizedBox(width: 8),
        IconButton.filledTonal(
          tooltip: 'Restore',
          onPressed: viewModel.restore,
          icon: const Icon(Icons.restore_rounded),
        ),
      ],
      child: ListView(
        children: [
          if (state.isLoading) ...[
            const ShimmerLoading(height: 72),
            const SizedBox(height: 12),
          ],
          if (state.message != null) ...[
            Text(
              state.message!,
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: AppColors.accentGreen),
            ),
            const SizedBox(height: 12),
          ],
          _Section(
            title: 'Default languages',
            icon: Icons.language_rounded,
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                _LanguageDropdown(
                  label: 'From',
                  value: settings.defaultSourceLanguage,
                  languages: SupportedLanguages.values,
                  onChanged: viewModel.updateSourceLanguage,
                ),
                _LanguageDropdown(
                  label: 'To',
                  value: settings.defaultTargetLanguage,
                  languages: SupportedLanguages.values,
                  onChanged: viewModel.updateTargetLanguage,
                ),
              ],
            ),
          ),
          _Section(
            title: 'Appearance',
            icon: Icons.palette_rounded,
            child: Column(
              children: [
                _DropdownRow<AppThemeMode>(
                  label: 'Theme',
                  value: settings.themeMode,
                  values: AppThemeMode.values,
                  labelBuilder: (mode) => mode.label,
                  onChanged: viewModel.updateThemeMode,
                ),
                _SliderRow(
                  label: 'Font size',
                  value: settings.fontSize,
                  min: 12,
                  max: 24,
                  onChanged: viewModel.updateFontSize,
                ),
              ],
            ),
          ),
          _Section(
            title: 'Voice',
            icon: Icons.record_voice_over_rounded,
            child: Column(
              children: [
                _VoiceDropdown(
                  voices: ttsState.voices,
                  selectedVoiceId: settings.voiceId,
                  onChanged: viewModel.updateVoice,
                ),
                _SliderRow(
                  label: 'Speech speed',
                  value: settings.speechSpeed,
                  min: 0.1,
                  max: 1,
                  onChanged: viewModel.updateSpeechSpeed,
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: settings.autoSpeak,
                  onChanged: viewModel.updateAutoSpeak,
                  title: const Text('Auto speak'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: settings.autoCopy,
                  onChanged: viewModel.updateAutoCopy,
                  title: const Text('Auto copy'),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Notifications and privacy',
            icon: Icons.shield_rounded,
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: settings.notificationsEnabled,
                  onChanged: viewModel.updateNotifications,
                  title: const Text('Notifications'),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: settings.privacyMode,
                  onChanged: viewModel.updatePrivacyMode,
                  title: const Text('Privacy mode'),
                ),
              ],
            ),
          ),
          _Section(
            title: 'Backup and cache',
            icon: Icons.storage_rounded,
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FeatureActionButton(
                  icon: Icons.backup_rounded,
                  label: 'Backup',
                  onPressed: viewModel.backup,
                ),
                FeatureActionButton(
                  icon: Icons.restore_rounded,
                  label: 'Restore',
                  onPressed: viewModel.restore,
                ),
                FeatureActionButton(
                  icon: Icons.delete_sweep_rounded,
                  label: 'Clear cache',
                  onPressed: viewModel.clearCache,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.icon,
    required this.child,
  });

  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.secondary),
                const SizedBox(width: 10),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _LanguageDropdown extends StatelessWidget {
  const _LanguageDropdown({
    required this.label,
    required this.value,
    required this.languages,
    required this.onChanged,
  });

  final String label;
  final Language value;
  final List<Language> languages;
  final ValueChanged<Language> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 260,
      child: DropdownButtonFormField<Language>(
        value: value,
        decoration: InputDecoration(labelText: label),
        items: languages
            .map(
              (language) => DropdownMenuItem(
                value: language,
                child: Text(language.name),
              ),
            )
            .toList(growable: false),
        onChanged: (language) {
          if (language != null) {
            onChanged(language);
          }
        },
      ),
    );
  }
}

class _DropdownRow<T> extends StatelessWidget {
  const _DropdownRow({
    required this.label,
    required this.value,
    required this.values,
    required this.labelBuilder,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> values;
  final String Function(T value) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(labelText: label),
      items: values
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(labelBuilder(item)),
            ),
          )
          .toList(growable: false),
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}

class _VoiceDropdown extends StatelessWidget {
  const _VoiceDropdown({
    required this.voices,
    required this.selectedVoiceId,
    required this.onChanged,
  });

  final List<TextToSpeechVoice> voices;
  final String? selectedVoiceId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final selected =
        voices.any((voice) => voice.id == selectedVoiceId) ? selectedVoiceId : null;

    return DropdownButtonFormField<String>(
      value: selected,
      decoration: const InputDecoration(labelText: 'Voice'),
      hint: const Text('System voice'),
      items: [
        const DropdownMenuItem<String>(
          child: Text('System voice'),
        ),
        ...voices.map(
          (voice) => DropdownMenuItem(
              value: voice.id,
              child: Text(_voiceLabel(voice)),
            ),
        ),
      ],
      onChanged: onChanged,
    );
  }

  String _voiceLabel(TextToSpeechVoice voice) {
    final gender = voice.gender == null ? '' : ' - ${voice.gender}';
    return '${voice.name} (${voice.locale})$gender';
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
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
        SizedBox(
          width: 42,
          child: Text(value.toStringAsFixed(1)),
        ),
      ],
    );
  }
}
