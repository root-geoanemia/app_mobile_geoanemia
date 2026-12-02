import 'package:flutter/material.dart';
import 'package:geo_anemia/app/util/exports.dart';
import 'package:get/get.dart';

class SearchChildConnections {
  late final SearchChildPage _searchChildPage;
  SearchChildPage get searchChildPage => _searchChildPage;

  bool _loading = true;
  bool get loading => _loading;
  bool _loadingChilds = true;
  bool get loadingChilds => _loadingChilds;

  String searchChild = "";

  final TextEditingController _searchChildController = TextEditingController();
  TextEditingController get searchChildController => _searchChildController;

  SearchChildConnections(SearchChildPage sp) {
    _searchChildPage = sp;
  }

  void sendSearchText(String value) async {
    _loadingChilds = false;
    searchChild = value;
    //await getAllLocales();
    Get.find<SearchChildController>().update();
  }
}
