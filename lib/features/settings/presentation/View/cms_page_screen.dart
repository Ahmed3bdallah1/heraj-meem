import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:url_launcher/url_launcher_string.dart';
import '../../../../config/app_font.dart';
import '../manager/cms_provider.dart';

class CmsPageScreen extends ConsumerWidget {
  final String slug;
  final String? fallbackTitle;

  const CmsPageScreen({
    super.key,
    required this.slug,
    this.fallbackTitle,
  });

  IconData _getHeaderIcon() {
    switch (slug.toLowerCase()) {
      case 'privacy':
        return Icons.privacy_tip_outlined;
      case 'terms':
        return Icons.gavel_outlined;
      default:
        return Icons.article_outlined;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageAsync = ref.watch(cmsPageProvider(slug));
    final isArabic = Get.locale?.languageCode == 'ar' ||
        Localizations.localeOf(context).languageCode == 'ar';

    final defaultTitle = fallbackTitle ??
        (slug.toLowerCase() == 'privacy'
            ? 'Privacy Policy'.tr
            : (slug.toLowerCase() == 'terms'
                ? 'Terms of Use'.tr
                : slug.capitalizeFirst ?? slug));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: Text(
          pageAsync.valueOrNull?.getLocalizedTitle(isArabic) ?? defaultTitle,
          style: AppFont.font18W700Black.copyWith(color: Colors.white),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.invalidate(cmsPageProvider(slug));
            },
          ),
        ],
      ),
      body: pageAsync.when(
        loading: () => const Center(
          child: CircularProgressIndicator(),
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
                  color: AppColor.grey1,
                ),
                const Gap(16),
                Text(
                  'Failed to load page'.tr,
                  style: AppFont.font16W700Black,
                  textAlign: TextAlign.center,
                ),
                const Gap(20),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.primary,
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
                  onPressed: () => ref.invalidate(cmsPageProvider(slug)),
                ),
              ],
            ),
          ),
        ),
        data: (page) {
          final title = page.getLocalizedTitle(isArabic);
          final contentHtml = page.getLocalizedContent(isArabic);

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(cmsPageProvider(slug));
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColor.primary.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getHeaderIcon(),
                            color: AppColor.primary,
                            size: 32,
                          ),
                        ),
                        const Gap(12),
                        Text(
                          title,
                          style: AppFont.font18W700Black.copyWith(fontSize: 20),
                          textAlign: TextAlign.center,
                        ),
                        if (page.updatedAt != null) ...[
                          const Gap(8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEDF2F7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${'Last updated'.tr}: ${DateFormat('yyyy-MM-dd').format(page.updatedAt!.toLocal())}',
                              style: AppFont.font12w500Grey2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const Gap(16),

                  // Content Body Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: HtmlWidget(
                      contentHtml,
                      textStyle: AppFont.font14W500Black.copyWith(
                        height: 1.75,
                        color: const Color(0xFF2D3748),
                      ),
                      customStylesBuilder: (element) {
                        if (element.localName == 'h2') {
                          return {
                            'color': '#0C41B0',
                            'font-size': '18px',
                            'font-weight': '700',
                            'margin-top': '20px',
                            'margin-bottom': '10px',
                          };
                        }
                        if (element.localName == 'h3') {
                          return {
                            'color': '#1A202C',
                            'font-size': '16px',
                            'font-weight': '600',
                            'margin-top': '16px',
                            'margin-bottom': '8px',
                          };
                        }
                        if (element.localName == 'p') {
                          return {
                            'margin-bottom': '12px',
                          };
                        }
                        if (element.classes.contains('cms-lead')) {
                          return {
                            'font-size': '15px',
                            'font-weight': '500',
                            'color': '#4A5568',
                            'margin-bottom': '16px',
                          };
                        }
                        if (element.localName == 'strong') {
                          return {
                            'color': '#1A202C',
                            'font-weight': '700',
                          };
                        }
                        return null;
                      },
                      onTapUrl: (url) async {
                        if (await canLaunchUrlString(url)) {
                          await launchUrlString(url, mode: LaunchMode.externalApplication);
                          return true;
                        }
                        return false;
                      },
                    ),
                  ),

                  const Gap(30),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

