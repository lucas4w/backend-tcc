import 'package:flutter/material.dart';
import 'package:app/models/unidade.dart';
import 'package:app/services/unidade_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UnidadeListController extends ChangeNotifier {
  String? _cursor;
  bool isLoading = false;
  bool hasMore = true;
  final List<Unidade> unidadesPaginadas = [];
  List<Unidade> favoritos = [];
  List<Unidade> get unidades => [...favoritos, ...unidadesPaginadas];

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

      final favs = await SharedPreferences.getInstance();
      List<String> favoritosIds = favs.getStringList('favoritos_ids') ?? [];

      final List<Unidade> novasFiltradas = novas.where((nova) {
        return !favoritosIds.contains(nova.id.toString());
      }).toList();

      unidadesPaginadas.addAll(novasFiltradas);
    } catch (e) {
      debugPrint('erro ao buscar unidades: $e');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavoritos(double? lat, double? lng) async {
    try {
      final favs = await SharedPreferences.getInstance();

      List<String> favoritosIds = favs.getStringList('favoritos_ids') ?? [];
      if (favoritosIds.isEmpty) return;

      favoritos = await UnidadeService.buscarFavoritos(
        lat: lat,
        lng: lng,
        ids: favoritosIds,
      );
      notifyListeners();
    } catch (e) {
      throw Exception("erro ao carregar favoritos");
    }
  }

  Future<void> toggleFavorito(Unidade unidade) async {
    final favs = await SharedPreferences.getInstance();
    List<String> favoritosIds = favs.getStringList('favoritos_ids') ?? [];
    String unidadeIdString = unidade.id.toString();
    bool isFavorito = favoritosIds.contains(unidadeIdString);
    await Future.delayed(const Duration(milliseconds: 180));
    if (isFavorito) {
      favoritosIds.remove(unidadeIdString);
      favoritos.removeWhere((f) => f.id == unidade.id);
      unidadesPaginadas.add(unidade);
      unidadesPaginadas.sort((a, b) => a.distancia!.compareTo(b.distancia!));
    } else {
      favoritosIds.add(unidadeIdString);
      favoritos.add(unidade);
      unidadesPaginadas.removeWhere((u) => u.id == unidade.id);
      favoritos.sort((a, b) => a.distancia!.compareTo(b.distancia!));
    }

    await favs.setStringList('favoritos_ids', favoritosIds);
    notifyListeners();
  }
}
