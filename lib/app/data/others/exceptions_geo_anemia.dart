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
    return 'GeoAnemia Exception -> $msg - $code';
  }

  bool get offline => msg == 'NO INTERNET';
}
