import 'package:heraj_meem/features/profile/presentation/view/widgets/edit_profile_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:heraj_meem/core/service/auth_service.dart';
import 'package:heraj_meem/features/profile/presentation/view/widgets/edit_personal_info.dart';
import 'package:heraj_meem/models/user_model.dart';
import 'package:heraj_meem/features/store/presentation/view/widgets/all_top_stores/animated_background.dart';
import 'package:reactive_forms/reactive_forms.dart';
import '../../../../../config/app_color.dart';
import '../../../../../config/app_font.dart';
import '../../../../../helper/map_not_equals_validator.dart';
import '../../../../../helper/phone_validation_mixin.dart';
import 'widgets/edit_profile_confirm_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen>
    with PhoneValidationMixin, TickerProviderStateMixin {
  late final FormGroup formGroup;
  UserModel? _initialUser;
  bool _phoneOptional = false;
  final nameFocus = FocusNode();
  final phoneFocus = FocusNode();
  final emailFocus = FocusNode();
  final bioFocus = FocusNode();
  late AnimationController _backgroundAnimationController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _initialUser = ref.read(userProvider);
    _initializeForm();
    _backgroundAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 25),
    )..repeat();
  }

  void _initializeForm() {
    final user = _initialUser;
    // Social-login accounts have no phone yet; let them add one (optional).
    _phoneOptional = (user?.phone ?? '').isEmpty;
    final phoneParts = splitStoredPhone(user?.phone, user?.countryCode);
    formGroup = FormGroup({
      'name': FormControl<String>(
        validators: [Validators.required],
        value: user?.name ?? '',
      ),
      'avatar': FormControl<String>(
        validators: [],
        value: user?.image,
      ),
      'phone': FormControl<String>(
        validators: [if (!_phoneOptional) Validators.required],
        value: phoneParts.local,
      ),
      'countryCode': FormControl<String>(
        validators: [Validators.required],
        value: phoneParts.code,
      ),
      'email': FormControl<String>(
        value: user?.email ?? '',
        validators: [
          if ((user?.email ?? '').isNotEmpty) Validators.required,
          Validators.email,
        ],
      ),
      'bio': FormControl<String>(
        value: user?.bio ?? '',
      ),
    });

    _setupPhoneValidation();

    // An existing phone is the account identity and can't be changed here;
    // accounts without one (social login) can add it.
    if (!_phoneOptional) {
      formGroup.control('phone').markAsDisabled();
      formGroup.control('countryCode').markAsDisabled();
    }

    formGroup.setValidators([
      MapNotEqualsValidator(Map.from(formGroup.value)),
    ], autoValidate: true);
  }

  void _setupPhoneValidation() {
    final phoneControl = formGroup.control('phone');
    final countryCodeControl = formGroup.control('countryCode');

    countryCodeControl.valueChanges.listen((_) {
      final phoneLength =
          getPhoneLengthForCountryCode(countryCodeControl.value);
      phoneControl.setValidators(_phoneValidators(phoneLength));
      phoneControl.updateValueAndValidity();
    });

    final initialPhoneLength =
        getPhoneLengthForCountryCode(countryCodeControl.value);
    if (initialPhoneLength != null) {
      phoneControl.setValidators(_phoneValidators(initialPhoneLength));
    }
  }

  List<Validator<dynamic>> _phoneValidators(int? length) {
    if (!_phoneOptional) {
      return [
        Validators.required,
        if (length != null) ...[
          Validators.minLength(length),
          Validators.maxLength(length),
        ],
      ];
    }
    // Optional: empty is fine, but a typed number must have the right length.
    return [
      Validators.delegate((control) {
        final value = (control.value ?? '').toString();
        if (value.isEmpty || length == null || value.length == length) {
          return null;
        }
        return {'phoneLength': true};
      }),
    ];
  }

  @override
  void dispose() {
    nameFocus.dispose();
    phoneFocus.dispose();
    emailFocus.dispose();
    bioFocus.dispose();
    formGroup.dispose();
    _backgroundAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userId = ref.watch(userProvider.select((user) => user?.id));
    return Scaffold(
      body: Stack(
        children: [
          AnimatedBackground(
            animation: _backgroundAnimationController,
          ),
          CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Animated AppBar
              SliverAppBar(
                expandedHeight: 120,
                floating: true,
                pinned: true,
                elevation: 0,
                backgroundColor: Colors.transparent,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColor.white.withAlpha(230),
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(10),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_rounded,
                      color: AppColor.black,
                    ),
                    onPressed: () => Get.back(),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 16, bottom: 16),
                  title: Text(
                    "Profile".tr,
                    style: AppFont.font20W700Black,
                  ),
                  centerTitle: false,
                ),
              ),
              // Content
              SliverToBoxAdapter(
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                    child: ReactiveForm(
                      formGroup: formGroup,
                      child: Column(
                        children: [
                          EditProfileImageWidget(
                            ref: ref,
                            formGroup: formGroup,
                          ),
                          const Gap(10),
                          Text(
                            "ID: #${userId ?? ''}",
                            style: AppFont.subLabelTextField
                                .copyWith(fontWeight: FontWeight.bold),
                          ),
                          const Gap(10),
                          EditPersonalInfo(
                            formGroup: formGroup,
                            phoneValidationMixin: this,
                            nameFocus: nameFocus,
                            phoneFocus: phoneFocus,
                            emailFocus: emailFocus,
                            bioFocus: bioFocus,
                          ),
                          Gap(MediaQuery.of(context).padding.bottom + 100),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          // Floating Save Button
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).padding.bottom + 16,
                left: 12,
                right: 12,
                top: 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.white.withAlpha(0),
                    Colors.white,
                    Colors.white,
                  ],
                ),
              ),
              child: EditProfileConfirmButton(formGroup: formGroup),
            ),
          ),
        ],
      ),
    );
  }
}
