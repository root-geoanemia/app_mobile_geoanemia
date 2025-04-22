import 'dart:developer';

import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/util/exports.dart';

class GeoAnemiaServices {
  GeoAnemiaServices._internal();
  static final GeoAnemiaServices _instance = GeoAnemiaServices._internal();
  static GeoAnemiaServices get instance => _instance;

  final NetworkUtil _net = NetworkUtil();

  //Onboarding
  /*Future<OnboardingModel> getOnboarding() async {
    try {
      final data = await _net.get(url: '/onboarding');
      return OnboardingModel.fromJson(data);
    } catch (e) {
      debugPrint('Error api getOnboarding $e');
      if (e is GeoAnemiaException) {
        rethrow;
      } else {
        throw GeoAnemiaException(e.toString(), 500);
      }
    }
  }*/

  //Register
  Future<LoginModel> setLogin({
    required String email, required String password
  }) async {
    try {
      final data = await _net.post(
        url: '/api/users/login/',
        map: {
          'email': email,
          'password': password,
        },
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
}
