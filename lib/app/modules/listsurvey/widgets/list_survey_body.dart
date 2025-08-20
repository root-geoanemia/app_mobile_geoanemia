import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListSurveyBody extends StatelessWidget {
  const ListSurveyBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListSurveyController>(
      builder:
          (controller) =>
              (controller.listSurveysConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.85,
                    child: Scrollbar(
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
                                MyMargins.instance.marginHorizontal30Vertical25,
                            child: InkWell(
                              onTap: () {
                                controller.tapToDetailSurvey(
                                  controller
                                          .listSurveysConnections
                                          .listSurveys[index]
                                          .id ??
                                      0,
                                );
                              },
                              child: Column(
                                mainAxisSize: MainAxisSize.max,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    controller
                                            .listSurveysConnections
                                            .listSurveys[index]
                                            .formName ??
                                        "",
                                    style: MyStyles.instance.black_18W700,
                                    textAlign: TextAlign.start,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    controller
                                            .listSurveysConnections
                                            .listSurveys[index]
                                            .userEmail ??
                                        "",
                                    style: MyStyles.instance.black_18W700,
                                    textAlign: TextAlign.start,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 15),
                                  Text(
                                    controller
                                        .listSurveysConnections
                                        .listSurveys[index]
                                        .created
                                        .toString(),
                                    style: MyStyles.instance.black_18W700,
                                    textAlign: TextAlign.start,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
    );
  }
}
