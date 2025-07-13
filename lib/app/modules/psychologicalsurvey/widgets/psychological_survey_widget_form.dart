import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

Widget psychologicalSurveyWidgetForm(
  String typeForm,
  BuildContext context,
  PsychologicalSurveyController controller,
  Question question,
) {
  switch (typeForm) {
    case 'text':
      return 
      (question.isShortText == false) ? 
      FormFieldWidget(
                          text: question.questionText ?? "text",
                          onChanged: (value) {
                            controller.psychologicalSurveyConnections.validateField(
                              question.id!,
                              value,
                              isRequired: question.isRequired ?? false,
                            );
                          },
                          controller:
            controller.psychologicalSurveyConnections.textControllers[question
                .id!],
        focusNode:
            controller.psychologicalSurveyConnections.focusNodes[question.id!],
                          onSubmitted: (p0) {
                            FocusScope.of(context).requestFocus(
                              controller
                                  .psychologicalSurveyConnections
                                  .fieldEmail,
                            );
                          },
                          isError:
            !(controller
                    .psychologicalSurveyConnections
                    .validationStates[question.id!] ??
                true),
                          keyboardType: TextInputType.multiline,
                          minLines: 1,
                          maxLines: 5,
                          maxLength: question.sizeTextType,
                          isTextStyle: MyStyles.instance.redEA132D_14W500,
                          isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
                          isBackgroundColor: true,
                        )
      :
      FormFieldWidget(
                          text: question.questionText ?? "text",
                          onChanged: (value) {
                            controller.psychologicalSurveyConnections.validateField(
                              question.id!,
                              value,
                              isRequired: question.isRequired ?? false,
                            );
                          },
                          controller:
            controller.psychologicalSurveyConnections.textControllers[question
                .id!],
        focusNode:
            controller.psychologicalSurveyConnections.focusNodes[question.id!],
                          onSubmitted: (p0) {
                            FocusScope.of(context).requestFocus(
                              controller
                                  .psychologicalSurveyConnections
                                  .fieldEmail,
                            );
                          },
                          isError:
            !(controller
                    .psychologicalSurveyConnections
                    .validationStates[question.id!] ??
                true),
                          keyboardType: TextInputType.text,
                          maxLength: question.sizeTextType,
                          isTextStyle: MyStyles.instance.redEA132D_14W500,
                          isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
                          isBackgroundColor: true,
                        );
    case 'number':
      return FormFieldWidget(
        text: question.questionText ?? "number",
        onChanged: (value) {
          controller.psychologicalSurveyConnections.validateField(
            question.id!,
            value,
            isRequired: question.isRequired ?? false,
          );
        },
        controller:
            controller.psychologicalSurveyConnections.textControllers[question
                .id!],
        focusNode:
            controller.psychologicalSurveyConnections.focusNodes[question.id!],
        onSubmitted: (p0) {
          FocusScope.of(
            context,
          ).requestFocus(controller.psychologicalSurveyConnections.fieldEmail);
        },
        isError:
            !(controller
                    .psychologicalSurveyConnections
                    .validationStates[question.id!] ??
                true),
        keyboardType: TextInputType.number,
        isTextStyle: MyStyles.instance.redEA132D_14W500,
        isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
        isBackgroundColor: true,
        maxLength: question.sizeNumberType,
      );
    case 'list':
    final int id = question.id!;
    final selectedValue =
        controller.psychologicalSurveyConnections.dropDownValues[id];
    final options = question.options ?? [];
      return ButtonTheme(
                          alignedDropdown: true,
                          padding: EdgeInsets.zero,
                          child: DrowpdownWidget(
                            textHint: question.questionText ?? "list",
                            value:
                                selectedValue,
                            items: options.map<DropdownMenuItem<String>>((option) {
      return DropdownMenuItem<String>(
        value: option.optionText,
        child: Text(option.optionText ?? '', style: MyStyles.instance.greyAEA0A2_14W500,),
      );
    }).toList(),
                            onChanged: (value) {
                              controller.psychologicalSurveyConnections.dropDownValues[id] = value;
    
                            },
                          ),
                        );
    case 'date':
    final int id = question.id!;
    final controllerMap = controller.psychologicalSurveyConnections;
    final TextEditingController dateController =
        controllerMap.dateControllers[id]!;
    final bool isCalendarVisible = controllerMap.calendarVisibility[id] ?? false;
      return Column(
        children: [
          InkWell(
                              onTap: () {
                                controllerMap.toggleCalendarVisibility(id);
                              },
                              child: TextField(
                                onTap: () {
                                  controllerMap.toggleCalendarVisibility(id);
                                },
                                style: MyStyles.instance.redEA132D_14W500,
                                controller:
                                    dateController,
                                readOnly: true,
                                textAlign: TextAlign.start,
                                cursorColor: MyColors.instance.redEA132D,
                                decoration: InputDecoration(
                                  counterText: "",
                                  contentPadding:
                                      MyMargins
                                          .instance
                                          .marginHorizontal20Vertical15,
                                  filled: true,
                                  isDense: true,
                                  fillColor: MyColors.instance.redEA132D.withValues(
                                    alpha: 0.1,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                    borderSide: BorderSide(
                                      color: MyColors.instance.redEA132D,
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                    borderSide: BorderSide(
                                      color: MyColors.instance.redEA132D,
                                      width: 1.0,
                                    ),
                                  ),
                                  focusColor: MyColors.instance.redEA132D,
                                  hintText: DateFormat('dd/MM/yy')
                .format(controllerMap.datenow),
                                  hintStyle: MyStyles.instance.greyAEA0A2_14W700,
                                  errorStyle: MyStyles.instance.redEA132D_18W600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                        Visibility(
                          visible:
                              isCalendarVisible,
                          child: SfDateRangePicker(
                            onSelectionChanged: (args) {
            controllerMap.selectDate(id, args);
          },
                            todayHighlightColor: MyColors.instance.redEA132D,
                            backgroundColor: MyColors.instance.white,
                            selectionShape:
                                DateRangePickerSelectionShape.rectangle,
                            selectionMode: DateRangePickerSelectionMode.single,
                            selectionColor: MyColors.instance.redEA132D,
                            startRangeSelectionColor:
                                MyColors.instance.redEA132D,
                            endRangeSelectionColor: MyColors.instance.redEA132D,
                            showNavigationArrow: true,
                            rangeSelectionColor: MyColors.instance.redEA132D
                                .withValues(alpha: 0.20),
                            headerStyle: DateRangePickerHeaderStyle(
                              backgroundColor: MyColors.instance.white,
                              textAlign: TextAlign.center,
                              textStyle: MyStyles.instance.black_18W700,
                            ),
                            monthViewSettings: DateRangePickerMonthViewSettings(
                              showTrailingAndLeadingDates: true,
                              dayFormat: "EEE",
                              viewHeaderStyle: DateRangePickerViewHeaderStyle(
                                textStyle: MyStyles.instance.black_16W700,
                              ),
                            ),
                          ),
                        )
        ],
      );
                        
    case 'url':
      final int id = question.id!;
  final urlController =
      controller.psychologicalSurveyConnections.textControllers[id]!;

  return FutureBuilder(
    future:
        controller.psychologicalSurveyConnections.getCurrentCoordinates(),
    builder: (context, snapshot) {
      if (snapshot.connectionState == ConnectionState.done) {
        if (snapshot.hasData) {
          // Una sola vez asigna la coordenada
          if (urlController.text.isEmpty) {
            urlController.text = "https://www.google.com/maps?q=${snapshot.data!}";
          }
        }
        return TextField(
                                
                                style: MyStyles.instance.redEA132D_14W500,
                                controller:
                                    urlController,
                                readOnly: true,
                                textAlign: TextAlign.start,
                                cursorColor: MyColors.instance.redEA132D,
                                decoration: InputDecoration(
                                  counterText: "",
                                  contentPadding:
                                      MyMargins
                                          .instance
                                          .marginHorizontal20Vertical15,
                                  filled: true,
                                  isDense: true,
                                  fillColor: MyColors.instance.redEA132D.withValues(
                                    alpha: 0.1,
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                    borderSide: BorderSide(
                                      color: MyColors.instance.redEA132D,
                                      width: 1.0,
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8.0),
                                    borderSide: BorderSide(
                                      color: MyColors.instance.redEA132D,
                                      width: 1.0,
                                    ),
                                  ),
                                  focusColor: MyColors.instance.redEA132D,
                                  hintText: question.questionText ?? "Ubicación",
                                  hintStyle: MyStyles.instance.greyAEA0A2_14W700,
                                  errorStyle: MyStyles.instance.redEA132D_18W600,
                                ),
                              );
      } else {
        return const CircularProgressIndicator();
      }
    },
  );
    default:
      return SizedBox.shrink(); // Tipo no manejado
  }
}
