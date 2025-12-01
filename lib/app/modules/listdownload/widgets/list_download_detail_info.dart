import 'package:flutter/material.dart';

import 'package:flutter_svg/svg.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get_state_manager/get_state_manager.dart';

class ListDownloadDetailInfo extends StatelessWidget {
  const ListDownloadDetailInfo({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ListDownloadController>(
      builder:
          (controller) => Expanded(
            child: Scrollbar(
              thumbVisibility: false,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    if (controller
                        .listDownloadConnections
                        .listTotalDownload
                        .isNotEmpty)
                      Padding(
                        padding: MyMargins.instance.marginHorizontal25,
                        child: Container(
                          padding:
                              MyMargins.instance.marginHorizontal10Vertical15,
                          decoration: BoxDecoration(
                            color: MyColors.instance.redFDE8EB,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: MyColors.instance.redEA132D,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Total General",
                                style: MyStyles.instance.redEA132D_20W900,
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Distrito: ${controller.listDownloadConnections.listTotalDownload[0].district ?? ''}",
                                    style: MyStyles.instance.redA9091D_16W500,
                                  ),
                                  Text(
                                    "Niños: ${controller.listDownloadConnections.listTotalDownload[0].children ?? 0}",
                                    style: MyStyles.instance.redA9091D_16W500,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                "Periodo: ${controller.listDownloadConnections.listTotalDownload[0].period ?? ''}",
                                style: MyStyles.instance.redA9091D_16W500,
                              ),
                              const SizedBox(height: 15),
                              (controller
                                          .listDownloadConnections
                                          .listTotalDownload[0]
                                          .children ==
                                      0)
                                  ? SizedBox.shrink()
                                  : Center(
                                    child: InkWell(
                                      onTap: () {
                                        controller.tapTotalDownload(
                                          controller
                                              .listDownloadConnections
                                              .listTotalDownload[0]
                                              .district!,

                                          controller
                                              .listDownloadConnections
                                              .listTotalDownload[0]
                                              .month!,

                                          controller
                                              .listDownloadConnections
                                              .listTotalDownload[0]
                                              .year!,
                                        );
                                      },
                                      child: SvgPicture.asset(
                                        MyImages.instance.buttonDownload,
                                        width: 160,
                                        height: 50,
                                      ),
                                    ),
                                  ),
                            ],
                          ),
                        ),
                      ),

                    const SizedBox(height: 20),

                    //Ya no es necesario porque aparece el otro mensaje
                    /* if (controller
                                      .listDownloadConnections
                                      .listDownload
                                      .isEmpty)
                                    Padding(
                                      padding:
                                          MyMargins.instance.marginHorizontal25,
                                      child: Column(
                                        children: [
                                          const SizedBox(height: 180),
                                          Text(
                                            "No se encuentran tamizajes registrados",
                                            style: MyStyles.instance.black_20W700,
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    ),
      */
                    if (controller
                        .listDownloadConnections
                        .listDownload
                        .isNotEmpty)
                      ListView.builder(
                        itemCount:
                            controller
                                .listDownloadConnections
                                .listDownload
                                .length,
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          final item =
                              controller
                                  .listDownloadConnections
                                  .listDownload[index];
                          return Padding(
                            padding:
                                MyMargins.instance.marginHorizontal25Vertical20,
                            child: Container(
                              padding:
                                  MyMargins
                                      .instance
                                      .marginHorizontal10Vertical15,
                              decoration: BoxDecoration(
                                color: MyColors.instance.redFDE8EB,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: MyColors.instance.redEA132D,
                                  width: 2,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.district ?? "",
                                    style: MyStyles.instance.redEA132D_18W900,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            "Periodo: ",
                                            style:
                                                MyStyles
                                                    .instance
                                                    .redA9091D_16W500,
                                          ),
                                          Text(
                                            item.period ?? "",
                                            style:
                                                MyStyles
                                                    .instance
                                                    .redA9091D_16W500,
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            "Niños: ",
                                            style:
                                                MyStyles
                                                    .instance
                                                    .redA9091D_16W500,
                                          ),
                                          Text(
                                            item.children.toString(),
                                            style:
                                                MyStyles
                                                    .instance
                                                    .redA9091D_16W500,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(width: 10),
                                    ],
                                  ),
                                  const SizedBox(height: 15),
                                  Center(
                                    child: InkWell(
                                      onTap: () {
                                        controller.tapDownload(
                                          item.district!,
                                          item.month!,
                                          item.year!,
                                        );
                                      },
                                      child: SvgPicture.asset(
                                        MyImages.instance.buttonDownload,
                                        width: 160,
                                        height: 50,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),
          ),
    );
  }
}
