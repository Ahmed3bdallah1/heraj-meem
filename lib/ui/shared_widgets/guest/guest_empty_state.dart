import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import '../../../config/app_font.dart';
import '../custom_filled_button.dart';
import 'guest_prompt.dart';

/// Shown instead of a screen's content when a guest opens a screen that
/// needs an account (Chats, Favorites, My Ads, Notifications).
class GuestEmptyState extends StatelessWidget {
  const GuestEmptyState({
    super.key,
    this.icon = Icons.person_outline_rounded,
    this.titleKey = 'Please login first to proceed',
    this.messageKey = 'You need an account for this. Signing up is free.',
  });

  final IconData icon;
  final String titleKey;
  final String messageKey;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 120),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 96,
              height: 96,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      color: AppColor.primary.withAlpha(Get.isDarkMode ? 50 : 26),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 44, color: AppColor.primary),
                  ),
                  PositionedDirectional(
                    end: 2,
                    bottom: 2,
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: AppColor.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Theme.of(context).scaffoldBackgroundColor,
                            width: 3),
                      ),
                      child: const Icon(Icons.lock_outline_rounded,
                          size: 14, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
            const Gap(20),
            Text(
              titleKey.tr,
              style: AppFont.font18W700Black,
              textAlign: TextAlign.center,
            ),
            const Gap(8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                messageKey.tr,
                style: AppFont.font14W500Grey2.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
            ),
            const Gap(24),
            CustomFilledButton(
              width: 220,
              text: 'Create account'.tr,
              textSize: 16,
              onPressed: () => openSignUp(),
            ),
            const Gap(4),
            TextButton(
              onPressed: () => openLogin(),
              child: Text.rich(
                TextSpan(
                  text: '${'Already have an account?'.tr} ',
                  style: AppFont.font14W500Grey2,
                  children: [
                    TextSpan(
                      text: 'Login'.tr,
                      style: AppFont.font14W600Primary,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Full screen version of [GuestEmptyState] for pushed screens
/// (Favorites, My Ads, Notifications) so guests still get a back button.
class GuestEmptyScaffold extends StatelessWidget {
  const GuestEmptyScaffold({
    super.key,
    required this.title,
    required this.icon,
    required this.titleKey,
    required this.messageKey,
  });

  final String title;
  final IconData icon;
  final String titleKey;
  final String messageKey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: Text(title, style: AppFont.font18W700Black),
      ),
      body: GuestEmptyState(
        icon: icon,
        titleKey: titleKey,
        messageKey: messageKey,
      ),
    );
  }
}
