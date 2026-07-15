import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/createUniversityAdmin.dart';
import 'package:flutter_application_1/dashbord/departmenthead.dart';
import 'package:flutter_application_1/dashbord/faculatydean.dart';
import 'package:flutter_application_1/dashbord/manageunvirsity.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_application_1/screen/chat_screen.dart';
import 'package:get/get.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Rxn<User> firebaseUser = Rxn<User>();
  RxMap<String, dynamic> userData = <String, dynamic>{}.obs;
  RxString userRole = 'guest'.obs;
  RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever(firebaseUser, _handleAuthChanged);
  }

  void _handleAuthChanged(User? user) async {
    if (user != null) {
      await _fetchUserData(user.uid);
    } else {
      userData.value = {};
      userRole.value = 'guest';
    }
  }

  Future<void> _fetchUserData(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists) {
        userData.value = doc.data()!;
        userRole.value = doc['role'] ?? 'user';
        print('Role: ${userRole.value}');
      }
    } catch (e) {
      Get.defaultDialog(
        title: 'خطاء',
        content: Text(e.toString()),
        barrierDismissible: false,
      );
      Future.delayed(const Duration(seconds: 2), () => Get.back());
    }
  }

  Future<void> login(String usernameOrEmail, String password) async {
    isLoading.value = true;
    try {
      if (usernameOrEmail.isEmpty || password.isEmpty) {
        Get.defaultDialog(
          title: 'خطاء',
          content: const Text('يرجى تعبئة جميع الحقول'),
          barrierDismissible: false,
        );
        Future.delayed(const Duration(seconds: 2), () => Get.back());
        return;
      }

      String email;
      if (usernameOrEmail.contains('@')) {
        email = usernameOrEmail.trim();
      } else {
        email = await _findEmailByUsername(usernameOrEmail.trim());
      }

      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password.trim(),
      );

      await _fetchUserData(_auth.currentUser!.uid);

      switch (userRole.value) {
        case 'admin':
          Get.to(() => const UniversityTablePage());
          break;
        case 'universityAdmin':
          // Get.offAll(
          //     () => CollegeTablePage(universityId: userData['universityId']));
          final universityId = userData['universityId'];
          if (universityId != null &&
              universityId is String &&
              universityId.isNotEmpty) {
            Get.to(() => ManageUnvirsity(universityId: universityId));
          } else {
            Get.defaultDialog(
              title: 'خطاء',
              content: const Text('الكلية غير موجودة'),
              barrierDismissible: false,
            );
            Future.delayed(const Duration(seconds: 2), () => Get.back());
          }
          break;

        case 'facultyDean':
          Get.to(() => FacultyDeanPage(collegeId: userData['collegeId']));
          break;

        case 'departmentHead':
          Get.to(
              () => DepartmentheadPage(departmentId: userData['departmentId']));
          break;
        case 'user':
          Get.to(() => ChatScreen());
          break;
        default:
          Get.offAll(() => const MyApp());
      }

      Get.defaultDialog(
        title: 'تم',
        content: const Text('  ✅ تم تسجيل الدخول بنجاح'),
        barrierDismissible: false,
      );
      Future.delayed(const Duration(seconds: 2), () => Get.back());
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      Get.defaultDialog(
        title: "خطاء",
        content: Text(e.toString()),
        barrierDismissible: false,
      );
      Future.delayed(const Duration(seconds: 2), () => Get.back());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> registerUser({
    required String username,
    required String email,
    required String password,
    required String role,
    String? universityId,
    String? collegeId,
    String? departmentId,
  }) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      String uid = userCredential.user!.uid;

      Map<String, dynamic> userMap = {
        'username': username.trim(),
        'email': email.trim(),
        'role': role,
      };

      if (role == 'universityAdmin' && universityId != null) {
        userMap['universityId'] = universityId;
      } else if (role == 'facultyDean' && collegeId != null) {
        userMap['collegeId'] = collegeId;
      } else if (role == 'departmentHead' && departmentId != null) {
        userMap['departmentId'] = departmentId;
      }

      await _firestore.collection('users').doc(uid).set(userMap);

      userData.value = userMap;
      userRole.value = role;

      Get.defaultDialog(
        title: ' ✅ تم التسجيل بنجاح',
      );
    } on FirebaseAuthException catch (e) {
      _handleAuthError(e);
    } catch (e) {
      Get.defaultDialog(
        title: 'خطاء في التسجيل',
        content: Text(e.toString()),
      );
    }
  }

  Future<String> _findEmailByUsername(String username) async {
    final query = await _firestore
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw Exception('اسم المستخدم غير موجود');
    }

    return query.docs.first['email'];
  }

  Future<bool> _checkUniversityHasColleges(String universityId) async {
    final query = await _firestore
        .collection('colleges')
        .where('universityId', isEqualTo: universityId)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<bool> _checkFacultyHasDepartments(String collegeId) async {
    final query = await _firestore
        .collection('departments')
        .where('collegeId', isEqualTo: collegeId)
        .get();
    return query.docs.isNotEmpty;
  }

  Future<bool> _checkDepartmentHasResearchAndGraduates(
      String departmentId) async {
    final research = await _firestore
        .collection('research')
        .where('departmentId', isEqualTo: departmentId)
        .get();
    final graduates = await _firestore
        .collection('graduates')
        .where('departmentId', isEqualTo: departmentId)
        .get();
    return research.docs.isNotEmpty || graduates.docs.isNotEmpty;
  }

  Future<void> logout() async {
    await _auth.signOut();
    userData.value = {};
    userRole.value = 'guest';
    Get.offAllNamed('/');
    Get.snackbar("تم", "تم تسجيل الخروج");
  }

  void _handleAuthError(FirebaseAuthException e) {
    String message = "خطأ أثناء تسجيل الدخول";
    switch (e.code) {
      case 'user-not-found':
        message = "المستخدم غير موجود";
        break;
      case 'wrong-password':
        message = "كلمة المرور غير صحيحة";
        break;
      case 'invalid-email':
        message = "البريد الإلكتروني غير صالح";
        break;
      case 'email-already-in-use':
        message = "البريد مستخدم مسبقًا";
        break;
      case 'weak-password':
        message = "كلمة المرور ضعيفة";
        break;
      case 'too-many-requests':
        message = "تم حظر الحساب مؤقتًا، حاول لاحقًا";
        break;
    }
    Get.defaultDialog(title: 'خطاء', content: Text(message));
  }

  // Getters
  bool get isGuest => userRole.value == 'guest';
  bool get isRegularUser => userRole.value == 'user';
  bool get isUniversityAdmin => userRole.value == 'universityAdmin';
  bool get isFacultyDean => userRole.value == 'facultyDean';
  bool get isDepartmentHead => userRole.value == 'departmentHead';
}
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter_application_1/controll/user_model.dart';
// import 'package:flutter_application_1/dashbord/createUniversityAdmin.dart';
// import 'package:flutter_application_1/dashbord/departmenthead.dart';
// import 'package:flutter_application_1/dashbord/faculatydean.dart';
// import 'package:flutter_application_1/dashbord/manageunvirsity.dart';
// import 'package:flutter_application_1/screen/chat_screen.dart';
// import 'package:flutter_application_1/screen/sin_in.dart';
// import 'package:get/get.dart';
// // **مهم**: استخدم موديل للمستخدم لتنظيم الكود

// class AuthController extends GetxController {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;

//   final Rxn<User> firebaseUser = Rxn<User>();
//   final Rxn<UserModel> firestoreUser =
//       Rxn<UserModel>(); // **تحسين**: استخدم موديل للمستخدم

//   final RxBool isLoading = false.obs;

//   @override
//   void onInit() {
//     super.onInit();
//     firebaseUser.bindStream(_auth.authStateChanges());
//     // "ever" سيراقب أي تغيير في حالة تسجيل الدخول
//     ever(firebaseUser, _handleAuthChanged);
//   }

//   /// هذه الدالة تستجيب تلقائياً لتسجيل الدخول أو الخروج
//   void _handleAuthChanged(User? user) async {
//     if (user != null) {
//       // إذا كان المستخدم قد تحقق من بريده
//       if (user.emailVerified) {
//         await fetchUserData(user.uid);
//       }
//     } else {
//       // المستخدم سجل الخروج
//       firestoreUser.value = null;
//       Get.offAll(() => const SinIn()); // توجيه إلى شاشة تسجيل الدخول
//     }
//   }

//   /// جلب بيانات المستخدم وتوجيهه إلى الشاشة الصحيحة
//   Future<void> fetchUserData(String uid) async {
//     try {
//       final doc = await _firestore.collection('users').doc(uid).get();
//       if (doc.exists) {
//         firestoreUser.value = UserModel.fromSnap(doc);
//         navigateToDashboard(); // دالة جديدة لتوجيه المستخدم
//       } else {
//         // حالة نادرة: المستخدم موجود في Auth ولكن ليس في Firestore
//         Get.offAll(() => const SinIn());
//       }
//     } catch (e) {
//       Get.snackbar("خطأ في جلب البيانات", e.toString());
//     }
//   }

//   /// دالة منفصلة للتوجيه بناءً على دور المستخدم
//   void navigateToDashboard() {
//     if (firestoreUser.value == null) return;

//     final role = firestoreUser.value!.role;
//     final userData = firestoreUser.value!;

//     switch (role) {
//       case 'admin':
//         Get.offAll(() => const UniversityTablePage());
//         break;
//       case 'universityAdmin':
//         Get.offAll(() => ManageUnvirsity(universityId: userData.universityId!));
//         break;
//       case 'facultyDean':
//         Get.offAll(() => FacultyDeanPage(collegeId: userData.collegeId!));
//         break;
//       case 'departmentHead':
//         Get.offAll(
//             () => DepartmentheadPage(departmentId: userData.departmentId!));
//         break;
//       case 'user':
//         Get.offAll(() => ChatScreen());
//         break;
//       default:
//         Get.offAll(() => const SinIn());
//     }
//   }

//   /// تسجيل الدخول مع التحقق من البريد الإلكتروني
//   Future<void> login(String usernameOrEmail, String password) async {
//     isLoading.value = true;
//     try {
//       if (usernameOrEmail.isEmpty || password.isEmpty) {
//         throw 'يرجى تعبئة جميع الحقول';
//       }

//       String email;
//       if (usernameOrEmail.contains('@')) {
//         email = usernameOrEmail.trim();
//       } else {
//         email = await _findEmailByUsername(usernameOrEmail.trim());
//       }

//       UserCredential userCredential = await _auth.signInWithEmailAndPassword(
//         email: email,
//         password: password.trim(),
//       );

//       User? user = userCredential.user;

//       if (user != null) {
//         await user.reload(); // **مهم**: تحديث حالة التحقق من البريد
//         user = _auth.currentUser;

//         if (user!.emailVerified) {
//           // fetchUserData سيتم استدعاؤها تلقائيًا بواسطة _handleAuthChanged
//           // لا حاجة لاستدعائها هنا مرة أخرى
//         } else {
//           // إذا لم يتم التحقق، أظهر رسالة وافصل المستخدم
//           await _auth.signOut();
//           throw 'الحساب غير مفعّل. يرجى التحقق من بريدك الإلكتروني.';
//         }
//       }
//     } on FirebaseAuthException catch (e) {
//       _handleAuthError(e);
//     } catch (e) {
//       Get.snackbar("خطأ", e.toString(), snackPosition: SnackPosition.BOTTOM);
//     } finally {
//       isLoading.value = false;
//     }
//   }

//   // ... (باقي الدوال مثل _findEmailByUsername, logout, _handleAuthError تبقى كما هي)
//   Future<String> _findEmailByUsername(String username) async {
//     final query = await _firestore
//         .collection('users')
//         .where('username', isEqualTo: username)
//         .limit(1)
//         .get();

//     if (query.docs.isEmpty) {
//       throw Exception('اسم المستخدم غير موجود');
//     }

//     return query.docs.first['email'];
//   }

//   Future<void> logout() async {
//     await _auth.signOut();
//   }

//   void _handleAuthError(FirebaseAuthException e) {
//     String message = "حدث خطأ غير متوقع";
//     switch (e.code) {
//       case 'user-not-found':
//       case 'INVALID_LOGIN_CREDENTIALS': // رمز الخطأ الجديد في SDK الحديث
//         message = "البريد الإلكتروني أو كلمة المرور غير صحيحة";
//         break;
//       case 'wrong-password':
//         message = "البريد الإلكتروني أو كلمة المرور غير صحيحة";
//         break;
//       // ... باقي الأخطاء
//     }
//     Get.snackbar(
//       "خطأ",
//       message,
//       snackPosition: SnackPosition.BOTTOM,
//     );
//   }

//   // Getters - أصبح الآن يعتمد على firestoreUser وهو أكثر أمانًا
//   bool get isGuest => firestoreUser.value == null;
//   bool get isAdmin => firestoreUser.value?.role == 'admin';
//   bool get isUniversityAdmin => firestoreUser.value?.role == 'universityAdmin';
//   bool get isFacultyDean => firestoreUser.value?.role == 'facultyDean';
//   bool get isDepartmentHead => firestoreUser.value?.role == 'departmentHead';
//   bool get isUser => firestoreUser.value?.role == 'user';
//   UserModel? get currentUserData => firestoreUser.value;
// }
