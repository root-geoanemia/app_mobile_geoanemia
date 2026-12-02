import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../util/exports.dart';

class NewWelcomeBody extends StatelessWidget {
  const NewWelcomeBody({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<NewWelcomeController>(
      builder:
          (controller) => Padding(
            padding: MyMargins.instance.marginHorizontal25Vertical25,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.25,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(MyImages.instance.welcomeLogo),
                        fit: BoxFit.fitHeight,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  "Welcome to Anemia Geolocalization App",
                  style: MyStyles.instance.black_28W700,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 25),
                ButtonWidget(
                  onTap: () {
                    controller.tapToWelcome();
                  },
                  text: "Continue as Guest",
                  isRed: true,
                  isRectangular: true,
                ),
                const SizedBox(height: 15),
                ButtonWidget(
                  onTap: () {
                    //controller.tapToNotifications();
                  },
                  text: "Log in as Nurse",
                  isGray: true,
                  isRectangular: true,
                ),
                const SizedBox(height: 15),
                ButtonWidget(
                  onTap: () {},
                  text: "Log in as Admin",
                  isGray: true,
                  isRectangular: true,
                ),
              ],
            ),
          ),
    );
  }
}
