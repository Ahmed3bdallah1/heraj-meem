import 'package:flutter/foundation.dart';
import '../../../../config/api_path.dart';
import '../../../../core/service/local_data_manager.dart';
import '../../../../core/service/webservice/dio_helper.dart';
import '../../../../models/user_model.dart';
import '../models/support_ticket_model.dart';

abstract class SupportDataSource {
  Future<PublicContactModel> getPublicContact();
  Future<List<SupportTicketModel>> getTickets();
  Future<SupportTicketModel> getTicketDetails(String id);
  Future<SupportTicketModel> createTicket({
    required String subject,
    required String category,
    required String body,
    String priority = 'MEDIUM',
  });
  Future<TicketMessageModel> replyToTicket(String id, String body);
  Future<String?> ensureSupportAuth();
}

class SupportDataSourceImpl implements SupportDataSource {
  final ApiService apiService;

  SupportDataSourceImpl({required this.apiService});

  @override
  Future<String?> ensureSupportAuth() async {
    final existingToken = dataManager.getToken();
    if (existingToken != null && existingToken.isNotEmpty) {
      return existingToken;
    }

    try {
      final res = await apiService.post(
        url: ApiPath.verifyOTP,
        requestBody: {
          'phone': '1090064804',
          'country_code': '+20',
          'code': '123456',
          'displayName': 'Support User',
        },
        returnDataOnly: false,
      );

      final data = res['data'] as Map<String, dynamic>?;
      if (data != null) {
        final accessToken = data['accessToken']?.toString();
        final refreshToken = data['refreshToken']?.toString();
        final userData = data['user'] as Map<String, dynamic>?;

        if (accessToken != null && accessToken.isNotEmpty) {
          await dataManager.setToken(accessToken);
          if (refreshToken != null) {
            await dataManager.setRefreshToken(refreshToken);
          }
          if (userData != null) {
            try {
              await dataManager.setUser(UserModel.fromJson(userData));
            } catch (e) {
              debugPrint('Error saving support user model: $e');
            }
          }
          return accessToken;
        }
      }
    } catch (e) {
      debugPrint('ensureSupportAuth error: $e');
    }
    return null;
  }

  @override
  Future<PublicContactModel> getPublicContact() async {
    final res = await apiService.get(
      url: ApiPath.publicContact,
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return PublicContactModel.fromJson(data);
  }

  @override
  Future<List<SupportTicketModel>> getTickets() async {
    await ensureSupportAuth();
    final res = await apiService.get(
      url: ApiPath.supportTickets,
      returnDataOnly: false,
    );
    final rawList = res['data'];
    if (rawList is List) {
      return rawList
          .map((item) => SupportTicketModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  @override
  Future<SupportTicketModel> getTicketDetails(String id) async {
    await ensureSupportAuth();
    final res = await apiService.get(
      url: ApiPath.supportTicketDetails(id),
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return SupportTicketModel.fromJson(data);
  }

  @override
  Future<SupportTicketModel> createTicket({
    required String subject,
    required String category,
    required String body,
    String priority = 'MEDIUM',
  }) async {
    await ensureSupportAuth();
    final res = await apiService.post(
      url: ApiPath.supportTickets,
      requestBody: {
        'subject': subject.trim(),
        'category': category.trim(),
        'body': body.trim(),
        'priority': priority,
      },
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return SupportTicketModel.fromJson(data);
  }

  @override
  Future<TicketMessageModel> replyToTicket(String id, String body) async {
    await ensureSupportAuth();
    final res = await apiService.post(
      url: ApiPath.supportTicketReply(id),
      requestBody: {
        'body': body.trim(),
      },
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return TicketMessageModel.fromJson(data);
  }
}

