import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:heraj_meem/features/ads/data/models/product_model.dart';
import '../../../../main.dart';
import '../../../../core/service/auth_service.dart' show isGuestProvider;
import '../../domain/use_case/favorites_use_case.dart';

final favoritesProvider =
    FutureProvider.autoDispose<List<ProductModel>>((ref) async {
  // Guests have no favorites; skip the API call (it would fail with 401).
  if (ref.watch(isGuestProvider)) return <ProductModel>[];
  final favorites = await getIt<FetchFavoritesUseCase>().call();
  return favorites.fold(
    (l) => throw l,
    (r) => r,
  );
});

final isFavoritedProduct = StateProvider.family<bool, String>((ref, productId) {
  List<ProductModel>? favoritesList = ref.watch(favoritesProvider).valueOrNull;
  return favoritesList?.any((element) => element.id.toString() == productId) ??
      false;
});
