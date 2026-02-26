class FileUploadLog {
  final int id;
  final String fileName;
  final String
  uploadDate; // Usamos String para simplificar el formato en este ejemplo.
  final String result; // "OK" o "Error"
  final String? errorFileUrl; // Opcional, solo si hay error.

  FileUploadLog({
    required this.id,
    required this.fileName,
    required this.uploadDate,
    required this.result,
    this.errorFileUrl,
  });
}
