import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ChildProfileBody extends StatelessWidget {
  const ChildProfileBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ChildProfileController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: AssetImage(MyImages.instance.hero1),
                            fit: BoxFit.cover,
                          ),
                          border: Border.all(
                            width: 0,
                            color: MyColors.instance.black,
                          ),
                          borderRadius: BorderRadius.circular(90),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Liam Carter",
                        style: MyStyles.instance.black_22W700,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Edad: 5 años",
                        style: MyStyles.instance.grey61758A_16W500,
                      ),
                      const SizedBox(height: 5),
                      Text(
                        "Locación: 123 Maple Street, Anytown",
                        style: MyStyles.instance.grey61758A_16W500,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Text("Estatus Anemia", style: MyStyles.instance.black_18W700),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Anemia cronica",
                      style: MyStyles.instance.black_16W500,
                    ),
                    Text("Sí", style: MyStyles.instance.black_16W500),
                  ],
                ),
                const SizedBox(height: 15),
                Text("Historial Médico", style: MyStyles.instance.black_18W700),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Chequeo regular",
                          style: MyStyles.instance.black_16W500,
                        ),
                        Text(
                          "Último chequeo: 2024-01-15",
                          style: MyStyles.instance.grey61758A_14W500,
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                      color: MyColors.instance.black,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Vacunas", style: MyStyles.instance.black_16W500),
                        Text(
                          "Fecha de vacunación: 2023-12-01",
                          style: MyStyles.instance.grey61758A_14W500,
                        ),
                      ],
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 20,
                      color: MyColors.instance.black,
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Text("Notas", style: MyStyles.instance.black_18W700),
                const SizedBox(height: 15),
                Text(
                  "Liam ha presentado síntomas de fatiga y palidez. Cita de seguimiento programada para el 20-02-2024.",
                  style: MyStyles.instance.black_16W500,
                ),
                const SizedBox(height: 40),
                Row(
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
              ],
            ),
          ),
    );
  }
}
