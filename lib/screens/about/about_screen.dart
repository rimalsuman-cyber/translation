import 'package:flutter/material.dart';

import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/glass_panel.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScreenScaffold(
      title: 'About',
      subtitle: 'PolyTranslate AI foundation',
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phase 2 UI', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(
              'A premium, responsive Flutter interface for text, speech, OCR, '
              'conversation, history, favorites, settings, and app information. '
              'No translation API, speech recognition, camera, or TTS provider is connected yet.',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
