import 'package:get/get.dart';

import '../util/exports.dart';
import 'app_routes.dart';

class AppPages {
  static final List<GetPage> pages = [
    GetPage(
      name: AppRoutes.instance.splash,
      page: () => const SplashPage(),
      binding: SplashBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.login,
      page: () {
        const lp = LoginPage();
        Get.put<LoginPage>(lp);
        return lp;
      },
      binding: LoginBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.preLogin,
      page: () {
        const plp = PreLoginPage();
        Get.put<PreLoginPage>(plp);
        return plp;
      },
      binding: PreLoginBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.welcome,
      page: () {
        const wp = WelcomePage();
        Get.put<WelcomePage>(wp);
        return wp;
      },
      binding: WelcomeBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.main,
      page: () {
        const mp = MainPage();
        Get.put<MainPage>(mp);
        return mp;
      },
      binding: MainBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.infoVideos,
      page: () {
        const ivp = InfoVideosPage();
        Get.put<InfoVideosPage>(ivp);
        return ivp;
      },
      binding: InfoVideosBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.profile,
      page: () {
        const pp = ProfilePage();
        Get.put<ProfilePage>(pp);
        return pp;
      },
      binding: ProfileBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.newWelcome,
      page: () {
        const nwp = NewWelcomePage();
        Get.put<NewWelcomePage>(nwp);
        return nwp;
      },
      binding: NewWelcomeBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.newMain,
      page: () {
        final nmp = NewMainPage();
        Get.put<NewMainPage>(nmp);
        return nmp;
      },
      binding: NewMainBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.scheduleDetail,
      page: () {
        final sdp = ScheduleDetailPage();
        Get.put<ScheduleDetailPage>(sdp);
        return sdp;
      },
      binding: ScheduleDetailBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.notifications,
      page: () {
        final np = NotificationsPage();
        Get.put<NotificationsPage>(np);
        return np;
      },
      binding: NotificationsBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.detailVideo,
      page: () {
        final dvp = DetailVideoPage();
        Get.put<DetailVideoPage>(dvp);
        return dvp;
      },
      binding: DetailVideoBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.calendar,
      page: () {
        final cp = CalendarPage();
        Get.put<CalendarPage>(cp);
        return cp;
      },
      binding: CalendarBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.phychologicalSurvival,
      page: () {
        final psp = PsychologicalSurveyPage();
        Get.put<PsychologicalSurveyPage>(psp);
        return psp;
      },
      binding: PsychologicalSurveyBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.listSurveys,
      page: () {
        final lsp = ListSurveyPage();
        Get.put<ListSurveyPage>(lsp);
        return lsp;
      },
      binding: ListSurveyBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.detailSurvey,
      page: () {
        final dsp = DetailSurveyPage();
        Get.put<DetailSurveyPage>(dsp);
        return dsp;
      },
      binding: DetailSurveyBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.listDownload,
      page: () {
        final ldp = ListDownloadPage();
        Get.put<ListDownloadPage>(ldp);
        return ldp;
      },
      binding: ListDownloadBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.updateSurvey,
      page: () {
        final usp = UpdateSurveyPage();
        Get.put<UpdateSurveyPage>(usp);
        return usp;
      },
      binding: UpdateSurveyBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.infoRecipes,
      page: () {
        final irp = InfoRecipesPage();
        Get.put<InfoRecipesPage>(irp);
        return irp;
      },
      binding: InfoRecipesBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.loginAdmin,
      page: () {
        final lap = LoginAdminPage();
        Get.put<LoginAdminPage>(lap);
        return lap;
      },
      binding: LoginAdminBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.uploadFiles,
      page: () {
        final ufp = UploadFilesPage();
        Get.put<UploadFilesPage>(ufp);
        return ufp;
      },
      binding: UploadFilesBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.listResponseNurse,
      page: () {
        final lrnp = ListResponseNursePage();
        Get.put<ListResponseNursePage>(lrnp);
        return lrnp;
      },
      binding: ListResponseNurseBinding(),
    ),

    GetPage(
      name: AppRoutes.instance.listFormId,
      page: () {
        final lfp = ListFormIdPage();
        Get.put<ListFormIdPage>(lfp);
        return lfp;
      },
      binding: ListFormIdBinding(),
    ),
  ];
}
