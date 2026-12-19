import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../../core/errors/failure.dart';
import '../../../../../models/user_model.dart';
import '../../domain/repositories/auth_repo.dart';
import '../data_sources/auth_data_source.dart';

class AuthRepoImpl extends AuthRepo {
  final AuthDataSource dataSource;

  AuthRepoImpl(this.dataSource);

  @override
  Future<Either<Failure, UserAuthResponseModel>> login(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.login(data);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> register(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.register(data);
      return Right(res);
    } catch (e) {
      print(e);
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> vendorRegister(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.vendorRegister(data);
      return Right(res);
    } catch (e) {
      print(e);
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> selectRole(String role) async {
    try {
      final res = await dataSource.selectRole(role);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserModel>> getMyProfile() async {
    try {
      final res = await dataSource.getMyProfile();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, PreLoginResponseModel>> preLogin(
      Map<String, dynamic> data) async {
    try {
      final res = await dataSource.preLogin(data);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> logOut() async {
    try {
      final res = await dataSource.logOut();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> deleteAccount() async {
    try {
      final res = await dataSource.deleteAccount();
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, AppleChallenge>> appleChallenge() async {
    try {
      return Right(await dataSource.appleChallenge());
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> appleLogin({
    required String identityToken,
    required String challengeId,
    bool create = false,
    String? registrationTicket,
    String? fullName,
  }) async {
    try {
      return Right(await dataSource.appleLogin(
        identityToken: identityToken,
        challengeId: challengeId,
        create: create,
        registrationTicket: registrationTicket,
        fullName: fullName,
      ));
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, UserAuthResponseModel>> socialLogin(String idToken,
      {bool create = false, String? displayName}) async {
    try {
      final res = await dataSource.socialLogin(idToken,
          create: create, displayName: displayName);
      return Right(res);
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      } else {
        return Left(GeneralError(e));
      }
    }
  }

  @override
  Future<Either<Failure, bool>> requestPhone(String phone) async {
    try {
      await dataSource.requestPhone(phone);
      return const Right(true);
    } catch (e) {
      return Left(e is DioException
          ? ServerFailure.fromDioError(e)
          : GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, bool>> verifyPhone(String phone, String code) async {
    try {
      await dataSource.verifyPhone(phone, code);
      return const Right(true);
    } catch (e) {
      return Left(e is DioException
          ? ServerFailure.fromDioError(e)
          : GeneralError(e));
    }
  }
}
