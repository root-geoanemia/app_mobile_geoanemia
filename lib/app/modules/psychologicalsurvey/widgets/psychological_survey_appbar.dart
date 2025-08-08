import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class PsychologicalSurveyAppbar extends StatelessWidget {
  const PsychologicalSurveyAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PsychologicalSurveyController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.55,
                  child: Text(
                    "Seguimiento de pacientes",
                    style: MyStyles.instance.redEA132D_30W700,
                    maxLines: 2,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    controller.tapToCancel();
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Icon(Icons.menu, size: 35),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
