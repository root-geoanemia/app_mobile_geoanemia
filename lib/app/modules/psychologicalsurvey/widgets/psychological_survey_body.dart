import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

import '../../../util/exports.dart';

class PsychologicalSurveyBody extends StatelessWidget {
  const PsychologicalSurveyBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PsychologicalSurveyController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal20Vertical30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "Distrito:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DrowpdownWidget(
                    textHint: "Selecciona el distrito",
                    value:
                        controller
                            .psychologicalSurveyConnections
                            .dropDownDistrict,
                    items: [
                      DropdownMenuItem<String>(
                        value: "1",
                        child: Text("Tiabaya",  style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),),
                      ),
                      DropdownMenuItem<String>(
                        value: "2",
                        child: Text(
                          "Uchumayo",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "3",
                        child: Text(
                          "La Joya",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "4",
                        child: Text(
                          "Matarani",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "5",
                        child: Text(
                          "Yarabamba",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      controller.dropDownOptionDistrict(value.toString());
                    },
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Centro de Salud:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DrowpdownWidget(
                    textHint: "Selecciona el Centro de Salud",
                    value:
                        controller
                            .psychologicalSurveyConnections
                            .dropDownHealthCenter,
                    items: [
                      DropdownMenuItem<String>(
                        value: "1",
                        child: Text(
                          "Puesto de Salud Yarabamba",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "2",
                        child: Text(
                          "Centro de Salud Matarani",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "3",
                        child: Text(
                          "Centro de Salud La Joya",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "4",
                        child: Text(
                          "Centro de Salud El Cruce",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "5",
                        child: Text(
                          "Puesto de Salud Los Medanos",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "6",
                        child: Text(
                          "Puesto de Salud Benito Lazo",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "7",
                        child: Text(
                          "Puesto de Salud Cerrito Buena Vista",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "8",
                        child: Text(
                          "Puesto de Salud La Cano",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "9",
                        child: Text(
                          "Centro de Salud San Isidro",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "10",
                        child: Text(
                          "Puesto de Salud San José",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "11",
                        child: Text(
                          "Puesto de Salud San Camilo 6",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "12",
                        child: Text(
                          "Puesto de Salud San Camilo 7",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "13",
                        child: Text(
                          "Centro de Salud Uchumayo",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "14",
                        child: Text(
                          "Centro Salud Tiabaya",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "15",
                        child: Text(
                          "Centro de Salud Congata",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "16",
                        child: Text(
                          "Centro de Salud Cerro Verde",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            const TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      controller.dropDownOptionHealthCenter(value.toString());
                    },
                  ),
                ),
                const SizedBox(height: 15),
                Text(
                  "Tipo de paciente:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DrowpdownWidget(
                    textHint: "Selecciona el tipo de paciente",
                    value:
                        controller
                            .psychologicalSurveyConnections
                            .dropDownTypePatient,
                    items: [
                      DropdownMenuItem<String>(
                        value: "1",
                        child: Text("Madre gestante",  style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),),
                      ),
                      DropdownMenuItem<String>(
                        value: "2",
                        child: Text(
                          "Nino menor de 5 anios",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "3",
                        child: Text(
                          "Nina menor a 5 anios",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      controller.dropDownOptionTypePatient(value.toString());
                    },
                  ),
                ),
                const SizedBox(height: 15),
                
                
                
                
                Text(
                  "Input en formato Fecha - Hora",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                InkWell(
                  onTap: () {
                    controller.tapVisibleCalendar();
                  },
                  child: TextField(
                    onTap: () {
                      controller.tapVisibleCalendar();
                    },
                    style: MyStyles.instance.redEA132D_14W500,
                    controller:
                        controller
                            .psychologicalSurveyConnections
                            .dateController,
                    readOnly: true,
                    textAlign: TextAlign.start,
                    cursorColor: MyColors.instance.redEA132D,
                    decoration: InputDecoration(
                      counterText: "",
                      contentPadding:
                          MyMargins.instance.marginHorizontal20Vertical15,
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
                      hintText: DateFormat('dd/MM/yy').format(
                        controller.psychologicalSurveyConnections.datenow,
                      ),
                      hintStyle: MyStyles.instance.greyAEA0A2_14W700,
                      errorStyle: MyStyles.instance.redEA132D_18W600,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Visibility(
                  visible:
                      controller
                          .psychologicalSurveyConnections
                          .visibilityCalendar,
                  child: SfDateRangePicker(
                    onSelectionChanged: controller.selectionChangedCalendar,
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
                const SizedBox(height: 10),
                Text(
                  "Input en formato Text(*):",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                FormFieldWidget(
                  text: "Ingresar Texto",
                  onChanged: (value) {
                    controller.validateText(value);
                  },
                  controller:
                      controller.psychologicalSurveyConnections.textController,
                  focusNode:
                      controller.psychologicalSurveyConnections.fieldText,
                  onSubmitted: (p0) {
                    FocusScope.of(context).requestFocus(
                      controller.psychologicalSurveyConnections.fieldEmail,
                    );
                  },
                  isError:
                      !controller.psychologicalSurveyConnections.isValidText,
                  keyboardType: TextInputType.multiline,
                  minLines: 1,
                  maxLines: 5,
                  isTextStyle: MyStyles.instance.redEA132D_14W500,
                  isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
                  isBackgroundColor: true,
                ),
                const SizedBox(height: 10),
                Text(
                  "Input en formato email:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                FormFieldWidget(
                  text: "Ingresar Email",
                  onChanged: (value) {
                    controller.validateEmail(value);
                  },
                  controller:
                      controller.psychologicalSurveyConnections.emailController,
                  focusNode:
                      controller.psychologicalSurveyConnections.fieldEmail,
                  onSubmitted: (p0) {
                    FocusScope.of(context).unfocus();
                  },
                  isError:
                      !controller.psychologicalSurveyConnections.isValidEmail,
                  keyboardType: TextInputType.emailAddress,
                  isTextStyle: MyStyles.instance.redEA132D_14W500,
                  isTextStyleHint: MyStyles.instance.greyAEA0A2_14W700,
                  isBackgroundColor: true,
                ),
                const SizedBox(height: 10),
                Text(
                  "Input en formato opción Multiple:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        controller.tapMultipleOption();
                      },
                      child: Container(
                        padding: MyMargins.instance.marginHorizontal15Vertical5,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: MyColors.instance.redEA132D,
                          ),
                          borderRadius: BorderRadius.circular(5),
                          color:
                              (controller
                                      .psychologicalSurveyConnections
                                      .optionMultiple)
                                  ? MyColors.instance.redEA132D
                                  : MyColors.instance.redEA132D.withValues(
                                    alpha: 0.1,
                                  ),
                        ),
                        child: Text(
                          "Si",
                          style:
                              (controller
                                      .psychologicalSurveyConnections
                                      .optionMultiple)
                                  ? MyStyles.instance.white_14W700
                                  : MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                    ),
                    SizedBox(width: 15),
                    InkWell(
                      onTap: () {
                        controller.tapMultipleOption();
                      },
                      child: Container(
                        padding: MyMargins.instance.marginHorizontal15Vertical5,
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: MyColors.instance.redEA132D,
                          ),
                          borderRadius: BorderRadius.circular(5),
                          color:
                              (!controller
                                      .psychologicalSurveyConnections
                                      .optionMultiple)
                                  ? MyColors.instance.redEA132D
                                  : MyColors.instance.redEA132D.withValues(
                                    alpha: 0.1,
                                  ),
                        ),
                        child: Text(
                          "No",
                          style:
                              (!controller
                                      .psychologicalSurveyConnections
                                      .optionMultiple)
                                  ? MyStyles.instance.white_14W700
                                  : MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "Input en formato tipo seleccion A:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                
                const SizedBox(height: 20),
                ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DropdownButtonFormField(
                    icon: Icon(
                      Icons.expand_more,
                      color: MyColors.instance.redEA132D,
                      size: 20,
                    ),
                    value:
                        controller
                            .psychologicalSurveyConnections
                            .dropDownDistrict,
                    style: MyStyles.instance.greyAEA0A2_14W700,
                    dropdownColor: MyColors.instance.redFDE8EB,
                    hint: Text(
                      "Seleccion una opción",
                      style: MyStyles.instance.greyAEA0A2_14W700,
                    ),
                    isExpanded: true,
                    /*items:
                          _.localsConnections.listPricesModel.data!.range!
                              .map<DropdownMenuItem<String>>((e) {
                                return DropdownMenuItem<String>(
                                  value: e.value.toString(),
                                  child: Text(e.label!),
                                );
                              })
                              .toList(),*/
                    items: [
                      const DropdownMenuItem<String>(
                        value: "",
                        child: Text("Precio"),
                      ),
                      DropdownMenuItem<String>(
                        value: "1",
                        child: Text(
                          "S/. 0 - 50",
                          style: MyStyles.instance.greyAEA0A2_14W700.merge(
                            TextStyle(fontFamily: "Aileron"),
                          ),
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "2",
                        child: Text(
                          "S/. 50 - 100",
                          style: MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "3",
                        child: Text(
                          "S/. 100 - 150",
                          style: MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "4",
                        child: Text(
                          "S/. 150 - 200",
                          style: MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                      DropdownMenuItem<String>(
                        value: "5",
                        child: Text(
                          "S/. 200 a más",
                          style: MyStyles.instance.greyAEA0A2_14W700,
                        ),
                      ),
                    ],
                    onChanged: (value) {
                      controller.dropDownOptionDistrict(value.toString());
                    },
                    decoration: InputDecoration(
                      contentPadding:
                          MyMargins.instance.marginHorizontal5Vertical15,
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
                      hintStyle: MyStyles.instance.greyAEA0A2_14W700,
                      errorStyle: MyStyles.instance.redEA132D_14W500,
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: MyColors.instance.redEA132D,
                          width: 1.0,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                        borderSide: BorderSide(
                          color: MyColors.instance.redEA132D,
                          width: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  "Input en formato tipo seleccion B:",
                  style: MyStyles.instance.redEA132D_18W500,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    InkWell(
                      onTap: () {
                        controller.tapCheck1();
                      },
                      child: Row(
                        children: [
                          Checkbox(
                            activeColor: MyColors.instance.redEA132D,
                            checkColor: MyColors.instance.white,
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: Colors.black),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            side: BorderSide(
                              color: MyColors.instance.redEA132D,
                              width: 1,
                              style: BorderStyle.solid,
                            ),
                            value:
                                controller
                                    .psychologicalSurveyConnections
                                    .isChecked1,
                            onChanged: (newValue) {
                              controller.tapCheck1();
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          Text(
                            "Opc1",
                            style: MyStyles.instance.redEA132D_14W500,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 15),
                    InkWell(
                      onTap: () {
                        controller.tapCheck2();
                      },
                      child: Row(
                        children: [
                          Checkbox(
                            activeColor: MyColors.instance.redEA132D,
                            checkColor: MyColors.instance.white,
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: Colors.black),
                              borderRadius: BorderRadius.circular(3),
                            ),
                            side: BorderSide(
                              color: MyColors.instance.redEA132D,
                              width: 1,
                              style: BorderStyle.solid,
                            ),
                            value:
                                controller
                                    .psychologicalSurveyConnections
                                    .isChecked2,
                            onChanged: (newValue) {
                              controller.tapCheck2();
                            },
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                          Text(
                            "Opc2",
                            style: MyStyles.instance.redEA132D_14W500,
                          ),
                        ],
                      ),
                    ),
                  ],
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
                        controller.tapToMessageInfo();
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
    );
  }
}
