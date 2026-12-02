class GeoAnemiaException implements Exception {
  final String msg;
  final int code;
  final int? idQuestion;
  final String? questionError;

  GeoAnemiaException(
    this.msg,
    this.code, {
    this.idQuestion,
    this.questionError,
  });

  @override
  String toString() {
    return '$msg - $code';
  }

  bool get offline => msg == 'NO INTERNET';
}
