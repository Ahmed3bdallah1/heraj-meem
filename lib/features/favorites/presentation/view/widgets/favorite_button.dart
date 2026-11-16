import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import '../../../../../config/app_color.dart';
import '../../../../../main.dart';
import '../../../../../ui/ui.dart';
import '../../../../../ui/shared_widgets/guest/guest_prompt.dart';
import '../../../../favorites/domain/use_case/favorites_use_case.dart';
import '../../../../favorites/presentation/managers/favorites.dart';
import '../../../../ads/data/models/product_model.dart';

class FavoriteButton extends StatelessWidget {
  const FavoriteButton({
    super.key,
    required this.product,
    required this.ref,
    required this.isFavorited,
    this.isOutlined = false,
    this.size, this.color = Colors.white,
    this.activeColor = AppColor.primary,
  });

  final ProductModel product;
  final WidgetRef ref;
  final bool isFavorited;
  final bool isOutlined;
  final Color? color;
  final Color activeColor;
  final double? size;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () async {
        if (!await requireAccount(GuestAction.save)) return;
        final res = await getIt<AddOrDeleteFavoritesUseCase>().call(
          product.id.toString(),
        );
        res.fold((l) {
          UIHelper.showGlobalSnackBar(
              text: "Something went wrong".tr, color: AppColor.danger2);
        }, (r) {
          UIHelper.showGlobalSnackBar(
              text: isFavorited
                  ? "Product Removed from favorites successfully".tr
                  : "Product Added to favorites successfully".tr,
              color: AppColor.primary);
        });
        ref.invalidate(favoritesProvider);
      },
      child: Icon(
        isFavorited ? Icons.favorite : Icons.favorite_border,
        size: size != null ? size! * .5 : 20,
        color: isFavorited ? activeColor : color,
      ),
    );
  }
}