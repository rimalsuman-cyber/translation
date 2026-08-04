import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/supported_languages.dart';
import '../../models/conversation_turn.dart';
import '../../models/language.dart';
import '../../providers/conversation_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/feature_action_button.dart';
import '../../widgets/glass_panel.dart';

class ConversationScreen extends ConsumerWidget {
  const ConversationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(conversationViewModelProvider);
    final viewModel = ref.read(conversationViewModelProvider.notifier);

    return AppScreenScaffold(
      title: 'Conversation',
      subtitle: 'Two-way continuous speech translation',
      child: Column(
        children: [
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 860;
                final personA = _PersonPanel(
                  title: 'Person A',
                  speaker: ConversationSpeaker.personA,
                  language: state.personALanguage,
                  activeSpeaker: state.activeSpeaker,
                  isListening: state.isListening,
                  liveTranscript: state.liveTranscript,
                  turns: state.turns,
                  languages: SupportedLanguages.values,
                  onLanguageChanged: viewModel.selectPersonALanguage,
                  onStart: () => viewModel.startFor(ConversationSpeaker.personA),
                );
                final personB = _PersonPanel(
                  title: 'Person B',
                  speaker: ConversationSpeaker.personB,
                  language: state.personBLanguage,
                  activeSpeaker: state.activeSpeaker,
                  isListening: state.isListening,
                  liveTranscript: state.liveTranscript,
                  turns: state.turns,
                  languages: SupportedLanguages.values,
                  onLanguageChanged: viewModel.selectPersonBLanguage,
                  onStart: () => viewModel.startFor(ConversationSpeaker.personB),
                );

                return isWide
                    ? Row(
                        children: [
                          Expanded(child: personA),
                          const SizedBox(width: 16),
                          Expanded(child: personB),
                        ],
                      )
                    : Column(
                        children: [
                          Expanded(child: personA),
                          const SizedBox(height: 16),
                          Expanded(child: personB),
                        ],
                      );
              },
            ),
          ),
          const SizedBox(height: 16),
          GlassPanel(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FeatureActionButton(
                  icon: Icons.swap_horiz_rounded,
                  label: 'Swap Languages',
                  onPressed: viewModel.swapLanguages,
                ),
                FeatureActionButton(
                  icon: Icons.stop_rounded,
                  label: 'Stop',
                  onPressed: viewModel.stop,
                  isEnabled: state.isListening,
                ),
                FeatureActionButton(
                  icon: Icons.clear_rounded,
                  label: 'Clear',
                  onPressed: viewModel.clearConversation,
                ),
                if (state.isTranslating)
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(strokeWidth: 3),
                  ),
                if (state.errorMessage != null)
                  Text(
                    state.errorMessage!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: AppColors.accentRed),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonPanel extends StatelessWidget {
  const _PersonPanel({
    required this.title,
    required this.speaker,
    required this.language,
    required this.activeSpeaker,
    required this.isListening,
    required this.liveTranscript,
    required this.turns,
    required this.languages,
    required this.onLanguageChanged,
    required this.onStart,
  });

  final String title;
  final ConversationSpeaker speaker;
  final Language language;
  final ConversationSpeaker? activeSpeaker;
  final bool isListening;
  final String liveTranscript;
  final List<ConversationTurn> turns;
  final List<Language> languages;
  final ValueChanged<Language> onLanguageChanged;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    final isActive = activeSpeaker == speaker && isListening;
    final relevantTurns = turns
        .where((turn) => turn.speaker == speaker)
        .toList(growable: false)
        .reversed
        .toList(growable: false);

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              _ListeningOrb(isActive: isActive),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      isActive ? 'Listening continuously' : 'Tap mic to speak',
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: AppColors.mutedText),
                    ),
                  ],
                ),
              ),
              DropdownButton<Language>(
                value: language,
                underline: const SizedBox.shrink(),
                items: languages
                    .map(
                      (item) => DropdownMenuItem(
                        value: item,
                        child: Text(item.name),
                      ),
                    )
                    .toList(growable: false),
                onChanged: (value) {
                  if (value != null) {
                    onLanguageChanged(value);
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 18),
          FeatureActionButton(
            icon: isActive ? Icons.graphic_eq_rounded : Icons.mic_rounded,
            label: isActive ? 'Listening' : 'Microphone',
            onPressed: onStart,
          ),
          if (isActive && liveTranscript.isNotEmpty) ...[
            const SizedBox(height: 16),
            _LiveTranscript(text: liveTranscript),
          ],
          const SizedBox(height: 18),
          Expanded(
            child: relevantTurns.isEmpty
                ? Center(
                    child: Text(
                      'Conversation turns appear here.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: AppColors.mutedText),
                    ),
                  )
                : ListView.separated(
                    reverse: true,
                    itemCount: relevantTurns.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      return _TurnCard(turn: relevantTurns[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ListeningOrb extends StatefulWidget {
  const _ListeningOrb({required this.isActive});

  final bool isActive;

  @override
  State<_ListeningOrb> createState() => _ListeningOrbState();
}

class _ListeningOrbState extends State<_ListeningOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.84,
      upperBound: 1.16,
    );
    _sync();
  }

  @override
  void didUpdateWidget(covariant _ListeningOrb oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _sync() {
    if (widget.isActive) {
      _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 1;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _controller,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: AppColors.brandGradient,
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(widget.isActive ? 0.42 : 0.16),
              blurRadius: widget.isActive ? 34 : 14,
            ),
          ],
        ),
        child: const Icon(Icons.mic_rounded, color: Colors.white),
      ),
    );
  }
}

class _LiveTranscript extends StatelessWidget {
  const _LiveTranscript({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: Container(
        key: ValueKey(text),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.16),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.primary.withOpacity(0.34)),
        ),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _TurnCard extends StatelessWidget {
  const _TurnCard({required this.turn});

  final ConversationTurn turn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card.withOpacity(0.74),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(turn.originalText, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 8),
          Text(
            turn.translatedText,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(color: AppColors.accentGreen),
          ),
        ],
      ),
    );
  }
}
