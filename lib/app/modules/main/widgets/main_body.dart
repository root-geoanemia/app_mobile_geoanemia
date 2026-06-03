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
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "Volver al inicio",
                        style: MyStyles.instance.black_22W500,
                      ),
                      const SizedBox(width: 15),
                      InkWell(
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
                    ],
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
                                "Registro de nuevo paciente",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapToListSurveys();
                              },
                              child: Text(
                                "Seguimiento de pacientes",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapToDownload();
                              },
                              child: Text(
                                "Descargar tamizajes",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                          ],
                        )
                        : (controller.mainConnections.typeAccess == "ADMIN")
                        ? Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                controller.tapToUploadFiles();
                              },
                              child: Text(
                                "Subir archivos",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapToEraseResponseNurses();
                              },
                              child: Text(
                                "Borrar respuestas por enfermera",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.tapDownloadTemplate();
                              },
                              child: Text(
                                "Descargar plantilla de formulario",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                            const SizedBox(height: 20),
                            InkWell(
                              onTap: () {
                                controller.goToDeleteForm();
                              },
                              child: Text(
                                "Eliminar formulario por ID",
                                style: MyStyles.instance.redEA132D_25W700,
                              ),
                            ),
                          ],
                        )
                        : Column(
                          mainAxisSize: MainAxisSize.max,
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                controller.tapToAllInfoVideos();
                              },
                              child: Text(
                                "Conoce más sobre la anemia",
                                style: MyStyles.instance.redEA132D_30W500,
                              ),
                            ),
                            const SizedBox(height: 50),
                            InkWell(
                              onTap: () {
                                controller.tapToCalendar();
                              },
                              child: Text(
                                "Calendario de Actividades",
                                style: MyStyles.instance.redEA132D_30W500,
                              ),
                            ),
                            const SizedBox(height: 50),
                            InkWell(
                              onTap: () {
                                controller.tapToRecipes();
                              },
                              child: Text(
                                "Recetas fáciles y deliciosas para prevenir la anemia ",
                                style: MyStyles.instance.redEA132D_30W500,
                              ),
                            ),
                          ],
                        ),
              ),
            ],
          ),
    );
  }
}
