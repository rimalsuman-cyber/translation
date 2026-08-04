enum TranslationRecordSort {
  newest,
  oldest,
  sourceAZ,
  targetAZ;

  String get label {
    return switch (this) {
      TranslationRecordSort.newest => 'Newest',
      TranslationRecordSort.oldest => 'Oldest',
      TranslationRecordSort.sourceAZ => 'Source A-Z',
      TranslationRecordSort.targetAZ => 'Target A-Z',
    };
  }
}

enum TranslationRecordFilter {
  all,
  favorites,
  pinned;

  String get label {
    return switch (this) {
      TranslationRecordFilter.all => 'All',
      TranslationRecordFilter.favorites => 'Favorites',
      TranslationRecordFilter.pinned => 'Pinned',
    };
  }
}
