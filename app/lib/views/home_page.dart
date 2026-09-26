import 'package:app/controller/unidade_list_controller.dart';
import 'package:app/theme/pallete.dart';
import 'package:app/widgets/searchbar_widget.dart';
import 'package:app/widgets/unidade_card.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final UnidadeListController controller = UnidadeListController();
  final ScrollController scrollController = ScrollController();
  Position? _posicaoAtual;

  @override
  void initState() {
    super.initState();
    controller.addListener(_onControllerChanged);

    scrollController.addListener(() {
      if (scrollController.position.pixels >=
              scrollController.position.maxScrollExtent - 200 &&
          !controller.isLoading &&
          controller.hasMore) {
        controller.loadMore(
          lat: _posicaoAtual?.latitude,
          lng: _posicaoAtual?.longitude,
        );
      }
    });

    _iniciar();
  }

  Future<void> _iniciar() async {
    await _obterLocalizacao();
    final lat = _posicaoAtual?.latitude;
    final lng = _posicaoAtual?.longitude;

    await controller.loadFavoritos(lat, lng);
    await controller.loadMore(lat: lat, lng: lng);
  }

  Future<void> _obterLocalizacao() async {
    try {
      bool servicoAtivo = await Geolocator.isLocationServiceEnabled();
      if (!servicoAtivo) return;

      LocationPermission permissao = await Geolocator.checkPermission();
      if (permissao == LocationPermission.denied) {
        permissao = await Geolocator.requestPermission();
        if (permissao == LocationPermission.denied ||
            permissao == LocationPermission.deniedForever) {
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      _posicaoAtual = position;
    } catch (e) {
      debugPrint('erro ao obter localização: $e');
    }
  }

  void _onControllerChanged() => setState(() {});

  @override
  void dispose() {
    controller.removeListener(_onControllerChanged);
    scrollController.dispose();
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Projeto TCC'), centerTitle: true),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 20),
          const SearchBarWidget(),
          const SizedBox(height: 20),
          Divider(thickness: 1.2, color: AppPallete.borderColor, height: 20),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 8.0,
              ),
              child: Column(
                children: [
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text("Unidades próximas a você"),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount:
                          controller.unidades.length +
                          (controller.hasMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= controller.unidades.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16.0),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final unidade = controller.unidades[index];
                        return Container(
                          key: ValueKey(unidade.id),
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: UnidadeCardWidget(
                            controller: controller,
                            unidade: unidade,
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
