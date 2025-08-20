import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class DetailSurveyBottom extends StatelessWidget {
  const DetailSurveyBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailSurveyController>(
      builder:
          (_) => Container(
            height: 110,
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              color: MyColors.instance.orangeFF6900,
              image: DecorationImage(
                image: AssetImage(MyImages.instance.logoCerroVerdeNaranjaNew),
                alignment: Alignment.topCenter,
              ),
            ),
          ),
    );
  }
}
