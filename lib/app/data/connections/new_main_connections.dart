import 'package:get/get.dart';

import '../../util/exports.dart';

class NewMainConnections {
  late NewMainPage _newMainPage;
  NewMainPage get newMainPage => _newMainPage;

  bool homeDefault = true;

  NewMainConnections() {
    _newMainPage = Get.find<NewMainPage>();
  }

  void changeViewHome() {
    homeDefault = !homeDefault;
  }
}
