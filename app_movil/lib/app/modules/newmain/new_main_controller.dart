import 'dart:developer';

import 'package:geo_anemia/app/data/connections/new_main_connections.dart';
import 'package:get/get.dart';

import '../../util/app_helpers.dart';

class NewMainController extends GetxController {
  late NewMainConnections _main;
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  NewMainConnections get main => _main;

  @override
  void onInit() {
    super.onInit();
    _main = NewMainConnections();
  }

  @override
  void onReady() {
    super.onReady();
    onTap(0);
  }

  void onTap(int index) async {
    log('Tab bar $index');
    _currentTabIndex = index;
    AppHelpers.instance.currentTabIndex = _currentTabIndex;
    update();
  }

  @override
  void onClose() {
    super.onClose();
    log('On close main controller');
  }
}
