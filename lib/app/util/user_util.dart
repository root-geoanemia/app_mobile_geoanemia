import 'app_helpers.dart';
import 'preferences.dart';

class UserUtil {
  static String getToken() {
    final tokenPrefs = Prefs.getString(AppHelpers.instance.tokenKeyPrefs);
    return tokenPrefs;
  }
}
