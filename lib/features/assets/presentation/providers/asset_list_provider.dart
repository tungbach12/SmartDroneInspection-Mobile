import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_drone_inspection/core/network/api_failure.dart';
import 'package:smart_drone_inspection/core/network/api_result.dart';
import 'package:smart_drone_inspection/features/assets/data/asset_repository.dart';
import 'package:smart_drone_inspection/features/assets/domain/models/asset.dart';

class AssetListNotifier extends AsyncNotifier<List<Asset>> {
  String _searchQuery = '';
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  String get searchQuery => _searchQuery;
  bool get hasMore => _hasMore;
  bool get loadingMore => _loadingMore;

  @override
  Future<List<Asset>> build() => _fetch(1);

  Future<List<Asset>> _fetch(int page) async {
    final result = await ref
        .read(assetRepositoryProvider)
        .listPaged(
          page: page,
          pageSize: 20,
          search: _searchQuery.isEmpty ? null : _searchQuery,
        );
    return switch (result) {
      ApiSuccess(:final data) => () {
        _page = data.page;
        _hasMore = data.hasMore;
        return data.items;
      }(),
      ApiError(:final failure) => throw ApiFailureException(failure),
    };
  }

  Future<void> setSearch(String query) async {
    _searchQuery = query.trim();
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(1));
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetch(1));
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore) return;
    _loadingMore = true;
    try {
      final next = await _fetch(_page + 1);
      final current = state.value ?? const <Asset>[];
      final existing = {for (final a in current) a.id};
      state = AsyncData([
        ...current,
        for (final item in next)
          if (!existing.contains(item.id)) item,
      ]);
    } finally {
      _loadingMore = false;
    }
  }

  Future<ApiResult<Asset>> createAsset(CreateAssetInput input) async {
    final res = await ref.read(assetRepositoryProvider).create(input);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }

  Future<ApiResult<Asset>> updateAsset(
    String id,
    UpdateAssetInput input,
  ) async {
    final res = await ref.read(assetRepositoryProvider).update(id, input);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }

  Future<ApiResult<Asset>> retireAsset(String id) async {
    final res = await ref.read(assetRepositoryProvider).retire(id);
    if (res is ApiSuccess<Asset>) {
      await refresh();
    }
    return res;
  }
}

final assetListProvider = AsyncNotifierProvider<AssetListNotifier, List<Asset>>(
  AssetListNotifier.new,
);

final assetCategoriesProvider = FutureProvider<List<AssetCategory>>((
  ref,
) async {
  final res = await ref.read(assetRepositoryProvider).listCategories();
  return switch (res) {
    ApiSuccess(:final data) => data,
    ApiError(:final failure) => throw ApiFailureException(failure),
  };
});

final assetDetailProvider = FutureProvider.family<Asset, String>((
  ref,
  assetId,
) async {
  final res = await ref.read(assetRepositoryProvider).getById(assetId);
  return switch (res) {
    ApiSuccess(:final data) => data,
    ApiError(:final failure) => throw ApiFailureException(failure),
  };
});

final assetDocumentsProvider =
    FutureProvider.family<List<AssetDocument>, String>((ref, assetId) async {
      final res = await ref
          .read(assetRepositoryProvider)
          .listDocuments(assetId);
      return switch (res) {
        ApiSuccess(:final data) => data,
        ApiError(:final failure) => throw ApiFailureException(failure),
      };
    });
