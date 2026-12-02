import 'dart:io';

import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/listsurvey/widgets/list_survey_android.dart';
import 'package:geo_anemia/app/modules/listsurvey/widgets/list_survey_ios.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListSurveyList extends StatelessWidget {
  const ListSurveyList({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListSurveyController>(
      builder:
          (controller) =>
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
                            ? ListSurveyIos()
                            : ListSurveyAndroid(),
                  ),
    );
  }
}
