import 'package:geo_anemia/app/data/connections/calendar_connections.dart';

import 'package:get/get.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

class CalendarController extends GetxController {
  late CalendarConnections _calendarConnections;
  CalendarConnections get calendarConnections => _calendarConnections;

  @override
  void onInit() {
    super.onInit();
    _calendarConnections = CalendarConnections();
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

  void getSearchCalendar(String value) {
    _calendarConnections.getSearchCalendar(value);
    update();
  }
}
