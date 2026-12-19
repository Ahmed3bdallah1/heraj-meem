import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:heraj_meem/core/service/location_service/location_provider.dart';
import 'package:heraj_meem/features/auth/presentation/view/widgets/location_request_bottom_sheet.dart';
import 'package:heraj_meem/models/user_model.dart';
// import 'package:flutter_firebase_chat/flutter_firebase_chat.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/service/auth_service.dart';
import '../../../../../core/service/apple_sign_in_service.dart';
import '../../../../../core/service/google_sign_in_service.dart';
import '../../../../../core/service/local_data_manager.dart';
import '../../../../../core/service/fcm_token_service.dart';
import '../../../../../main.dart';
import '../../../verify/domain/repositories/verification_repo.dart';
import '../../../verify/presentation/pages/verify_view.dart';
import '../../../root/view/root_view.dart';
import '../../domain/use_cases/login_user_use_case.dart';
import '../../domain/use_cases/register_user_use_case.dart';
import '../view/widgets/google_create_account_sheet.dart';
import '../../../onboarding/view/get_started_screen.dart';
import '../../../../ui/shared_widgets/guest/guest_prompt.dart' show GuestReturnRoute;

final authNotifierProvider =
    StateNotifierProvider.autoDispose<AuthNotifier, bool>((ref) {
  return AuthNotifier(ref);
});

final isLoadingProvider = StateProvider.autoDispose<bool>((ref) => false);

class AuthNotifier extends StateNotifier<bool> {
  AuthNotifier(this.ref) : super(false);
  Ref ref;

  Future login(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<LoginUserUseCase>().call(data);
      res.fold((l) {
        throw l;
      }, (r) {
        handleUser(r, null, data);
      });
    } finally {
      state = false;
    }
  }

  Future register(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<RegisterUserUseCase>().call(data);
      res.fold((l) {
        throw l;
      }, (r) {
        handleUser(r, null, data, checkIsVerified: false);
      });
    } finally {
      state = false;
    }
  }

  Future vendorRegister(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<VendorRegisterUserUseCase>().call(data);
      res.fold((l) {
        throw l;
      }, (r) {
        handleVendorUser(r, data);
      });
    } finally {
      state = false;
    }
  }

  Future<PreLoginResponseModel?> preLogin(Map<String, dynamic> data) async {
    state = true;
    try {
      final res = await getIt<PreLoginUserUseCase>().call(data);
      return res.fold((l) {
        throw l;
      }, (r) {
        return r;
      });
    } finally {
      state = false;
    }
  }

  /// Google sign-in. [idToken] is the Google ID token.
  /// Returns normally on cancel; throws a [Failure] on errors.
  Future socialLogin(String idToken) async {
    state = true;
    try {
      final first = (await getIt<SocialLoginUserUseCase>()
              .call(SocialLoginParams(idToken)))
          .fold((l) => throw l, (r) => r);

      if (!first.registrationRequired) {
        await handleUser(first, null, {}, checkIsVerified: true);
        return;
      }

      // Unknown Google identity: nothing was created yet. Ask first.
      state = false;
      final name = await showGoogleCreateAccountSheet(
        googleName: first.googleName,
        avatarUrl: first.googleAvatar,
        nameRequired: first.displayNameRequired,
      );
      if (name == null) return;

      state = true;
      final fresh = await GoogleSignInService().getFreshIdToken();
      if (fresh.cancelled) return;
      if (!fresh.success || fresh.idToken == null) {
        throw GeneralError(null, fresh.error);
      }
      final created = (await getIt<SocialLoginUserUseCase>().call(
        SocialLoginParams(fresh.idToken!, create: true, displayName: name),
      ))
          .fold((l) => throw l, (r) => r);
      await handleUser(created, null, {}, checkIsVerified: true);
    } finally {
      state = false;
    }
  }

  /// Sign in with Apple (iOS). Flow per the Baho Apple guide: challenge ->
  /// native sheet (hashed nonce) -> login; unknown identities confirm first and
  /// are re-sent with the same token and challenge plus the registration ticket.
  /// Returns normally on cancel; throws a [Failure] on errors.
  Future appleLogin() async {
    state = true;
    try {
      final challenge = (await getIt<AppleChallengeUseCase>().call())
          .fold((l) => throw l, (r) => r);

      final apple = await AppleSignInService()
          .signIn(rawNonce: challenge.nonce);
      if (apple.cancelled) return;
      if (!apple.success || apple.idToken == null) {
        throw GeneralError(null, apple.error);
      }

      final first = (await getIt<AppleLoginUseCase>().call(AppleLoginParams(
        apple.idToken!,
        challenge.challengeId,
        fullName: apple.fullName,
      )))
          .fold((l) => throw l, (r) => r);

      if (!first.registrationRequired) {
        await handleUser(first, null, {}, checkIsVerified: true);
        return;
      }

      state = false;
      final name = await showGoogleCreateAccountSheet(
        googleName: first.googleName ?? apple.fullName,
        avatarUrl: first.googleAvatar,
        nameRequired: first.displayNameRequired && apple.fullName == null,
        provider: 'Apple',
      );
      if (name == null) return;

      state = true;
      final created = (await getIt<AppleLoginUseCase>().call(AppleLoginParams(
        apple.idToken!,
        challenge.challengeId,
        create: true,
        registrationTicket: first.registrationTicket,
        fullName: name.isNotEmpty ? name : apple.fullName,
      )))
          .fold((l) => throw l, (r) => r);
      await handleUser(created, null, {}, checkIsVerified: true);
    } finally {
      state = false;
    }
  }

  Future<void> handleUser(UserAuthResponseModel? user,
      PreAuthResponseModel? preAuth, Map<String, dynamic> data,
      {bool checkIsVerified = false}) async {
    state = true;
    try {
      if (preAuth != null) {
        return Get.offAll(() => VerifyView(
                repo: getIt<VerificationRepo>(
              param1: data["email"],
            )));
      }
      if (user != null) {
        final locationDetails = await showLocationRequestBottomSheet();
        if (user.token != null && user.user != null) {
          await dataManager.setUser(user.user!);
          await dataManager.setToken(user.token!);

          // try {
          //   final uploader = FirestoreDataUploader();
          //   final userData = {
          //     "_id": user.user!.id,
          //     "id": user.user!.id,
          //     "phone": user.user?.phone ?? "",
          //     "countryCode": user.user?.countryCode ?? "",
          //     "role": user.user?.role ?? "",
          //     "name": user.user?.name ?? "",
          //     "email": user.user?.email ?? "",
          //     "avatar": user.user?.image ?? "",
          //     "isVerified": user.user?.isVerified ?? false,
          //     "isProfileComplete": user.user?.isProfileComplete ?? false,
          //   };
          //   await uploader.initUserDataIfNotExists(
          //     userData: userData,
          //     createChatRoom: true,
          //     createSampleMessages: true,
          //   );
          // } catch (e) {
          //   print("Error uploading user to Firestore: $e");
          // }
        }
        ref.read(userProvider.notifier).state = user.user;
        if (locationDetails != null) {
          Future.microtask(() {
            ref.invalidate(fetchLocationDetailsProvider);
          });
        }

        try {
          await getIt<FCMTokenService>().registerFCMToken();
        } catch (e) {
          print('Error registering FCM token: $e');
        }

        // A guest who signed up from the create-account dialog goes back to
        // the screen they were on instead of being reset to Home.
        if (GuestReturnRoute.returnIfPending()) return;
        return Get.offAll(() => const RootView());
      }
    } finally {
      state = false;
    }
  }

  Future<void> handleVendorUser(
      UserAuthResponseModel user, Map<String, dynamic> data) async {
    state = true;
    try {
      final locationDetails = await showLocationRequestBottomSheet();
      if (user.token != null && user.user != null) {
        await dataManager.setUser(user.user!);
        await dataManager.setToken(user.token!);

        // Set vendor flow to true
        await dataManager.setVendorFlow(true);

        // try {
        //   final uploader = FirestoreDataUploader();
        //   final userData = {
        //     "_id": user.user!.id,
        //     "id": user.user!.id,
        //     "phone": user.user?.phone ?? "",
        //     "countryCode": user.user?.countryCode ?? "",
        //     "role": user.user?.role ?? "",
        //     "name": user.user?.name ?? "",
        //     "email": user.user?.email ?? "",
        //     "avatar": user.user?.image ?? "",
        //     "isVerified": user.user?.isVerified ?? false,
        //     "isProfileComplete": user.user?.isProfileComplete ?? false,
        //   };
        //   await uploader.initUserDataIfNotExists(
        //     userData: userData,
        //     createChatRoom: true,
        //     createSampleMessages: true,
        //   );
        // } catch (e) {
        //   print("Error uploading user to Firestore: $e");
        // }
      }
      ref.read(userProvider.notifier).state = user.user;
      if (locationDetails != null) {
        Future.microtask(() {
          ref.invalidate(fetchLocationDetailsProvider);
        });
      }

      try {
        await getIt<FCMTokenService>().registerFCMToken();
      } catch (e) {
        print('Error registering FCM token: $e');
      }

      if (GuestReturnRoute.returnIfPending()) return;
      return Get.offAll(() => const RootView());
    } finally {
      state = false;
    }
  }
}

final fingerprintControllerProvider = StateProvider.autoDispose<bool>((ref) {
  return dataManager.getFingerprintEnabled();
});
