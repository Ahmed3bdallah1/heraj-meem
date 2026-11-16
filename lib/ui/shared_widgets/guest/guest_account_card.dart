import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

import '../../../config/app_font.dart';
import '../custom_filled_button.dart';
import 'guest_prompt.dart';

/// The More-tab card shown to guests in place of the profile header.
class GuestAccountCard extends StatelessWidget {
  const GuestAccountCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColor.primary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [AppColor.defaultPrimaryShadow],
      ),
      child: Stack(
        children: [
          PositionedDirectional(
            top: -70,
            end: -50,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: Colors.white.withAlpha(20),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Colors.white.withAlpha(46),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_outline_rounded,
                          color: Colors.white, size: 24),
                    ),
                    const Gap(12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "You're browsing as a guest".tr,
                            style: AppFont.font16W700Black
                                .copyWith(color: Colors.white),
                          ),
                          const Gap(2),
                          Text(
                            'Create a free account to unlock everything'.tr,
                            style: AppFont.font12w500Grey2.copyWith(
                                color: Colors.white.withAlpha(217)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const Gap(14),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _Perk(icon: Icons.campaign_outlined, label: 'Post ads'.tr),
                    _Perk(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'Chat with sellers'.tr),
                    _Perk(icon: CupertinoIcons.heart, label: 'Save favorites'.tr),
                  ],
                ),
                const Gap(16),
                CustomFilledButton(
                  text: 'Create account'.tr,
                  height: 44,
                  textSize: 15,
                  color: Colors.white,
                  fontColor: AppColor.primary,
                  onPressed: () => openSignUp(),
                ),
                const Gap(6),
                Center(
                  child: TextButton(
                    onPressed: () => openLogin(),
                    child: Text.rich(
                      TextSpan(
                        text: '${'Already have an account?'.tr} ',
                        style: AppFont.font12W600White
                            .copyWith(color: Colors.white.withAlpha(230)),
                        children: [
                          TextSpan(
                            text: 'Login'.tr,
                            style: const TextStyle(
                              decoration: TextDecoration.underline,
                              decorationColor: Colors.white,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Perk extends StatelessWidget {
  const _Perk({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(41),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: Colors.white),
          const Gap(4),
          Text(
            label,
            style: AppFont.font12W600White.copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
