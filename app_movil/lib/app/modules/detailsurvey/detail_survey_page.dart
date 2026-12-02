import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/global_widgets/custom_system_bottom_color.dart';
import 'package:geo_anemia/app/modules/detailsurvey/widgets/detail_survey_appbar.dart';
import 'package:geo_anemia/app/modules/detailsurvey/widgets/detail_survey_body.dart';
import 'package:geo_anemia/app/modules/detailsurvey/widgets/detail_survey_bottom.dart';

import 'package:get/get.dart';

import '../../util/exports.dart';

class DetailSurveyPage extends StatelessWidget {
  const DetailSurveyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailSurveyController>(
      builder:
          (controller) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: CustomSystemUi.setNavigationBarColor(
              navBarColor: MyColors.instance.orangeFE6800,
            ),
            child: PopScope(
              canPop: false,
              child: Container(
                color: MyColors.instance.backgroundColor,
                child: SafeArea(
                  bottom: false,
                  child: Scaffold(
                    backgroundColor: MyColors.instance.white,
                    appBar: const PreferredSize(
                      preferredSize: Size.fromHeight(80),
                      child: DetailSurveyAppbar(),
                    ),
                    body: const DetailSurveyBody(),
                    bottomNavigationBar: DetailSurveyBottom(),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
