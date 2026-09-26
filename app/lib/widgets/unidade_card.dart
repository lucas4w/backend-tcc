import 'package:app/theme/pallete.dart';
import 'package:app/widgets/favorite_button_widget.dart';
import 'package:flutter/material.dart';
import 'package:app/models/unidade.dart';
import 'package:app/controller/unidade_list_controller.dart';

class UnidadeCardWidget extends StatefulWidget {
  const UnidadeCardWidget({
    super.key,
    required this.unidade,
    required this.controller,
  });
  final Unidade unidade;
  final UnidadeListController controller;

  @override
  State<UnidadeCardWidget> createState() => _UnidadeCardWidgetState();
}

class _UnidadeCardWidgetState extends State<UnidadeCardWidget> {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.all(8.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(8.0)),
          boxShadow: [
            BoxShadow(
              color: AppPallete.borderColor.withValues(alpha: 100),
              spreadRadius: 0.1,
              blurRadius: 1,
              offset: Offset(0, 1),
            ),
          ],
          border: Border.all(color: AppPallete.borderColor, width: 1.0),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.unidade.nome,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 19,
                        letterSpacing: -0.2,
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: AppPallete.greyText,
                        ),
                        SizedBox(width: 1),
                        Text(
                          widget.unidade.bairro,
                          style: TextStyle(
                            color: AppPallete.greyText,
                            fontSize: 14,
                            letterSpacing: -0.2,
                          ),
                        ),
                        SizedBox(width: 5),
                        Icon(
                          Icons.circle,
                          size: 4,
                          color: Colors.grey.shade700,
                        ),
                        SizedBox(width: 5),
                        Text(
                          "${widget.unidade.distancia?.toStringAsFixed(2)} km",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 12,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                    Text('movimento'),
                  ],
                ),
                Column(
                  children: [
                    FavoriteButtonWidget(
                      controller: widget.controller,
                      unidade: widget.unidade,
                    ),
                    Row(
                      children: [
                        Icon(Icons.layers_outlined),
                        RichText(
                          text: TextSpan(
                            children: <TextSpan>[
                              TextSpan(text: "${widget.unidade.qtdServicos} "),
                              TextSpan(text: 'serviços'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
