// import 'package:device_preview/device_preview.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'package:flutter_application_1/controll/nav_controller.dart';
// import 'package:flutter_application_1/dashbord/homepage_dashbord.dart';
import 'package:flutter_application_1/screen/chat_screen.dart';
import 'package:flutter_application_1/screen/collage.dart';

// import 'package:flutter_application_1/screen/home.dart';
import 'package:flutter_application_1/screen/job.dart';
import 'package:flutter_application_1/screen/sin_up.dart';
import 'package:flutter_application_1/screen/tostion.dart';
import 'package:flutter_application_1/screen/welcom_screen.dart';
import 'package:flutter_application_1/them/darkthem.dart';
import 'package:flutter_application_1/them/lightthem.dart';
import 'package:flutter_application_1/translat.dart';
import 'package:flutter_application_1/widget/BottomNavigation.dart';
import 'package:flutter_application_1/widget/custom_app_bar.dart';
import 'package:flutter_application_1/widget/drawer.dart';
import 'package:get_storage/get_storage.dart';

import 'firebase_options.dart';

import 'package:get/get.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  Locale locale = Locale('ar'); // default language is Arabic
  Get.put(NavController());
  Get.put(LocaleController());
  await GetStorage.init();
  runApp(MyApp());
}

// void main() {
//   Get.put(NavController()); // تسجيل NavController
//   // Get.put(AuthController()); // تسجيل AuthController
//   runApp(MyApp());
// }

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  // VoidCallback? changeTheme;

  // MyApp({
  //   super.key,
  //   this.changeTheme,
  // });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final NavController navController = Get.put(NavController());

  ThemeData appTheme = lightTheme;

  void _changeTheme() {
    setState(() {
      appTheme = (appTheme == lightTheme) ? darkTheme : lightTheme;
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // الصفحات الأساسية
  final List<Widget> phonePages = [
    // ChatScreen(),
    FacultiesPage(),
    Jobs(),
    TostionPage(),
    Center(child: Text('Services')),
  ];

  final List<Widget> desktopPages = [
    // ChatScreen(),
    FacultiesPage(),
    Jobs(),
    TostionPage(),
    Center(child: Text('Profile')),
    SinUp(),
    WelcomScreen(),
  ];
  // ThemeData? appTheme;
  @override
  void initState() {
    super.initState();
    // تعيين الصفحة الابتدائية عند بدء التشغيل
    // هذا يضمن أن دالة البحث للصفحة الأولى يتم تسجيلها
    navController.currentPage.value = desktopPages[0];
  }

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 600;
    // appTheme = (appTheme == lightTheme) ? darkTheme : lightTheme;
    return Obx(() {
      return GetMaterialApp(
        locale: Get.find<LocaleController>()._locale,

        debugShowCheckedModeBanner: false,

        translations: Translat(),
        theme: appTheme,
        // darkTheme: darkTheme,

        // themeMode: ThemeMode.system,
        // home:Home(),

        home: Scaffold(
          key: _scaffoldKey,
          appBar: CustomAppBar(),
          drawer: isWideScreen ? null : AppDrawer(changeTheme: _changeTheme),
          body: Row(
            children: [
              if (isWideScreen) buildNavigationRail(),
              Expanded(
                child: navController.currentPage.value,
              ),
            ],
          ),
          bottomNavigationBar:
              !isWideScreen ? Bottomnavigation(phonePage: phonePages) : null,
          floatingActionButton: FloatingActionButton(
            child: const Icon(Icons.chat),
            onPressed: () {
              // navController.currentPage.value = const ChatScreen();
              Get.to(() => ChatScreen());
            },
          ),
        ),
      );
    });
  }

  Widget buildNavigationRail() {
    return Container(
      width: 120,
      color: Colors.blue,
      child: ListView(
        children: [
          // if (navController.currentPage.value == ChatScreen())
          //   buildRailItem(Icons.chat, 'Chat', 0),
          buildRailItem(Icons.school, 'Collage'.tr, 0),
          buildRailItem(Icons.work, 'Job'.tr, 1),
          buildRailItem(Icons.settings, 'Tostion'.tr, 2),
          buildRailItem(Icons.person, 'Profile'.tr, 3),
          buildRailItem(Icons.login, 'Login'.tr, 4),
          buildRailItem(Icons.logout, 'Logout'.tr, 5),
        ],
      ),
    );
  }

  Widget buildRailItem(IconData icon, String label, int index) {
    return ListTile(
      leading: Icon(icon,
          color: navController.selectedDesktopIndex.value == index
              ? Colors.white
              : Colors.white54),
      title: Text(label, style: TextStyle(color: Colors.white, fontSize: 12)),
      selected: navController.selectedDesktopIndex.value == index,
      selectedTileColor: Colors.black26,
      onTap: () {
        navController.selectedDesktopIndex.value = index;
        navController.currentPage.value = desktopPages[index];
      },
    );
  }
}

class LocaleController extends GetxController {
  Locale _locale = Locale('ar'); // default language is Arabic

  // void updateLocale(Locale locale) {
  //   _locale = locale;
  //   Get.updateLocale(_locale);
  // }

  void changeLang(String langCode) {
    _locale = Locale(langCode);
    Get.updateLocale(_locale);
  }
}
