import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'cms_page_screen.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsPageScreen(
      slug: 'privacy',
      fallbackTitle: 'Privacy Policy'.tr,
    );
  }
}
