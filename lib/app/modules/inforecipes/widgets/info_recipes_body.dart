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
                      child: ListView.builder(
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
                      ),
                    ),
                  ),
    );
  }
}
