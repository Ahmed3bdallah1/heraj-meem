import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../main.dart';
import '../../../../core/service/webservice/dio_helper.dart';
import '../../data/data_source/cms_data_source.dart';
import '../../data/models/cms_page_model.dart';

final cmsDataSourceProvider = Provider<CmsDataSource>((ref) {
  return CmsDataSourceImpl(apiService: getIt<ApiService>());
});

final cmsPageProvider = FutureProvider.autoDispose.family<CmsPageModel, String>((ref, slug) async {
  final dataSource = ref.watch(cmsDataSourceProvider);
  return dataSource.getCmsPage(slug);
});

final cmsPrivacyProvider = FutureProvider.autoDispose<CmsPageModel>((ref) async {
  final dataSource = ref.watch(cmsDataSourceProvider);
  return dataSource.getPrivacyPolicy();
});

final cmsTermsProvider = FutureProvider.autoDispose<CmsPageModel>((ref) async {
  final dataSource = ref.watch(cmsDataSourceProvider);
  return dataSource.getTermsOfUse();
});

