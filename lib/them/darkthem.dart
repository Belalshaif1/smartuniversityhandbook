import 'package:flutter/material.dart';
ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    surface: Color.fromARGB(255, 24, 36, 43),
    primary: Colors.yellow,
    secondary: Color.fromARGB(255, 24, 36, 43),
    // error: Colors.red,
  ),
  // cardColor: Color.fromARGB(15, 105, 119, 127),
  appBarTheme: AppBarTheme(
      backgroundColor: Color.fromARGB(255, 22, 44, 57),
      iconTheme: IconThemeData(color: Colors.white),
      elevation: 5),

  cardTheme: CardTheme(
    elevation: 1,
    shadowColor: Colors.yellow[400],
    color: Color.fromARGB(255, 21, 35, 44),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
    backgroundColor: Color.fromARGB(255, 22, 44, 57),
    selectedItemColor: Colors.yellow[300],
    unselectedItemColor: Color.fromARGB(255, 95, 180, 222),
    elevation: 5,
  ),
  drawerTheme: DrawerThemeData(
    backgroundColor: Color.fromARGB(255, 24, 36, 43),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shadowColor: Colors.yellow[200],
      elevation: 5,
      backgroundColor: Color.fromARGB(255, 22, 44, 57),
      textStyle: TextStyle(color: Colors.white),
      iconColor: const Color.fromARGB(255, 199, 216, 227),
    ),
  ),
  // scaffoldBackgroundColor: Color.fromARGB(255, 87, 97, 103),
);
