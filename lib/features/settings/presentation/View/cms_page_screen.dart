import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher_string.dart';
import '../../../../config/app_font.dart';
import '../manager/cms_provider.dart';

class CmsPageScreen extends ConsumerStatefulWidget {
  final String slug;
  final String? fallbackTitle;

  const CmsPageScreen({
    super.key,
    required this.slug,
    this.fallbackTitle,
  });

  @override
  ConsumerState<CmsPageScreen> createState() => _CmsPageScreenState();
}

class _CmsPageScreenState extends ConsumerState<CmsPageScreen> {
  bool? _isDarkOverride;

  bool _isDark(BuildContext context) {
    if (_isDarkOverride != null) return _isDarkOverride!;
    return Theme.of(context).brightness == Brightness.dark || Get.isDarkMode;
  }

  String _getEyebrow(bool isArabic) {
    switch (widget.slug.toLowerCase()) {
      case 'privacy':
        return isArabic ? 'المعلومات القانونية' : 'Legal Information'.tr;
      case 'terms':
        return isArabic ? 'الشروط والأحكام' : 'Terms & Conditions'.tr;
      default:
        return isArabic ? 'معلومات عامة' : 'General Information'.tr;
    }
  }

  String _getSubtitle(bool isArabic) {
    switch (widget.slug.toLowerCase()) {
      case 'privacy':
        return isArabic
            ? 'كيف نجمع بياناتك ونحميها على منصة بهو'
            : 'How we collect and protect your data on Baho platform'.tr;
      case 'terms':
        return isArabic
            ? 'اتفاقية الاستخدام والضوابط القانونية على منصة بهو'
            : 'Terms of use and legal guidelines on Baho platform'.tr;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(cmsPageProvider(widget.slug));
    final isArabic = Get.locale?.languageCode == 'ar' ||
        Localizations.localeOf(context).languageCode == 'ar';
    final dark = _isDark(context);
    final colors = _CmsThemeColors(dark);

    final defaultTitle = widget.fallbackTitle ??
        (widget.slug.toLowerCase() == 'privacy'
            ? 'Privacy Policy'.tr
            : (widget.slug.toLowerCase() == 'terms'
                ? 'Terms of Use'.tr
                : widget.slug.capitalizeFirst ?? widget.slug));

    return Scaffold(
      backgroundColor: colors.pageBg,
      appBar: AppBar(
        backgroundColor: colors.pageBg,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.appBarFg),
          onPressed: () => Get.back(),
        ),
        title: Text(
          pageAsync.valueOrNull?.getLocalizedTitle(isArabic) ?? defaultTitle,
          style: AppFont.font18W700Black.copyWith(
            color: colors.appBarFg,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              color: colors.appBarFg,
              size: 22,
            ),
            tooltip: dark ? 'Light mode' : 'Dark mode',
            onPressed: () {
              setState(() {
                _isDarkOverride = !dark;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.refresh, color: colors.appBarFg, size: 22),
            onPressed: () {
              ref.invalidate(cmsPageProvider(widget.slug));
            },
          ),
          const Gap(4),
        ],
      ),
      body: Stack(
        children: [
          // Top atmospheric glow
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 220,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -1.0),
                    radius: 1.2,
                    colors: [
                      colors.radialGlow,
                      colors.radialGlow.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          pageAsync.when(
            loading: () => Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(colors.eyebrow),
              ),
            ),
            error: (error, _) => Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.signal_wifi_connected_no_internet_4_outlined,
                      size: 60,
                      color: dark ? Colors.white38 : AppColor.grey1,
                    ),
                    const Gap(16),
                    Text(
                      'Failed to load page'.tr,
                      style: AppFont.font16W700Black.copyWith(
                        color: colors.bodyText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const Gap(20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.title,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                      icon: const Icon(Icons.refresh),
                      label: Text('Retry'.tr),
                      onPressed: () =>
                          ref.invalidate(cmsPageProvider(widget.slug)),
                    ),
                  ],
                ),
              ),
            ),
            data: (page) {
              final title = page.getLocalizedTitle(isArabic);
              final contentHtml = page.getLocalizedContent(isArabic);
              final eyebrow = _getEyebrow(isArabic);
              final subtitle = _getSubtitle(isArabic);

              return RefreshIndicator(
                color: colors.title,
                backgroundColor: colors.cardBg,
                onRefresh: () async {
                  ref.invalidate(cmsPageProvider(widget.slug));
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Breadcrumb Trail (الرئيسية > سياسة الخصوصية)
                      _buildBreadcrumb(context, isArabic, title, colors),

                      const Gap(12),

                      // Main Elevated Card (.md-surface .md-surface--elevated)
                      Container(
                        decoration: BoxDecoration(
                          color: colors.cardBg,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: colors.cardBorder, width: 1),
                          boxShadow: [colors.cardShadow],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Card Hero Header (.md-page-header)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 24,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    colors.headerGradientStart,
                                    colors.headerGradientEnd,
                                  ],
                                ),
                                border: Border(
                                  bottom: BorderSide(
                                    color: colors.headerBorder,
                                    width: 1,
                                  ),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Eyebrow Tag (.md-page-eyebrow)
                                  Text(
                                    eyebrow,
                                    style: TextStyle(
                                      color: colors.eyebrow,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.8,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  const Gap(8),
                                  // Page Title (.md-page-title)
                                  Text(
                                    title,
                                    style: TextStyle(
                                      color: colors.title,
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      height: 1.3,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  if (subtitle.isNotEmpty) ...[
                                    const Gap(8),
                                    // Page Subtitle (.md-page-subtitle)
                                    Text(
                                      subtitle,
                                      style: TextStyle(
                                        color: colors.subtitle,
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w500,
                                        height: 1.6,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                  if (page.updatedAt != null) ...[
                                    const Gap(12),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.dateBadgeBg,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${'Last updated'.tr}: ${DateFormat('yyyy-MM-dd').format(page.updatedAt!.toLocal())}',
                                        style: TextStyle(
                                          color: colors.dateBadgeText,
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            // Body Content (.cms-content .md-page-body)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 20,
                              ),
                              child: HtmlWidget(
                                contentHtml,
                                textStyle: TextStyle(
                                  color: colors.bodyText,
                                  fontSize: 14.5,
                                  height: 1.75,
                                ),
                                customWidgetBuilder: (element) {
                                  // <h2> Section Header Bar: | Title
                                  if (element.localName == 'h2') {
                                    return Container(
                                      margin: const EdgeInsets.only(
                                        top: 22,
                                        bottom: 12,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 11,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colors.h2Bg,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.max,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Container(
                                            width: 4,
                                            height: 18,
                                            decoration: BoxDecoration(
                                              color: colors.h2Bar,
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                          ),
                                          const Gap(10),
                                          Expanded(
                                            child: Text(
                                              element.text.trim(),
                                              style: TextStyle(
                                                color: colors.h2Text,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                letterSpacing: 0.1,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  // .cms-lead: Highlighted intro box
                                  if (element.classes.contains('cms-lead')) {
                                    return Container(
                                      margin:
                                          const EdgeInsets.only(bottom: 16),
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: [
                                            colors.leadGradientStart,
                                            colors.leadGradientEnd,
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: colors.leadBorder,
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        element.text.trim(),
                                        style: TextStyle(
                                          color: colors.leadText,
                                          fontSize: 14.5,
                                          height: 1.85,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }

                                  return null;
                                },
                                customStylesBuilder: (element) {
                                  if (element.localName == 'p') {
                                    return {
                                      'color': colors.bodyTextHex,
                                      'font-size': '14.5px',
                                      'line-height': '1.8',
                                      'margin-bottom': '12px',
                                    };
                                  }
                                  if (element.localName == 'h3') {
                                    return {
                                      'color': colors.h2TextHex,
                                      'font-size': '15px',
                                      'font-weight': '700',
                                      'margin-top': '14px',
                                      'margin-bottom': '6px',
                                    };
                                  }
                                  if (element.localName == 'strong') {
                                    return {
                                      'color': colors.strongTextHex,
                                      'font-weight': '800',
                                    };
                                  }
                                  if (element.localName == 'a') {
                                    return {
                                      'color': colors.linkTextHex,
                                      'font-weight': '700',
                                      'text-decoration': 'underline',
                                      'text-underline-offset': '3px',
                                    };
                                  }
                                  if (element.classes.contains('cms-closing')) {
                                    return {
                                      'color': colors.subtitleHex,
                                      'font-style': 'italic',
                                      'margin-top': '18px',
                                      'font-size': '14px',
                                    };
                                  }
                                  return null;
                                },
                                onTapUrl: (url) async {
                                  if (await canLaunchUrlString(url)) {
                                    await launchUrlString(
                                      url,
                                      mode: LaunchMode.externalApplication,
                                    );
                                    return true;
                                  }
                                  return false;
                                },
                              ),
                            ),
                          ],
                        ),
                      ),

                      const Gap(32),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumb(
    BuildContext context,
    bool isArabic,
    String currentTitle,
    _CmsThemeColors colors,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Get.back(),
            child: Text(
              isArabic ? 'الرئيسية' : 'Home'.tr,
              style: TextStyle(
                color: colors.breadcrumbLink,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              isArabic ? Icons.chevron_left : Icons.chevron_right,
              size: 14,
              color: colors.breadcrumbSep,
            ),
          ),
          Flexible(
            child: Text(
              currentTitle,
              style: TextStyle(
                color: colors.breadcrumbCurrent,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Exact design token mapping from baho.com.sa for Light & Dark modes
class _CmsThemeColors {
  final bool isDark;

  const _CmsThemeColors(this.isDark);

  Color get pageBg => isDark ? const Color(0xFF070A12) : const Color(0xFFF8F9FA);
  Color get radialGlow =>
      isDark ? const Color(0x243D7CFF) : const Color(0x0F0C41B0);

  Color get cardBg => isDark ? const Color(0xFF0D1527) : Colors.white;
  Color get cardBorder =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFE6E9EF);
  BoxShadow get cardShadow => isDark
      ? BoxShadow(
          color: Colors.black.withValues(alpha: 0.4),
          blurRadius: 28,
          offset: const Offset(0, 8),
        )
      : BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.06),
          blurRadius: 24,
          offset: const Offset(0, 8),
        );

  Color get headerGradientStart =>
      isDark ? const Color(0xFF111C36) : const Color(0xFFF0F5FF);
  Color get headerGradientEnd =>
      isDark ? const Color(0xFF0D1527) : Colors.white;
  Color get headerBorder =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFE6E9EF);

  Color get eyebrow => isDark ? const Color(0xFF38BDF8) : const Color(0xFF0C41B0);
  Color get title => isDark ? const Color(0xFF3D7CFF) : const Color(0xFF082F85);
  Color get subtitle =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF5C6570);

  Color get dateBadgeBg =>
      isDark ? const Color(0xFF1E293B) : const Color(0xFFEDF2F7);
  Color get dateBadgeText =>
      isDark ? const Color(0xFF94A3B8) : const Color(0xFF5C6570);

  Color get leadGradientStart =>
      isDark ? const Color(0xFF101C38) : const Color(0xFFE8F0FF);
  Color get leadGradientEnd =>
      isDark ? const Color(0xFF0D1527) : Colors.white;
  Color get leadBorder =>
      isDark ? const Color(0x383D7CFF) : const Color(0x230C41B0);
  Color get leadText =>
      isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A1F2E);

  Color get h2Bg => isDark ? const Color(0xFF111C36) : const Color(0xFFEFF5FF);
  Color get h2Bar => isDark ? const Color(0xFF3D7CFF) : const Color(0xFF0C41B0);
  Color get h2Text => isDark ? const Color(0xFF93C5FD) : const Color(0xFF082F85);

  Color get bodyText =>
      isDark ? const Color(0xFFCBD5E1) : const Color(0xFF334155);
  Color get appBarBg => isDark ? const Color(0xFF070A12) : const Color(0xFFF8F9FA);
  Color get appBarFg => isDark ? Colors.white : const Color(0xFF1A1F2E);

  Color get breadcrumbLink =>
      isDark ? const Color(0xFF60A5FA) : const Color(0xFF0C41B0);
  Color get breadcrumbSep =>
      isDark ? Colors.white38 : const Color(0x8A5C6570);
  Color get breadcrumbCurrent =>
      isDark ? const Color(0xFFE2E8F0) : const Color(0xFF1A1F2E);

  String get bodyTextHex => isDark ? '#CBD5E1' : '#334155';
  String get h2TextHex => isDark ? '#93C5FD' : '#082F85';
  String get strongTextHex => isDark ? '#60A5FA' : '#082F85';
  String get linkTextHex => isDark ? '#60A5FA' : '#0C41B0';
  String get subtitleHex => isDark ? '#94A3B8' : '#5C6570';
}
