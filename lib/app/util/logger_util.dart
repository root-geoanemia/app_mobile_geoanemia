import 'package:logger/logger.dart';

class LoggerUtil extends LogPrinter {
  final String project = "Geo Anemia";

  @override
  List<String> log(LogEvent event) {
    return [event.message];
  }
}
