import 'package:geo_anemia/app/data/connections/calendar_connections.dart';

import 'package:geo_anemia/app/util/exports.dart';

import 'package:get/get.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class CalendarController extends GetxController {
  late CalendarConnections _calendarConnections;
  CalendarConnections get calendarConnections => _calendarConnections;

  CalendarController(CalendarPage cp) {
    _calendarConnections = CalendarConnections(cp);
  }

  void tapChangeView(int index) {
    _calendarConnections.changeView(index);
    update();
  }

  void selectionChangedCalendarHolidays(
    DateRangePickerSelectionChangedArgs args,
  ) {
    _calendarConnections.onSelectionChangedHolidays(args);
    update();
  }

  void tapToNewMain() {
    _calendarConnections.goToNewMain();
    update();
  }
}
