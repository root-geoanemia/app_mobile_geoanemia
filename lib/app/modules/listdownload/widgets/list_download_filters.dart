import 'package:flutter/material.dart';

import 'package:geo_anemia/app/global_widgets/dropdown_widget.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class ListDownloadFilters extends StatelessWidget {
  const ListDownloadFilters({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 20),
              Padding(
                padding: MyMargins.instance.marginHorizontal25,
                child: ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DrowpdownWidget(
                    textHint: "Periodo (mm-aa)",
                    value: null,
                    items:
                        controller.listDownloadConnections.monthYearList
                            .map<DropdownMenuItem<String>>((option) {
                              return DropdownMenuItem<String>(
                                value: option,
                                child: Text(
                                  option,
                                  style: MyStyles.instance.redEA132D_14W500,
                                ),
                              );
                            })
                            .toList(),
                    onChanged: (value) {
                      controller.listDownloadConnections.setPeriod(value!);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: MyMargins.instance.marginHorizontal25,
                child: ButtonTheme(
                  alignedDropdown: true,
                  padding: EdgeInsets.zero,
                  child: DrowpdownWidget(
                    textHint: "Distrito",
                    value: null,
                    items:
                        controller.listDownloadConnections.listDistrict
                            .map<DropdownMenuItem<String>>((option) {
                              return DropdownMenuItem<String>(
                                value: option,
                                child: Text(
                                  option ?? '',
                                  style: MyStyles.instance.redEA132D_14W500,
                                ),
                              );
                            })
                            .toList(),
                    onChanged: (value) {
                      controller.listDownloadConnections.setDistrict(value);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Text(
                  "Lista de Tamizajes",
                  style: MyStyles.instance.redEA132D_20W900,
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
    );
  }
}
