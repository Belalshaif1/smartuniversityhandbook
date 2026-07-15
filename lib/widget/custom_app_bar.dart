// // custom_app_bar.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/controll/nav_controller.dart';
// import 'package:get/get.dart';
// import 'search_page.dart';

// class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
//   final GlobalKey<ScaffoldState>? scaffoldKey;

//   const CustomAppBar({super.key, this.scaffoldKey});

//   @override
//   Widget build(BuildContext context) {
//     final NavController navController = Get.find();

//     return Obx(() => AppBar(
//           // backgroundColor: Color(0xFF2A2F4F),
//           title: Text(
//             navController.currentTitle,
//             style: TextStyle(color: Colors.white),
//           ),
//           leading: IconButton(
//             icon: Icon(Icons.menu, color: Colors.white),
//             onPressed: () {
//               scaffoldKey?.currentState?.openDrawer();
//             },
//           ),
//           actions: [
//             IconButton(
//               icon: Icon(Icons.search, color: Colors.white),
//               onPressed: () {
//                 Get.to(() => SearchPage());
//               },
//             ),
//           ],
//         ));
//   }

//   @override
//   Size get preferredSize => Size.fromHeight(kToolbarHeight);
// }
// custom_app_bar.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/controll/nav_controller.dart';
// import 'package:get/get.dart';

// // نحدد نوع الدالة التي سيستقبلها الـ AppBar
// typedef SearchCallback = void Function(String query);

// class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
//   // final String title;
//   final SearchCallback onSearch; // دالة للتعامل مع البحث
//   final GlobalKey<ScaffoldState>? scaffoldKey;

//   CustomAppBar({
//     Key? key,
//     // required this.title,
//     required this.onSearch,
//     this.scaffoldKey,
//   }) : super(key: key);

//   @override
//   _CustomAppBarState createState() => _CustomAppBarState();

//   @override
//   Size get preferredSize => Size.fromHeight(kToolbarHeight);
// }

// class _CustomAppBarState extends State<CustomAppBar> {
//   bool _isSearching = false;
//   final TextEditingController _searchController = TextEditingController();

//   // الويدجت الخاص بالعنوان الافتراضي
//   Widget _buildTitle() {
//     final NavController navController = Get.find();
//     return Text(
//             navController.currentTitle,
//             style: TextStyle(color: Colors.white),
//           );
//   }

//   // الويدجت الخاص بحقل البحث
//   Widget _buildSearchField() {
//     return TextField(
//       controller: _searchController,
//       autofocus: true,
//       decoration: InputDecoration(
//         hintText: 'Search...',
//         border: InputBorder.none,
//         hintStyle: TextStyle(color: Colors.white70),
//       ),
//       style: TextStyle(color: Colors.white, fontSize: 16.0),
//       // عند كل تغيير في النص، نستدعي دالة البحث
//       onChanged: widget.onSearch,
//     );
//   }

//   // قائمة الأيقونات في الحالة العادية
//   List<Widget> _buildActions() {
//     return [
//       IconButton(
//         icon: Icon(Icons.search),
//         onPressed: () {
//           setState(() {
//             _isSearching = true;
//           });
//         },
//       ),
//     ];
//   }

//   // أيقونة الإغلاق في حالة البحث
//   Widget _buildLeading() {
//     return IconButton(
//       icon: Icon(Icons.arrow_back),
//       onPressed: () {
//         setState(() {
//           _isSearching = false;
//           _searchController.clear();
//           widget.onSearch(''); // إرسال نص فارغ لإعادة عرض كل العناصر
//         });
//       },
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AppBar(
//       // تغيير الـ leading والـ title بناءً على حالة البحث
//       leading: _isSearching ? _buildLeading() : null,
//       title: _isSearching ? _buildSearchField() : _buildTitle(),
//       actions: _isSearching ? null : _buildActions(),
//     );
//   }
// }

// widget/custom_app_bar.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controll/nav_controller.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  // final String title;
  // لقد أزلنا onSearch من هنا لأنه سيأتي من Controller
  
  CustomAppBar({
    Key? key,
    // required this.title,
  }) : super(key: key);

  @override
  _CustomAppBarState createState() => _CustomAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends State<CustomAppBar> {
  final NavController navController = Get.find();
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();

  Widget _buildTitle() {
    return Text(
      navController.currentTitle.tr,);
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      autofocus: true,
      decoration: InputDecoration(
        hintText: 'Search...',
        border: InputBorder.none,
        hintStyle: TextStyle(color: Colors.white70),
      ),
      style: TextStyle(color: Colors.white, fontSize: 16.0),
      // **الجزء المهم:** استدعاء الدالة مباشرة من الـ Controller
      onChanged: (query) {
        navController.currentSearchFunction.value(query);
      },
    );
  }

  List<Widget> _buildActions() {
    return [
      IconButton(
        icon: Icon(Icons.search),
        onPressed: () {
          setState(() {
            _isSearching = true;
          });
        },
      ),
    ];
  }

  Widget _buildLeading() {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        setState(() {
          _isSearching = false;
          // إخبار الصفحة الحالية بأن البحث انتهى (إرسال نص فارغ)
          navController.currentSearchFunction.value('');
          _searchController.clear();
        });
      },
    );
  }
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // **الحل:** لا نحتاج لـ Obx هنا لأن استدعاء الدالة من controller
    // سيؤثر على حالة الصفحة (StatefulWidget) التي تحتوي على البيانات.
    // الـ AppBar نفسه لا يحتاج لمراقبة الدالة، بل فقط استدعائها.
    return AppBar(
      
      leading: _isSearching ? _buildLeading() : null,
      title: _isSearching ? _buildSearchField() : _buildTitle(),
      actions: _isSearching ? null : _buildActions(),
    );
  }
}