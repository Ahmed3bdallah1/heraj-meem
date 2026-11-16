import '../../../../config/api_path.dart';
import '../../../../core/service/webservice/dio_helper.dart';
import '../models/cms_page_model.dart';

abstract class CmsDataSource {
  Future<CmsPageModel> getCmsPage(String slug);
  Future<CmsPageModel> getPrivacyPolicy();
  Future<CmsPageModel> getTermsOfUse();
}

class CmsDataSourceImpl implements CmsDataSource {
  final ApiService apiService;

  CmsDataSourceImpl({required this.apiService});

  @override
  Future<CmsPageModel> getCmsPage(String slug) async {
    final res = await apiService.get(
      url: ApiPath.cmsPage(slug),
      returnDataOnly: false,
    );
    final data = res['data'] as Map<String, dynamic>? ?? {};
    return CmsPageModel.fromJson(data);
  }

  @override
  Future<CmsPageModel> getPrivacyPolicy() async {
    return getCmsPage('privacy');
  }

  @override
  Future<CmsPageModel> getTermsOfUse() async {
    return getCmsPage('terms');
  }
}

