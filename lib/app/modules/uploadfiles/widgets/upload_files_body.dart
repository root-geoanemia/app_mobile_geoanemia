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
      builder: (controller) {
        final listFiles =
            controller.uploadFilesConnections.listFilesDownloadsModel;
        final bool hasData = listFiles.isNotEmpty;
        return RefreshIndicator(
          color: MyColors.instance.redEA132D,
          onRefresh: () async {
            /*if (controller.uploadFilesConnections.isProcessingUpload) {
              Get.snackbar(
                "Procesando...",
                "El archivo se está procesando en el servidor. Por favor, espera un momento.",
                snackPosition: SnackPosition.BOTTOM,
                backgroundColor: Colors.orange, // Un color de advertencia
                colorText: Colors.white,
                margin: const EdgeInsets.all(10),
                duration: const Duration(seconds: 2),
              );
              return; // Cancelamos la ejecución del refresh
            }

            // Si no está procesando, refrescamos normal
            await controller.refreshData();*/
            await controller.handleSafeRefresh();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
            child: Column(
              children: [
                const SizedBox(height: 5),
                /*ButtonWidget(
                  onTap: () {
                    controller.uploadFiles();
                  },
                  text: "Subir archivo",
                  isRed: true,
                  isRectangular: true,
                ),*/
                Row(
                  children: [
                    // El botón original de Subir archivo (le ponemos Expanded para que tome el espacio disponible)
                    Expanded(
                      child: ButtonWidget(
                        onTap: () {
                          controller.uploadFiles();
                        },
                        text: "Subir archivo",
                        isRed: true,
                        isRectangular: true,
                      ),
                    ),
                    const SizedBox(width: 10), // Separación
                    // EL NUEVO BOTÓN DE ACTUALIZAR
                    InkWell(
                      onTap: () async {
                        await controller.handleSafeRefresh();
                      },
                      child: Container(
                        height:
                            58, // Ajusta esta altura para que cuadre con tu ButtonWidget
                        width: 58,
                        decoration: BoxDecoration(
                          color: MyColors.instance.redEA132D, // Tu color rojo
                          borderRadius: BorderRadius.circular(
                            5,
                          ), // Bordes redondeados
                        ),
                        child: Icon(
                          Icons.refresh,
                          color: MyColors.instance.white,
                          size: 28,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Expanded(
                  child:
                      hasData
                          ? _buildDataTable(
                            controller,
                            listFiles,
                          ) // Si hay datos, la tabla
                          : _buildEmptyMessage(),
                ),
                if (hasData) ...[
                  const SizedBox(height: 30),
                  ButtonWidget(
                    onTap: () {
                      controller.deleteAllFiles();
                    },
                    text: "Limpiar el historial",
                    isRed: true,
                    isRectangular: true,
                    height: 45,
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

Widget _buildEmptyMessage() {
  return ListView(
    // ListView para que el RefreshIndicator siga funcionando al deslizar
    children: [
      SizedBox(height: 60),
      Center(
        child: Column(
          children: [
            Icon(
              Icons.cloud_upload_outlined,
              size: 70,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 15),
            Text(
              "Aún no has subido archivos.\nPresiona el botón superior para comenzar.",
              textAlign: TextAlign.center,
              style: MyStyles.instance.black_14W500.copyWith(
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

Widget _buildDataTable(UploadFilesController controller, List listFiles) {
  return DataTable2(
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
      horizontalInside: BorderSide(color: Colors.grey.shade300),
      verticalInside: BorderSide(color: MyColors.instance.black),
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
      DataColumn2(
        label: Center(
          child: Text(
            'Acciones',
            maxLines: 1,
            softWrap: true,
            textAlign: TextAlign.center,
          ),
        ),

        size: ColumnSize.S,
      ),
    ],
    rows: List<
      DataRow
    >.generate(controller.uploadFilesConnections.listFilesDownloadsModel.length, (
      index,
    ) {
      // 1. Obtenemos el elemento actual de la lista
      final file =
          controller.uploadFilesConnections.listFilesDownloadsModel[index];
      bool isSuccess = file.status == Status.SUCCESS;
      bool isPartial = file.status == Status.PARTIAL_SUCCESS;
      bool hasErrorFile = file.errorFile != null && file.errorFile!.isNotEmpty;

      // Configuramos las propiedades visuales según el estado
      IconData statusIcon;
      Color statusColor;
      TextStyle statusStyle;

      if (isSuccess) {
        statusIcon = Icons.check_circle;
        statusColor = Colors.green;
        statusStyle = MyStyles.instance.greenSuccess_14W700;
      } else if (isPartial) {
        statusIcon = Icons.warning_rounded; // Triángulo de warning
        statusColor = Colors.orange; // Amarillo/Naranja
        statusStyle = MyStyles.instance.redEA132D_14W700.copyWith(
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
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Center(
                child: Text(
                  file.id?.toString() ?? (index + 1).toString(),
                  style: MyStyles.instance.black_14W500,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          DataCell(
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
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
                        file.originalFilename ?? 'Archivo desconocido',
                        style: MyStyles.instance.blueLink_14W500,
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
              padding: const EdgeInsets.symmetric(horizontal: 5),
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
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, color: statusColor, size: 20),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        file.statusDisplay ??
                            (isSuccess
                                ? 'Éxito Total'
                                : (isPartial ? 'Éxito Parcial' : 'Error')),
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
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Center(
                child:
                    !hasErrorFile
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
                                file.errorFile!.split('/').last,
                                style: MyStyles.instance.blueLink_14W500,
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
                !hasErrorFile
                    ? null
                    : () {
                      // Descarga el archivo de error específico
                      controller.downloadFile(file.errorFile!);
                    },
          ),
          DataCell(
            Center(
              child: IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                padding: EdgeInsets.only(left: 10),
                constraints: const BoxConstraints(),
                onPressed: () {
                  controller.deleteFile(file.id!);
                },
              ),
            ),
          ),
        ],
      );
    }),
  );
}
