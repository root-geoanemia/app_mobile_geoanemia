import 'dart:convert';
import 'dart:typed_data';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:geo_anemia/app/data/others/interceptors.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:logger/logger.dart';

class NetworkUtil {
  final logger = Logger(printer: LoggerUtil());
  final noInternet = 'NO INTERNET';

  final Dio _dio = Dio(BaseOptions(baseUrl: AppConfig.instance.networkUrl));

  NetworkUtil() {
    final customInterceptor = CustomInterceptors();
    _dio.interceptors.add(customInterceptor);
  }

  Future<dynamic> post({
    String url = '',
    Map<String, dynamic>? map,
    String? token,
    Encoding? encoding,
    bool showPrint = true,
  }) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL POST: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");

    if (showPrint) logger.d("Body: $map");

    final formData = FormData.fromMap(map ?? {});

    try {
      final response = await _dio.post(
        url,
        data: formData,
        options: Options(method: 'POST', responseType: ResponseType.json),
      );

      logger.d("Response [${response.statusCode}]: $response");
      return response.data;
    } on DioException catch (e) {
      logger.d("EL ERROR Dio Exception : $e");
      rethrow;
    }
  }

  Future<dynamic> postJson({
    String url = '',
    Map<String, dynamic>? map,
    String? token,
    Encoding? encoding,
    bool showPrint = true,
  }) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL POST: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");

    if (showPrint) logger.d("Body: $map");

    try {
      final response = await _dio.post(
        url,
        data: map, // ✅ Aquí va el map, no FormData
        options: Options(method: 'POST', responseType: ResponseType.json),
      );

      logger.d("Response [${response.statusCode}]: ${response.data}");
      return response.data;
    } on DioException catch (e) {
      logger.d("EL ERROR Dio Exception : $e");
      rethrow;
    }
  }

  Future<dynamic> postWithDocument({
    String url = '',
    dynamic map,
    String? token,
    Encoding? encoding,
    bool showPrint = true,
  }) async {
    if (!await _checkInternetConnection()) {
      throw Exception(['NOT_INTERNET_EXCEPTION']);
    }

    String validToken = token ?? '';
    if (validToken.isNotEmpty &&
        !validToken.toLowerCase().startsWith('bearer') &&
        !validToken.toLowerCase().startsWith('jwt')) {
      validToken = 'Bearer $validToken';
    }

    final data = map is FormData ? map : FormData.fromMap(map ?? {});

    if (showPrint) {
      logger.d("URL POST: ${AppConfig.instance.networkUrl}$url");
      final buffer = StringBuffer();
      buffer.writeln("🧾 BODY (FormData):");
      for (var field in data.fields) {
        buffer.writeln("  ${field.key}: ${field.value}");
      }
      for (var fileEntry in data.files) {
        final fileName = fileEntry.value.filename;
        buffer.writeln("  ${fileEntry.key}: [FILE: $fileName]");
      }
      logger.d(buffer.toString());
    }

    final cleanDio = Dio(BaseOptions(baseUrl: AppConfig.instance.networkUrl));

    try {
      final response = await cleanDio.post(
        url,
        data: data,
        options: Options(
          headers: {if (validToken.isNotEmpty) "Authorization": validToken},
        ),
      );

      logger.d("Response [${response.statusCode}]: ${response.data}");
      return response.data;
    } on DioException catch (e) {
      logger.d("Estatus del servidor: ${e.response?.statusCode}");
      logger.d("Mensaje del backend: ${e.response?.data}");
      rethrow;
    }
  }

  Future<dynamic> get({
    String url = '',
    Map<String, String>? parameters,
    String? token,
    Encoding? encoding,
  }) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL GET: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");

    try {
      final response = await _dio.get(
        url,
        queryParameters: parameters ?? {},
        options: Options(method: 'GET', responseType: ResponseType.json),
      );

      logger.d("Response [${response.statusCode}]: $response");
      return response.data;
    } on DioException catch (e) {
      logger.d("EL ERROR Dio Exception : $e");
      rethrow;
    }
  }

  Future<Uint8List> downloadFile({required String url, String? token}) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL DOWNLOAD: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");

    try {
      final response = await _dio.get(
        url,
        options: Options(responseType: ResponseType.bytes),
      );
      return Uint8List.fromList(response.data);
    } on DioException catch (e) {
      logger.d("ERROR downloadFile: $e");
      rethrow;
    }
  }

  Future<dynamic> uploadImage({
    String url = '',
    FormData? formData,
    String? token,
    Encoding? encoding,
  }) async {
    if (!await _checkInternetConnection()) {
      throw Exception(['NOT_INTERNET_EXCEPTION']);
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": "Token $token"});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL POST: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");
    logger.d("Body: $formData");

    return _dio
        .post(
          url,
          data: formData,
          options: Options(method: 'POST', responseType: ResponseType.json),
        )
        .then((Response response) {
          logger.d("Response [${response.statusCode}]: $response");
          return response.data;
        })
        .catchError((error) => logger.d("EL ERROR $error"));
  }

  // PATCH
  Future<dynamic> patch({
    String url = '',
    Map<String, dynamic>? data,
    String? token,
  }) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL PATCH: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");
    logger.d("Body: $data");

    try {
      final response = await _dio.patch(
        url,
        data: data,
        options: Options(method: 'PATCH', responseType: ResponseType.json),
      );

      logger.d("Response [${response.statusCode}]: $response");
      return response.data;
    } on DioException catch (e) {
      logger.d("EL ERROR Dio Exception : $e");
      rethrow;
    }
  }

  // DELETE
  Future<dynamic> delete({
    String url = '',
    Map<String, dynamic>? data,
    String? token,
  }) async {
    if (!await _checkInternetConnection()) {
      throw noInternet;
    }

    if (token != null) {
      _dio.options.headers.addAll({"Authorization": token});
    } else {
      _dio.options.headers.remove("Authorization");
    }

    _dio.options.contentType = Headers.jsonContentType;

    logger.d("URL DELETE: ${AppConfig.instance.networkUrl}$url");
    logger.d("Headers: ${_dio.options.headers}");
    if (data != null) logger.d("Body: $data");

    try {
      final response = await _dio.delete(
        url,
        data: data,
        options: Options(method: 'DELETE', responseType: ResponseType.json),
      );

      logger.d("Response [${response.statusCode}]: $response");
      return response.data;
    } on DioException catch (e) {
      logger.d("EL ERROR Dio Exception : $e");
      rethrow;
    }
  }

  Future<bool> _checkInternetConnection() async {
    var connectivityResult = await (Connectivity().checkConnectivity());
    // ignore: unrelated_type_equality_checks
    return connectivityResult != ConnectivityResult.none;
  }

  Future<dynamic> postWithDifferentUrl({
    String url = '',
    String? baseUrl,
    Map<String, String>? headers,
    Map? formData,
    String? token,
    Encoding? encoding,
  }) async {
    if (!await _checkInternetConnection()) {
      throw Exception(['NOT_INTERNET_EXCEPTION']);
    }

    if (headers != null) {
      _dio.options.headers.addAll(headers);
    } else {
      if (token != null) {
        _dio.options.headers.addAll({"Authorization": token});
      } else {
        _dio.options.headers.remove("Authorization");
      }
      _dio.options.headers.remove("identifier");
      _dio.options.headers.remove("signedElement");
      _dio.options.headers.remove("signature");
    }

    _dio.options.contentType = Headers.jsonContentType;

    _dio.options.baseUrl = url;

    logger.d("URL POST: $url");
    logger.d("Headers: ${_dio.options.headers}");
    logger.d("Body: $formData");

    return _dio
        .post(
          url,
          data: formData,
          options: Options(method: 'POST', responseType: ResponseType.json),
        )
        .then((Response response) {
          logger.d("Response [${response.statusCode}]: $response");

          return response.data;
        })
        .catchError((error) => print("EL ERROR $error"));
  }
}
