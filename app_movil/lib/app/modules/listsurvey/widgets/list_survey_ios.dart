import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListSurveyIos extends StatelessWidget {
  const ListSurveyIos({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListSurveyController>(
      builder:
          (controller) => RawScrollbar(
            thumbColor: MyColors.instance.redEA132D,
            radius: const Radius.circular(10),
            thickness: 10,
            thumbVisibility: false,
            child: ListView.builder(
              itemCount: controller.listSurveysConnections.listSurveys.length,
              physics: const AlwaysScrollableScrollPhysics(),
              shrinkWrap: false,
              itemBuilder: (context, index) {
                return Padding(
                  padding: MyMargins.instance.marginHorizontal25Vertical20,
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
                        Text(
                          controller
                                  .listSurveysConnections
                                  .listSurveys[index]
                                  .pacientName ??
                              "",
                          style: MyStyles.instance.redEA132D_18W900,
                          textAlign: TextAlign.start,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Edad: ",
                                  style: MyStyles.instance.redA9091D_16W500,
                                  textAlign: TextAlign.start,
                                ),
                                Text(
                                  controller
                                          .listSurveysConnections
                                          .listSurveys[index]
                                          .ageMonth ??
                                      "",
                                  style: MyStyles.instance.redA9091D_16W500,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                            const SizedBox(width: 25),
                            Row(
                              children: [
                                Text(
                                  "DNI: ",
                                  style: MyStyles.instance.redA9091D_16W500,
                                  textAlign: TextAlign.start,
                                ),
                                Text(
                                  controller
                                          .listSurveysConnections
                                          .listSurveys[index]
                                          .dni ??
                                      "",
                                  style: MyStyles.instance.redA9091D_16W500,
                                  textAlign: TextAlign.start,
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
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
                                MyImages.instance.buttonDownload,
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
    );
  }
}
