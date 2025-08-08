import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/others/dialogs_api.dart';
import 'package:geo_anemia/app/modules/psychologicalsurvey/widgets/psychological_survey_appbar.dart';

import 'package:geo_anemia/app/modules/psychologicalsurvey/widgets/psychological_survey_body.dart';
import 'package:geo_anemia/app/modules/psychologicalsurvey/widgets/psychological_survey_bottom.dart';
import 'package:get/get.dart';

import '../../util/exports.dart';

class PsychologicalSurveyPage extends StatelessWidget with DialogApi {
  const PsychologicalSurveyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PsychologicalSurveyController>(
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
                      child: PsychologicalSurveyAppbar(),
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
                                        .psychologicalSurveyConnections
                                        .scrollController,
                                child: const PsychologicalSurveyBody(),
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
                                        .psychologicalSurveyConnections
                                        .scrollController,
                                thumbVisibility: false,
                                child: SingleChildScrollView(
                                  controller:
                                      controller
                                          .psychologicalSurveyConnections
                                          .scrollController,
                                  child: const PsychologicalSurveyBody(),
                                ),
                              ),
                            ),

                    bottomNavigationBar: PsychologicalSurveyBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
