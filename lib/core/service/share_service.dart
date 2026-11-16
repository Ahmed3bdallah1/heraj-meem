import 'package:flutter/widgets.dart';
import 'package:heraj_meem/core/service/deep_linking_service/deep_linking_service.dart';
import 'package:heraj_meem/features/ads/data/models/product_model.dart';
import 'package:share_plus/share_plus.dart';

class ShareService {
  ShareService._();

  /// Opens the native share sheet (iOS & Android) with the ad title and a
  /// deep link that reopens this ad inside the app.
  static Future<void> shareAd(ProductModel product, BuildContext context) {
    final box = context.findRenderObject() as RenderBox?;
    // iPad needs an anchor rect for the share popover.
    final origin = box != null && box.hasSize
        ? box.localToGlobal(Offset.zero) & box.size
        : null;
    return SharePlus.instance.share(
      ShareParams(
        text: '${product.name}\n${DeepLinkService.adShareLink(product.id)}',
        subject: product.name,
        sharePositionOrigin: origin,
      ),
    );
  }
}
