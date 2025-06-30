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
  final String groupHeros = '$path/grupo-heroes.png';
  final String dropBloof = '$path/gota-sangre.png';
  final String hero1 = '$path/heroe-1.png';
  final String hero1Position = '$path/heroe-1-postura.png';
  final String hero2 = '$path/heroe-2.png';
  final String hero2Position = '$path/heroe-2-postura.png';
  final String logoCerroVerde = '$path/logo-cerro-verde.jpg';
  final String logoCerroVerdeNaranja = '$path/logo-cerro-verde-naranja.jpg';
  final String backgroundCerroVerde = '$path/fondo-cerro-verde.jpg';
  final String welcomeLogo = '$path/welcome-logo.png';

  // Menu
  final String profesorIcon = '$pathMenu/profesor.png';
}
