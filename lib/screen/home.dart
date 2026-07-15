// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/controll/nav_controller.dart';
// import 'package:flutter_application_1/screen/chat_screen.dart';
// import 'package:flutter_application_1/screen/collage.dart';
// import 'package:flutter_application_1/screen/job.dart';
// import 'package:flutter_application_1/screen/sin_up.dart';
// import 'package:flutter_application_1/screen/tostion.dart';
// import 'package:flutter_application_1/screen/welcom_screen.dart';
// import 'package:flutter_application_1/them/darkthem.dart';
// import 'package:flutter_application_1/them/lightthem.dart';
// import 'package:flutter_application_1/widget/BottomNavigation.dart';
// import 'package:flutter_application_1/widget/custom_app_bar.dart';
// import 'package:flutter_application_1/widget/drawer.dart';
// import 'package:get/get.dart';

// class Home extends StatefulWidget {
//   const Home({super.key});

//   @override
//   State<Home> createState() => _HomeState();
// }

// class _HomeState extends State<Home> {
//   final NavController navController = Get.put(NavController());
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

//   // الصفحات الأساسية
//   final List<Widget> phonePages = [
//     // ChatScreen(),
//     FacultiesPage(),
//     Jobs(),
//     TostionPage(),
//     Center(child: Text('Services')),
//   ];

//   final List<Widget> desktopPages = [
//     // ChatScreen(),
//     FacultiesPage(),
//     Jobs(),
//     TostionPage(),
//     Center(child: Text('Profile')),
//     SinUp(),
//     WelcomScreen(),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       navController.currentPage.value = FacultiesPage(); // ✅ آمن الآن
//       // _changeTheme();
//     });
//   }

//   void _changeTheme() {
//     setState(() {
//       appTheme = (appTheme == lightTheme) ? darkTheme : lightTheme;
//     });
//   }

//   ThemeData appTheme = lightTheme;
//   @override
//   Widget build(BuildContext context) {
//     bool isWideScreen = MediaQuery.of(context).size.width > 600;

//     return Obx(() {
//       return MaterialApp(
//         debugShowCheckedModeBanner: false,
//         theme: appTheme,
//         home: Scaffold(
//           key: _scaffoldKey,
//           appBar: CustomAppBar(scaffoldKey: _scaffoldKey),
//           drawer: isWideScreen ? null : AppDrawer(changeTheme: _changeTheme),
//           body: Row(
//             children: [
//               if (isWideScreen) buildNavigationRail(),
//               Expanded(
//                 child: navController.currentPage.value,
//               ),
//             ],
//           ),
//           bottomNavigationBar:
//               !isWideScreen ? Bottomnavigation(phonePage: phonePages) : null,
//           floatingActionButton: FloatingActionButton(
//             child: const Icon(Icons.chat),
//             onPressed: () {
//               // navController.currentPage.value = const ChatScreen();
//               Get.to(() => const ChatScreen());
//             },
//           ),
//         ),
//       );
//     });
//   }

//   Widget buildNavigationRail() {
//     return Container(
//       width: 120,
//       color: Colors.blue,
//       child: ListView(
//         children: [
//           // if (navController.currentPage.value == ChatScreen())
//           //   buildRailItem(Icons.chat, 'Chat', 0),
//           buildRailItem(Icons.school, 'Collage', 0),
//           buildRailItem(Icons.work, 'Job', 1),
//           buildRailItem(Icons.settings, 'Tostion', 2),
//           buildRailItem(Icons.person, 'Profile', 3),
//           buildRailItem(Icons.login, 'Login', 4),
//           buildRailItem(Icons.logout, 'Logout', 5),
//         ],
//       ),
//     );
//   }

//   Widget buildRailItem(IconData icon, String label, int index) {
//     return ListTile(
//       leading: Icon(icon,
//           color: navController.selectedDesktopIndex.value == index
//               ? Colors.white
//               : Colors.white54),
//       title: Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
//       selected: navController.selectedDesktopIndex.value == index,
//       selectedTileColor: Colors.black26,
//       onTap: () {
//         navController.selectedDesktopIndex.value = index;
//         navController.currentPage.value = desktopPages[index];
//       },
//     );
//   }
// }
