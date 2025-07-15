import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:geo_anemia/app/data/models/all_information_model.dart';
import 'package:geo_anemia/app/data/models/all_info_videos_model.dart';
import 'package:geo_anemia/app/data/models/calendar_info_model.dart';
import 'package:geo_anemia/app/data/models/detail_video_model.dart';
import 'package:geo_anemia/app/data/models/profile_model.dart';
import 'package:geo_anemia/app/data/models/questions_form_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:geo_anemia/app/util/user_util.dart';

class GeoAnemiaServices {
  GeoAnemiaServices._internal();
  static final GeoAnemiaServices _instance = GeoAnemiaServices._internal();
  static GeoAnemiaServices get instance => _instance;

  final NetworkUtil _net = NetworkUtil();

  //Me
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

  //Register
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

  //Get 1 Information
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

  //Get All Information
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

  //Create Information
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

  //Actualizar Information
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

  //Delete Information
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
      /*final data = {
        "id": 1,
        "name": "DATOS",
        "description": "",
        "is_active": true,
        "order": 1,
        "questions": [
          {
            "id": 1,
            "question_text": "Distrito",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "list",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 1,
            "options": [
              {
                "id": 1,
                "option_text": "Tiabaya",
                "value": null,
                "is_default": true,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 2,
                "option_text": "Uchumayo",
                "value": null,
                "is_default": false,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 3,
                "option_text": "La Joya",
                "value": null,
                "is_default": false,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 4,
                "option_text": "Matarani",
                "value": null,
                "is_default": false,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 5,
                "option_text": "Yarabamba",
                "value": null,
                "is_default": false,
                "is_active": true,
                "order": 1,
              },
            ],
          },
          {
            "id": 2,
            "question_text": "Centro de Salud",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "list",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 2,
            "options": [
              {
                "id": 7,
                "option_text": "Puesto de Salud Yarabamba",
                "value": null,
                "is_default": true,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 8,
                "option_text": "Centro de Salud Matarani",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 9,
                "option_text": "Centro de Salud La Joya",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 10,
                "option_text": "Centro de Salud El Cruce",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 11,
                "option_text": "Puesto de Salud Los Medanos",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 12,
                "option_text": "Puesto de Salud Benito Lazo",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 13,
                "option_text": "Puesto de Salud Cerrito Buena Vista",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 14,
                "option_text": "Puesto de Salud La Cano",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 15,
                "option_text": "Centro de Salud San Isidro",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 16,
                "option_text": "Puesto de Salud San José",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 17,
                "option_text": "Puesto de Salud San Camilo 6",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 18,
                "option_text": "Puesto de Salud San Camilo 7",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 19,
                "option_text": "Centro de Salud Uchumayo",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 20,
                "option_text": "Centro Salud Tiabaya",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 21,
                "option_text": "Centro de Salud Congata",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 22,
                "option_text": "Centro de Salud Cerro Verde",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
            ],
          },
          {
            "id": 3,
            "question_text": "Tipo de paciente",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "list",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 3,
            "options": [
              {
                "id": 23,
                "option_text": "Madre gestante",
                "value": null,
                "is_default": true,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 24,
                "option_text": "Niño menor de 5 años",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 25,
                "option_text": "Niña menor de 5 años",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
            ],
          },
          {
            "id": 4,
            "question_text": "DNI",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "number",
            "size_number_type": 8,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": true,
            "is_decimal": null,
            "is_active": true,
            "order": 4,
          },
          {
            "id": 5,
            "question_text": "Apellido Paterno",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 20,
            "is_short_text": true,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 5,
          },
          {
            "id": 6,
            "question_text": "Apellido Materno",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 20,
            "is_short_text": true,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 6,
          },
          {
            "id": 7,
            "question_text": "Primer Nombre",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 20,
            "is_short_text": true,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 7,
          },
          {
            "id": 8,
            "question_text": "Segundo Nombre",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 20,
            "is_short_text": true,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 8,
          },
          {
            "id": 9,
            "question_text": "Tercer Nombre",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 20,
            "is_short_text": true,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 9,
          },
          {
            "id": 10,
            "question_text": "Fecha de Nacimiento",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "date",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 10,
          },
          {
            "id": 11,
            "question_text": "Edad en meses",
            "is_required": false,
            "category": "Datos personales",
            "type_question": "calculated",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 11,
          },
          {
            "id": 15,
            "question_text": "Estado Civil",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "list",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 12,
            "options": [
              {
                "id": 37,
                "option_text": "Conviviente",
                "value": null,
                "is_default": true,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 38,
                "option_text": "Soltero",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 39,
                "option_text": "Casada",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 40,
                "option_text": "Divorciada",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
              {
                "id": 41,
                "option_text": "Viuda",
                "value": null,
                "is_default": null,
                "is_active": true,
                "order": 1,
              },
            ],
          },
          {
            "id": 16,
            "question_text": "Talla (cm.)",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "number",
            "size_number_type": 3,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": true,
            "is_decimal": null,
            "is_active": true,
            "order": 13,
          },
          {
            "id": 17,
            "question_text": "Peso (Kg.)",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "number",
            "size_number_type": 3,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": true,
            "is_decimal": null,
            "is_active": true,
            "order": 14,
          },
          {
            "id": 18,
            "question_text": "Apellidos y Nombres del Apoderado",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 100,
            "is_short_text": false,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 15,
          },
          {
            "id": 19,
            "question_text": "Teléfono de contacto 1",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "number",
            "size_number_type": 9,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": true,
            "is_decimal": null,
            "is_active": true,
            "order": 16,
          },
          {
            "id": 20,
            "question_text": "Teléfono de contacto 2",
            "is_required": true,
            "category": "Datos personales",
            "type_question": "number",
            "size_number_type": 9,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": true,
            "is_decimal": null,
            "is_active": true,
            "order": 17,
          },
          {
            "id": 21,
            "question_text": "Dirección",
            "is_required": true,
            "category": "Localización",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 200,
            "is_short_text": false,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 18,
          },
          {
            "id": 22,
            "question_text": "Referencia",
            "is_required": true,
            "category": "Localización",
            "type_question": "text",
            "size_number_type": null,
            "size_text_type": 200,
            "is_short_text": false,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 19,
          },
          {
            "id": 23,
            "question_text": "Ubicación - google maps",
            "is_required": true,
            "category": "Localización",
            "type_question": "url",
            "size_number_type": null,
            "size_text_type": null,
            "is_short_text": null,
            "is_integer": null,
            "is_decimal": null,
            "is_active": true,
            "order": 20,
          },
        ],
      };*/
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
}
