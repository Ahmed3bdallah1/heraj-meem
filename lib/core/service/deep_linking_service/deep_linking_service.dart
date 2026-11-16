import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:heraj_meem/config/api_path.dart';
import 'package:heraj_meem/features/ads/presentation/view/ad_details_screen.dart';

/// Opens `herajmeem://ad/<id>` links (the format produced by [adShareLink]).
/// No backend is involved: the ad id travels inside the link itself.
class DeepLinkService {
  DeepLinkService._();

  static const scheme = 'herajmeem';
  static const adHost = 'ad';

  static final AppLinks _appLinks = AppLinks();
  static String? _pendingAdId;
  static bool _appReady = false;
  static bool _started = false;

  static String adShareLink(String adId) => Uri(
        scheme: scheme,
        host: adHost,
        pathSegments: [adId],
        queryParameters: {'base_url': ApiPath.serverUrl},
      ).toString();

  static String? parseAdId(Uri? uri) {
    if (uri == null || uri.scheme != scheme || uri.host != adHost) return null;
    final segments = uri.pathSegments.where((s) => s.isNotEmpty);
    return segments.isEmpty ? null : segments.first;
  }

  static Future<void> init() async {
    if (_started) return;
    _started = true;
    try {
      _pendingAdId = parseAdId(await _appLinks.getInitialLink());
    } catch (e) {
      if (kDebugMode) print('DeepLinkService initial link error: $e');
    }
    _appLinks.uriLinkStream.listen(
      (uri) {
        final id = parseAdId(uri);
        if (id == null) return;
        if (_appReady) {
          _open(id);
        } else {
          _pendingAdId = id;
        }
      },
      onError: (Object e) {
        if (kDebugMode) print('DeepLinkService stream error: $e');
      },
    );
  }

  /// Call once the first real screen (after splash) is on screen.
  static void markAppReady() {
    _appReady = true;
    final id = _pendingAdId;
    _pendingAdId = null;
    if (id != null) _open(id);
  }

  static void _open(String adId) {
    Get.to(() => AdDetailsScreen(productId: adId));
  }
}
