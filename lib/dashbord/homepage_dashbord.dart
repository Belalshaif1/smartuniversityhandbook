import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_application_2/app_them.dart';
import 'package:flutter_application_1/controll/nav_controller.dart';
import 'package:flutter_application_1/dashbord/jopmanagment.dart';
import 'package:flutter_application_1/dashbord/managetostion.dart';
import 'package:flutter_application_1/dashbord/research.dart';
import 'package:flutter_application_1/dashbord/table_collageData.dart';
import 'package:flutter_application_1/dashbord/table_departmentData.dart';
import 'package:flutter_application_1/dashbord/table_griduintData.dart';
import 'package:flutter_application_1/screen/sin_up.dart';
import 'package:flutter_application_1/screen/welcom_screen.dart';
import 'package:flutter_application_1/them/darkthem.dart';
import 'package:flutter_application_1/them/lightthem.dart';
import 'package:flutter_application_1/widget/BottomNavigation.dart';
import 'package:flutter_application_1/widget/custom_app_bar.dart';
import 'package:flutter_application_1/widget/drawer.dart';
import 'package:get/get.dart';

class HomepageDashbord extends StatefulWidget {
  const HomepageDashbord({super.key});

  // HomepageDashbord(BuildContext context);

  @override
  State<HomepageDashbord> createState() => _HomepageDashbordState();
}

class _HomepageDashbordState extends State<HomepageDashbord> {
  final NavController navController = Get.put(NavController());
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  String collageId = '';
  String universityId = '';
  String departmentId = '';
  List<Widget> phonePages = [];
  List<Widget> desktopPages = [];
  ThemeData appTheme = lightTheme;
  @override
  void initState() {
    super.initState();

    _getUniversityId().then((_) {
      phonePages = [
        CollegeTablePage(universityId: universityId),
        DepartmentTablePage(
          collegeId: collageId,
        ),
        GraduateControlPage(
          departmentId: departmentId,
        ),
        ResearchControlPage(
          departmentId: departmentId,
        ),
        // AddJobPage(),
      ];

      desktopPages = [
        CollegeTablePage(universityId: universityId),
        DepartmentTablePage(
          collegeId: collageId,
        ),
        GraduateControlPage(
          departmentId: departmentId,
        ),
        ManageTostion(
          universityId: '',
        ),
        AddJobPage(
          collegeId: collageId,
        ),
        SinUp(),
        WelcomScreen(),
      ];
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      navController.currentPage.value =
          CollegeTablePage(universityId: universityId);
      ();
    });
  }
  // الصفحات الأساسية

  // جلب universityId من Firebase
  Future<void> _getUniversityId() async {
    try {
      // جلب معرف الجامعة من Firebase
      DocumentSnapshot snapshot = await FirebaseFirestore.instance
          .collection('universities')
          .doc('some_document_id') // تأكد من تحديد الـ documentId بشكل صحيح
          .get();

      if (snapshot.exists) {
        setState(() {
          universityId = snapshot[
              'universityId']; // تحديث الـ universityId من بيانات Firebase
        });
        // بعد تحديث universityId، يمكننا تحديث الصفحة الرئيسية
        navController.currentPage.value =
            CollegeTablePage(universityId: universityId);
      } else {
        print('الجامعة غير موجودة');
      }
    } catch (e) {
      print('خطأ في جلب الـ universityId: $e');
    }
  }

  void _changeTheme() {
    setState(() {
      appTheme = (appTheme == lightTheme) ? darkTheme : lightTheme;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 600;

    return Obx(() {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appTheme,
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
        ),
      );
    });
  }

  // Widget buildDrawer() {
  //   return Drawer(
  //     // backgroundColor: Color(0xFF2A2F4F),
  //     child: ListView(
  //       padding: EdgeInsets.zero,
  //       children: [
  //         DrawerHeader(
  //           decoration: BoxDecoration(color: Color(0xFF1E2336)),
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               IconButton(
  //                 onPressed: _changeTheme,
  //                 icon: Icon(
  //                     appTheme == lightTheme ? Icons.mode_night : Icons.sunny),
  //               ),
  //               const CircleAvatar(
  //                 backgroundColor: Colors.white,
  //                 radius: 30,
  //                 child: Icon(Icons.person, size: 30, color: Colors.grey),
  //               ),
  //             ],
  //           ),
  //         ),
  //         ListTile(
  //           leading: Icon(Icons.settings, color: Colors.white),
  //           title: Text('الإعدادات', style: TextStyle(color: Colors.white)),
  //           onTap: () {},
  //         ),
  //         ListTile(
  //           leading: Icon(Icons.info_outline, color: Colors.white),
  //           title: Text('حول التطبيق', style: TextStyle(color: Colors.white)),
  //           onTap: () {},
  //         ),
  //         ListTile(
  //           leading: Icon(Icons.login, color: Colors.white),
  //           title: Text('تسجيل دخول', style: TextStyle(color: Colors.white)),
  //           onTap: () {},
  //         ),
  //         ListTile(
  //           leading: Icon(Icons.logout, color: Colors.white),
  //           title: Text('تسجيل الخروج', style: TextStyle(color: Colors.white)),
  //           onTap: () {
  //             navController.currentPage.value =
  //                 FacultiesPage(); // مثال على التنقل
  //           },
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget buildBottomNavigation() {
  //   return BottomNavigationBar(
  //     currentIndex: navController.selectedPhoneIndex.value,
  //     onTap: (index) {
  //       navController.selectedPhoneIndex.value = index;
  //       navController.currentPage.value = phonePages[index];
  //     },
  //     type: BottomNavigationBarType.fixed,
  //     // backgroundColor: Color(0xFF2A2F4F),
  //     // selectedItemColor: Colors.white,
  //     // unselectedItemColor: Colors.grey[400],
  //     showUnselectedLabels: true,
  //     items: const [
  //       BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
  //       BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Collage'),
  //       BottomNavigationBarItem(icon: Icon(Icons.work), label: 'Job'),
  //       BottomNavigationBarItem(icon: Icon(Icons.settings), label: 'Services'),
  //     ],
  //   );
  // }

  Widget buildNavigationRail() {
    return Container(
      width: 120,
      color: Colors.blue,
      child: ListView(
        children: [
          buildRailItem(Icons.chat, 'Collage_Dashbord', 0),
          buildRailItem(Icons.school, 'Department_Dashbord', 1),
          buildRailItem(Icons.work, 'Job_Dashbord', 2),
          buildRailItem(Icons.settings, 'Services', 3),
          buildRailItem(Icons.person, 'Profile', 4),
          buildRailItem(Icons.login, 'Login', 5),
          buildRailItem(Icons.logout, 'Logout', 6),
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

// Widget buildNavigationRail() {
//   return Container(
//     width: 80,
//     color: Colors.blue,
//     child: ListView(
//       children: List.generate(desktopPages.length, (index) {
//         final icons = [
//           Icons.chat,
//           Icons.school,
//           Icons.work,
//           Icons.settings,
//           Icons.person,
//           Icons.login,
//           Icons.logout
//         ];

//         final labels = [
//           'Chat',
//           'Collage',
//           'Job',
//           'Services',
//           'Profile',
//           'Login',
//           'Logout'
//         ];

//         return Obx(() => ListTile(
//               leading: Icon(
//                 icons[index],
//                 color: navController.selectedDesktopIndex.value == index
//                     ? Colors.white
//                     : Colors.white70,
//               ),
//               title: Text(
//                 labels[index],
//                 style: TextStyle(
//                   color: navController.selectedDesktopIndex.value == index
//                       ? Colors.white
//                       : Colors.white70,
//                   fontSize: 12,
//                 ),
//                 textAlign: TextAlign.center,
//               ),
//               selected: navController.selectedDesktopIndex.value == index,
//               selectedTileColor: Colors.black26,
//               onTap: () {
//                 navController.selectedDesktopIndex.value = index;
//                 navController.currentPage.value = desktopPages[index];
//               },
//             ));
//       }),
//     ),
//   );
// }
