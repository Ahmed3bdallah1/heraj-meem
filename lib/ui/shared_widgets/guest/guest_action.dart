import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Every action a guest can attempt that needs an account.
/// Each value carries the icon and the translation keys used by
/// [CreateAccountDialog], plus the name sent to analytics.
enum GuestAction {
  message(
    icon: Icons.chat_bubble_outline_rounded,
    titleKey: 'Sign up to message the seller',
    messageKey:
        'Create a free account to chat with sellers and keep all your conversations in one place.',
    analyticsName: 'message',
  ),
  call(
    icon: Icons.phone_outlined,
    titleKey: 'Sign up to call the seller',
    messageKey:
        'Create a free account to see seller contact details and call them directly.',
    analyticsName: 'call',
  ),
  postAd(
    icon: Icons.campaign_outlined,
    titleKey: 'Sign up to post your ad',
    messageKey:
        'Posting is free. Create an account so buyers can reach you and you can manage your ads.',
    analyticsName: 'post_ad',
  ),
  save(
    icon: CupertinoIcons.heart,
    titleKey: 'Sign up to save this ad',
    messageKey:
        'Keep the ads you like in Favorites and find them again on any device.',
    analyticsName: 'save',
  ),
  rate(
    icon: Icons.star_outline_rounded,
    titleKey: 'Sign up to rate this seller',
    messageKey:
        'Ratings come from real accounts, which keeps them trustworthy for everyone.',
    analyticsName: 'rate',
  ),
  notifications(
    icon: Icons.notifications_none_rounded,
    titleKey: 'Sign up to get notifications',
    messageKey: 'Get alerts for new messages and updates on your ads.',
    analyticsName: 'notifications',
  ),
  account(
    icon: Icons.person_outline_rounded,
    titleKey: 'Create an account to continue',
    messageKey: 'You need an account for this. Signing up is free.',
    analyticsName: 'account',
  );

  const GuestAction({
    required this.icon,
    required this.titleKey,
    required this.messageKey,
    required this.analyticsName,
  });

  final IconData icon;
  final String titleKey;
  final String messageKey;
  final String analyticsName;
}
