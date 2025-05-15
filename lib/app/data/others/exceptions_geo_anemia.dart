class GeoAnemiaException implements Exception {
  final String msg;
  final int code;

  GeoAnemiaException(this.msg, this.code);

  @override
  String toString() {
    return 'GeoAnemia Exception -> $msg - $code';
  }

  bool get offline => msg == 'NO INTERNET';
}
