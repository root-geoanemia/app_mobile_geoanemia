import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ScheduleDetailBody extends StatelessWidget {
  const ScheduleDetailBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ScheduleDetailController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Cita", style: MyStyles.instance.black_22W700),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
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
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Niño", style: MyStyles.instance.black_16W500),
                        const SizedBox(height: 5),
                        Text(
                          "Lian Carter",
                          style: MyStyles.instance.red8C5C5C_14W500,
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.calendar_month,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text("Fecha", style: MyStyles.instance.black_16W500),
                    Spacer(),
                    Text(
                      "Julio 15, 2024",
                      style: MyStyles.instance.black_16W500,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.timer,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text("Horario", style: MyStyles.instance.black_16W500),
                    Spacer(),
                    Text("10:00 AM", style: MyStyles.instance.black_16W500),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.location_on,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Text("Locación", style: MyStyles.instance.black_16W500),
                    Spacer(),
                    Text(
                      "Hospital Yanahuara",
                      style: MyStyles.instance.black_16W500,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: MyMargins.instance.marginAll8,
                      decoration: BoxDecoration(
                        color: MyColors.instance.redF2E8E8,
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Icon(
                        Icons.description,
                        size: 20,
                        color: MyColors.instance.black,
                      ),
                    ),
                    const SizedBox(width: 20),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Descripción",
                          style: MyStyles.instance.black_16W500,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.7,
                          child: Text(
                            "Chequeo rutinario para anemia. Por favor, traiga cualquier historial médico relevante.",
                            style: MyStyles.instance.red8C5C5C_14W500,
                            textAlign: TextAlign.justify,
                          ),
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
