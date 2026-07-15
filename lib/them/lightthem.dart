import 'package:flutter/material.dart';

ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  // inputDecorationTheme: InputDecorationTheme(
  //   border: const OutlineInputBorder(
  //     borderRadius: BorderRadius.all(Radius.circular(20)),
  //   ),
  //   enabledBorder: const OutlineInputBorder(
  //     borderSide: BorderSide(color: Colors.orange, width: 1),
  //     borderRadius: BorderRadius.all(Radius.circular(20)),
  //   ),
  //   focusedBorder: const OutlineInputBorder(
  //     borderSide: BorderSide(color: Colors.blue, width: 2),
  //     borderRadius: BorderRadius.all(Radius.circular(20)),
  //   ),
  // ),

  colorScheme: const ColorScheme.light(
    surface: Colors.white,
    primary: Colors.blue,
    // secondary: Colors.yellow,
  ),
  appBarTheme: AppBarTheme(
    backgroundColor: Color.fromARGB(255, 109, 176, 231),
    iconTheme: IconThemeData(color: Colors.black),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: const Color.fromARGB(255, 109, 176, 231),
      selectedIconTheme: IconThemeData(color: Colors.blue)),
  cardTheme: CardTheme(
    shadowColor: Colors.yellow[200],
  ),
  listTileTheme: ListTileThemeData(
    iconColor: const Color.fromARGB(255, 109, 176, 231),
  ),
  drawerTheme: DrawerThemeData(
    backgroundColor: Color.fromARGB(255, 31, 98, 131),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      shadowColor: Color.fromARGB(255, 65, 101, 119),
      textStyle: TextStyle(color: Colors.black),
      elevation: 5,
      iconColor: Colors.black,
    ),
  ),
  iconTheme: IconThemeData(color: Colors.black),
);
