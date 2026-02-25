import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
      final bool onlyLetters = [5, 6, 7, 8, 9].contains(question.id);
      final bool isEnabled =
          controller.psychologicalSurveyConnections.enabledStates[question
              .id!] ??
          true;
      return (question.isShortText == false)
          ? FormFieldWidget(
            text: question.questionText ?? "text",
            readOnly: !isEnabled,
            onChanged: (value) {
              controller.psychologicalSurveyConnections.validateField(
                question.id!,
                value,
                isRequired: question.isRequired ?? false,
              );
            },
            controller:
                controller
                    .psychologicalSurveyConnections
                    .textControllers[question.id!],
            focusNode:
                controller.psychologicalSurveyConnections.focusNodes[question
                    .id!],
            onSubmitted: (p0) {
              controller.psychologicalSurveyConnections.focusNextField(
                context,
                question.id!,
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
              controller.psychologicalSurveyConnections.validateField(
                question.id!,
                value,
                isRequired: question.isRequired ?? false,
              );
            },
            controller:
                controller
                    .psychologicalSurveyConnections
                    .textControllers[question.id!],
            focusNode:
                controller.psychologicalSurveyConnections.focusNodes[question
                    .id!],
            onSubmitted: (p0) {
              controller.psychologicalSurveyConnections.focusNextField(
                context,
                question.id!,
              );
            },
            isError:
                !(controller
                        .psychologicalSurveyConnections
                        .validationStates[question.id!] ??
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
          controller.psychologicalSurveyConnections.enabledStates[question
              .id!] ??
          true;

      return FormFieldWidget(
        text: question.questionText ?? "number",
        readOnly: !isEnabled,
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
          controller.psychologicalSurveyConnections.focusNextField(
            context,
            question.id!,
          );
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
        //maxLength: question.sizeNumberType,
        maxLength: question.maxValue,
      );

    case 'list':
      final int id = question.id!;
      final connections = controller.psychologicalSurveyConnections;

      // 🔹 Distrito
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

              // 🔥 FILTRA CENTROS
              connections.filterHealthCenters(value);
            },
          ),
        );
      }

      // 🔹 Centro de Salud
      if (id == connections.healthCenterQuestionId) {
        // Guarda lista completa una sola vez
        if (connections.allHealthCenters.isEmpty) {
          connections.allHealthCenters = question.options!;
        }

        return ButtonTheme(
          alignedDropdown: true,
          padding: EdgeInsets.zero,
          child: DrowpdownWidget(
            textHint: question.questionText ?? "Centro de Salud",
            value: connections.dropDownValues[id],
            items:
                connections.filteredHealthCenters.isEmpty
                    ? []
                    : connections.filteredHealthCenters
                        .map<DropdownMenuItem<String>>((option) {
                          return DropdownMenuItem<String>(
                            value: option.optionText,
                            child: Text(
                              option.optionText ?? '',
                              style: MyStyles.instance.redEA132D_14W500,
                            ),
                          );
                        })
                        .toList(),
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
              for (final q in connections.questionsFormModel.questions ?? []) {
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
              }

              controller.update();
            },
          ),
        );
      }

      // 🔹 Otros dropdowns normales
      return ButtonTheme(
        alignedDropdown: true,
        padding: EdgeInsets.zero,
        child: DrowpdownWidget(
          textHint: question.questionText ?? "list",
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
            connections.dropDownValues[id] = value;
          },
        ),
      );
    case 'date':
      final int id = question.id!;
      final controllerMap = controller.psychologicalSurveyConnections;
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
          controller.psychologicalSurveyConnections.textControllers[id]!;

      // Disparamos la lógica de ubicación si el campo de texto está vacío.
      // El controlador se actualizará solo y la vista reflejará el cambio al instante.
      if (urlController.text.isEmpty) {
        controller.psychologicalSurveyConnections.fetchLocationAndUpdate(
          urlController,
        );
      }

      /*return FutureBuilder(
        future:
            controller.psychologicalSurveyConnections
                .getCurrentCoordinatesOnce(),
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
      );*/
      return Visibility(
        visible: false,
        child: TextField(
          style: MyStyles.instance.redEA132D_14W500,
          controller: urlController,
          readOnly:
              true, // Lo mantienes en solo lectura para que no lo editen manualmente
          textAlign: TextAlign.start,
          cursorColor: MyColors.instance.redEA132D,
          decoration: InputDecoration(
            counterText: "",
            contentPadding: MyMargins.instance.marginHorizontal20Vertical15,
            filled: true,
            isDense: true,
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
        ),
      );
    case 'calculated':
      return FormFieldWidget(
        text: question.questionText ?? "calculado",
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
