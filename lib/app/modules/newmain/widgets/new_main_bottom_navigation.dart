import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../global_widgets/tab_bottom_navigation_bar.dart';
import '../../../util/exports.dart';

class NewMainBottomNavigation extends StatelessWidget {
  final TabController tabController;
  const NewMainBottomNavigation({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewMainController>(
      builder:
          (controller) => TabBottomNavigationBar(
            tabController: tabController,
            onTap: controller.onTap,
          ),
    );
  }
}
