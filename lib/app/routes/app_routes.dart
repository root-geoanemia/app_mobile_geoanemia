class AppRoutes {
  AppRoutes._internal();
  static final AppRoutes _instance = AppRoutes._internal();
  static AppRoutes get instance => _instance;

  final splash = '/splash';
  final login = '/login';
  final preLogin = '/prelogin';
  final welcome = '/welcome';
  final main = '/main';
  final profile = '/profile';
  final infoVideos = '/infovideos';
  final newWelcome = '/newwelcome';
  final childProfile = '/childprofile';
  final newMain = '/newmain';
  final scheduleDetail = '/scheduledetail';
  final notifications = '/notifications';
  final detailVideo = '/detailvideo';
  final calendar = '/calendar';
  final phychologicalSurvival = '/phychologicalsurvival';
  final listSurveys = '/listsurvey';
  final detailSurvey = '/detailsurvey';
  final listDownload = '/listdownload';
  final updateSurvey = '/updatesurvey';
  final infoRecipes = '/inforecipes';
  final loginAdmin = '/loginadmin';
  final uploadFiles = '/uploadfiles';
  final listResponseNurse = '/listresponsenurse';
  final listFormId = '/listformid';
}
