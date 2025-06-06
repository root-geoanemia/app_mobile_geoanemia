import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ChildProfileBottom extends StatelessWidget {
  const ChildProfileBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChildProfileController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Row(
              children: [
                ButtonWidget(
                  onTap: () {},
                  text: "Editar Info",
                  isRectangular: true,
                  isGray: true,
                  isTextStyle: true,
                  textStyle: MyStyles.instance.black_14W700,
                  width: 120,
                ),
                Spacer(),
                ButtonWidget(
                  onTap: () {
                    controller.tapToScheduleDetail();
                  },
                  text: "Programar cita",
                  isRectangular: true,
                  isRed: true,
                  isTextStyle: true,
                  width: 190,
                  textStyle: MyStyles.instance.white_14W700,
                ),
              ],
            ),
          ),
    );
  }
}
