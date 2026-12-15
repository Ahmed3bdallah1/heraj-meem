import 'package:fpdart/fpdart.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../core/use_cases/use_case.dart';
import '../../../../../models/user_model.dart';
import '../repositories/auth_repo.dart';

class LoginUserUseCase
    extends UseCaseParam<UserAuthResponseModel, Map<String, dynamic>> {
  final AuthRepo authRepo;

  LoginUserUseCase(this.authRepo);

  @override
  Future<Either<Failure, UserAuthResponseModel>> call(
      Map<String, dynamic> param) {
    return authRepo.login(param);
  }
}

class LogOutUserUseCase extends UseCaseNoParam<bool> {
  final AuthRepo authRepo;

  LogOutUserUseCase(this.authRepo);

  @override
  Future<Either<Failure, bool>> call([void param]) {
    return authRepo.logOut();
  }
}

class DeleteAccountUseCase extends UseCaseNoParam<bool> {
  final AuthRepo authRepo;

  DeleteAccountUseCase(this.authRepo);

  @override
  Future<Either<Failure, bool>> call([void param]) {
    return authRepo.deleteAccount();
  }
}

class PreLoginUserUseCase
    extends UseCaseParam<PreLoginResponseModel, Map<String, dynamic>> {
  final AuthRepo authRepo;

  PreLoginUserUseCase(this.authRepo);

  @override
  Future<Either<Failure, PreLoginResponseModel>> call(
      Map<String, dynamic> param) {
    return authRepo.preLogin(param);
  }
}


class SocialLoginParams {
  final String idToken;
  final bool create;
  final String? displayName;
  final String provider;

  const SocialLoginParams(this.idToken,
      {this.create = false, this.displayName, this.provider = 'google'});
}

class SocialLoginUserUseCase
    extends UseCaseParam<UserAuthResponseModel, SocialLoginParams> {
  final AuthRepo authRepo;

  SocialLoginUserUseCase(this.authRepo);

  @override
  Future<Either<Failure, UserAuthResponseModel>> call(SocialLoginParams param) {
    return authRepo.socialLogin(param.idToken,
        create: param.create,
        displayName: param.displayName,
        provider: param.provider);
  }
}

class RequestPhoneUseCase extends UseCaseParam<bool, String> {
  final AuthRepo authRepo;

  RequestPhoneUseCase(this.authRepo);

  @override
  Future<Either<Failure, bool>> call(String phone) =>
      authRepo.requestPhone(phone);
}

class VerifyPhoneUseCase extends UseCaseParam<bool, Map<String, String>> {
  final AuthRepo authRepo;

  VerifyPhoneUseCase(this.authRepo);

  @override
  Future<Either<Failure, bool>> call(Map<String, String> p) =>
      authRepo.verifyPhone(p['phone']!, p['code']!);
}
