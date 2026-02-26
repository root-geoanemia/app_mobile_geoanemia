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
  final Color red8C5C5C = const Color(0xff8C5C5C);
  final Color redF2E8E8 = const Color(0xffF2E8E8);
  final Color redFDE8EB = const Color(0xffFDE8EB);
  final Color redA9091D = const Color(0xffA9091D);
  final Color greyD9D9D9 = const Color(0xffD9D9D9);
  final Color grey61758A = const Color(0xff61758A);
  final Color greyF5F2F2 = const Color(0xffF5F2F2);
  final Color greyAEA0A2 = const Color(0xffAEA0A2);
  final Color orangeFF6900 = const Color(0xffFF6900);
  final Color orangeFE6800 = const Color(0xffFE6800);
  final Color blueLink = const Color(0xFF1976D2);
  final Color greenSuccess = const Color(0xFF4CAF50);
}
