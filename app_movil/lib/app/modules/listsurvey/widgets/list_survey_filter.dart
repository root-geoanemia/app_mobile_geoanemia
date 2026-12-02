import 'package:flutter/material.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListSurveyFilter extends StatelessWidget {
  const ListSurveyFilter({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListSurveyController>(
      builder:
          (controller) => Column(
            children: [
              Padding(
                padding: MyMargins.instance.marginHorizontal25Vertical20,
                child: TextFormField(
                  onFieldSubmitted: (value) {
                    controller.getSearchDni(value);
                  },
                  controller:
                      controller.listSurveysConnections.searchDniController,
                  cursorColor: MyColors.instance.redEA132D,
                  style: MyStyles.instance.redEA132D_14W500,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.search,
                      color: MyColors.instance.redEA132D,
                    ),
                    counterText: "",
                    contentPadding:
                        MyMargins.instance.marginHorizontal20Vertical15,
                    filled: true,
                    isDense: true,
                    fillColor: MyColors.instance.redFDE8EB,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.redEA132D,
                        width: 2.0,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                      borderSide: BorderSide(
                        color: MyColors.instance.redEA132D,
                        width: 2.0,
                      ),
                    ),
                    focusColor: MyColors.instance.white,
                    hintText: "Buscar paciente (DNI)",
                    hintStyle: MyStyles.instance.redA9091D_14W500,
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Text(
                  "Lista de Pacientes",
                  style: MyStyles.instance.redEA132D_20W900,
                ),
              ),
              const SizedBox(height: 5),
            ],
          ),
    );
  }
}
