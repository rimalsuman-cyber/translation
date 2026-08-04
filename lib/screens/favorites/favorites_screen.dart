import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/translation_memory_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_screen_scaffold.dart';
import '../../widgets/glass_panel.dart';
import '../../widgets/shimmer_loading.dart';
import '../../widgets/translation_record_tile.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(translationMemoryViewModelProvider);
    final viewModel = ref.read(translationMemoryViewModelProvider.notifier);
    final favorites = state.favorites;

    return AppScreenScaffold(
      title: 'Favorites',
      subtitle: 'Pinned favorites stay at the top',
      child: Column(
        children: [
          GlassPanel(
            padding: const EdgeInsets.all(14),
            child: TextField(
              onChanged: viewModel.updateSearch,
              decoration: const InputDecoration(
                hintText: 'Search favorites',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: state.isLoading
                ? ListView.separated(
                    itemCount: 4,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (_, __) => const ShimmerLoading(height: 104),
                  )
                : favorites.isEmpty
                ? Center(
                    child: Text(
                      'No favorite translations yet.',
                      style: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.copyWith(color: AppColors.mutedText),
                    ),
                  )
                : ListView.separated(
                    itemCount: favorites.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final record = favorites[index];
                      return TranslationRecordTile(
                        record: record,
                        onDelete: () => viewModel.delete(record.id),
                        onFavorite: () => viewModel.toggleFavorite(record),
                        onPin: () => viewModel.togglePinned(record),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
