import 'package:dio/dio.dart';

class CmsService {
  final Dio _dio = Dio();
  final String _baseUrl = 'http://154.41.209.93:4081';

  Future<Map<String, dynamic>?> getPageContent(String slug) async {
    try {
      final response = await _dio.get('$_baseUrl/api/Pages/GetPageBySlug?slug=$slug');
      if (response.statusCode == 200 && response.data['status'] == 0) {
        return response.data['returnObject'];
      }
    } catch (e) {
      // Error fetching content
    }
    return null;
  }
}
