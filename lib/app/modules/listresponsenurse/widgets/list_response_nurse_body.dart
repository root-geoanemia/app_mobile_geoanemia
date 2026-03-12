import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/listresponsenurse/widgets/list_response_nurse.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class ListResponseNurseBody extends StatelessWidget {
  const ListResponseNurseBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListResponseNurseController>(
      builder:
          (controller) =>
              (controller.listNursesConnections.loading)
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
                  : (controller.listNursesConnections.listNurses.isEmpty)
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Center(
                        child: Text(
                          "No hay enfermeras registradas",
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
                        child: ButtonWidget(
                          onTap: () {
                            controller.listNursesConnections
                                .deleteAllResponseNurse();
                          },
                          text: "Borrar todas las encuestas",
                          isRectangular: true,
                          isRed: true,
                        ),
                      ),

                      Expanded(child: ListResponseNurse()),
                    ],
                  ),
    );
  }
}
