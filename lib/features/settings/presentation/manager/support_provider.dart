import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../../core/service/webservice/dio_helper.dart';
import '../../data/data_source/support_data_source.dart';
import '../../data/models/support_ticket_model.dart';

final supportDataSourceProvider = Provider<SupportDataSource>((ref) {
  return SupportDataSourceImpl(apiService: getIt<ApiService>());
});

final publicContactProvider = FutureProvider.autoDispose<PublicContactModel>((ref) async {
  final dataSource = ref.watch(supportDataSourceProvider);
  return dataSource.getPublicContact();
});

final supportTicketsProvider = FutureProvider.autoDispose<List<SupportTicketModel>>((ref) async {
  final dataSource = ref.watch(supportDataSourceProvider);
  return dataSource.getTickets();
});

final ticketDetailsProvider = FutureProvider.autoDispose.family<SupportTicketModel, String>((ref, id) async {
  final dataSource = ref.watch(supportDataSourceProvider);
  return dataSource.getTicketDetails(id);
});

