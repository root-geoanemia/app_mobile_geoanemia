import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

Widget updateSurveyWidgetForm(
  String typeForm,
  BuildContext context,
  UpdateSurveyController controller,
  Question question,
) {
  switch (typeForm) {
    case 'text':
      final bool onlyLetters = [5, 6, 7, 8, 9].contains(question.id);
      final bool isEnabled =
          controller.updateSurveyConnections.enabledStates[question.id!] ??
          true;
      return (question.isShortText == false)
          ? FormFieldWidget(
            text: question.questionText ?? "text",
            onChanged: (value) {
              controller.updateSurveyConnections.validateField(
                question.id!,
                value,
                isRequired: question.isRequired ?? false,
              );
            },
            controller:
                controller.updateSurveyConnections.textControllers[question
                    .id!],
            focusNode:
                controller.updateSurveyConnections.focusNodes[question.id!],
            onSubmitted: (p0) {
              controller.updateSurveyConnections.focusNextField(
                context,
                question.id!,
              );
            },
            isError:
                !(controller.updateSurveyConnections.validationStates[question
                        .id!] ??
                    true),
            keyboardType: TextInputType.multiline,
            minLines: 1,
            maxLines: 5,
            maxLength: question.maxLength,
            isTextStyle: MyStyles.instance.redEA132D_14W500,
            isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
            isBackgroundColor: true,
            inputFormatters:
                onlyLetters
                    ? [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'),
                      ),
                    ]
                    : null,
          )
          : FormFieldWidget(
            text: question.questionText ?? "text",
            readOnly: !isEnabled,
            onChanged: (value) {
              controller.updateSurveyConnections.validateField(
                question.id!,
                value,
                isRequired: question.isRequired ?? false,
              );
            },
            controller:
                controller.updateSurveyConnections.textControllers[question
                    .id!],
            focusNode:
                controller.updateSurveyConnections.focusNodes[question.id!],
            onSubmitted: (p0) {
              controller.updateSurveyConnections.focusNextField(
                context,
                question.id!,
              );
            },
            isError:
                !(controller.updateSurveyConnections.validationStates[question
                        .id!] ??
                    true),
            keyboardType: TextInputType.text,
            maxLength: question.maxLength,
            isTextStyle: MyStyles.instance.redEA132D_14W500,
            isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
            isBackgroundColor: true,
            inputFormatters:
                onlyLetters
                    ? [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'),
                      ),
                    ]
                    : null,
          );
    case 'number':
      final bool isEnabled =
          controller.updateSurveyConnections.enabledStates[question.id!] ??
          true;
      // 🔥 Identificamos si esta pregunta es la que depende del dropdown de Documento
      final bool isDocumentField =
          question.dependsOnQuestion != null &&
          question.dependsOnQuestion ==
              controller.updateSurveyConnections.typeDocument;
      return FormFieldWidget(
        text: question.questionText ?? "number",
        readOnly: !isEnabled,
        onChanged: (value) {
          controller.updateSurveyConnections.validateField(
            question.id!,
            value,
            isRequired: question.isRequired ?? false,
          );
        },
        controller:
            controller.updateSurveyConnections.textControllers[question.id!],
        focusNode: controller.updateSurveyConnections.focusNodes[question.id!],
        onSubmitted: (p0) {
          controller.updateSurveyConnections.focusNextField(
            context,
            question.id!,
          );
        },
        isError:
            !(controller.updateSurveyConnections.validationStates[question
                    .id!] ??
                true),
        keyboardType: TextInputType.number,
        isTextStyle: MyStyles.instance.redEA132D_14W500,
        isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
        isBackgroundColor: true,
        //maxLength: question.sizeNumberType,
        maxLength: question.maxValue,
        inputFormatters:
            isDocumentField ? [FilteringTextInputFormatter.digitsOnly] : null,
      );
    case 'list':
      final int id = question.id!;
      final selectedValue =
          controller.updateSurveyConnections.dropDownValues[id];
      final options = question.options ?? [];

      final connections = controller.updateSurveyConnections;
      if (id == connections.districtQuestionId) {
        return ButtonTheme(
          alignedDropdown: true,
          padding: EdgeInsets.zero,
          child: DrowpdownWidget(
            textHint: question.questionText ?? "Distrito",
            value: connections.dropDownValues[id],
            items:
                question.options!.map<DropdownMenuItem<String>>((option) {
                  return DropdownMenuItem<String>(
                    value: option.optionText,
                    child: Text(
                      option.optionText ?? '',
                      style: MyStyles.instance.redEA132D_14W500,
                    ),
                  );
                }).toList(),
            onChanged: (value) {
              if (value == null) return;
              connections.dropDownValues[id] = value;
              connections.filterHealthCenters(value);
              controller.update();
            },
          ),
        );
      }

      if (id == connections.healthCenterQuestionId) {
        // Guarda lista completa una sola vez
        if (connections.allHealthCenters.isEmpty) {
          connections.allHealthCenters = question.options!;

          final district =
              connections.dropDownValues[connections.districtQuestionId];

          if (district != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              connections.filterHealthCenters(district, fromInit: true);
            });
          }
        }

        return ButtonTheme(
          alignedDropdown: true,
          padding: EdgeInsets.zero,
          child: DrowpdownWidget(
            textHint: question.questionText ?? "Centro de Salud",
            value: connections.dropDownValues[id],
            items:
                connections.filteredHealthCenters.map<DropdownMenuItem<String>>(
                  (option) {
                    return DropdownMenuItem<String>(
                      value: option.optionText,
                      child: Text(
                        option.optionText ?? '',
                        style: MyStyles.instance.redEA132D_14W500,
                      ),
                    );
                  },
                ).toList(),
            onChanged: (value) {
              connections.dropDownValues[id] = value;
              connections.validationStates[id] = true;
              controller.update();
            },
          ),
        );
      }

      if (id == connections.typeDocument) {
        return ButtonTheme(
          alignedDropdown: true,
          padding: EdgeInsets.zero,
          child: DrowpdownWidget(
            textHint: question.questionText ?? "Tipo de documento",
            value: connections.dropDownValues[id],
            items:
                question.options!.map<DropdownMenuItem<String>>((option) {
                  return DropdownMenuItem<String>(
                    value: option.optionText,
                    child: Text(
                      option.optionText ?? '',
                      style: MyStyles.instance.redEA132D_14W500,
                    ),
                  );
                }).toList(),
            onChanged: (value) {
              /*connections.dropDownValues[id] = value;
              connections.enabledStates[4] = true;
              if (connections.dropDownValues[id] == "DNI") {
                connections.questionsFormModel.questions![4].maxLength = 8;
              } else if (connections.dropDownValues[id] == "CE") {
                connections.questionsFormModel.questions![4].maxLength = 9;
              } else {
                connections.questionsFormModel.questions![4].maxLength = 50;
              }
              controller.update();*/
              if (value == null) return;
              connections.dropDownValues[id] = value;
              /*for (final q in connections.questionsFormModel.questions ?? []) {
                if (q.dependsOnQuestion == id) {
                  connections.enabledStates[q.id!] = value.isNotEmpty;

                  if (value.isEmpty) {
                    connections.textControllers[q.id!]?.clear();
                    connections.validationStates[q.id!] = false;
                  }
                }
              }
              if (value == "DNI") {
                final dependent = connections.questionsFormModel.questions!
                    .firstWhere((q) => q.dependsOnQuestion == id);
                dependent.maxValue = 8;
              } else if (value == "CE") {
                final dependent = connections.questionsFormModel.questions!
                    .firstWhere((q) => q.dependsOnQuestion == id);
                dependent.maxValue = 9;
              } else {
                final dependent = connections.questionsFormModel.questions!
                    .firstWhere((q) => q.dependsOnQuestion == id);
                dependent.maxValue = 50;
              }*/
              connections.evaluateDocumentTypeDependency(value);
              controller.update();
            },
          ),
        );
      }

      return ButtonTheme(
        alignedDropdown: true,
        padding: EdgeInsets.zero,
        child: DrowpdownWidget(
          textHint: question.questionText ?? "list",
          /*DropdownButtonFormField<String>(
          hint: Text(
            question.questionText ?? "list",
            style: MyStyles.instance.greyAEA0A2_14W700,
          ), */
          value: selectedValue,
          items:
              options.map<DropdownMenuItem<String>>((option) {
                return DropdownMenuItem<String>(
                  value: option.optionText,
                  child: Text(
                    option.optionText ?? '',
                    style: MyStyles.instance.redEA132D_14W500,
                  ),
                );
              }).toList(),
          onChanged: (value) {
            controller.updateSurveyConnections.dropDownValues[id] = value;
          },
        ),
      );
    case 'date':
      final int id = question.id!;
      final controllerMap = controller.updateSurveyConnections;
      final TextEditingController dateController =
          controllerMap.dateControllers[id]!;
      final bool isCalendarVisible =
          controllerMap.calendarVisibility[id] ?? false;
      return Column(
        children: [
          TextField(
            onTap: () {
              controller.toggleCalendarVisibility(id);
            },
            style: MyStyles.instance.redEA132D_14W500,
            controller: dateController,
            readOnly: true,
            textAlign: TextAlign.start,
            cursorColor: MyColors.instance.redEA132D,
            decoration: InputDecoration(
              counterText: "",
              contentPadding: MyMargins.instance.marginHorizontal20Vertical15,
              filled: true,
              isDense: true,
              fillColor: MyColors.instance.redEA132D.withValues(alpha: 0.1),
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
              hintText: DateFormat('yyyy-MM-dd').format(controllerMap.datenow),
              hintStyle: MyStyles.instance.greyAEA0A2_14W700,
              errorStyle: MyStyles.instance.redEA132D_18W600,
            ),
          ),
          Visibility(
            visible: isCalendarVisible,
            child: SfDateRangePicker(
              onSelectionChanged: (args) {
                controller.selectDate(id, args);
              },
              todayHighlightColor: MyColors.instance.redEA132D,
              backgroundColor: MyColors.instance.white,
              selectionShape: DateRangePickerSelectionShape.rectangle,
              selectionMode: DateRangePickerSelectionMode.single,
              selectionColor: MyColors.instance.redEA132D,
              startRangeSelectionColor: MyColors.instance.redEA132D,
              endRangeSelectionColor: MyColors.instance.redEA132D,
              showNavigationArrow: true,
              rangeSelectionColor: MyColors.instance.redEA132D.withValues(
                alpha: 0.20,
              ),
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
          ),
        ],
      );

    case 'url':
      final int id = question.id!;
      final urlController =
          controller.updateSurveyConnections.textControllers[id]!;

      return FutureBuilder(
        future: controller.updateSurveyConnections.getCurrentCoordinatesOnce(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            if (snapshot.hasData) {
              // Una sola vez asigna la coordenada
              if (urlController.text.isEmpty) {
                /*urlController.text =
                    "https://www.google.com/maps?q=${snapshot.data!}";*/
                if (snapshot.data! == "Permiso denegado permanentemente") {
                  urlController.text = "https://www.google.com/maps";
                } else {
                  urlController.text =
                      "https://www.google.com/maps?q=${snapshot.data!}";
                  //controller.psychologicalSurveyConnections.ubication = true;
                }
              }
            }
            return TextField(
              style: MyStyles.instance.redEA132D_14W500,
              controller: urlController,
              readOnly: true,
              textAlign: TextAlign.start,
              cursorColor: MyColors.instance.redEA132D,
              decoration: InputDecoration(
                counterText: "",
                contentPadding: MyMargins.instance.marginHorizontal20Vertical15,
                filled: true,
                isDense: true,
                //fillColor: MyColors.instance.redEA132D.withValues(alpha: 0.1),
                fillColor: MyColors.instance.greyD9D9D9,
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
    case 'calculated':
      return FormFieldWidget(
        text: question.questionText ?? "calculado",
        onChanged: (value) {
          controller.updateSurveyConnections.validateField(
            question.id!,
            value,
            isRequired: question.isRequired ?? false,
          );
        },
        controller:
            controller.updateSurveyConnections.textControllers[question.id!],
        readOnly: true,
        keyboardType: TextInputType.number,
        isTextStyle: MyStyles.instance.redEA132D_14W500,
        isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
        isBackgroundColor: false,
        maxLength: question.maxLength,
      );
    default:
      return SizedBox.shrink(); // Tipo no manejado
  }
}
