import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../../config/app_font.dart';

/// Shown when Google sign-in reports REGISTRATION_REQUIRED.
/// Returns the display name to send (empty when Google already supplied one),
/// or null when the user dismisses the sheet.
Future<String?> showGoogleCreateAccountSheet({
  String? googleName,
  String? avatarUrl,
  required bool nameRequired,
  String provider = 'Google',
}) {
  return Get.bottomSheet<String>(
    _CreateAccountSheet(
      provider: provider,
      googleName: googleName,
      avatarUrl: avatarUrl,
      nameRequired: nameRequired,
    ),
    isScrollControlled: true,
  );
}

class _CreateAccountSheet extends StatefulWidget {
  const _CreateAccountSheet({
    required this.provider,
    required this.googleName,
    required this.avatarUrl,
    required this.nameRequired,
  });

  final String provider;
  final String? googleName;
  final String? avatarUrl;
  final bool nameRequired;

  @override
  State<_CreateAccountSheet> createState() => _CreateAccountSheetState();
}

class _CreateAccountSheetState extends State<_CreateAccountSheet> {
  final _name = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _name.text.trim();
    if (widget.nameRequired && (name.length < 2 || name.length > 80)) {
      setState(() => _error = 'Name must be 2-80 characters'.tr);
      return;
    }
    Get.back(result: widget.nameRequired ? name : '');
  }

  @override
  Widget build(BuildContext context) {
    final avatar = widget.avatarUrl;
    return Container(
      decoration: BoxDecoration(
        color: AppColor.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
          24, 24, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (avatar != null && avatar.isNotEmpty)
            CircleAvatar(radius: 32, backgroundImage: NetworkImage(avatar)),
          if (avatar != null && avatar.isNotEmpty) const Gap(16),
          Text('Create new account'.tr,
              style: AppFont.font20W700Black, textAlign: TextAlign.center),
          const Gap(8),
          Text(
            widget.googleName != null && widget.googleName!.isNotEmpty
                ? '${(widget.provider == 'Apple' ? 'No Baho account is linked to this Apple account yet. Continue as' : 'No Baho account is linked to this Google account yet. Continue as').tr} ${widget.googleName}'
                : (widget.provider == 'Apple' ? 'No Baho account is linked to this Apple account yet.' : 'No Baho account is linked to this Google account yet.').tr,
            style: AppFont.font14W500Black.copyWith(color: AppColor.grey2),
            textAlign: TextAlign.center,
          ),
          if (widget.nameRequired) ...[
            const Gap(16),
            TextField(
              controller: _name,
              maxLength: 80,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(
                labelText: 'Your name'.tr,
                errorText: _error,
              ),
              onSubmitted: (_) => _submit(),
            ),
          ],
          const Gap(24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _submit,
              child: Text('Create new account'.tr),
            ),
          ),
          const Gap(8),
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel'.tr),
          ),
        ],
      ),
    );
  }
}
