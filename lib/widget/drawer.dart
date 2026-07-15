import 'package:flutter/material.dart';
import 'package:flutter_application_1/controll/nav_controller.dart';
import 'package:flutter_application_1/screen/settingsPage.dart';
// import 'package:flutter_application_1/screen/collage.dart';
import 'package:flutter_application_1/screen/sin_in.dart';
import 'package:flutter_application_1/screen/welcom_screen.dart';
import 'package:flutter_application_1/them/lightthem.dart';
import 'package:flutter_application_1/them/darkthem.dart';
import 'package:get/get.dart';

// ignore: must_be_immutable
class AppDrawer extends StatefulWidget {
  VoidCallback? changeTheme;

  AppDrawer({
    super.key,
    this.changeTheme,
  });
  // void @override

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final NavController navController = Get.put(NavController());
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // _changeTheme();
  }

  // void _changeTheme() {
  //   setState(() {
  //     appTheme == lightTheme ? darkTheme : lightTheme;
  //   });
  // }

  @override
  Widget build(BuildContext context) {
    ThemeData? appTheme;
    return Drawer(
      // backgroundColor: Color(0xFF2A2F4F),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            // decoration: BoxDecoration(color: Color(0xFF1E2336)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(Icons.person, size: 30, color: Colors.grey),
                IconButton(
                  onPressed: widget.changeTheme,
                  icon: Icon(
                      appTheme == lightTheme ? Icons.mode_night : Icons.sunny),
                ),
              ],
            ),
          ),
          ListTile(
            leading: Icon(Icons.settings, color: Colors.white),
            title: Text('Setting'.tr, style: TextStyle(color: Colors.white)),
            onTap: () {
              Get.to(() => SettingsPage());
            },
          ),
          ListTile(
            leading: Icon(Icons.info_outline, color: Colors.white),
            title: Text('About'.tr, style: TextStyle(color: Colors.white)),
            onTap: () {},
          ),
          ListTile(
            leading: Icon(Icons.login, color: Colors.white),
            title: Text('Login'.tr, style: TextStyle(color: Colors.white)),
            onTap: () {
              Get.to(() => SinIn());
              // navController.currentPage.value = SinIn();
            },
          ),
          ListTile(
            leading: Icon(Icons.logout, color: Colors.white),
            title: Text('Logout'.tr, style: TextStyle(color: Colors.white)),
            onTap: () {
              // navController.currentPage.value =
              //     FacultiesPage(); // مثال على التنقل
              Get.to(() => WelcomScreen());
            },
          ),
        ],
      ),
    );
  }
}
