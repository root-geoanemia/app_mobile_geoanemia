import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class DetailSurveyAppbar extends StatelessWidget {
  const DetailSurveyAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailSurveyController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                Text("Encuesta", style: MyStyles.instance.redEA132D_25W700),
                Spacer(),
                InkWell(
                  onTap: () {
                    Get.back();
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(50),
                      color: MyColors.instance.redEA132D,
                    ),
                    child: Icon(Icons.arrow_back, size: 30),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
