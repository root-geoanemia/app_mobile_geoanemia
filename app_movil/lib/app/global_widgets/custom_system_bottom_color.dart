import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

/// Helper para aplicar colores de barra de navegación y status bar
class CustomSystemUi {
  /// Cambia el color de la barra de navegación y status bar
  static SystemUiOverlayStyle setNavigationBarColor({
    required Color navBarColor,
    Brightness navBarIconBrightness = Brightness.light,
    Color statusBarColor = Colors.transparent,
    Brightness statusBarIconBrightness = Brightness.dark,
  }) {
    return SystemUiOverlayStyle(
      systemNavigationBarColor: navBarColor,
      systemNavigationBarIconBrightness: navBarIconBrightness,
      statusBarColor: statusBarColor,
      statusBarIconBrightness: statusBarIconBrightness,
    );
  }
}
