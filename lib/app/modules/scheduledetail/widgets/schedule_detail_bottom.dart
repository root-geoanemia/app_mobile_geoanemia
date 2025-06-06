import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ScheduleDetailBottom extends StatelessWidget {
  const ScheduleDetailBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleDetailController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Row(
              children: [
                ButtonWidget(
                  onTap: () {},
                  text: "Reprogramar",
                  isRectangular: true,
                  isGray: true,
                  isTextStyle: true,
                  textStyle: MyStyles.instance.black_14W700,
                  width: 160,
                ),
                Spacer(),
                ButtonWidget(
                  onTap: () {},
                  text: "Editar",
                  isRectangular: true,
                  isRed: true,
                  isTextStyle: true,
                  textStyle: MyStyles.instance.white_14W700,
                  width: 140,
                ),
              ],
            ),
          ),
    );
  }
}
