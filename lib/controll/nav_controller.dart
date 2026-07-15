import 'package:flutter/widgets.dart';
import 'package:flutter_application_1/screen/collage.dart';
import 'package:get/get.dart';

class NavController extends GetxController {
  var currentPage = Rx<Widget>(FacultiesPage());

  var selectedPhoneIndex = 0.obs;
  var selectedDesktopIndex = 0.obs;
  // متغير ليحمل دالة البحث الخاصة بالصفحة النشطة حاليًا
  // القيمة الابتدائية هي دالة فارغة لا تفعل شيئًا
  var currentSearchFunction = Rx<void Function(String)>((_) {});

  // العنوان الحالي بناءً على الصفحة المختارة
  var titlesPhone = [
    'Collage',
    'Job',
    'Tostion',
    'Service',
    // 'ar',
    // 'ar',
    // 'ar',
    // 'ar',
  ];
  var titlesDesktop = [
    'Collage',
    'Job',
    'Tostion',
    'Profile',
    'Login',
    'Logout'
  ];
  // دالة لتحديث دالة البحث
  void updateSearchFunction(void Function(String) newSearchFunction) {
    currentSearchFunction.value = newSearchFunction;
  }

  // يمكنك توحيد دالة تغيير الصفحة إذا أردت
  // void changePage(int index, {required bool isPhone}) {
  //   if (isPhone) {
  //     selectedPhoneIndex.value = index;
  //     // currentPage.value = phonePages[index]; // ستحتاج إلى الوصول لقائمة الصفحات
  //   } else {
  //     selectedDesktopIndex.value = index;
  //     // currentPage.value = desktopPages[index];
  //   }
  //
  String get currentTitle {
    if (Get.context != null && MediaQuery.of(Get.context!).size.width > 600) {
      // شاشة عريضة (كمبيوتر)
      return titlesDesktop[selectedDesktopIndex.value];
    } else {
      // شاشة جوال
      return titlesPhone[selectedPhoneIndex.value];
    }
  }
}
