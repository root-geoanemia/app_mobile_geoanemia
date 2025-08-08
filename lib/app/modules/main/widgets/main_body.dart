import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class MainBody extends StatelessWidget {
  const MainBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<MainController>(
      builder:
          (controller) => Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  MyImages.instance.backgroundCerroVerde,
                  fit: BoxFit.cover,
                  //opacity: const AlwaysStoppedAnimation(.2),
                ),
              ),
              Padding(
                padding: MyMargins.instance.marginHorizontal25Vertical20,
                child: Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                    onTap: () {
                      //controller.tapToSignOffDialog();
                      controller.tapToWelcome();
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(50),
                        color: MyColors.instance.redEA132D,
                      ),
                      child: Icon(Icons.close, size: 30),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: MyMargins.instance.marginHorizontal25Vertical20,
                child:
                    (controller.mainConnections.typeAccess == "NURSE")
                        ? Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                controller.tapToPsychologicalSurvey();
                              },
                              child: Text(
                                "Seguimiento de pacientes",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            /*const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapToAllInfoVideos();
                              },
                              child: Text(
                                "Encuesta PDTM",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapToCalendar();
                              },
                              child: Text(
                                "Tratamiento y Seguimiento de casos",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),*/
                          ],
                        )
                        : Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                controller.tapToWelcome();
                              },
                              child: Text(
                                "Inicio",
                                style: MyStyles.instance.redEA132D_45W500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            InkWell(
                              onTap: () {
                                controller.tapToAllInfoVideos();
                              },
                              child: Text(
                                "Videos",
                                style: MyStyles.instance.redEA132D_45W500,
                              ),
                            ),
                            const SizedBox(height: 5),
                            InkWell(
                              onTap: () {
                                controller.tapToCalendar();
                              },
                              child: Text(
                                "Calendario",
                                style: MyStyles.instance.redEA132D_45W500,
                              ),
                            ),
                            /* const SizedBox(height: 10),
                    InkWell(
                      onTap: () {
                        controller.tapToSignOffDialog();
                      },
                      child: Text(
                        "Cerrar Sesión",
                        style: MyStyles.instance.redEA132D_45W500,
                      ),
                    ),*/
                          ],
                        ),
              ),
            ],
          ),
    );
  }
}
