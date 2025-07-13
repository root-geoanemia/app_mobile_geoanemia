import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/util/exports.dart';

Widget psychologicalSurveyWidgetForm(
  String typeForm,
  BuildContext context,
  PsychologicalSurveyController controller,
  Question question,
) {
  switch (typeForm) {
    case 'text':
      return Text("text");
    /*TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: question.questionText),
        maxLength: question.sizeText,
        validator:
            question.isRequired
                ? (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null
                : null,
      );*/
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
      return Text("list");

    /*DropdownButtonFormField<String>(
        value:
            question.options
                .firstWhere(
                  (o) => o.isDefault,
                  orElse: () => question.options.first,
                )
                .text,
        decoration: InputDecoration(labelText: question.questionText),
        items:
            question.options.map((option) {
              return DropdownMenuItem(
                value: option.text,
                child: Text(option.text),
              );
            }).toList(),
        onChanged: (_) {},
      );*/
    case 'date':
      return Text("date");
    /*return TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(labelText: question.questionText),
        onTap: () async {},
        validator:
            question.isRequired
                ? (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null
                : null,
      );*/
    case 'url':
      return Text("url");
    /*return TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: question.questionText),
        validator:
            question.isRequired
                ? (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null
                : null,
      );*/
    default:
      return SizedBox.shrink(); // Tipo no manejado
  }
}
