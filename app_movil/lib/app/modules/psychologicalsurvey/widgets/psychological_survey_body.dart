import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geo_anemia/app/modules/psychologicalsurvey/widgets/psychological_survey_widget_form.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class PsychologicalSurveyBody extends StatelessWidget {
  const PsychologicalSurveyBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PsychologicalSurveyController>(
      builder:
          (controller) =>
              (controller.psychologicalSurveyConnections.loading)
                  ? SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: MyColors.instance.redEA132D,
                      ),
                    ),
                  )
                  : Scrollbar(
                    thumbVisibility: false,
                    child: Padding(
                      padding:
                          MyMargins.instance.marginHorizontal20Bottom30Top10,
                      child: Column(
                        children: [
                          ListView.builder(
                            itemCount:
                                controller
                                    .psychologicalSurveyConnections
                                    .questionsFormModel
                                    .questions!
                                    .length,
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemBuilder: (context, index) {
                              final question =
                                  controller
                                      .psychologicalSurveyConnections
                                      .questionsFormModel
                                      .questions![index];
                              final bool isUrl = question.typeQuestion == 'url';
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Visibility(
                                    visible: !isUrl,
                                    child:
                                        (controller
                                                .psychologicalSurveyConnections
                                                .questionsFormModel
                                                .questions![index]
                                                .isRequired!)
                                            ? Text(
                                              "${controller.psychologicalSurveyConnections.questionsFormModel.questions![index].questionText}"
                                              " *",
                                              style:
                                                  MyStyles
                                                      .instance
                                                      .redEA132D_18W500,
                                              textAlign: TextAlign.center,
                                            )
                                            : Text(
                                              controller
                                                      .psychologicalSurveyConnections
                                                      .questionsFormModel
                                                      .questions![index]
                                                      .questionText ??
                                                  "-",
                                              style:
                                                  MyStyles
                                                      .instance
                                                      .redEA132D_18W500,
                                              textAlign: TextAlign.center,
                                            ),
                                  ),
                                  if (!isUrl) const SizedBox(height: 10),
                                  psychologicalSurveyWidgetForm(
                                    controller
                                        .psychologicalSurveyConnections
                                        .questionsFormModel
                                        .questions![index]
                                        .typeQuestion!,
                                    context,
                                    controller,
                                    controller
                                        .psychologicalSurveyConnections
                                        .questionsFormModel
                                        .questions![index],
                                  ),
                                  if (!isUrl) const SizedBox(height: 10),
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 25),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              InkWell(
                                onTap: () {
                                  controller.tapToCancel();
                                },
                                child: SvgPicture.asset(
                                  MyImages.instance.buttonCancel,
                                  width: 160,
                                  height: 50,
                                ),
                              ),
                              InkWell(
                                onTap: () {
                                  controller.tapToMessageInfo(context);
                                },
                                child: SvgPicture.asset(
                                  MyImages.instance.buttonSend,
                                  width: 160,
                                  height: 50,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
    );
  }
}
