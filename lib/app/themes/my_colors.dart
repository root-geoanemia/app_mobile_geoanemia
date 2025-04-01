import 'package:flutter/material.dart';

class MyColors {
  MyColors._internal();
  static final MyColors _instance = MyColors._internal();
  static MyColors get instance => _instance;

  //Main Palette
  final Color white = const Color(0xffffffff);
  final Color black = const Color(0xff000000);
  final Color backgroundColor = const Color(0xffFEFEFF);
  final Color redEA132D = const Color(0xffEA132D);
  final Color greyD9D9D9 = const Color(0xffD9D9D9);
  final Color orangeFF6900 = const Color(0xffFF6900);
}
