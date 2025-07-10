import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class PsychologicalSurveyBottom extends StatelessWidget {
  const PsychologicalSurveyBottom({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PsychologicalSurveyController>(
      builder:
          (_) => Image.asset(
            MyImages.instance.logoCerroVerde,
            width: 200,
            height: 42,
          ),
    );
  }
}
