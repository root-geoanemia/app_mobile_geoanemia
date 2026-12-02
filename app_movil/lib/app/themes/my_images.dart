class MyImages {
  MyImages._internal();
  static final MyImages _instance = MyImages._internal();
  static MyImages get instance => _instance;

  static const String path = 'assets/images';
  static const String pathMenu = '$path/tabmenu';
  static const String pathExtra = '$path/extra';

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
  final String logoCerroVerde = '$path/logo-cerro-verde.png';
  final String logoCerroVerdeNaranja = '$path/logo-cerro-verde-naranja.png';
  final String logoCerroVerdeNaranjaNew =
      '$path/logo-cerro-verde-naranja-new.png';
  final String backgroundCerroVerde = '$path/fondo-cerro-verde.png';
  final String welcomeLogo = '$path/welcome-logo.png';
  final String userIconPng = '$path/user-icon.png';
  final String logoBloodPrincipalPng = '$path/logo-blood-principal.png';
  final String iconNurse = '$path/enfermera.png';

  //SVG
  final String welcomeLogoAnemia = '$path/gotita_bienvenida.svg';
  final String bloodLogo1 = '$path/gotita_bienvenida_1.svg';
  final String bloodLogo = '$path/gotita_sentada.svg';
  final String logoBloodPrincipal = '$path/logo-blood-principal.svg';
  final String backArrow = '$path/flecha.svg';
  final String hamburgerMenu = '$path/menu-hamburguesa.svg';
  final String userIcon = '$path/user_icon.svg';
  final String crossMenu = '$path/x.svg';
  final String buttonNurse = '$path/button-nurse.svg';
  final String buttonGuest = '$path/button-guest.svg';
  final String buttonAdmin = '$path/button-admin.svg';
  final String buttonGetInto = '$path/button-get-into.svg';
  final String buttonSkip = '$path/button-skip.svg';
  final String buttonBack = '$path/button-back.svg';
  final String buttonOk = '$path/button-ok.svg';
  final String buttonCancel = '$path/button-cancel.svg';
  final String buttonSend = '$path/button-send.svg';
  final String buttonDownload = '$path/button-download.svg';
  final String buttonUpdate = '$path/button-update.svg';

  // Menu
  final String profesorIcon = '$pathMenu/profesor.png';

  //Extra
  final String alimentos = '$path/alimentos.png';
  final String porciones = '$path/porciones_anemia.png';
  final String queAnemia = '$path/que_anemia.png';
  final String trataAnemia = '$path/trata_anemia.png';
}
