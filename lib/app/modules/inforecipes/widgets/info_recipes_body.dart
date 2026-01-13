import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class InfoRecipesBody extends StatelessWidget {
  const InfoRecipesBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<InfoRecipesController>(
      builder:
          (controller) =>
              (controller.infoRecipesConnections.loading)
                  ? Center(
                    child: CircularProgressIndicator(
                      color: MyColors.instance.redEA132D,
                    ),
                  )
                  : SizedBox(
                    height: MediaQuery.sizeOf(context).height * 0.85,
                    child: Scrollbar(
                      thumbVisibility: false,
                      child: SingleChildScrollView(
                        controller: ScrollController(),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25),
                          child: Column(
                            mainAxisSize: MainAxisSize.max,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(height: 20),
                              Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  "Infografías",
                                  style: MyStyles.instance.redEA132D_20W700,
                                ),
                              ),
                              const SizedBox(height: 20),
                              InkWell(
                                onTap: () {
                                  controller.popImage(1);
                                },
                                child: Container(
                                  height: 180,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 2,
                                      color: MyColors.instance.redEA132D,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(20),
                                      right: Radius.circular(20),
                                    ),
                                    child: Image.asset(
                                      MyImages.instance.alimentos,
                                      width: MediaQuery.of(context).size.width,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Text(
                                "Alimentos y contenido de hierro",
                                style: MyStyles.instance.black_18W700,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 30),
                              InkWell(
                                onTap: () {
                                  controller.popImage(2);
                                },
                                child: Container(
                                  height: 180,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 2,
                                      color: MyColors.instance.redEA132D,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(20),
                                      right: Radius.circular(20),
                                    ),
                                    child: Image.asset(
                                      MyImages.instance.trataAnemia,
                                      width: MediaQuery.of(context).size.width,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Text(
                                "¿Cómo se trata la anemia?",
                                style: MyStyles.instance.black_18W700,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 30),
                              InkWell(
                                onTap: () {
                                  controller.popImage(3);
                                },
                                child: Container(
                                  height: 180,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 2,
                                      color: MyColors.instance.redEA132D,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(20),
                                      right: Radius.circular(20),
                                    ),
                                    child: Image.asset(
                                      MyImages.instance.porciones,
                                      width: MediaQuery.of(context).size.width,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Text(
                                "Porciones ideales por edad",
                                style: MyStyles.instance.black_18W700,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(height: 30),
                              InkWell(
                                onTap: () {
                                  controller.popImage(4);
                                },
                                child: Container(
                                  height: 180,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      width: 2,
                                      color: MyColors.instance.redEA132D,
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(20),
                                      right: Radius.circular(20),
                                    ),
                                    child: Image.asset(
                                      MyImages.instance.queAnemia,
                                      width: MediaQuery.of(context).size.width,
                                      fit: BoxFit.contain,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 15),
                              Text(
                                "¿Qué es la anemia?",
                                style: MyStyles.instance.black_18W700,
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(width: double.infinity, height: 30),
                              Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  "Libros",
                                  style: MyStyles.instance.redEA132D_20W700,
                                ),
                              ),
                              SizedBox(height: 20),
                              GestureDetector(
                                onTap: () {
                                  controller.downloadPdf(1);
                                },
                                child: Text(
                                  "Libro de Nutrición ciclo 1",
                                  style: MyStyles.instance.black_18W700
                                      .copyWith(
                                        decoration: TextDecoration.underline,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () {
                                  controller.downloadPdf(2);
                                },
                                child: Text(
                                  "Libro de Nutrición ciclo 2",
                                  style: MyStyles.instance.black_18W700
                                      .copyWith(
                                        decoration: TextDecoration.underline,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 30),
                              Align(
                                alignment: Alignment.topLeft,
                                child: Text(
                                  "Recetario",
                                  style: MyStyles.instance.redEA132D_20W700,
                                ),
                              ),
                              const SizedBox(height: 20),
                              GestureDetector(
                                onTap: () {
                                  controller.downloadPdf(3);
                                },
                                child: Text(
                                  "Recetario\nPlan de lucha contra la anemia",
                                  style: MyStyles.instance.black_18W700
                                      .copyWith(
                                        decoration: TextDecoration.underline,
                                      ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                              const SizedBox(height: 40),
                            ],
                          ),
                        ),
                      ),

                      /* ListView.builder(
                        itemCount:
                            controller
                                .infoRecipesConnections
                                .listRecipes
                                .length,
                        physics: const AlwaysScrollableScrollPhysics(),
                        shrinkWrap: false,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding:
                                MyMargins.instance.marginHorizontal30Vertical25,
                            child: Column(
                              mainAxisSize: MainAxisSize.max,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    controller.tapToDetailVideo(
                                      controller
                                              .infoRecipesConnections
                                              .listRecipes[index]
                                              .id ??
                                          0,
                                    );
                                  },
                                  child: Container(
                                    height: 200,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        width: 2,
                                        color: MyColors.instance.redEA132D,
                                      ),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.horizontal(
                                        left: Radius.circular(20),
                                        right: Radius.circular(20),
                                      ),
                                      child:
                                          (controller
                                                      .infoRecipesConnections
                                                      .listRecipes[index]
                                                      .file ==
                                                  null)
                                              ? Image.asset(
                                                MyImages
                                                    .instance
                                                    .logoBloodPrincipalPng,
                                                width:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.width,
                                                fit: BoxFit.fill,
                                              )
                                              : Image.network(
                                                controller
                                                    .infoRecipesConnections
                                                    .listRecipes[index]
                                                    .file!,
                                                width:
                                                    MediaQuery.of(
                                                      context,
                                                    ).size.width,
                                                fit: BoxFit.fill,
                                                loadingBuilder: (
                                                  BuildContext context,
                                                  Widget child,
                                                  ImageChunkEvent?
                                                  loadingProgress,
                                                ) {
                                                  if (loadingProgress == null) {
                                                    return child; // Imagen ya cargada
                                                  }
                                                  return Center(
                                                    child: CircularProgressIndicator(
                                                      value:
                                                          loadingProgress
                                                                      .expectedTotalBytes !=
                                                                  null
                                                              ? loadingProgress
                                                                      .cumulativeBytesLoaded /
                                                                  loadingProgress
                                                                      .expectedTotalBytes!
                                                              : null,
                                                      color:
                                                          MyColors
                                                              .instance
                                                              .redEA132D,
                                                    ),
                                                  );
                                                },
                                                errorBuilder: (
                                                  context,
                                                  error,
                                                  stackTrace,
                                                ) {
                                                  return const Icon(
                                                    Icons.broken_image,
                                                  ); // Puedes personalizar esto también
                                                },
                                              ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 15),
                                Text(
                                  controller
                                          .infoRecipesConnections
                                          .listRecipes[index]
                                          .title ??
                                      "",
                                  style: MyStyles.instance.black_18W700,
                                  textAlign: TextAlign.start,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          );
                        },
                      ),*/
                    ),
                  ),
    );
  }
}
