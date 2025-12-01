import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListSurveyBody extends StatelessWidget {
  const ListSurveyBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListSurveyController>(
      builder:
          (controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: MyMargins.instance.marginHorizontal25Vertical20,
                child: TextFormField(
                  onFieldSubmitted: (value) {
                    controller.getSearchDni(value);
                  },
                  controller:
                      controller.listSurveysConnections.searchDniController,
                  cursorColor: MyColors.instance.redEA132D,
                  style: MyStyles.instance.redEA132D_14W500,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: MyColors.instance.redEA132D,
                    ),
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
                    hintText: "Buscar paciente (DNI)",
                    hintStyle: MyStyles.instance.redA9091D_14W500,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Text(
                  "Lista de Pacientes",
                  style: MyStyles.instance.redEA132D_20W900,
                ),
              ),
              const SizedBox(height: 5),

              (controller.listSurveysConnections.loading)
                  ? Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                      ),
                      Center(
                        child: CircularProgressIndicator(
                          color: MyColors.instance.redEA132D,
                        ),
                      ),
                    ],
                  )
                  : (controller.listSurveysConnections.listSurveys.isEmpty)
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 180),
                      Center(
                        child: Text(
                          "No hay pacientes registrados",
                          style: MyStyles.instance.black_20W700,
                        ),
                      ),
                    ],
                  )
                  : Expanded(
                    child:
                        (Platform.isIOS)
                            ? RawScrollbar(
                              thumbColor: MyColors.instance.redEA132D,
                              radius: const Radius.circular(10),
                              thickness: 10,
                              thumbVisibility: false,
                              child: ListView.builder(
                                itemCount:
                                    controller
                                        .listSurveysConnections
                                        .listSurveys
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
                                                    .listSurveysConnections
                                                    .listSurveys[index]
                                                    .pacientName ??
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
                                            mainAxisAlignment:
                                                MainAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    "Edad: ",
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                  Text(
                                                    controller
                                                            .listSurveysConnections
                                                            .listSurveys[index]
                                                            .ageMonth ??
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
                                                    "DNI: ",
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .redA9091D_16W500,
                                                    textAlign: TextAlign.start,
                                                  ),
                                                  Text(
                                                    controller
                                                            .listSurveysConnections
                                                            .listSurveys[index]
                                                            .dni ??
                                                        "",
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
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceAround,
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  controller.tapDownloadSurvey(
                                                    controller
                                                            .listSurveysConnections
                                                            .listSurveys[index]
                                                            .id ??
                                                        0,
                                                  );
                                                },
                                                child: SvgPicture.asset(
                                                  MyImages
                                                      .instance
                                                      .buttonDownload,
                                                  width: 140,
                                                ),
                                              ),

                                              InkWell(
                                                onTap: () {
                                                  controller.tapToUpdateSurvey(
                                                    controller
                                                            .listSurveysConnections
                                                            .listSurveys[index]
                                                            .id ??
                                                        0,
                                                  );
                                                },
                                                child: SvgPicture.asset(
                                                  MyImages
                                                      .instance
                                                      .buttonUpdate,
                                                  width: 140,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            )
                            : ListView.builder(
                              itemCount:
                                  controller
                                      .listSurveysConnections
                                      .listSurveys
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
                                                  .listSurveysConnections
                                                  .listSurveys[index]
                                                  .pacientName ??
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
                                          mainAxisAlignment:
                                              MainAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Text(
                                                  "Edad: ",
                                                  style:
                                                      MyStyles
                                                          .instance
                                                          .redA9091D_16W500,
                                                  textAlign: TextAlign.start,
                                                ),
                                                Text(
                                                  controller
                                                          .listSurveysConnections
                                                          .listSurveys[index]
                                                          .ageMonth ??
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
                                                  "DNI: ",
                                                  style:
                                                      MyStyles
                                                          .instance
                                                          .redA9091D_16W500,
                                                  textAlign: TextAlign.start,
                                                ),
                                                Text(
                                                  controller
                                                          .listSurveysConnections
                                                          .listSurveys[index]
                                                          .dni ??
                                                      "",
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
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceAround,
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                controller.tapDownloadSurvey(
                                                  controller
                                                          .listSurveysConnections
                                                          .listSurveys[index]
                                                          .id ??
                                                      0,
                                                );
                                              },
                                              child: SvgPicture.asset(
                                                MyImages
                                                    .instance
                                                    .buttonDownload,
                                                width: 140,
                                              ),
                                            ),

                                            InkWell(
                                              onTap: () {
                                                controller.tapToUpdateSurvey(
                                                  controller
                                                          .listSurveysConnections
                                                          .listSurveys[index]
                                                          .id ??
                                                      0,
                                                );
                                              },
                                              child: SvgPicture.asset(
                                                MyImages.instance.buttonUpdate,
                                                width: 140,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                  ),
            ],
          ),
    );
  }
}
