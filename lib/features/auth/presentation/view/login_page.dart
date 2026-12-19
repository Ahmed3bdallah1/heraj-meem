import 'package:awesome_dialog/awesome_dialog.dart';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:heraj_meem/config/feature_flags.dart';
import 'package:heraj_meem/core/service/auth_service.dart';
import 'package:heraj_meem/core/service/google_sign_in_service.dart';
import 'package:heraj_meem/core/service/local_data_manager.dart';
import 'package:heraj_meem/features/root/view/root_view.dart';
import 'package:heraj_meem/gen/assets.gen.dart';
import 'package:heraj_meem/main.dart';
import 'package:heraj_meem/ui/shared_widgets/custom_filled_button.dart';
import 'package:local_auth/local_auth.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../config/app_font.dart';
import '../../../../../helper/responsive.dart';
import '../../../../../ui/shared_widgets/custom_reactive_form_consumer.dart';
import '../../../../../ui/shared_widgets/custom_text_field.dart';
import '../../../../../ui/ui.dart';
import '../../../../../core/errors/failure.dart';
import '../manager/auth_provuder.dart';
import '../view/widgets/country_code_button.dart';
import '../view/widgets/otp_bottom_sheet.dart';
import 'otp_register_page.dart';
import '../../../../ui/shared_widgets/guest/guest_prompt.dart' show startGuestMode;

final securePasswordProvider =
    StateProvider.family.autoDispose<bool, dynamic>((ref, _) => true);
final isRememberProvider = StateProvider.autoDispose<bool>((ref) => false);

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  late final FormGroup formGroup;
  final FocusNode phoneNode = FocusNode();
  bool _googleBusy = false;

  String _googleErrorText(Object e) {
    final code = e is Failure ? e.code : null;
    switch (code) {
      case 'GOOGLE_NOT_CONFIGURED':
        return 'Google sign-in is not available right now. Please use your phone number.'
            .tr;
      case 'GOOGLE_TOKEN_EXPIRED':
        return 'Google sign-in expired, please try again'.tr;
      case 'GOOGLE_EMAIL_UNVERIFIED':
        return 'Please verify your Google email first'.tr;
      case 'GOOGLE_EMAIL_REQUIRED':
        return 'This Google account has no email'.tr;
      case 'ACCOUNT_BANNED':
        return 'This account has been banned'.tr;
      case 'ACCOUNT_SUSPENDED':
        return 'This account has been suspended'.tr;
      case 'RATE_LIMITED':
        return 'Too many requests, try again later'.tr;
      case 'INVALID_GOOGLE_TOKEN':
      case 'FIREBASE_TOKEN_NOT_ACCEPTED':
        return 'Google sign-in failed, please try again'.tr;
    }
    return e is Failure ? e.message : 'Google sign-in failed, please try again'.tr;
  }

  String _appleErrorText(Object e) {
    final code = e is ServerFailure ? e.code : null;
    switch (code) {
      case 'APPLE_AUTH_DISABLED':
        return 'Sign in with Apple is not available yet'.tr;
      case 'ACCOUNT_BANNED':
        return 'This account has been banned'.tr;
      case 'ACCOUNT_SUSPENDED':
        return 'This account has been suspended'.tr;
      case 'RATE_LIMITED':
        return 'Too many requests, try again later'.tr;
      case 'APPLE_VERIFIED_EMAIL_REQUIRED':
        return 'Apple did not share a verified email. Remove Baho from Settings > Apple ID > Sign in with Apple, then try again'
            .tr;
    }
    return e is Failure ? e.message : 'Apple sign-in failed, please try again'.tr;
  }

  Future<void> _appleSignIn() async {
    if (_googleBusy) return;
    setState(() => _googleBusy = true);
    try {
      await ref.read(authNotifierProvider.notifier).appleLogin();
    } catch (e) {
      UIHelper.showGlobalSnackBar(
        text: _appleErrorText(e),
        color: AppColor.danger,
      );
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  Future<void> _googleSignIn() async {
    if (_googleBusy) return;
    setState(() => _googleBusy = true);
    try {
      final result = await GoogleSignInService().signInAndGetIdToken();
      if (result.cancelled) return;
      if (!result.success || result.idToken == null) {
        UIHelper.showGlobalSnackBar(
          text: 'Google sign-in failed, please try again'.tr,
          color: AppColor.danger,
        );
        return;
      }
      // Debug builds only: lets you paste the token into Postman (guide 8.2).
      if (kDebugMode) debugPrint('GOOGLE_ID_TOKEN: ${result.idToken}');
      await ref.read(authNotifierProvider.notifier).socialLogin(result.idToken!);
    } catch (e) {
      UIHelper.showGlobalSnackBar(
        text: _googleErrorText(e),
        color: AppColor.danger,
      );
    } finally {
      if (mounted) setState(() => _googleBusy = false);
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (dataManager.getFingerprintEnabled() &&
          ref.read(userProvider)?.id != null) {
        _localAuth();
      }
    });

    formGroup = FormGroup({
      'country_code': FormControl<String>(
        value: '+966',
        validators: [Validators.required],
      ),
      'phone': FormControl<String>(
        validators: [
          Validators.required,
          Validators.minLength(9),
          Validators.maxLength(15),
        ],
      ),
    });

    super.initState();
  }

  Future<void> _localAuth() async {
    final local = getIt<LocalAuthentication>();
    if (await local.authenticate(localizedReason: "Authenticate To Login".tr)) {
      Get.offAll(() => const RootView());
    }
  }

  @override
  void dispose() {
    super.dispose();
    formGroup.dispose();
    phoneNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    responsiveInit(context);
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: height * 0.4,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  Assets.base.loginHero.path,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(color: AppColor.backGround);
                  },
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withAlpha(0),
                        Colors.black.withAlpha(77),
                      ],
                    ),
                  ),
                ),
                SafeArea(
                  top: false,
                  child: Center(
                      child: Image.asset(
                    Assets.base.logoWhite.path,
                    width: width * .4,
                  )),
                ),
              ],
            ),
          ),
          if (Navigator.canPop(context))
            PositionedDirectional(
              top: MediaQuery.of(context).padding.top + 8,
              start: 8,
              child: IconButton(
                onPressed: () => Get.back(),
                icon: const BackButtonIcon(),
                color: Colors.white,
                tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              ),
            ),
          Positioned(
            top: height * 0.28,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(60)),
              ),
              child: ReactiveForm(
                formGroup: formGroup,
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                      20, 28, 20, 24 + MediaQuery.of(context).padding.bottom),
                  children: [
                    Text(
                      'Welcome!'.tr,
                      style: AppFont.font24w600Black.copyWith(
                        color: AppColor.primary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'Please type your phone number'.tr,
                      style: AppFont.font14W500Black.copyWith(
                        color: const Color(0xff666666),
                      ),
                    ),
                    const Gap(20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CountryCodeButton(formGroup: formGroup),
                        const Gap(8),
                        Expanded(
                          child: CustomTextField(
                            radius: 16,
                            formControlName: "phone",
                            hintText: "Phone Number".tr,
                            inputType: TextInputType.phone,
                            inputFormatter: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            focusNode: phoneNode,
                          ),
                        ),
                      ],
                    ),
                    const Gap(24),
                    CustomReactiveFormValidationConsumer(
                      formGroup: formGroup,
                      builder: (context, _, child) {
                        return Consumer(builder: (context, ref, child) {
                          final isLoading = ref.watch(authNotifierProvider);
                          return CustomFilledButton(
                            isLoading: isLoading,
                            isValid: formGroup.valid,
                            text: "Log In".tr,
                            textSize: 16,
                            radius: 100,
                            color: AppColor.primary,
                            fontColor: Colors.white,
                            onPressed: () async {
                              if (formGroup.valid) {
                                final countryCode =
                                    formGroup.value['country_code'] as String;
                                final phoneNumber =
                                    formGroup.value['phone'] as String;

                                try {
                                  final preLoginResponse = await ref
                                      .read(authNotifierProvider.notifier)
                                      .preLogin({
                                    'phone': phoneNumber,
                                    'countryCode': countryCode,
                                  });
                                  if (preLoginResponse != null &&
                                      preLoginResponse.success) {
                                    if (preLoginResponse.data?.isNewUser ==
                                        true) {
                                      Get.to(() => OtpRegisterPage(
                                            phone: phoneNumber,
                                            countryCode: countryCode,
                                            otpAlreadySent: true,
                                          ));
                                      return;
                                    }
                                    if (!context.mounted) return;
                                    showModalBottomSheet(
                                      context: context,
                                      isScrollControlled: true,
                                      useSafeArea: true,
                                      backgroundColor: Colors.transparent,
                                      builder: (context) => OTPBottomSheet(
                                        phoneNumber: phoneNumber,
                                        countryCode: countryCode,
                                        isLoading: isLoading,
                                        onVerify: (otp) async {
                                          try {
                                            Navigator.pop(context);
                                            await ref
                                                .read(authNotifierProvider
                                                    .notifier)
                                                .login({
                                              'phone': phoneNumber,
                                              'countryCode': countryCode,
                                              'code': otp,
                                            });
                                          } catch (e) {
                                            UIHelper.showAlert(
                                              e.toString(),
                                              type: DialogType.error,
                                            );
                                          }
                                        },
                                        onResend: () async {
                                          try {
                                            await ref
                                                .read(authNotifierProvider
                                                    .notifier)
                                                .preLogin({
                                              'phone': phoneNumber,
                                              'countryCode': countryCode,
                                            });
                                          } catch (e) {
                                            UIHelper.showAlert(
                                              e.toString(),
                                              type: DialogType.error,
                                            );
                                          }
                                        },
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  UIHelper.showAlert(e.toString(),
                                      type: DialogType.error);
                                }
                              } else {
                                formGroup.markAllAsTouched();
                              }
                            },
                          );
                        });
                      },
                    ),
                    const Gap(16),
                    Row(
                      children: [
                        const Expanded(child: Divider(color: Color(0xffE6E6E6))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'Or'.tr,
                            style: AppFont.font14W600Grey2.copyWith(
                              fontSize: 18,
                              color: const Color(0xff666666),
                            ),
                          ),
                        ),
                        const Expanded(child: Divider(color: Color(0xffE6E6E6))),
                      ],
                    ),
                    const Gap(10),
                    Center(
                      child: Text(
                        'Sign up with social media'.tr,
                        style: AppFont.font14W500Black.copyWith(
                          fontSize: 16,
                          color: const Color(0xff1A1A1A),
                        ),
                      ),
                    ),
                    const Gap(12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _SocialCircle(
                          color: Colors.white,
                          bordered: true,
                          child: SvgPicture.asset(
                            Assets.socialMedia.google,
                            width: 20,
                            height: 20,
                          ),
                          onTap: () => _googleSignIn(),
                        ),
                        if (FeatureFlags.appleSignInEnabled &&
                            !kIsWeb &&
                            Platform.isIOS) ...[
                          const Gap(16),
                          _SocialCircle(
                            color: Colors.black,
                            child: SvgPicture.asset(
                              Assets.socialMedia.appleSvg,
                              width: 20,
                              height: 20,
                              colorFilter: const ColorFilter.mode(
                                  Colors.white, BlendMode.srcIn),
                            ),
                            onTap: () => _appleSignIn(),
                          ),
                        ],
                      ],
                    ),
                    const Gap(24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Don't have an account?".tr,
                          style: AppFont.font14W500Black.copyWith(
                            color: const Color(0xff515151),
                          ),
                        ),
                        const Gap(8),
                        GestureDetector(
                          onTap: () => Get.to(() => const OtpRegisterPage()),
                          child: Text(
                            'Sign up'.tr,
                            style: AppFont.font14W600Black.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Guests who opened login from inside the app already
                    // browse as guests, so only offer it on the entry screen.
                    if (!Navigator.canPop(context)) ...[
                      const Gap(16),
                      const _ContinueAsGuestButton(),
                    ],
                    if (dataManager.getFingerprintEnabled() &&
                        ref.watch(userProvider)?.id != null) ...[
                      const Gap(24),
                      Row(
                        children: [
                          Expanded(
                            child: Divider(
                              thickness: 1,
                              color: Colors.grey,
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              "Or Login with fingerprint".tr,
                              style: AppFont.font10w400Black,
                            ),
                          ),
                          Expanded(
                            child: Divider(
                              thickness: 1,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                      const Gap(24),
                      InkWell(
                        onTap: _localAuth,
                        child: Center(
                          child: SvgPicture.asset(
                            Assets.base.eye,
                            width: 48,
                            height: 48,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialCircle extends StatelessWidget {
  const _SocialCircle({
    required this.color,
    required this.child,
    required this.onTap,
    this.bordered = false,
  });

  final Color color;
  final Widget child;
  final VoidCallback onTap;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: bordered ? const Color(0xffEAEAEA) : Colors.transparent,
          ),
        ),
        child: child,
      ),
    );
  }
}

class _ContinueAsGuestButton extends StatelessWidget {
  const _ContinueAsGuestButton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: AppColor.primary.withAlpha(Get.isDarkMode ? 50 : 26),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
            side: BorderSide(color: AppColor.primary.withAlpha(120), width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(25),
            onTap: () async {
              await startGuestMode();
              Get.offAll(() => const RootView());
            },
            child: SizedBox(
              height: 46,
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.visibility_outlined,
                      size: 20, color: AppColor.primary),
                  const Gap(8),
                  Text(
                    'Continue as guest'.tr,
                    style: AppFont.font14W600Primary.copyWith(fontSize: 15),
                  ),
                ],
              ),
            ),
          ),
        ),
        const Gap(6),
        Text(
          'Browse ads without an account'.tr,
          style: AppFont.font12w500Grey2,
        ),
      ],
    );
  }
}
