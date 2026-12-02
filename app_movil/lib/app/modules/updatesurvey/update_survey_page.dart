import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/modules/updatesurvey/widgets/update_survey_appbar.dart';

import 'package:geo_anemia/app/modules/updatesurvey/widgets/update_survey_body.dart';
import 'package:geo_anemia/app/modules/updatesurvey/widgets/update_survey_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class UpdateSurveyPage extends StatelessWidget with DialogApi {
  const UpdateSurveyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UpdateSurveyController>(
      builder:
          (controller) => PopScope(
            canPop: false,
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: Container(
                color: MyColors.instance.backgroundColor,
                child: SafeArea(
                  child: Scaffold(
                    backgroundColor: MyColors.instance.white,
                    appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(165),
                      child: UpdateSurveyAppbar(),
                    ),
                    body:
                        (Platform.isIOS)
                            ? RawScrollbar(
                              thumbColor: MyColors.instance.redEA132D,
                              radius: const Radius.circular(10),
                              thickness: 10,
                              thumbVisibility: false,
                              child: SingleChildScrollView(
                                controller:
                                    controller
                                        .updateSurveyConnections
                                        .scrollController,
                                child: const UpdateSurveyBody(),
                              ),
                            )
                            : ScrollbarTheme(
                              data: ScrollbarThemeData(
                                thumbColor: WidgetStateProperty.all(
                                  MyColors.instance.redEA132D,
                                ),
                                thickness: WidgetStateProperty.all(10),
                                radius: Radius.circular(10),
                                trackColor: WidgetStateProperty.all(
                                  MyColors.instance.redEA132D,
                                ),
                              ),
                              child: Scrollbar(
                                controller:
                                    controller
                                        .updateSurveyConnections
                                        .scrollController,
                                thumbVisibility: false,
                                child: SingleChildScrollView(
                                  controller:
                                      controller
                                          .updateSurveyConnections
                                          .scrollController,
                                  child: const UpdateSurveyBody(),
                                ),
                              ),
                            ),

                    bottomNavigationBar: UpdateSurveyBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
