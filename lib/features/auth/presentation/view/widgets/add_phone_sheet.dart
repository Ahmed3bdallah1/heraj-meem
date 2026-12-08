import 'dart:async';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../../config/app_font.dart';
import '../../../../../config/feature_flags.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/service/auth_service.dart';
import '../../../../../core/service/local_data_manager.dart';
import '../../../../../main.dart';
import '../../../data/data_sources/auth_data_source.dart';
import '../../../domain/repositories/auth_repo.dart';
import '../../../domain/use_cases/login_user_use_case.dart';

/// Opened when an action needs a verified phone (403 PHONE_VERIFICATION_REQUIRED).
/// While [FeatureFlags.addPhoneEnabled] is false it only explains that the
/// feature is not available yet.
Future<void> showAddPhoneSheet() async {
  if (!FeatureFlags.addPhoneEnabled) {
    await Get.defaultDialog(
      title: 'Phone number required'.tr,
      middleText:
          'A verified phone number is required for this action. Adding a phone number is not available yet.'
              .tr,
      textConfirm: 'OK'.tr,
      onConfirm: () => Get.back(),
    );
    return;
  }
  await Get.bottomSheet(const _AddPhoneSheet(), isScrollControlled: true);
}

/// True when [failure] is the backend's "verified phone required" answer.
bool isPhoneVerificationRequired(Object? failure) =>
    failure is ServerFailure && failure.code == 'PHONE_VERIFICATION_REQUIRED';

class _AddPhoneSheet extends StatefulWidget {
  const _AddPhoneSheet();

  @override
  State<_AddPhoneSheet> createState() => _AddPhoneSheetState();
}

class _AddPhoneSheetState extends State<_AddPhoneSheet> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  int _resendIn = 0;
  String? _error;
  Timer? _timer;

  String get _fullPhone =>
      authPhone({'phone': _phone.text, 'countryCode': '+966'});

  @override
  void dispose() {
    _timer?.cancel();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  String _messageFor(Failure f) {
    switch (f.code) {
      case 'FEATURE_DISABLED':
        return 'Adding a phone number is not available yet'.tr;
      case 'PHONE_IN_USE':
        return 'This number is registered to another account'.tr;
      case 'PHONE_ALREADY_SET':
        return 'This account already has a phone number'.tr;
      case 'INVALID_OTP':
        return 'Invalid or expired code'.tr;
      case 'OTP_RATE_LIMITED':
      case 'RATE_LIMITED':
        return 'Too many requests, try again later'.tr;
      default:
        return f.message;
    }
  }

  Future<void> _request() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await getIt<RequestPhoneUseCase>().call(_fullPhone);
    if (!mounted) return;
    res.fold(
      (l) => setState(() => _error = _messageFor(l)),
      (_) {
        setState(() {
          _codeSent = true;
          _resendIn = 30;
        });
        _timer?.cancel();
        _timer = Timer.periodic(const Duration(seconds: 1), (t) {
          if (!mounted) return t.cancel();
          setState(() => _resendIn--);
          if (_resendIn <= 0) t.cancel();
        });
      },
    );
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final res = await getIt<VerifyPhoneUseCase>()
        .call({'phone': _fullPhone, 'code': _code.text.trim()});
    if (!mounted) return;
    final failure = res.fold<Failure?>((l) => l, (_) => null);
    if (failure != null) {
      setState(() {
        _error = _messageFor(failure);
        _busy = false;
      });
      return;
    }
    final profile = await getIt<AuthRepo>().getMyProfile();
    await profile.fold((_) async {}, (user) async {
      await dataManager.setUser(user);
      providerContainer.read(userProvider.notifier).state = user;
    });
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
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
          Text('Add your phone number'.tr, style: AppFont.font20W700Black),
          const Gap(16),
          TextField(
            controller: _phone,
            enabled: !_codeSent,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Phone number'.tr,
              prefixText: '+966 ',
            ),
          ),
          if (_codeSent) ...[
            const Gap(12),
            TextField(
              controller: _code,
              keyboardType: TextInputType.number,
              maxLength: 6,
              decoration: InputDecoration(labelText: 'Verification code'.tr),
            ),
          ],
          if (_error != null) ...[
            const Gap(8),
            Text(_error!, style: TextStyle(color: AppColor.danger)),
          ],
          const Gap(16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _busy ? null : (_codeSent ? _verify : _request),
              child: Text(_codeSent ? 'Verify'.tr : 'Send code'.tr),
            ),
          ),
          if (_codeSent)
            TextButton(
              onPressed: (_busy || _resendIn > 0) ? null : _request,
              child: Text(_resendIn > 0
                  ? '${'Resend code'.tr} ($_resendIn)'
                  : 'Resend code'.tr),
            ),
        ],
      ),
    );
  }
}
