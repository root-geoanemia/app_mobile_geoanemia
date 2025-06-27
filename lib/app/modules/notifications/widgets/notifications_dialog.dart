import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class NotificationsDialog extends StatelessWidget {
  const NotificationsDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NotificationsController>(
      builder:
          (_) => Material(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30.0),
            ),
            child: Container(
              height: 240,
              width: 350,
              padding: MyMargins.instance.marginHorizontal25Vertical20,
              decoration: BoxDecoration(
                color: MyColors.instance.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Align(
                    alignment: Alignment.topRight,
                    child: GestureDetector(
                      onTap: () {
                        Get.back();
                      },
                      child: Icon(
                        Icons.close,
                        color: MyColors.instance.black,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Upcoming Birthday",
                    style: MyStyles.instance.black_22W700,
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 15),
                  Text(
                    "Sofia Carte cumplirá 5 años en: Enero 5",
                    style: MyStyles.instance.black_16W500,
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      ButtonWidget(
                        onTap: () {},
                        text: "Ver Perfil",
                        isRectangular: true,
                        isRed: true,
                        isTextStyle: true,
                        textStyle: MyStyles.instance.white_16W700,
                        width: 135,
                      ),
                      Spacer(),
                      ButtonWidget(
                        onTap: () {
                          Get.back();
                        },
                        text: "Cancelar",
                        isRectangular: true,
                        isGray: true,
                        isTextStyle: true,
                        width: 135,
                        textStyle: MyStyles.instance.black_16W700,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
    );
  }
}
