import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class UploadFilesBody extends StatelessWidget {
  UploadFilesBody({super.key});

  final UploadFilesController controller = Get.put(UploadFilesController());

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UploadFilesController>(
      builder:
          (controller) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 5),
                ButtonWidget(
                  onTap: () {
                    controller.uploadFiles();
                  },
                  text: "Subir archivo",
                  isRed: true,
                  isRectangular: true,
                ),
                const SizedBox(height: 30),
                Expanded(
                  child: DataTable2(
                    columnSpacing: 12,
                    horizontalMargin: 12,
                    minWidth: 700,
                    headingRowColor: WidgetStateProperty.all(
                      MyColors.instance.redEA132D.withValues(alpha: 0.15),
                    ),
                    headingRowHeight: 80,
                    dataRowHeight: 80,

                    headingTextStyle: MyStyles.instance.redA9091D_16W500,

                    border: TableBorder(
                      top: BorderSide(color: MyColors.instance.black),
                      bottom: BorderSide(color: MyColors.instance.black),
                      left: BorderSide(color: MyColors.instance.black),
                      right: BorderSide(color: MyColors.instance.black),
                      horizontalInside: BorderSide(color: Colors.grey[300]!),
                      verticalInside: BorderSide(
                        color: MyColors.instance.black,
                      ),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(5),
                        topRight: Radius.circular(5),
                      ),
                    ),

                    columns: [
                      DataColumn2(
                        label: Center(
                          child: Text(
                            'ID',
                            maxLines: 2,
                            softWrap: true,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        size: ColumnSize.S,
                      ),
                      DataColumn2(
                        label: Center(
                          child: Text(
                            'Archivo Subido',
                            maxLines: 2,
                            softWrap: true,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        size: ColumnSize.L,
                      ),

                      DataColumn2(
                        label: Center(
                          child: Text(
                            'Fecha de Subida',
                            maxLines: 2,
                            softWrap: true,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        size: ColumnSize.M,
                      ),
                      DataColumn2(
                        label: Center(
                          child: Text(
                            'Resultado',
                            maxLines: 2,
                            softWrap: true,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        size: ColumnSize.M,
                      ),
                      DataColumn2(
                        label: Center(
                          child: Text(
                            'Archivos de Errores',
                            maxLines: 2,
                            softWrap: true,
                            textAlign: TextAlign.center,
                          ),
                        ),
                        numeric: true,
                        size: ColumnSize.L,
                      ),
                    ],
                    rows: List<DataRow>.generate(100, (index) {
                      bool isSuccess = index % 2 == 0;
                      return DataRow(
                        cells: [
                          DataCell(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                child: Text(
                                  ((index + 1)).toString(),
                                  style: MyStyles.instance.black_14W500,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),

                          DataCell(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.insert_drive_file,
                                      color: MyColors.instance.blueLink,
                                      size: 16,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        'archivo_correcto${index}.csv',
                                        style:
                                            MyStyles.instance.blueLink_14W500,
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            onTap: () {
                              controller.downloadFile();
                            },
                          ),
                          DataCell(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                child: Text(
                                  '24 de febrero 2026, 10:50',
                                  style: MyStyles.instance.black_14W500,
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      isSuccess
                                          ? Icons.check_circle
                                          : Icons.error,
                                      color:
                                          isSuccess ? Colors.green : Colors.red,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Flexible(
                                      child: Text(
                                        isSuccess ? 'Subida OK' : 'Error',
                                        style:
                                            isSuccess
                                                ? MyStyles
                                                    .instance
                                                    .greenSuccess_14W700
                                                : MyStyles
                                                    .instance
                                                    .redEA132D_14W700,
                                        softWrap: true,
                                        overflow: TextOverflow.visible,
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          DataCell(
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              child: Center(
                                child:
                                    isSuccess
                                        ? Text(
                                          '-',
                                          style: MyStyles.instance.black_14W500,
                                          textAlign: TextAlign.center,
                                        )
                                        : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.file_download,
                                              color: MyColors.instance.blueLink,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 8),
                                            Flexible(
                                              child: Text(
                                                'archivo_erroneo${index}.csv',
                                                style:
                                                    MyStyles
                                                        .instance
                                                        .blueLink_14W500,
                                                softWrap: true,
                                                overflow: TextOverflow.visible,
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          ],
                                        ),
                              ),
                            ),

                            onTap:
                                isSuccess
                                    ? null
                                    : () {
                                      controller.downloadFile();
                                    },
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
