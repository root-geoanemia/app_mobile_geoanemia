import 'package:geo_anemia/app/routes/app_routes.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class CalendarConnections {
  late final CalendarPage _calendarPage;
  CalendarPage get calendarPage => _calendarPage;

  bool _loading = true;
  bool get loading => _loading;
  int _indexBodyView = 0;
  int get indexBodyView => _indexBodyView;

  CalendarConnections(CalendarPage cp) {
    _calendarPage = cp;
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

  void onSelectionChangedHolidays(DateRangePickerSelectionChangedArgs args) {
    if (args.value is DateTime) {
      String date = DateFormat('dd/MM/yyyy').format(args.value);
      print("Esta es la fecha: ${date}");
    }
  }

  void goToNewMain() {
    Get.until((route) => Get.currentRoute == AppRoutes.instance.newWelcome);
  }
}
