import 'package:flutter/material.dart';

import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../util/exports.dart';

class TabBottomNavigationBar extends StatelessWidget {
  final TabController tabController;
  final Function(int)? onTap;
  final bool isMainPage;

  const TabBottomNavigationBar({
    super.key,
    required this.tabController,
    this.onTap,
    this.isMainPage = true,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        decoration: BoxDecoration(
          color: MyColors.instance.backgroundColor,
          border: Border(top: BorderSide(color: MyColors.instance.greyD9D9D9)),
          boxShadow: [
            BoxShadow(
              color: MyColors.instance.greyD9D9D9,
              blurRadius: 16,
              spreadRadius: 5,
              offset: const Offset(0, -1),
            ),
          ],
        ),
        child: TabBar(
          padding: EdgeInsets.zero,
          indicatorPadding: EdgeInsets.zero,
          labelPadding: EdgeInsets.zero,
          controller: tabController,
          labelColor: MyColors.instance.redEA132D,
          unselectedLabelColor: MyColors.instance.greyD9D9D9,
          indicatorColor: Colors.transparent,
          indicatorWeight: 1,
          onTap:
              onTap ??
              (index) {
                Get.until(
                  (route) => Get.currentRoute == AppRoutes.instance.newMain,
                );

                final mainVC = Get.find<NewMainController>();

                mainVC.onTap(index);
                mainVC.main.newMainPage.tabController.animateTo(index);
              },
          tabs: [
            Tab(
              iconMargin: const EdgeInsets.only(bottom: 3),
              icon: Icon(
                Icons.camera_alt,
                color:
                    AppHelpers.instance.currentTabIndex == 0
                        ? MyColors.instance.redEA132D
                        : MyColors.instance.greyD9D9D9,
              ),
              child: Text(
                "Videos",
                style:
                    (AppHelpers.instance.currentTabIndex == 0)
                        ? MyStyles.instance.redEA132D_12W400
                        : MyStyles.instance.greyD9D9D9_12W400,
                textAlign: TextAlign.center,
              ),
            ),
            Tab(
              iconMargin: const EdgeInsets.only(bottom: 3),
              icon: Icon(
                Icons.calendar_month,
                color:
                    AppHelpers.instance.currentTabIndex == 1
                        ? MyColors.instance.redEA132D
                        : MyColors.instance.greyD9D9D9,
              ),
              child: Text(
                "Calendario",
                style:
                    (AppHelpers.instance.currentTabIndex == 1)
                        ? MyStyles.instance.redEA132D_12W400
                        : MyStyles.instance.greyD9D9D9_12W400,
                textAlign: TextAlign.center,
              ),
            ),
            /*Tab(
              iconMargin: const EdgeInsets.only(bottom: 3),
              icon: Icon(
                Icons.map,
                color:
                    AppHelpers.instance.currentTabIndex == 2
                        ? MyColors.instance.redEA132D
                        : MyColors.instance.greyD9D9D9,
              ),
              child: Text(
                "Mapa",
                style:
                    (AppHelpers.instance.currentTabIndex == 2)
                        ? MyStyles.instance.redEA132D_12W400
                        : MyStyles.instance.greyD9D9D9_12W400,
                textAlign: TextAlign.center,
              ),
            ),
            Tab(
              iconMargin: const EdgeInsets.only(bottom: 3),
              icon: Icon(
                Icons.person,
                color:
                    AppHelpers.instance.currentTabIndex == 3
                        ? MyColors.instance.redEA132D
                        : MyColors.instance.greyD9D9D9,
              ),
              child: Text(
                "Perfil",
                style:
                    (AppHelpers.instance.currentTabIndex == 3)
                        ? MyStyles.instance.redEA132D_12W400
                        : MyStyles.instance.greyD9D9D9_12W400,
                textAlign: TextAlign.center,
              ),
            ),*/
          ],
        ),
      ),
    );
  }
}
