import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/translation_cache_service.dart';
import '../database/translation_database_service.dart';
import '../models/translation_record.dart';
import '../models/translation_record_filter.dart';
import '../repositories/translation_memory_repository.dart';

final translationMemoryRepositoryProvider =
    Provider<TranslationMemoryRepository>((ref) {
  return TranslationMemoryRepository(
    TranslationDatabaseService(),
    cache: TranslationCacheService(),
  );
});

final translationMemoryViewModelProvider =
    StateNotifierProvider<TranslationMemoryViewModel, TranslationMemoryState>(
  (ref) => TranslationMemoryViewModel(
    ref.watch(translationMemoryRepositoryProvider),
  )..load(),
);

class TranslationMemoryViewModel extends StateNotifier<TranslationMemoryState> {
  TranslationMemoryViewModel(this._repository)
      : super(const TranslationMemoryState());

  final TranslationMemoryRepository _repository;

  Future<void> load() async {
    state = state.copyWith(isLoading: true, message: null);
    try {
      state = state.copyWith(
        isLoading: false,
        records: await _repository.all(),
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, message: error.toString());
    }
  }

  Future<void> saveRecent(TranslationRecord record) async {
    await _repository.save(record);
    await load();
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await load();
  }

  Future<void> clear() async {
    await _repository.clear();
    await load();
  }

  Future<void> clearCache() async {
    await _repository.clearCache();
    state = state.copyWith(message: 'Translation cache cleared');
  }

  Future<void> toggleFavorite(TranslationRecord record) async {
    await _repository.save(record.copyWith(isFavorite: !record.isFavorite));
    await load();
  }

  Future<void> togglePinned(TranslationRecord record) async {
    await _repository.save(record.copyWith(isPinned: !record.isPinned));
    await load();
  }

  Future<void> exportJson() async {
    state = state.copyWith(isLoading: true, message: null);
    try {
      final path = await _repository.exportJson();
      state = state.copyWith(
        isLoading: false,
        message: 'Exported to $path',
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, message: error.toString());
    }
  }

  Future<void> importJson() async {
    state = state.copyWith(isLoading: true, message: null);
    try {
      final count = await _repository.importJson();
      state = state.copyWith(
        isLoading: false,
        records: await _repository.all(),
        message: 'Imported $count records',
      );
    } catch (error) {
      state = state.copyWith(isLoading: false, message: error.toString());
    }
  }

  void updateSearch(String value) {
    state = state.copyWith(searchQuery: value);
  }

  void updateSort(TranslationRecordSort value) {
    state = state.copyWith(sort: value);
  }

  void updateFilter(TranslationRecordFilter value) {
    state = state.copyWith(filter: value);
  }
}

class TranslationMemoryState {
  const TranslationMemoryState({
    this.records = const [],
    this.searchQuery = '',
    this.sort = TranslationRecordSort.newest,
    this.filter = TranslationRecordFilter.all,
    this.isLoading = false,
    this.message,
  });

  final List<TranslationRecord> records;
  final String searchQuery;
  final TranslationRecordSort sort;
  final TranslationRecordFilter filter;
  final bool isLoading;
  final String? message;

  List<TranslationRecord> get visibleRecords {
    final query = searchQuery.trim().toLowerCase();
    final filtered = records.where((record) {
      final matchesQuery = query.isEmpty ||
          record.sourceText.toLowerCase().contains(query) ||
          record.translatedText.toLowerCase().contains(query);
      final matchesFilter = switch (filter) {
        TranslationRecordFilter.all => true,
        TranslationRecordFilter.favorites => record.isFavorite,
        TranslationRecordFilter.pinned => record.isPinned,
      };
      return matchesQuery && matchesFilter;
    }).toList(growable: false);

    filtered.sort((a, b) {
      final pinned = _comparePinned(a, b);
      if (pinned != 0) {
        return pinned;
      }
      return switch (sort) {
        TranslationRecordSort.newest => b.createdAt.compareTo(a.createdAt),
        TranslationRecordSort.oldest => a.createdAt.compareTo(b.createdAt),
        TranslationRecordSort.sourceAZ => a.sourceText.compareTo(b.sourceText),
        TranslationRecordSort.targetAZ =>
          a.translatedText.compareTo(b.translatedText),
      };
    });
    return filtered;
  }

  List<TranslationRecord> get favorites {
    final query = searchQuery.trim().toLowerCase();
    return records
        .where(
          (record) =>
              record.isFavorite &&
              (query.isEmpty ||
                  record.sourceText.toLowerCase().contains(query) ||
                  record.translatedText.toLowerCase().contains(query)),
        )
        .toList(growable: false)
      ..sort((a, b) {
        final pinned = _comparePinned(a, b);
        if (pinned != 0) {
          return pinned;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
  }

  List<TranslationRecord> get recentTranslations {
    final sorted = [...records]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(10).toList(growable: false);
  }

  int _comparePinned(TranslationRecord a, TranslationRecord b) {
    if (a.isPinned == b.isPinned) {
      return 0;
    }
    return a.isPinned ? -1 : 1;
  }

  TranslationMemoryState copyWith({
    List<TranslationRecord>? records,
    String? searchQuery,
    TranslationRecordSort? sort,
    TranslationRecordFilter? filter,
    bool? isLoading,
    String? message,
  }) {
    return TranslationMemoryState(
      records: records ?? this.records,
      searchQuery: searchQuery ?? this.searchQuery,
      sort: sort ?? this.sort,
      filter: filter ?? this.filter,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }
}
