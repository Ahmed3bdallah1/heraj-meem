import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import '../../../config/app_font.dart';
import '../custom_filled_button.dart';
import '../custom_outlined_button.dart';
import 'guest_action.dart';

enum GuestPromptChoice { createAccount, login }

/// Dialog shown when a guest tries something that needs an account.
/// Use [requireAccount] instead of calling this directly.
class CreateAccountDialog extends StatelessWidget {
  const CreateAccountDialog({super.key, required this.action});

  final GuestAction action;

  static Future<GuestPromptChoice?> show(GuestAction action) {
    return Get.dialog<GuestPromptChoice>(
      CreateAccountDialog(action: action),
      barrierDismissible: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: reduceMotion ? 0 : 300),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(
          scale: reduceMotion ? 1 : 0.85 + 0.15 * t,
          child: child,
        ),
      ),
      child: Dialog(
        backgroundColor: AppColor.white,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ActionIcon(icon: action.icon),
                const Gap(16),
                Text(
                  action.titleKey.tr,
                  style: AppFont.font18W700Black,
                  textAlign: TextAlign.center,
                ),
                const Gap(8),
                Text(
                  action.messageKey.tr,
                  style: AppFont.font14W500Grey2.copyWith(height: 1.5),
                  textAlign: TextAlign.center,
                ),
                const Gap(24),
                CustomFilledButton(
                  text: 'Create account'.tr,
                  textSize: 16,
                  onPressed: () =>
                      Get.back(result: GuestPromptChoice.createAccount),
                ),
                const Gap(10),
                CustomOutlinedButton(
                  text: 'Login'.tr,
                  textSize: 16,
                  onPressed: () => Get.back(result: GuestPromptChoice.login),
                ),
                const Gap(4),
                TextButton(
                  onPressed: () => Get.back(),
                  child: Text(
                    'Not now'.tr,
                    style: AppFont.font14W600Grey2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColor.primary.withAlpha(Get.isDarkMode ? 50 : 26),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 36, color: AppColor.primary),
          ),
          PositionedDirectional(
            end: -2,
            bottom: -2,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: AppColor.primary,
                shape: BoxShape.circle,
                border: Border.all(color: AppColor.white, width: 3),
              ),
              child: const Icon(Icons.add, size: 14, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
