import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListDownloadBody extends StatelessWidget {
  const ListDownloadBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) =>
              (controller.listDownloadConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),
                      Padding(
                        padding: MyMargins.instance.marginHorizontal25,
                        child: ButtonTheme(
                          alignedDropdown: true,
                          padding: EdgeInsets.zero,
                          child: DrowpdownWidget(
                            // textHint: question.questionText ?? "list",
                            textHint: "Periodo (mm-aa)",
                            value: null,
                            items:
                                controller.listDownloadConnections.monthYearList
                                    .map<DropdownMenuItem<String>>((option) {
                                      return DropdownMenuItem<String>(
                                        value: option,
                                        child: Text(
                                          option ?? '',
                                          style:
                                              MyStyles
                                                  .instance
                                                  .redEA132D_14W500,
                                        ),
                                      );
                                    })
                                    .toList(),
                            onChanged: (value) {
                              controller.listDownloadConnections.setPeriod(
                                value!,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Padding(
                        padding: MyMargins.instance.marginHorizontal25,
                        child: ButtonTheme(
                          alignedDropdown: true,
                          padding: EdgeInsets.zero,
                          child: DrowpdownWidget(
                            textHint: "Centro de Salud",
                            value: null,
                            items:
                                controller.listDownloadConnections.listDistrict
                                    .map<DropdownMenuItem<String>>((option) {
                                      return DropdownMenuItem<String>(
                                        value: option,
                                        child: Text(
                                          option ?? '',
                                          style:
                                              MyStyles
                                                  .instance
                                                  .redEA132D_14W500,
                                        ),
                                      );
                                    })
                                    .toList(),
                            onChanged: (value) {
                              controller.listDownloadConnections.setDistrict(
                                value,
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 25),
                        child: Text(
                          "Lista de Tamizajes",
                          style: MyStyles.instance.redEA132D_20W900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      (controller.listDownloadConnections.listDownload.isEmpty)
                          ? Padding(
                            padding: MyMargins.instance.marginHorizontal25,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SizedBox(height: 180),
                                Center(
                                  child: Text(
                                    "No se encuentran tamizajes registrados",
                                    style: MyStyles.instance.black_20W700,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          )
                          : Expanded(
                            child: Scrollbar(
                              thumbVisibility: false,
                              child: ListView.builder(
                                itemCount:
                                    controller
                                        .listDownloadConnections
                                        .listDownload
                                        .length,
                                physics: const AlwaysScrollableScrollPhysics(),
                                shrinkWrap: false,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding:
                                        MyMargins
                                            .instance
                                            .marginHorizontal25Vertical20,
                                    child: Container(
                                      padding:
                                          MyMargins
                                              .instance
                                              .marginHorizontal10Vertical15,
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
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            controller
                                                    .listDownloadConnections
                                                    .listDownload[index]
                                                    .district ??
                                                "",
                                            style:
                                                MyStyles
                                                    .instance
                                                    .redEA132D_18W900,
                                            textAlign: TextAlign.start,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    "Periodo: ",
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                  Text(
                                                    controller
                                                            .listDownloadConnections
                                                            .listDownload[index]
                                                            .period ??
                                                        "",
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(width: 25),
                                              Row(
                                                children: [
                                                  Text(
                                                    "Niños: ",
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                  Text(
                                                    controller
                                                        .listDownloadConnections
                                                        .listDownload[index]
                                                        .children
                                                        .toString(),
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),

                                          const SizedBox(height: 15),
                                          Center(
                                            child: InkWell(
                                              onTap: () {
                                                controller.tapDownload(
                                                  controller
                                                      .listDownloadConnections
                                                      .listDownload[index]
                                                      .district!,
                                                  controller
                                                      .listDownloadConnections
                                                      .listDownload[index]
                                                      .month!,
                                                  controller
                                                      .listDownloadConnections
                                                      .listDownload[index]
                                                      .year!,
                                                );
                                              },
                                              child: SvgPicture.asset(
                                                MyImages
                                                    .instance
                                                    .buttonDownload,
                                                width: 160,
                                                height: 50,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                    ],
                  ),
    );
  }
}
