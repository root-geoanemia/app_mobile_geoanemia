import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:geo_anemia/app/data/models/list_files_download_model.dart';

import 'package:get/get.dart';

import '../../../util/exports.dart';

class UploadFilesBody extends StatelessWidget {
  const UploadFilesBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<UploadFilesController>(
      builder:
          (controller) => RefreshIndicator(
            color: MyColors.instance.redEA132D,
            onRefresh: () async {
              await controller.refreshData();
            },
            child: Padding(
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
                        horizontalInside: BorderSide(
                          color: Colors.grey.shade300,
                        ),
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
                      rows: List<DataRow>.generate(
                        controller
                            .uploadFilesConnections
                            .listFilesDownloadsModel
                            .length,
                        (index) {
                          // 1. Obtenemos el elemento actual de la lista
                          final file =
                              controller
                                  .uploadFilesConnections
                                  .listFilesDownloadsModel[index];
                          bool isSuccess = file.status == Status.SUCCESS;
                          bool isPartial =
                              file.status == Status.PARTIAL_SUCCESS;
                          bool hasErrorFile =
                              file.errorFile != null &&
                              file.errorFile!.isNotEmpty;

                          // Configuramos las propiedades visuales según el estado
                          IconData statusIcon;
                          Color statusColor;
                          TextStyle statusStyle;

                          if (isSuccess) {
                            statusIcon = Icons.check_circle;
                            statusColor = Colors.green;
                            statusStyle = MyStyles.instance.greenSuccess_14W700;
                          } else if (isPartial) {
                            statusIcon =
                                Icons.warning_rounded; // Triángulo de warning
                            statusColor = Colors.orange; // Amarillo/Naranja
                            statusStyle = MyStyles.instance.redEA132D_14W700
                                .copyWith(
                                  color: Colors.orange,
                                ); // Usa un estilo base y cámbiale el color, o crea uno nuevo en MyStyles
                          } else {
                            statusIcon = Icons.error;
                            statusColor = Colors.red;
                            statusStyle = MyStyles.instance.redEA132D_14W700;
                          }
                          return DataRow(
                            cells: [
                              DataCell(
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  child: Center(
                                    child: Text(
                                      file.id?.toString() ??
                                          (index + 1).toString(),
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
                                            file.originalFilename ??
                                                'Archivo desconocido',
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

                                onTap: () {
                                  if (file.originalFile != null) {
                                    controller.downloadFile(file.originalFile!);
                                  }
                                },
                              ),
                              DataCell(
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 5,
                                  ),
                                  child: Center(
                                    child: Text(
                                      file.created != null
                                          ? '${file.created!.day}/${file.created!.month}/${file.created!.year}'
                                          : '-',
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
                                          statusIcon,
                                          color: statusColor,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Flexible(
                                          child: Text(
                                            file.statusDisplay ??
                                                (isSuccess
                                                    ? 'Éxito Total'
                                                    : (isPartial
                                                        ? 'Éxito Parcial'
                                                        : 'Error')),
                                            style: statusStyle,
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
                                        !hasErrorFile
                                            ? Text(
                                              '-',
                                              style:
                                                  MyStyles
                                                      .instance
                                                      .black_14W500,
                                              textAlign: TextAlign.center,
                                            )
                                            : Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.file_download,
                                                  color:
                                                      MyColors
                                                          .instance
                                                          .blueLink,
                                                  size: 16,
                                                ),
                                                const SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    file.errorFile!
                                                        .split('/')
                                                        .last,
                                                    style:
                                                        MyStyles
                                                            .instance
                                                            .blueLink_14W500,
                                                    softWrap: true,
                                                    overflow:
                                                        TextOverflow.visible,
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ],
                                            ),
                                  ),
                                ),

                                onTap:
                                    !hasErrorFile
                                        ? null
                                        : () {
                                          // Descarga el archivo de error específico
                                          controller.downloadFile(
                                            file.errorFile!,
                                          );
                                        },
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }
}
