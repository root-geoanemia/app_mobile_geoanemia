import 'package:flutter/material.dart';
import 'package:geo_anemia/app/modules/newmain/widgets/new_main_bottom_navigation.dart';

import 'package:get/get.dart';

import '../../data/others/dialogs_api.dart';
import '../../util/exports.dart';

class NewMainPage extends StatefulWidget with DialogApi {
  late final TabController tabController;

  NewMainPage({super.key});

  @override
  State<NewMainPage> createState() => _NewMainPageState();
}

class _NewMainPageState extends State<NewMainPage>
    with TickerProviderStateMixin {
  final lengthTableView = 2;

  @override
  void initState() {
    super.initState();
    widget.tabController = TabController(length: lengthTableView, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewMainController>(
      builder: (controller) {
        return PopScope(
          canPop: true,
          child: DefaultTabController(
            length: lengthTableView,
            child: Scaffold(
              backgroundColor: MyColors.instance.backgroundColor,
              body: TabBarView(
                physics: const NeverScrollableScrollPhysics(),
                controller: widget.tabController,
                children: const [
                  VideosHomePage(),
                  //SearchChildPage(),
                  CalendarPage(),
                  //ChildProfilePage(),
                ],
              ),
              bottomNavigationBar: NewMainBottomNavigation(
                tabController: widget.tabController,
              ),
            ),
          ),
        );
      },
    );
  }
}
