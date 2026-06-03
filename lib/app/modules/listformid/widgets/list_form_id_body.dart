import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/listformid/widgets/list_form_id.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListFormIdBody extends StatelessWidget {
  const ListFormIdBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListFormIdController>(
      builder:
          (controller) =>
              (controller.listFormIdConnections.loading)
                  ? Column(
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.25,
                      ),
                      Center(
                        child: CircularProgressIndicator(
                          color: MyColors.instance.redEA132D,
                        ),
                      ),
                    ],
                  )
                  : (controller.listFormIdConnections.listNurses.isEmpty)
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: Text(
                          "No hay formularios actualmente",
                          style: MyStyles.instance.black_20W700,
                        ),
                      ),
                    ],
                  )
                  : Column(
                    children: [
                      Padding(
                        padding:
                            MyMargins.instance.marginHorizontal25Vertical20,
                        child: TextFormField(
                          onFieldSubmitted: (value) {
                            controller.getSearchId(value);
                          },
                          controller:
                              controller
                                  .listFormIdConnections
                                  .searchIdController,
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
                            hintText: "Buscar formulario (ID)",
                            hintStyle: MyStyles.instance.redA9091D_14W500,
                          ),
                        ),
                      ),

                      Expanded(child: ListFormId()),
                      Padding(
                        padding:
                            MyMargins.instance.marginHorizontal25Vertical20,
                        child: ButtonWidget(
                          onTap: () {
                            controller.listFormIdConnections
                                .deleteAllResponseNurse();
                          },
                          text: "Borrar todos los formularios",
                          isRectangular: true,
                          isRed: true,
                        ),
                      ),
                    ],
                  ),
    );
  }
}
