import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../util/exports.dart';

class DetailSurveyBody extends StatelessWidget {
  const DetailSurveyBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DetailSurveyController>(
      builder:
          (controller) =>
              (controller.detailSurveyConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        controller
                                .detailSurveyConnections
                                .detailSurveyModel
                                .formName ??
                            "",
                        style: MyStyles.instance.black_18W700,
                        textAlign: TextAlign.start,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        controller
                                .detailSurveyConnections
                                .detailSurveyModel
                                .userEmail ??
                            "",
                        style: MyStyles.instance.red8C5C5C_14W500,
                        textAlign: TextAlign.justify,
                      ),
                      const SizedBox(height: 15),
                      Text(
                        controller.detailSurveyConnections.detailSurveyModel.id
                                .toString() ??
                            "",
                        style: MyStyles.instance.red8C5C5C_14W500,
                        textAlign: TextAlign.justify,
                      ),
                    ],
                  ),
    );
  }
}
