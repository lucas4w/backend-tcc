import 'package:app/api/api.dart';
import 'package:app/models/unidade.dart';
import 'package:dio/dio.dart';

class UnidadeService {
  static final Dio _dio = DioClient.instance;

  static Future<Map<String, dynamic>> buscarUnidades({
    String? cursor,
    double? lat,
    double? lng,
  }) async {
    try {
      final response = await _dio.get(
        'unidades/',
        queryParameters: {
          'cursor': ?cursor,
          'limit': 9,
          'lat': ?lat,
          'lon': ?lng,
        },
      );
      final List<dynamic> data = response.data['unidades'];
      final List<Unidade> unidades = data
          .map((json) => Unidade.fromJson(json))
          .toList();

      final String? nextCursor = response.data['next_cursor'];
      final bool hasMore = response.data['has_more'];

      return {
        'unidades': unidades,
        'next_cursor': nextCursor,
        'has_more': hasMore,
      };
    } on DioException catch (e) {
      throw Exception('erro ao carregar unidades: ${e.message}');
    }
  }

  static Future<List<Unidade>> buscarFavoritos({
    double? lat,
    double? lng,
    required List<String> ids,
  }) async {
    try {
      final response = await _dio.get(
        'unidades/favoritos/',
        queryParameters: {'lat': ?lat, 'lon': ?lng, 'ids': ids.join(',')},
      );
      final List<dynamic> data = response.data['unidades'];
      final List<Unidade> unidades = data
          .map((json) => Unidade.fromJson(json))
          .toList();

      return unidades;
    } on DioException catch (e) {
      throw Exception('erro ao carregar favoritos: ${e.message}');
    }
  }
}
