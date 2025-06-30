import 'package:get/get.dart';

import '../../util/exports.dart';

class NewMainConnections {
  late NewMainPage _newMainPage;
  NewMainPage get newMainPage => _newMainPage;

  NewMainConnections() {
    _newMainPage = Get.find<NewMainPage>();
  }
}
