import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class MainSignOff extends StatelessWidget {
  const MainSignOff({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (controller) => Material(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30.0),
            ),
            child: Container(
              height: 290,
              width: 345,
              padding: MyMargins.instance.marginHorizontal25Vertical20,
              decoration: BoxDecoration(
                color: MyColors.instance.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close,
                        color: MyColors.instance.redE11429,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: Text(
                      "¿Estás seguro de que quieres cerrar sesión?",
                      style: MyStyles.instance.redE11429_18W700,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 25),
                  ButtonWidget(
                    onTap: () {
                      controller.tapSignOff();
                    },
                    text: "Sí, cerrar sesión",
                  ),
                  const SizedBox(height: 15),
                  ButtonWidget(
                    onTap: () {
                      Get.back();
                    },
                    text: "No, cancelar",
                    isRed: true,
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
