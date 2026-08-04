import 'package:flutter/material.dart';

import '../../core/routes/app_routes.dart';
import '../../theme/app_colors.dart';
import '../../widgets/animated_pressable.dart';
import '../../widgets/animated_premium_card.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/glass_panel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final items = [
      _HomeItem('Translate', 'Text translation workspace', Icons.translate,
          AppRoutes.translate),
      _HomeItem('Conversation', 'Two-way live dialogue mode', Icons.forum_rounded,
          AppRoutes.conversation),
      _HomeItem('OCR', 'Camera translation preview', Icons.camera_alt_rounded,
          AppRoutes.ocr),
      _HomeItem('History', 'Recent translations and exports', Icons.history_rounded,
          AppRoutes.history),
      _HomeItem('Favorites', 'Saved phrases and replies', Icons.favorite_rounded,
          AppRoutes.favorites),
      _HomeItem('Settings', 'Voice, language, and app preferences',
          Icons.settings_rounded, AppRoutes.settings),
      _HomeItem('About', 'Product and architecture notes', Icons.info_rounded,
          AppRoutes.about),
    ];

    return AppScreenScaffold(
      title: 'PolyTranslate AI',
      subtitle: 'Choose a translation workflow',
      actions: [
        IconButton.filledTonal(
          tooltip: 'Settings',
          onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 900
              ? 3
              : constraints.maxWidth > 560
                  ? 2
                  : 1;

          return GridView.builder(
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: columns == 1 ? 2.8 : 1.55,
            ),
            itemBuilder: (context, index) => AnimatedPremiumCard(
              delay: Duration(milliseconds: 45 * index),
              child: _HomeCard(item: items[index], index: index),
            ),
          );
        },
      ),
    );
  }
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.item, required this.index});

  final _HomeItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'home-card-${item.route}',
      child: AnimatedPressable(
        onTap: () => Navigator.pushNamed(context, item.route),
        borderRadius: BorderRadius.circular(28),
        child: GlassPanel(
          isInteractive: true,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(item.icon, color: AppColors.secondary, size: 30),
                const Spacer(),
                Text(item.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(
                  item.subtitle,
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.copyWith(color: AppColors.mutedText),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeItem {
  const _HomeItem(this.title, this.subtitle, this.icon, this.route);

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
}
