class MyImages {
  MyImages._internal();
  static final MyImages _instance = MyImages._internal();
  static MyImages get instance => _instance;

  static const String path = 'assets/images';
  static const String pathMenu = '$path/tabmenu';

  //General
  final String logoGeoAnemia = '$path/logo-anemia.jpg';
  final String imageAnemia = '$path/anemia-1.jpg';
  final String imageWelcome = '$path/anemia-welcome.jpg';
  final String profileAnonymous = '$path/perfil-anonymous.png';

  // Menu
  final String profesorIcon = '$pathMenu/profesor.png';
}
