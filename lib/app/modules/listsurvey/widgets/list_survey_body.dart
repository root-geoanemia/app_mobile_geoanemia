import 'dart:io';

import 'package:flutter/material.dart';

import 'package:geo_anemia/app/modules/listsurvey/widgets/list_survey_filter.dart';

import 'package:geo_anemia/app/modules/listsurvey/widgets/list_survey_list.dart';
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
            children: [ListSurveyFilter(), ListSurveyList()],
          ),
    );
  }
}
