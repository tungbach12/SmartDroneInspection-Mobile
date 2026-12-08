/// Canonical ordering and grouping helpers for MF3 evidence and findings by inspection item.
const String uncategorizedInspectionCategory = '__UNCATEGORIZED__';

class InspectionCategoryGroup<T> {
  const InspectionCategoryGroup({
    required this.key,
    required this.rawCategory,
    required this.label,
    required this.rank,
    required this.items,
  });

  final String key;
  final String? rawCategory;
  final String label;
  final int rank;
  final List<T> items;
}

String? normalizeInspectionCategory(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty ||
      trimmed.toUpperCase() == uncategorizedInspectionCategory) {
    return null;
  }
  return trimmed;
}

List<InspectionCategoryGroup<T>> groupByInspectionCategory<T>({
  required List<T> items,
  required List<String> inspectionItems,
  required String? Function(T item) categoryOf,
  required String uncategorizedLabel,
}) {
  const uncategorizedRank = 1 << 30;
  const customRank = uncategorizedRank - 1;

  final normalizedItems = inspectionItems
      .map(normalizeInspectionCategory)
      .whereType<String>()
      .toList(growable: false);

  final groups = <String, _MutableGroup<T>>{};

  for (final item in items) {
    final clean = normalizeInspectionCategory(categoryOf(item));
    late final String compareKey;
    late final String? displayCategory;
    late final int rank;

    if (clean == null) {
      compareKey = uncategorizedInspectionCategory;
      displayCategory = null;
      rank = uncategorizedRank;
    } else {
      final cleanLower = clean.toLowerCase();
      final matchedIdx = normalizedItems.indexWhere(
        (candidate) => candidate.toLowerCase() == cleanLower,
      );
      if (matchedIdx != -1) {
        compareKey = 'planned:$matchedIdx';
        displayCategory = normalizedItems[matchedIdx];
        rank = matchedIdx;
      } else {
        compareKey = 'custom:$cleanLower';
        displayCategory = clean;
        rank = customRank;
      }
    }

    final bucket = groups.putIfAbsent(
      compareKey,
      () => _MutableGroup<T>(
        key: displayCategory ?? uncategorizedInspectionCategory,
        rawCategory: displayCategory,
        label: displayCategory ?? uncategorizedLabel,
        rank: rank,
      ),
    );
    bucket.items.add(item);
  }

  final sorted = groups.values.toList()
    ..sort((a, b) {
      if (a.rank != b.rank) return a.rank.compareTo(b.rank);
      return a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });

  return sorted
      .map(
        (g) => InspectionCategoryGroup<T>(
          key: g.key,
          rawCategory: g.rawCategory,
          label: g.label,
          rank: g.rank,
          items: List<T>.unmodifiable(g.items),
        ),
      )
      .toList(growable: false);
}

class _MutableGroup<T> {
  _MutableGroup({
    required this.key,
    required this.rawCategory,
    required this.label,
    required this.rank,
  });

  final String key;
  final String? rawCategory;
  final String label;
  final int rank;
  final List<T> items = <T>[];
}
