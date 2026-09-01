import 'package:flutter/material.dart';
import 'package:app/theme/pallete.dart';

final border = OutlineInputBorder(
  borderRadius: BorderRadius.circular(28),
  borderSide: const BorderSide(color: AppPallete.borderColor, width: 2),
);

class SearchBarWidget extends StatefulWidget {
  const SearchBarWidget({super.key});

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 340),
          child: TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: AppPallete.greyText),
              filled: true,
              enabledBorder: border,
              focusedBorder: border,
              fillColor: Colors.white,
              hintText: "Buscar por nome ou bairro...",
              hintStyle: TextStyle(color: AppPallete.greyText),
            ),
          ),
        ),
      ),
    );
  }
}
