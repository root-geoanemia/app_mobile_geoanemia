import 'package:flutter/material.dart';

Widget psychologicalSurveyWidgetForm(String typeForm) {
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
      return Text("number");
    /*TextFormField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(labelText: question.questionText),
        maxLength: question.sizeNumber,
        validator:
            question.isRequired
                ? (value) =>
                    value == null || value.isEmpty ? 'Campo requerido' : null
                : null,
      );*/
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
