import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class UpdateSurveyAppbar extends StatelessWidget {
  const UpdateSurveyAppbar({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UpdateSurveyController>(
      builder:
          (controller) => Container(
            padding: MyMargins.instance.marginHorizontal25,
            child: Row(
              children: [
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.6,
                  child: Text(
                    "Actualización del paciente",
                    style: MyStyles.instance.redEA132D_25W700,
                    maxLines: 2,
                  ),
                ),
                Spacer(),
                InkWell(
                  onTap: () {
                    controller.tapToCancel();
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
