import 'package:flutter/material.dart';
import 'package:app/models/unidade.dart';
import 'package:app/controller/unidade_list_controller.dart';

class FavoriteButtonWidget extends StatefulWidget {
  const FavoriteButtonWidget({
    super.key,
    required this.unidade,
    required this.controller,
  });

  final Unidade unidade;
  final UnidadeListController controller;

  @override
  State<FavoriteButtonWidget> createState() => _FavoriteButtonWidgetState();
}

class _FavoriteButtonWidgetState extends State<FavoriteButtonWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onControllerChanged);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  Future<void> favoritar() async {
    _controller.forward(from: 0);

    await widget.controller.toggleFavorito(widget.unidade);
  }

  @override
  Widget build(BuildContext context) {
    final isFavorita = widget.controller.favoritos.any(
      (f) => f.id == widget.unidade.id,
    );

    return ScaleTransition(
      scale: _scale,
      child: IconButton(
        onPressed: favoritar,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          transitionBuilder: (child, animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Icon(
            isFavorita ? Icons.favorite : Icons.favorite_border,
            key: ValueKey(isFavorita),
            color: isFavorita ? Colors.red : null,
            size: 26,
          ),
        ),
      ),
    );
  }
}
