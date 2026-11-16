import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'cms_page_screen.dart';

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CmsPageScreen(
      slug: 'terms',
      fallbackTitle: 'Terms of Use'.tr,
    );
  }
}

