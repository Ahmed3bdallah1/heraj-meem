import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' as gg;
import '../../features/auth/presentation/view/login_page.dart';
import '../../features/splash/controllers/splash_controller.dart';
import '../../main.dart';
import '../service/local_data_manager.dart';
import '../service/webservice/dio_helper.dart';

class GeneralError extends Failure {
  GeneralError(e, [String? text])
      : super(text ?? e?.toString() ?? 'There was an Error, Please try again');
}

class StopFailure extends Failure {
  StopFailure([String? reason])
      : super(reason ?? 'There was an Error, Please try again');
}

class ServerFailure extends Failure {
  ServerFailure(super.message, {super.code, this.statusCode});

  final int? statusCode;

  factory ServerFailure.fromDioError(DioException e) {
    logger.e(e.response);
    final isGoogleAuth =
        e.requestOptions.path.contains('auth/google');
    if (e.response?.statusCode == 401 && !isGoogleAuth) {
      dataManager.removeLoggedUser();
      if (gg.Get.currentRoute != "/$LoginPage") {
        gg.Get.snackbar("Session Expired".tr, "Please login again".tr);
        gg.Get.offAll(() => const LoginPage());
      }
    }
    if (e.type == DioExceptionType.connectionError &&
        e.error is SocketException) {
      providerContainer.read(hasInternetProvider2.notifier).state = false;
    }

    return switch (e.type) {
      DioExceptionType.badResponse => ServerFailure.fromResponse(e.response),
      _ => ServerFailure(e.message ?? 'Something went wrong'),
    };
  }

  static String getMessage(int? code) {
    switch (code) {
      case 400:
        return 'Bad Request';
      case 401:
        return "No active account found with the given credentials";
      case 403:
        return "You are not authorized to access this endpoint";
      case 404:
        return "The endpoint you are trying to access is not found";
      case 406:
        return "Code Expired or not correct";
      case 500:
        return "Something went wrong";
      case 503:
        return "Service is unavailable";
      default:
        return "Something went wrong";
    }
  }

  factory ServerFailure.fromResponse(Response<dynamic>? response) {
    String error;
    String? code;

    final body = response?.data;
    final data = body is Map ? body : const {};
    final envelope = data['error'] is Map ? data['error'] as Map : null;
    code = envelope?['code'] is String ? envelope!['code'] as String : null;

    if (envelope?['message'] is String) {
      error = envelope!['message'] as String;
    } else if (data['errors'] is String) {
      error = data['errors'] as String;
    } else if (data['message'] is String) {
      error = data['message'] as String;
    } else {
      error = getMessage(response?.statusCode);
    }
    return ServerFailure(error,
        code: code, statusCode: response?.statusCode);
  }
}

abstract class Failure {
  final String message;
  final String? code;

  Failure(this.message, {this.code});

  @override
  String toString() {
    return message;
  }
}
