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

  @override
  void onReady() async {
    super.onReady();
    await _getAllInfoCalendar();
  }

  void tapChangeView(int index) {
    _calendarConnections.changeView(index);
    update();
  }

  void selectionChangedCalendar(DateRangePickerSelectionChangedArgs args) {
    _calendarConnections.onSelectionChanged(args);
    update();
  }

  void tapToNewMain() {
    _calendarConnections.goToNewMain();
    update();
  }

  Future<void> _getAllInfoCalendar() async {
    await _calendarConnections.getAllInfoCalendar(
      DateTime.now().day,
      DateTime.now().month,
      DateTime.now().year,
    );
    update();
  }
}
