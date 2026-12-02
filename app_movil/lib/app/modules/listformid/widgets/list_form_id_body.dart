import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListFormIdBody extends StatelessWidget {
  const ListFormIdBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListFormIdController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical20,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  "Introduce los ID de los formularios que deseas eliminar:",
                  style: MyStyles.instance.black_16W700,
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller:
                      controller.listFormIdConnections.idDeleteController,
                  cursorColor: MyColors.instance.redEA132D,
                  style: MyStyles.instance.redEA132D_14W500,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9,]')),
                  ],
                  decoration: InputDecoration(
                    counterText: "",
                    contentPadding:
                        MyMargins.instance.marginHorizontal20Vertical15,
                    filled: true,
                    isDense: true,
                    fillColor: MyColors.instance.redFDE8EB,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.redEA132D,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.redEA132D,
                        width: 2.0,
                      ),
                    ),
                    focusColor: MyColors.instance.white,
                    hintText: "16 o 16,17,20",
                    hintStyle: MyStyles.instance.redA9091D_14W500,
                  ),
                ),
                const SizedBox(height: 40),
                ButtonWidget(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();

                    controller.deleteIdForms(
                      controller.listFormIdConnections.idDeleteController.text,
                    );
                  },
                  text: "Borrar formulario(s)",
                  isRectangular: true,
                  isRed: true,
                  height: 50,
                  isTextStyle: true,
                  textStyle: MyStyles.instance.white_16W700,
                ),
              ],
            ),
          ),
    );
  }
}
