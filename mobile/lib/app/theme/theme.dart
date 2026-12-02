import 'package:first/shared/constants/constants.dart';
import 'package:flutter/material.dart';

const Color black = Color.fromRGBO(3, 10, 17, 1);

final darkTheme = ThemeData(
  scaffoldBackgroundColor: const Color.fromARGB(3, 10, 17, 1),
  primaryColor: const Color.fromRGBO(3, 10, 17, 1),
  fontFamily: 'Inter',
  colorScheme: const ColorScheme(
    brightness: Brightness.light,
    primary: Colors.white,
    onPrimary: Colors.white,
    secondary: blueColor,
    onSecondary: darkBlueColors,
    error: Colors.red,
    onError: Colors.redAccent,
    background: blueColor,
    onBackground: darkBlueColors,
    surface: blueColor,
    onSurface: darkBlueColors,
  ),
  snackBarTheme: const SnackBarThemeData(
      contentTextStyle: TextStyle(
    color: Colors.white,
    fontSize: 16,
  )),
  textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 32,
      ),
      titleMedium: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 28,
      ),
      titleSmall: TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 20,
      ),
      bodyLarge: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: Colors.white,
      ),
      bodyMedium: TextStyle(
        //fontFamily: Font,
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontSize: 20,
      ),
      bodySmall: TextStyle(
        color: Colors.white,
        fontSize: 16,
      ),
      labelMedium: TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
      labelSmall: TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      )),
  dialogTheme: const DialogTheme(
    backgroundColor: Colors.white,
    titleTextStyle: TextStyle(color: Colors.black, fontSize: 20),
  ),
  iconButtonTheme: const IconButtonThemeData(
    style: ButtonStyle(
      foregroundColor: MaterialStatePropertyAll(black),
      splashFactory: InkRipple.splashFactory,
      overlayColor: MaterialStatePropertyAll(blueColor),
    ),
  ),
);
