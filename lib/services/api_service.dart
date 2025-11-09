import 'package:dio/dio.dart';
import '../models/experience.dart';
import '../utils/constants.dart';

class ApiService {
  final Dio _dio = Dio();

  Future<List<Experience>> fetchExperiences() async {
    try {
      final resp = await _dio.get(Constants.experiencesApi);
      final data = resp.data;
      if (data != null &&
          data['data'] != null &&
          data['data']['experiences'] != null) {
        final arr = data['data']['experiences'] as List;
        return arr.map((e) => Experience.fromJson(e)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('API error: $e');
      return [];
    }
  }
}
