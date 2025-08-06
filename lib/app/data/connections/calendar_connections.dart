import 'package:flutter/widgets.dart';
import 'package:geo_anemia/app/data/apis/geo_anemia_services.dart';
import 'package:geo_anemia/app/data/models/calendar_info_model.dart';
import 'package:geo_anemia/app/data/others/exceptions_geo_anemia.dart';
import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/error_util.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class CalendarConnections {
  late final CalendarPage _calendarPage;
  CalendarPage get calendarPage => _calendarPage;

  bool _loading = true;
  bool get loading => _loading;

  int _indexBodyView = 0;
  int get indexBodyView => _indexBodyView;
  List<CalendarInfoModel> _listCalendar = [];
  List<CalendarInfoModel> get listCalendar => _listCalendar;

  DateTime dateNow = DateTime.now();
  int dayNow = 0;
  int mounthNow = 0;
  int yearNow = 0;

  final TextEditingController _searchCalendarController = TextEditingController();
  TextEditingController get searchCalendarController => _searchCalendarController;

  CalendarConnections() {
    _calendarPage = Get.find<CalendarPage>();
  }

  void changeView(int index) {
    switch (index) {
      case 0:
        _indexBodyView = index;
        break;
      case 1:
        _indexBodyView = index;
        break;
    }
  }

  void onSelectionChanged(DateRangePickerSelectionChangedArgs args) async {
    if (args.value is DateTime) {
      _searchCalendarController.clear();
      await getAllInfoCalendar(
        args.value.day,
        args.value.month,
        args.value.year,
      );
      Get.find<CalendarController>().update();
    }
  }

  Future<void> getAllInfoCalendar(int day, int month, int year) async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getAllInfoCalendar(
        year: year,
        month: month,
        day: day,
      );
      _listCalendar = response;
      _loading = false;
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  Future<void> getSearchCalendar(String search) async {
    _loading = true;
    try {
      final response = await GeoAnemiaServices.instance.getSearchCalendar(
         search: search,
      );
      _listCalendar = response;
      _searchCalendarController.clear();
      _loading = false;
      Get.find<CalendarController>().update();
    } on GeoAnemiaException catch (e) {
      ErrorUtilPopup.popUpError(e.toString());
    }
  }

  void goToNewMain() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.newWelcome);
  }
}
