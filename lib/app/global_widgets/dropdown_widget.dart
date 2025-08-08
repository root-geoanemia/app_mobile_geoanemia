import 'package:flutter/material.dart';

import 'package:geo_anemia/app/util/exports.dart';

class DrowpdownWidget extends StatefulWidget {
  final String? textHint;
  final String? value;
  final void Function(String?) onChanged;
  final List<DropdownMenuItem<String>> items;

  const DrowpdownWidget({
    super.key,
    this.textHint,
    this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  State<DrowpdownWidget> createState() => _InputDecorationDropdownState();
}

class _InputDecorationDropdownState extends State<DrowpdownWidget> {
  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField(
      icon: Icon(
        Icons.expand_more,
        color: MyColors.instance.redEA132D,
        size: 20,
      ),
      value: widget.value,
      style: MyStyles.instance.white_14W700,
      dropdownColor: MyColors.instance.redFDE8EB,
      hint: Text(
        widget.textHint ?? "Seleccion una opción",
        style: MyStyles.instance.greyAEA0A2_14W700.copyWith(
          fontFamily: "Aileron",
        ),
      ),
      isExpanded: true,
      /*items:
                          _.localsConnections.listPricesModel.data!.range!
                              .map<DropdownMenuItem<String>>((e) {
                                return DropdownMenuItem<String>(
                                  value: e.value.toString(),
                                  child: Text(e.label!),
                                );
                              })
                              .toList(),*/
      items: widget.items,
      onChanged: widget.onChanged,
      decoration: InputDecoration(
        contentPadding: MyMargins.instance.marginHorizontal5Vertical15,
        filled: true,
        isDense: true,
        fillColor: MyColors.instance.redEA132D.withValues(alpha: 0.1),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(
            color: MyColors.instance.redEA132D,
            width: 1.0,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(
            color: MyColors.instance.redEA132D,
            width: 1.0,
          ),
        ),
        hintStyle: MyStyles.instance.greyAEA0A2_14W700,
        errorStyle: MyStyles.instance.redEA132D_14W500,
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(
            color: MyColors.instance.redEA132D,
            width: 1.0,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
          borderSide: BorderSide(
            color: MyColors.instance.redEA132D,
            width: 1.0,
          ),
        ),
      ),
    );
  }
}
