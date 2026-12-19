import '../../../../../config/api_path.dart';
import '../../../../../core/service/webservice/dio_helper.dart';
import '../../../../../models/user_model.dart';
import '../../../../core/service/local_data_manager.dart';

String authPhone(Map<String, dynamic> data) {
  final raw = (data['phone'] ?? '').toString().trim();
  if (raw.startsWith('+')) return raw;
  var country =
      (data['countryCode'] ?? data['country_code'] ?? '+966').toString();
  if (!country.startsWith('+')) country = '+$country';
  var local = raw;
  if (local.startsWith('0')) local = local.substring(1);
  return '$country$local';
}

abstract class AuthDataSource {
  Future<UserAuthResponseModel> login(Map<String, dynamic> data);

  Future<UserAuthResponseModel> socialLogin(String idToken,
      {bool create = false, String? displayName});

  Future<AppleChallenge> appleChallenge();

  Future<UserAuthResponseModel> appleLogin({
    required String identityToken,
    required String challengeId,
    bool create = false,
    String? registrationTicket,
    String? fullName,
  });

  Future<void> requestPhone(String phone);

  Future<void> verifyPhone(String phone, String code);

  Future<UserAuthResponseModel> register(Map<String, dynamic> data);

  Future<UserAuthResponseModel> vendorRegister(Map<String, dynamic> data);

  Future<UserAuthResponseModel> selectRole(String role);

  Future<UserModel> getMyProfile();

  Future<bool> logOut();

  Future<bool> deleteAccount();

  Future<PreLoginResponseModel> preLogin(Map<String, dynamic> data);
}

class AuthDataSourceImpl extends AuthDataSource {
  final ApiService apiService;

  AuthDataSourceImpl(this.apiService);

  @override
  Future<UserAuthResponseModel> login(Map<String, dynamic> data) async {
    final displayName = data['displayName']?.toString();
    final res = await apiService.post(
      url: ApiPath.verifyOTP,
      requestBody: {
        'phone': authPhone(data),
        'code': data['code'] ?? data['otp'],
        if (displayName != null && displayName.isNotEmpty)
          'displayName': displayName,
      },
      returnDataOnly: false,
    );
    return _saveSession(res);
  }

  @override
  Future<UserAuthResponseModel> socialLogin(String idToken,
      {bool create = false, String? displayName}) async {
    final res = await apiService.post(
      url: ApiPath.googleLogin,
      requestBody: {
        'idToken': idToken,
        if (create) 'intent': 'CREATE',
        if (create && displayName != null && displayName.trim().length >= 2)
          'displayName': displayName.trim(),
      },
      returnDataOnly: false,
    );

    final data = res['data'] as Map<String, dynamic>?;
    if (data == null) throw Exception('Invalid response: missing data field');

    if (data['status'] == 'REGISTRATION_REQUIRED') {
      final profile = (data['profile'] as Map?) ?? const {};
      return UserAuthResponseModel(
        token: null,
        user: null,
        status: 'REGISTRATION_REQUIRED',
        displayNameRequired: data['displayNameRequired'] == true,
        googleName: profile['displayName'] as String?,
        googleAvatar: profile['avatarUrl'] as String?,
      );
    }

    final session = await _saveSession(res);
    await dataManager.setGoogleLogin(true);
    await dataManager.setGoogleBannerDismissed(false);
    return UserAuthResponseModel(
      token: session.token,
      user: session.user,
      message: session.message,
      status: 'AUTHENTICATED',
      isNewUser: data['isNewUser'] == true,
    );
  }

  @override
  Future<AppleChallenge> appleChallenge() async {
    final res = await apiService.post(
      url: ApiPath.appleChallenge,
      requestBody: <String, dynamic>{},
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>?;
    final id = data?['challengeId'] as String?;
    final nonce = data?['nonce'] as String?;
    if (id == null || nonce == null) {
      throw Exception('Invalid response: missing challenge');
    }
    return AppleChallenge(id, nonce);
  }

  @override
  Future<UserAuthResponseModel> appleLogin({
    required String identityToken,
    required String challengeId,
    bool create = false,
    String? registrationTicket,
    String? fullName,
  }) async {
    final name = fullName?.trim();
    final res = await apiService.post(
      url: ApiPath.appleLogin,
      requestBody: {
        'identityToken': identityToken,
        'challengeId': challengeId,
        if (create) 'intent': 'CREATE',
        if (create && registrationTicket != null)
          'registrationTicket': registrationTicket,
        if (name != null && name.isNotEmpty) 'fullName': name,
      },
      returnDataOnly: false,
    );

    final data = res['data'] as Map<String, dynamic>?;
    if (data == null) throw Exception('Invalid response: missing data field');

    if (data['status'] == 'REGISTRATION_REQUIRED') {
      final profile = (data['profile'] as Map?) ?? const {};
      return UserAuthResponseModel(
        token: null,
        user: null,
        status: 'REGISTRATION_REQUIRED',
        displayNameRequired: data['profileNameRequired'] == true,
        googleName: profile['displayName'] as String?,
        googleAvatar: profile['avatarUrl'] as String?,
        registrationTicket: data['registrationTicket'] as String?,
      );
    }

    final session = await _saveSession(res);
    return UserAuthResponseModel(
      token: session.token,
      user: session.user,
      message: session.message,
      status: 'AUTHENTICATED',
      isNewUser: data['isNewUser'] == true,
    );
  }

  @override
  Future<void> requestPhone(String phone) async {
    await apiService.post(
      url: ApiPath.phoneRequest,
      requestBody: {'phone': phone},
      returnDataOnly: false,
    );
  }

  @override
  Future<void> verifyPhone(String phone, String code) async {
    await apiService.post(
      url: ApiPath.phoneVerify,
      requestBody: {'phone': phone, 'code': code},
      returnDataOnly: false,
    );
  }

  @override
  Future<PreLoginResponseModel> preLogin(Map<String, dynamic> data) async {
    final res = await apiService.post(
      url: ApiPath.sendOTP,
      requestBody: {'phone': authPhone(data)},
      returnDataOnly: false,
    );
    return PreLoginResponseModel.fromJson(Map<String, dynamic>.from(res));
  }

  @override
  Future<UserAuthResponseModel> register(Map<String, dynamic> data) {
    return login(data);
  }

  @override
  Future<UserAuthResponseModel> vendorRegister(
      Map<String, dynamic> data) async {
    final res = await apiService.post(
      url: ApiPath.vendorRegister,
      requestBody: data,
      returnDataOnly: false,
    );

    final responseData = res["data"] as Map<String, dynamic>?;
    if (responseData == null) {
      throw Exception("Invalid response: missing data field");
    }

    final tokens = responseData["tokens"] as Map<String, dynamic>?;
    if (tokens == null) {
      throw Exception("Invalid response: missing tokens field");
    }

    final accessToken = tokens["accessToken"] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception("Invalid response: missing or empty accessToken");
    }

    final refreshToken = tokens["refreshToken"] as String?;

    await dataManager.setToken(accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await dataManager.setRefreshToken(refreshToken);
    }

    final userData = responseData["user"] as Map<String, dynamic>?;
    if (userData == null) {
      throw Exception("Invalid response: missing user field");
    }

    final userId = userData["id"] ?? userData["_id"];
    String userIdString = '';
    if (userId is int) {
      userIdString = userId.toString();
    } else if (userId is String) {
      userIdString = userId;
    } else {
      throw Exception("Invalid response: user ID is missing or invalid");
    }

    await dataManager.setId(userIdString);
    final user = UserModel.fromJson(userData);

    return UserAuthResponseModel(
      message: res["message"] as String? ?? "Vendor registered successfully",
      token: accessToken,
      user: user,
    );
  }

  @override
  Future<UserModel> getMyProfile() async {
    final response =
        await apiService.get(url: ApiPath.getUser, returnDataOnly: true);
    return UserModel.fromJson(Map<String, dynamic>.from(response as Map));
  }

  Future<UserAuthResponseModel> _saveSession(Map<String, dynamic> res) async {
    final responseData = res['data'] as Map<String, dynamic>?;
    if (responseData == null) {
      throw Exception('Invalid response: missing data field');
    }

    final accessToken = responseData['accessToken'] as String?;
    if (accessToken == null || accessToken.isEmpty) {
      throw Exception('Invalid response: missing or empty accessToken');
    }

    final refreshToken = responseData['refreshToken'] as String?;
    await dataManager.setGoogleLogin(false);
    await dataManager.setToken(accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await dataManager.setRefreshToken(refreshToken);
    }

    UserModel user;
    try {
      user = await getMyProfile();
    } catch (_) {
      final userData = responseData['user'] as Map<String, dynamic>?;
      if (userData == null) {
        throw Exception('Invalid response: missing user field');
      }
      user = UserModel.fromJson(userData);
    }

    await dataManager.setId(user.id);
    return UserAuthResponseModel(
      message: res['message'] as String? ?? 'Logged in successfully',
      token: accessToken,
      user: user,
    );
  }

  @override
  Future<bool> logOut() async {
    await apiService.post(url: ApiPath.logOut);
    return true;
  }

  @override
  Future<bool> deleteAccount() async {
    await apiService.post(url: ApiPath.deleteAccount);
    return true;
  }

  @override
  Future<UserAuthResponseModel> selectRole(String role) async {
    final res = await apiService.post(
      url: ApiPath.selectRole,
      requestBody: {'role': role},
      returnDataOnly: false,
    );

    final responseData = res["data"] as Map<String, dynamic>?;
    if (responseData == null) {
      throw Exception("Invalid response: missing data field");
    }

    final userData = responseData["user"] as Map<String, dynamic>?;
    if (userData == null) {
      throw Exception("Invalid response: missing user field");
    }

    final userId = userData["id"] ?? userData["_id"];
    String userIdString = '';
    if (userId is int) {
      userIdString = userId.toString();
    } else if (userId is String) {
      userIdString = userId;
    } else {
      throw Exception("Invalid response: user ID is missing or invalid");
    }

    await dataManager.setId(userIdString);
    final user = UserModel.fromJson(userData);

    return UserAuthResponseModel(
      message: res["message"] as String? ?? "Role selected successfully",
      token: null,
      user: user,
    );
  }
}
