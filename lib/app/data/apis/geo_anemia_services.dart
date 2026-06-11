import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/dio.dart' as dio;

import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:geo_anemia/app/data/models/all_information_model.dart';
import 'package:geo_anemia/app/data/models/all_info_videos_model.dart';
import 'package:geo_anemia/app/data/models/all_surveys_model.dart';
import 'package:geo_anemia/app/data/models/answers_model.dart';
import 'package:geo_anemia/app/data/models/calendar_info_model.dart';
import 'package:geo_anemia/app/data/models/delete_form_id_model.dart';
import 'package:geo_anemia/app/data/models/delete_response_nurse_model.dart';
import 'package:geo_anemia/app/data/models/detail_survey_model.dart';
import 'package:geo_anemia/app/data/models/detail_video_model.dart';
import 'package:geo_anemia/app/data/models/list_download_model.dart';
import 'package:geo_anemia/app/data/models/list_files_download_model.dart';
import 'package:geo_anemia/app/data/models/list_nurses_model.dart';
import 'package:geo_anemia/app/data/models/month_year_district_model.dart';
import 'package:geo_anemia/app/data/models/profile_model.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/data/models/response_message_model.dart';
import 'package:geo_anemia/app/data/models/response_survey_form_model.dart';
import 'package:geo_anemia/app/data/models/total_download_model.dart';
import 'package:geo_anemia/app/data/models/upload_file_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:http_parser/http_parser.dart';

import 'package:geo_anemia/app/util/exports.dart';
import 'package:geo_anemia/app/util/user_util.dart';

class GeoAnemiaServices {
  GeoAnemiaServices._internal();
  static final GeoAnemiaServices _instance = GeoAnemiaServices._internal();
  static GeoAnemiaServices get instance => _instance;

  final NetworkUtil _net = NetworkUtil();

  //Me No se utilza ahora
  Future<String> getMe() async {
    try {
      final data = await _net.get(url: '/api/users/me/');
      //return OnboardingModel.fromJson(data);
      return data;
    } catch (e) {
      log('Error api getMe $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Profile
  Future<ProfileModel> getProfile() async {
    try {
      final data = await _net.get(
        url: '/api/users/profile/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return ProfileModel.fromJson(data);
    } catch (e) {
      log('Error api getProfile $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Login
  Future<LoginModel> setLogin({
    required String email,
    required String password,
  }) async {
    try {
      final data = await _net.post(
        url: '/api/users/login/',
        map: {'email': email, 'password': password},
      );
      return LoginModel.fromJson(data);
    } catch (e) {
      log('Error api setLogin $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Register No se utilza ahora
  Future<LoginModel> setSignUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final data = await _net.post(
        url: '/api/users/signup/',
        map: {'name': name, 'email': email, 'password': password},
      );
      return LoginModel.fromJson(data);
    } catch (e) {
      log('Error api setSignUp $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get 1 Information No se utilza ahora
  Future<String> getInformation({required String idInformation}) async {
    try {
      final data = await _net.get(url: '/api/information/$idInformation/');
      //return OnboardingModel.fromJson(data);
      return data;
    } catch (e) {
      log('Error api getInformation $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Information No se utilza ahora
  Future<List<AllInformationModel>> getAllInformation() async {
    try {
      final data = await _net.get(
        url: '/api/information/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      //return AllInformationModel.fromJson(data);
      return List<AllInformationModel>.from(
        data.map((x) => AllInformationModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllInformation $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Create Information No se utilza ahora
  Future<LoginModel> setCreateInfo({
    required String title,
    required String description,
    required String content,
    required File file,
  }) async {
    try {
      final data = await _net.post(
        url: '/api/information/',
        map: {
          'title': title,
          'description': description,
          'content': content,
          'file': await MultipartFile.fromFile(
            file.path,
            filename: file.path.split("/").last,
          ),
        },
      );
      return LoginModel.fromJson(data);
    } catch (e) {
      log('Error api setCreateInfo $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Actualizar Information No se utilza ahora
  Future<LoginModel> updateInfo({
    String? title,
    String? description,
    String? content,
    File? file,
  }) async {
    try {
      final data = await _net.patch(
        url: '/api/information/2/',
        data: {
          'title': title,
          'description': description,
          'content': content,
          'file':
              (file == null)
                  ? null
                  : await MultipartFile.fromFile(
                    file.path,
                    filename: file.path.split("/").last,
                  ),
        },
      );
      return LoginModel.fromJson(data);
    } catch (e) {
      log('Error api updateInfo $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete Information No se utilza ahora
  Future<LoginModel> deleteInfo() async {
    try {
      final data = await _net.delete(url: '/api/information/2/');
      return LoginModel.fromJson(data);
    } catch (e) {
      log('Error api deleteInfo $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Calendar Info
  Future<List<CalendarInfoModel>> getAllInfoCalendar({
    required int year,
    required int month,
    required int day,
  }) async {
    try {
      final data = await _net.get(
        url: '/api/event/by-date/?year=$year&month=$month&day=$day',
      );
      return List<CalendarInfoModel>.from(
        data.map((x) => CalendarInfoModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllInfoCalendar $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Calendar Info
  Future<List<CalendarInfoModel>> getSearchCalendar({String? search}) async {
    try {
      final data = await _net.get(url: '/api/event/?search=$search');
      return List<CalendarInfoModel>.from(
        data.map((x) => CalendarInfoModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllInfoCalendar $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Info Videos Home
  Future<List<AllInfoVideosModel>> getAllInfoVideos() async {
    try {
      final data = await _net.get(url: '/api/information');
      return List<AllInfoVideosModel>.from(
        data.map((x) => AllInfoVideosModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllInfoVideos $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Detail Video
  Future<DetailVideoModel> getDetailVideo({required int idDetailVideo}) async {
    try {
      final data = await _net.get(url: '/api/information/$idDetailVideo/');
      return DetailVideoModel.fromJson(data);
    } catch (e) {
      log('Error api getDetailVideo $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Question Model
  Future<QuestionsFormModel> getAllQuestionsForm() async {
    try {
      final data = await _net.get(
        url: '/api/survey/form/1/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return QuestionsFormModel.fromJson(data);
    } catch (e) {
      log('Error api getAllQuestionsForm $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Question First Model
  Future<QuestionsFormModel> getAllQuestionsFormFirst() async {
    try {
      final data = await _net.get(
        url: '/api/survey/form/1/first',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return QuestionsFormModel.fromJson(data);
    } catch (e) {
      log('Error api getAllQuestionsFormFirst $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Answers
  Future<AnswersModel> getAnswers(int idForm) async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/$idForm/answers/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return AnswersModel.fromJson(data);
    } catch (e) {
      log('Error api getAnswers $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Post SendSurveyAnswers
  Future<ResponseSurveyForm> sendSurveyAnswers({
    required int formId,
    required List<Map<String, dynamic>> answers,
  }) async {
    try {
      final body = {'form': formId, 'answers': answers};
      final data = await _net.postJson(
        url: '/api/survey/form-response/',
        map: body,
        token: "Bearer ${UserUtil.getToken()}",
      );
      return ResponseSurveyForm.fromJson(data);
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;

        // Manejo específico para 400 Bad Request
        if (statusCode == 400 && responseData is Map<String, dynamic>) {
          final details = responseData['detail'] as List<dynamic>?;

          if (details != null && details.isNotEmpty) {
            final firstError = details.first;
            final questionId = firstError['question_id'] ?? '';
            final errorMsg = firstError['error_msg'] ?? 'Error desconocido';

            // Lanza tu excepción personalizada con mensaje más claro
            throw GeoAnemiaException(
              'Error en la pregunta $questionId: $errorMsg',
              400,
              idQuestion: int.tryParse(questionId),
              questionError: errorMsg,
            );
          }
        }
        // Otros códigos de error
        throw GeoAnemiaException(
          'Error ${statusCode ?? 'desconocido'}: ${responseData.toString()}',
          statusCode ?? 500,
        );
      } else {
        // Si no hay respuesta del servidor
        throw GeoAnemiaException('Error sin respuesta del servidor', 500);
      }
    } catch (e) {
      log('Error api sendSurveyAnswers $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Post SendSurveyAnswers
  Future<ResponseSurveyForm> sendSurveyAnswersUpdate({
    required int formId,
    required List<Map<String, dynamic>> answers,
    required idSurvey,
  }) async {
    try {
      final body = {'form': formId, 'answers': answers};
      final data = await _net.patch(
        url: '/api/survey/form-response/$idSurvey/',
        data: body,
        token: "Bearer ${UserUtil.getToken()}",
      );
      return ResponseSurveyForm.fromJson(data);
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response?.statusCode;
        final responseData = e.response?.data;

        // Manejo específico para 400 Bad Request
        if (statusCode == 400 && responseData is Map<String, dynamic>) {
          final details = responseData['detail'] as List<dynamic>?;

          if (details != null && details.isNotEmpty) {
            final firstError = details.first;
            final questionId = firstError['question_id'] ?? '';
            final errorMsg = firstError['error_msg'] ?? 'Error desconocido';

            // Lanza tu excepción personalizada con mensaje más claro
            throw GeoAnemiaException(
              'Error en la pregunta $questionId: $errorMsg',
              400,
              //idQuestion: int.tryParse(questionId),
              idQuestion:
                  questionId is int ? questionId : int.tryParse('$questionId'),
              questionError: errorMsg,
            );
          }
        }
        // Otros códigos de error
        throw GeoAnemiaException(
          'Error ${statusCode ?? 'desconocido'}: ${responseData.toString()}',
          statusCode ?? 500,
        );
      } else {
        // Si no hay respuesta del servidor
        throw GeoAnemiaException('Error sin respuesta del servidor', 500);
      }
    } catch (e) {
      log('Error api sendSurveyAnswers $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Download excel
  Future<String> downloadExcel(int formId) async {
    try {
      final fileBytes = await _net.downloadFile(
        url: '/api/survey/form-response/$formId/export-excel/',
        token: "Bearer ${UserUtil.getToken()}",
      );

      final params = SaveFileDialogParams(
        data: fileBytes,
        mimeTypesFilter: [
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ],
        fileName: "export-$formId.xlsx",
      );

      final filePath = await FlutterFileDialog.saveFile(params: params);
      return filePath ?? "null";
    } catch (e) {
      log('Error api downloadExcel $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Download excel Por Distrito y Periodo
  Future<String> downloadExcelDistrictPeriod(
    String district,
    int month,
    int year,
  ) async {
    try {
      final fileBytes = await _net.downloadFile(
        url:
            '/api/survey/form-response/export-excel-by-location/?district=$district&month=$month&year=$year',
        token: "Bearer ${UserUtil.getToken()}",
      );

      final params = SaveFileDialogParams(
        data: fileBytes,
        mimeTypesFilter: [
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ],
        fileName: "export-$district-$month-$year.xlsx",
      );

      final filePath = await FlutterFileDialog.saveFile(params: params);
      return filePath ?? "null";
    } catch (e) {
      log('Error api downloadExcelDistrictPeriod $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Download excel Por Distrito y Periodo
  Future<String> downloadExcelTotalDistrictPeriod(
    String district,
    String month,
    String year,
  ) async {
    try {
      final fileBytes = await _net.downloadFile(
        url:
            '/api/survey/form-response/export-excel-by-location/?district=$district&month=$month&year=$year',
        token: "Bearer ${UserUtil.getToken()}",
      );

      final params = SaveFileDialogParams(
        data: fileBytes,
        mimeTypesFilter: [
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ],
        fileName: "export-$district-$month-$year.xlsx",
      );

      final filePath = await FlutterFileDialog.saveFile(params: params);
      return filePath ?? "null";
    } catch (e) {
      log('Error api downloadExcelTotalDistrictPeriod $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All List Surveys
  Future<List<AllSurveysModel>> getAllSurveys() async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/my-responses/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<AllSurveysModel>.from(
        data.map((x) => AllSurveysModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllSurveys $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Search Dni
  Future<List<AllSurveysModel>> getSearchDni(String search) async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/my-responses/?search=$search',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<AllSurveysModel>.from(
        data.map((x) => AllSurveysModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllSurveys $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Period District
  Future<MonthnYearDistrictModel> getPeriodDistrict() async {
    try {
      final data = await _net.get(
        url: '/api/users/base/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return MonthnYearDistrictModel.fromJson(data);
    } catch (e) {
      log('Error api getPeriodDistrict $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Download Total
  Future<List<TotalDownloadModel>> getDownloadTotal() async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/total-responses-by-location/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<TotalDownloadModel>.from(
        data.map((x) => TotalDownloadModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllDownload $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Download Total Filter
  Future<List<TotalDownloadModel>> getDownloadTotalFilter(
    String month,
    String year,
    String district,
  ) async {
    try {
      final data = await _net.get(
        url:
            '/api/survey/form-response/total-responses-by-location/?month=$month&year=$year&district=$district',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<TotalDownloadModel>.from(
        data.map((x) => TotalDownloadModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllDownloadFilter $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Download
  Future<List<ListDownloadModel>> getAllDownload() async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/my-responses-by-location/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<ListDownloadModel>.from(
        data.map((x) => ListDownloadModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllDownload $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All Download Filter
  Future<List<ListDownloadModel>> getAllDownloadFilter(
    String month,
    String year,
    String district,
  ) async {
    try {
      final data = await _net.get(
        url:
            '/api/survey/form-response/my-responses-by-location/?month=$month&year=$year&district=$district',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<ListDownloadModel>.from(
        data.map((x) => ListDownloadModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllDownloadFilter $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get Detail Survey
  Future<DetailSurveyModel> getDetailSurvey({required int idSurvey}) async {
    try {
      final data = await _net.get(
        url: '/api/survey/form-response/$idSurvey/answers/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return DetailSurveyModel.fromJson(data);
    } catch (e) {
      log('Error api getDetailSurvey $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //UploadFile
  /*Future<UploadFileModel> uploadFile({required File file}) async {
    // 1. Obtenemos el nombre exacto del archivo con su extensión original (.csv, .xlsx, .pdf, etc.)
    String fileName = file.path.split("/").last;

    // ELIMINAMOS LA REGLA QUE FORZABA EL .xlsx

    // 2. Leemos los bytes físicos para evitar el error de archivo vacío de Android
    final fileBytes = await file.readAsBytes();

    // 3. Armamos el FormData
    final formData = dio.FormData.fromMap({
      "file": dio.MultipartFile.fromBytes(fileBytes, filename: fileName),
    });

    // 4. Se lo pasamos a tu NetworkUtil (que ya tiene el Dio limpio y el Bearer Token)
    final res = await _net.postWithDocument(
      url: '/api/survey/form/1/import/',
      token: UserUtil.getToken(),
      map: formData,
    );

    return UploadFileModel.fromJson(res);
  }*/
  Future<UploadFileModel> uploadFile({required File file}) async {
    try {
      // 1. Obtenemos el nombre y los bytes
      String fileName = file.path.split("/").last;
      final fileBytes = await file.readAsBytes();

      // 2. Armamos el FormData
      final formData = dio.FormData.fromMap({
        "file": dio.MultipartFile.fromBytes(fileBytes, filename: fileName),
      });

      // 3. Petición a red
      final res = await _net.postWithDocument(
        url: '/api/survey/form/1/import/',
        token: UserUtil.getToken(),
        map: formData,
      );

      return UploadFileModel.fromJson(res);
    } catch (e) {
      log('Error api uploadFile $e');
      // 4. Mantenemos el estándar de tu arquitectura
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Download excel
  Future<String> downloadTemplateExcel() async {
    try {
      final fileBytes = await _net.downloadFile(
        url: '/api/survey/form/1/export-template/',
        token: "Bearer ${UserUtil.getToken()}",
      );

      final params = SaveFileDialogParams(
        data: fileBytes,
        mimeTypesFilter: [
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
        ],
        fileName: "template-excel.xlsx",
      );

      final filePath = await FlutterFileDialog.saveFile(params: params);
      return filePath ?? "null";
    } catch (e) {
      log('Error api downloadTemplateExcel $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get List Files Downloads
  Future<List<ListFilesDownloadsModel>> getListFilesDownloads() async {
    try {
      final data = await _net.get(
        url: '/api/survey/imports/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<ListFilesDownloadsModel>.from(
        data.map((x) => ListFilesDownloadsModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getListFilesDownloads $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete Response Form
  Future<ResponseMessageModel> deleteResponseForm({required int idForm}) async {
    try {
      final data = await _net.delete(url: '/api/survey/form-response/$idForm/');
      return ResponseMessageModel.fromJson(data);
    } catch (e) {
      log('Error api deleteResponseForm $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete All Response Forms
  Future<ResponseMessageModel> deleteAllResponseForms() async {
    try {
      final data = await _net.delete(
        url: '/api/survey/form-response/delete-all-mine/',
      );
      return ResponseMessageModel.fromJson(data);
    } catch (e) {
      log('Error api deleteAllResponseForms $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Get All List Nurse
  Future<List<ListNursesModel>> getAllListNurse() async {
    try {
      final data = await _net.get(
        url: '/api/nurses/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return List<ListNursesModel>.from(
        data.map((x) => ListNursesModel.fromJson(x)),
      );
    } catch (e) {
      log('Error api getAllListNurse $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete Responde Nurse
  Future<DeleteResponseNurseModel> deleteResponseNurse({
    required int idNurse,
  }) async {
    try {
      final data = await _net.delete(
        url: '/api/survey/form-response/delete-by-nurse/?nurse_id=$idNurse',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return DeleteResponseNurseModel.fromJson(data);
    } catch (e) {
      log('Error api deleteResponseNurse $e');

      if (e is GeoAnemiaException) {
        rethrow;
      }
      // ✅ NUEVO: Verificamos si el error viene de Dio (de la red)
      else if (e is DioException) {
        String backendMessage =
            "Ocurrió un error en el servidor"; // Mensaje de rescate

        // Extraemos el JSON que envió el backend
        if (e.response != null && e.response?.data != null) {
          final responseData = e.response!.data;

          // OJO AQUÍ: 'message' es la llave más común.
          // Si tu backend usa otra (ej. 'error', 'detail'), cámbiala aquí.
          if (responseData is Map && responseData.containsKey('message')) {
            backendMessage = responseData['message'];
          } else if (responseData is String) {
            backendMessage = responseData;
          }
        }

        // Lanzamos tu excepción con el mensaje REAL y el código REAL (ej. 403)
        throw GeoAnemiaException(backendMessage, e.response?.statusCode ?? 500);
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete All Responde Nurse
  Future<DeleteResponseNurseModel> deleteAllResponseNurse() async {
    try {
      final data = await _net.delete(
        url: '/api/survey/form-response/delete-by-nurse/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return DeleteResponseNurseModel.fromJson(data);
    } catch (e) {
      log('Error api deleteResponseNurse $e');

      if (e is GeoAnemiaException) {
        rethrow;
      }
      // ✅ NUEVO: Verificamos si el error viene de Dio (de la red)
      else if (e is DioException) {
        String backendMessage =
            "Ocurrió un error en el servidor"; // Mensaje de rescate

        // Extraemos el JSON que envió el backend
        if (e.response != null && e.response?.data != null) {
          final responseData = e.response!.data;

          // OJO AQUÍ: 'message' es la llave más común.
          // Si tu backend usa otra (ej. 'error', 'detail'), cámbiala aquí.
          if (responseData is Map && responseData.containsKey('message')) {
            backendMessage = responseData['message'];
          } else if (responseData is String) {
            backendMessage = responseData;
          }
        }

        // Lanzamos tu excepción con el mensaje REAL y el código REAL (ej. 403)
        throw GeoAnemiaException(backendMessage, e.response?.statusCode ?? 500);
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete All Upload Files
  Future<DeleteResponseNurseModel> deleteAllUploadFiles() async {
    try {
      final data = await _net.delete(
        url: '/api/survey/imports/delete-all/?confirm_delete_all=true',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return DeleteResponseNurseModel.fromJson(data);
    } catch (e) {
      log('Error api deleteAllUploadFiles $e');

      if (e is GeoAnemiaException) {
        rethrow;
      } else if (e is DioException) {
        String backendMessage = "Ocurrió un error en el servidor";

        if (e.response != null && e.response?.data != null) {
          final responseData = e.response!.data;

          if (responseData is Map && responseData.containsKey('message')) {
            backendMessage = responseData['message'];
          } else if (responseData is String) {
            backendMessage = responseData;
          }
        }

        throw GeoAnemiaException(backendMessage, e.response?.statusCode ?? 500);
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Delete Upload File
  Future<DeleteResponseNurseModel> deleteUploadFile({
    required int idFile,
  }) async {
    try {
      final data = await _net.delete(
        url: '/api/survey/imports/$idFile/',
        token: "Bearer ${UserUtil.getToken()}",
      );
      return DeleteResponseNurseModel.fromJson(data);
    } catch (e) {
      log('Error api deleteUploadFile $e');

      if (e is GeoAnemiaException) {
        rethrow;
      } else if (e is DioException) {
        String backendMessage = "Ocurrió un error en el servidor";
        if (e.response != null && e.response?.data != null) {
          final responseData = e.response!.data;

          if (responseData is Map && responseData.containsKey('message')) {
            backendMessage = responseData['message'];
          } else if (responseData is String) {
            backendMessage = responseData;
          }
        }

        throw GeoAnemiaException(backendMessage, e.response?.statusCode ?? 500);
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }

  //Borrar por Id Formularios
  Future<DeleteFormIdModel> postAdminDelete({
    required List<int> idsToDelete,
  }) async {
    try {
      Map<String, dynamic> requestBody = {};

      if (idsToDelete.length == 1) {
        requestBody = {'id': idsToDelete.first};
      } else {
        requestBody = {'ids': idsToDelete};
      }

      final data = await _net.post(
        url: '/api/survey/form-response/admin-delete/',
        token: "Bearer ${UserUtil.getToken()}",
        map: requestBody,
      );
      return DeleteFormIdModel.fromJson(data);
    } on DioException catch (e) {
      // 1. Atrapamos específicamente el error de Dio
      log('DioException en postAdminDelete: $e');

      // 2. Verificamos si el error es un 404
      if (e.response?.statusCode == 404) {
        // Formateamos los IDs para mostrarlos en el mensaje
        final idsString = idsToDelete.join(', ');

        // Lanzamos tu excepción personalizada para que la UI la muestre
        throw GeoAnemiaException(
          "El/los registro(s) con ID: $idsString no existe(n).",
          404,
        );
      }

      // Si es otro error de Dio (ej. 500), lanzamos el mensaje genérico o el que viene en la respuesta
      throw GeoAnemiaException(
        e.message ?? "Error de red",
        e.response?.statusCode ?? 500,
      );
    } catch (e) {
      log('Error api postAdminDelete $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }
}
