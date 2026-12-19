import 'package:fpdart/fpdart.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';

abstract class AuthRepo {
  Future<Either<Failure, UserAuthResponseModel>> login(
      Map<String, dynamic> data);
  Future<Either<Failure, UserAuthResponseModel>> socialLogin(String idToken,
      {bool create = false, String? displayName});

  Future<Either<Failure, AppleChallenge>> appleChallenge();

  Future<Either<Failure, UserAuthResponseModel>> appleLogin({
    required String identityToken,
    required String challengeId,
    bool create = false,
    String? registrationTicket,
    String? fullName,
  });

  Future<Either<Failure, bool>> requestPhone(String phone);

  Future<Either<Failure, bool>> verifyPhone(String phone, String code);

  Future<Either<Failure, bool>> logOut();

  Future<Either<Failure, bool>> deleteAccount();

  Future<Either<Failure, UserAuthResponseModel>> register(
      Map<String, dynamic> data);

  Future<Either<Failure, UserAuthResponseModel>> vendorRegister(
      Map<String, dynamic> data);

  Future<Either<Failure, UserAuthResponseModel>> selectRole(String role);

  Future<Either<Failure, PreLoginResponseModel>> preLogin(
      Map<String, dynamic> data);

  Future<Either<Failure, UserModel>> getMyProfile();
}
