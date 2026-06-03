import 'package:flutter/material.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListFormId extends StatelessWidget {
  const ListFormId({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListFormIdController>(
      builder:
          (controller) => Scrollbar(
            thumbVisibility: false,
            child: ListView.builder(
              itemCount: controller.listFormIdConnections.listNurses.length,
              physics: const AlwaysScrollableScrollPhysics(),
              shrinkWrap: false,
              itemBuilder: (context, index) {
                return Padding(
                  padding: MyMargins.instance.marginHorizontal25Vertical15,
                  child: Container(
                    padding: MyMargins.instance.marginHorizontal10Vertical15,
                    decoration: BoxDecoration(
                      color: MyColors.instance.redFDE8EB,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: MyColors.instance.redEA132D,
                        width: 2,
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.assignment,
                          size: 50,
                          color: MyColors.instance.redEA132D,
                        ),

                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "ID: ",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                            Text(
                              controller
                                      .listFormIdConnections
                                      .listNurses[index]
                                      .fullName ??
                                  "-",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Formulario: ",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                            Text(
                              controller
                                      .listFormIdConnections
                                      .listNurses[index]
                                      .username ??
                                  "-",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "Enfermera: ",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                            Text(
                              controller
                                      .listFormIdConnections
                                      .listNurses[index]
                                      .email ??
                                  "-",
                              style: MyStyles.instance.redA9091D_16W500,
                              textAlign: TextAlign.start,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ButtonWidget(
                            onTap: () {
                              controller.deleteResponseNurse(
                                controller
                                    .listFormIdConnections
                                    .listNurses[index]
                                    .id!,
                              );
                            },
                            text: "Borrar formulario",
                            isRectangular: true,
                            isRed: true,
                            width: 160,
                            height: 50,
                            isTextStyle: true,
                            textStyle: MyStyles.instance.white_14W500,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
    );
  }
}
