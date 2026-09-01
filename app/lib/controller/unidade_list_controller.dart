import 'package:flutter/material.dart';
import 'package:app/models/unidade.dart';
import 'package:app/services/unidade_service.dart';

class UnidadeListController extends ChangeNotifier {
  final List<Unidade> unidades = [];
  String? _cursor;
  bool isLoading = false;
  bool hasMore = true;

  Future<void> loadMore({double? lat, double? lng}) async {
    if (isLoading || !hasMore) return;
    isLoading = true;
    notifyListeners();

    try {
      final response = await UnidadeService.buscarUnidades(
        cursor: _cursor,
        lat: lat,
        lng: lng,
      );

      final List<Unidade> novas = response['unidades'];
      _cursor = response['next_cursor'];
      hasMore = response['has_more'];
      unidades.addAll(novas);
    } catch (e) {
      debugPrint('erro ao buscar unidades: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  // Future<void> refresh({double? lat, double? lng}) async {
  //   unidades.clear();
  //   _cursor = null;
  //   hasMore = true;
  //   await loadMore(lat: lat, lng: lng);
  // }
}
