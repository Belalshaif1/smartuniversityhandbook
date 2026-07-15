import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/controll/otppage.dart';
import 'package:flutter_application_1/screen/chat_screen.dart';
import 'package:flutter_application_1/screen/sin_in.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class SinUp extends StatefulWidget {
  static const String sinUpScreenRout = 'SinUp';
  final String? role;
  final String? facultyId;
  final String? departmentId;

  const SinUp({
    super.key,
    this.role,
    this.facultyId,
    this.departmentId,
  });

  @override
  State<SinUp> createState() => _SinUpState();
}

class _SinUpState extends State<SinUp> {
  final _formKey = GlobalKey<FormState>();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late String userName;
  late String email;
  late String password;
  late String confirmPassword;
  bool isVisible = false;
  bool _isLoading = false;

  /// تسجيل بالبريد وكلمة المرور
  // Future<void> _registerUser() async {
  //   if (!_formKey.currentState!.validate()) return;

  //   setState(() => _isLoading = true);
  //   Get.defaultDialog(
  //       title: 'يرجى الانتظار',
  //       content: const CircularProgressIndicator(),
  //       actions: [
  //         TextButton(
  //           child: Center(child: const Text("اغلاق")),
  //           onPressed: () => Get.back(),
  //         ),
  //       ],
  //       barrierDismissible: false);

  //   try {
  //     // تأكد من إزالة المسافات
  //     final String cleanEmail = email.trim();
  //     final String cleanUsername = userName.trim();

  //     // تحقق من اسم المستخدم
  //     final usernameQuery = await _firestore
  //         .collection('users')
  //         .where('username', isEqualTo: cleanUsername)
  //         .get();
  //     if (usernameQuery.docs.isNotEmpty) {
  //       Get.back();
  //       Get.dialog(AlertDialog(
  //         content: const Text("اسم المستخدم مستخدم بالفعل"),
  //         actions: [
  //           TextButton(
  //             child: Center(child: const Text("اغلاق")),
  //             onPressed: () => Get.back(),
  //           ),
  //         ],
  //       ));
  //       return;
  //     }

  //     // تحقق من البريد
  //     final emailQuery = await _firestore
  //         .collection('users')
  //         .where('email', isEqualTo: cleanEmail)
  //         .get();
  //     if (emailQuery.docs.isNotEmpty) {
  //       Get.back();
  //       Get.dialog(AlertDialog(
  //         title: Icon(Icons.error),
  //         content: Container(
  //             // margin: EdgeInsets.symmetric(vertecal:10),
  //             child: const Text("البريد الإلكتروني مستخدم بالفعل")),
  //         actions: [
  //           TextButton(
  //             child: Center(child: const Text("اغلاق")),
  //             onPressed: () => Get.back(),
  //           ),
  //         ],
  //       ));
  //       return;
  //     }

  //     // إنشاء الحساب
  //     UserCredential userCredential =
  //         await _auth.createUserWithEmailAndPassword(
  //       email: cleanEmail,
  //       password: password.trim(),
  //     );

// التأكد من إرسال رابط التحقق
  //     final user = FirebaseAuth.instance.currentUser;
  //     if (user != null && !user.emailVerified) async {
  //       await user.sendEmailVerification();
  //       Get.defaultDialog(
  //         title: 'يرجى التحقق من البريد',
  //         content: const Text("يرجى التحقق من البريد الإلكتروني"),
  //       );
  //       Get.defaultDialog(
  //         title: "📩 تم إرسال رابط التحقق إلى: ${user.email}",
  //         actions: [
  //           TextButton(child: const Text("اغلاق"), onPressed: () => Get.back())
  //         ],
  //       );
  //       print("📩 تم إرسال رابط التحقق إلى: ${user.email}");
  //     } else {
  //       Get.defaultDialog(
  //         title: "⚠️ المستخدم غير موجود أو البريد مفعل بالفعل",
  //         actions: [
  //           TextButton(child: const Text("اغلاق"), onPressed: () => Get.back())
  //         ],
  //       );
  //       print("⚠️ المستخدم غير موجود أو البريد مفعل بالفعل");
  //     }
  //     if (user!.emailVerified == true) async {
  //       await _firestore.collection('users').doc(userCredential.user!.uid).set({
  //         'username': cleanUsername,
  //         'role': 'user',
  //         'email': cleanEmail,
  //         'createdAt': FieldValue.serverTimestamp(),
  //         // 'uid': userCredential.user!.uid,
  //       });
  //       Get.to(() => ChatScreen());
  //     }
  //     // حفظ بيانات المستخدم
  //     // await _firestore.collection('users').doc(userCredential.user!.uid).set({
  //     //   'username': cleanUsername,
  //     //   'role': 'user',
  //     //   'email': cleanEmail,
  //     //   'createdAt': FieldValue.serverTimestamp(),
  //     //   // 'uid': userCredential.user!.uid,
  //     // });

  //     Get.back();
  //     Get.defaultDialog(
  //         title: 'تم التسجيل بنجاح',
  //         content: Icon(Icons.done),
  //         actions: [
  //           TextButton(
  //             child: Center(child: const Text("اغلاق")),
  //             onPressed: () => Get.back(),
  //           ),
  //         ]);
  //   } on FirebaseAuthException catch (e) {
  //     Get.back();
  //     String errorMessage = 'حدث خطأ أثناء التسجيل';
  //     if (e.code == 'weak-password') {
  //       errorMessage = 'كلمة المرور ضعيفة جداً (6 أحرف على الأقل)';
  //     } else if (e.code == 'email-already-in-use') {
  //       errorMessage = 'هذا البريد الإلكتروني مسجل بالفعل';
  //     } else if (e.code == 'invalid-email') {
  //       errorMessage = 'صيغة البريد الإلكتروني غير صحيحة';
  //     }

  //     Get.defaultDialog(
  //         title: '! حدث خطاء',
  //         content: Text(errorMessage),
  //         actions: [
  //           TextButton(
  //             child: Center(child: const Text("اغلاق")),
  //             onPressed: () => Get.back(),
  //           ),
  //         ]);
  //   } catch (e) {
  //     Get.back();
  //     Get.defaultDialog(
  //         title: 'حدث خطاء',
  //         content: Text('حدث خطاء غير متوقع: $e'),
  //         actions: [
  //           TextButton(
  //             child: Center(child: const Text("اغلاق")),
  //             onPressed: () => Get.back(),
  //           )
  //         ]);
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }
//   import 'package:cloud_functions/cloud_functions.dart';
// import 'otp_page.dart'; // صفحة التحقق من الكود OTP

  // Future<void> _registerUser() async {
  //   if (!_formKey.currentState!.validate()) return;

  //   setState(() => _isLoading = true);
  //   Get.defaultDialog(
  //     title: 'يرجى الانتظار',
  //     content: const CircularProgressIndicator(),
  //     barrierDismissible: false,
  //   );

  //   try {
  //     final String cleanEmail = email.trim();
  //     final String cleanUsername = userName.trim();

  //     // التحقق من اسم المستخدم
  //     final usernameQuery = await _firestore
  //         .collection('users')
  //         .where('username', isEqualTo: cleanUsername)
  //         .get();
  //     if (usernameQuery.docs.isNotEmpty) {
  //       Get.back();
  //       Get.defaultDialog(
  //           title: "⚠️", content: const Text("اسم المستخدم مستخدم بالفعل"));
  //       return;
  //     }

  //     // التحقق من البريد
  //     final emailQuery = await _firestore
  //         .collection('users')
  //         .where('email', isEqualTo: cleanEmail)
  //         .get();
  //     if (emailQuery.docs.isNotEmpty) {
  //       Get.back();
  //       Get.defaultDialog(
  //           title: "⚠️",
  //           content: const Text("البريد الإلكتروني مستخدم بالفعل"));
  //       return;
  //     }

  //     // إرسال OTP عبر Cloud Function
  //     final callable =
  //         FirebaseFunctions.instance.httpsCallable('sendOtpToEmail');
  //     await callable.call({'email': cleanEmail});

  //     Get.back(); // إغلاق التحميل

  //     // الانتقال لصفحة التحقق
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => OTPPage(
  //           email: cleanEmail,
  //           password: password.trim(),
  //           username: cleanUsername,
  //           role: widget.role ?? 'user',
  //           facultyId: widget.facultyId,
  //           departmentId: widget.departmentId,
  //         ),
  //       ),
  //     );
  //   } catch (e) {
  //     Get.back();
  //     Get.defaultDialog(title: 'حدث خطأ', content: Text(e.toString()));
  //   } finally {
  //     setState(() => _isLoading = false);
  //   }
  // }

  Future<void> _registerUser() async {
    // التأكد من صحة مدخلات النموذج
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // إظهار مؤشر التحميل
    setState(() => _isLoading = true);
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      // 1. تنظيف المدخلات
      final String cleanEmail = email.trim();
      final String cleanUsername = userName.trim();

      // 2. التحقق من عدم استخدام البريد أو اسم المستخدم مسبقًا
      // (الكود الخاص بك للتحقق جيد، وسنفترض أنه موجود هنا لتجنب التكرار)
      // ...

      // 3. إنشاء المستخدم في Firebase Authentication
      //    هذا سيقوم بإنشاء المستخدم ولكنه لن يكون مفعلاً بعد
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password.trim(),
      );
      User? newUser = userCredential.user;

      if (newUser != null) {
        // 4. إرسال رابط التحقق إلى بريد المستخدم
        await newUser.sendEmailVerification();

        // 5. حفظ بيانات المستخدم في Firestore فورًا
        //    سنضيف هنا البيانات التي تأتي من الـ widget (الدور، ID الكلية، إلخ)
        await _firestore.collection('users').doc(newUser.uid).set({
          'username': cleanUsername,
          'email': cleanEmail,
          // يمكنك إضافة حقل لكلمة المرور هنا إذا أردت استخدامه لأغراض إدارية لاحقاً، لكن كن حذراً.
          // 'password': password.trim(),
          'role':
              widget.role ?? 'user', // استخدام الدور الممرر أو 'user' كافتراضي
          if (widget.facultyId != null) 'facultyId': widget.facultyId,
          if (widget.departmentId != null) 'departmentId': widget.departmentId,
          'createdAt': FieldValue.serverTimestamp(),
          // emailVerified سيتم تحديثه تلقائياً بواسطة Firebase Auth بعد التحقق
        });

        // 6. إغلاق مؤشر التحميل وعرض رسالة نجاح للمستخدم
        Get.back();
        Get.defaultDialog(
          title: "✅ تم إرسال رابط التحقق",
          middleText:
              "لقد أرسلنا رابطًا إلى بريدك الإلكتروني ($cleanEmail). يرجى الضغط عليه لتفعيل حسابك قبل تسجيل الدخول.",
          textConfirm: "حسنًا",
          onConfirm: () {
            Get.back(); // إغلاق مربع الحوار
            Get.off(() => const SinIn()); // الانتقال لصفحة تسجيل الدخول
          },
        );
      }
    } on FirebaseAuthException catch (e) {
      Get.back();
      String errorMessage = 'حدث خطأ غير متوقع';
      if (e.code == 'weak-password') {
        errorMessage = 'كلمة المرور ضعيفة جداً (6 أحرف على الأقل).';
      } else if (e.code == 'email-already-in-use') {
        errorMessage = 'هذا البريد الإلكتروني مسجل بالفعل.';
      } else if (e.code == 'invalid-email') {
        errorMessage = 'صيغة البريد الإلكتروني غير صحيحة.';
      }
      Get.defaultDialog(
        title: '! خطاء',
        titleStyle: const TextStyle(
            fontWeight: FontWeight.bold, fontSize: 18, color: Colors.red),
        // backgroundColor: Colors.red,
        content: Text(errorMessage),
        actions: [
          TextButton(
            child: const Text("اغلاق"),
            onPressed: () => Get.back(),
          ),
        ],
      );
    } catch (e) {
      Get.back();
      Get.defaultDialog(
        title: 'خطاء  في التسجيل',
        titleStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.red,
        ),
        // backgroundColor: Colors.red,
        content: Text("فشل التسجيل: $e"),
        actions: [
          TextButton(
            child: const Text("اغلاق"),
            onPressed: () => Get.back(),
          ),
        ],
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  /// تسجيل دخول Google
  Future<void> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) return;

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    await FirebaseAuth.instance.signInWithCredential(credential);
  }

  /// تسجيل دخول GitHub
  Future<void> signInWithGithub() async {
    GithubAuthProvider githubProvider = GithubAuthProvider();
    await FirebaseAuth.instance.signInWithProvider(githubProvider);
  }

  /// تسجيل دخول Facebook
  Future<void> signInWithFacebook() async {
    final LoginResult result = await FacebookAuth.instance.login();
    if (result.status == LoginStatus.success) {
      final OAuthCredential credential =
          FacebookAuthProvider.credential(result.accessToken!.tokenString);
      await FirebaseAuth.instance.signInWithCredential(credential);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign Up'.tr),
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ListTile(
                    title: Text(
                      "Register New Account".tr,
                      style: const TextStyle(
                          fontSize: 50, fontWeight: FontWeight.bold),
                    ),
                  ),

                  /// Email
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.deepPurple.withOpacity(.2)),
                    child: TextFormField(
                      onChanged: (value) => email = value,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "Email is required".tr;
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        icon: const Icon(Icons.email),
                        border: InputBorder.none,
                        hintText: "Email".tr,
                      ),
                    ),
                  ),

                  /// Username
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.deepPurple.withOpacity(.2)),
                    child: TextFormField(
                      onChanged: (value) => userName = value,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "username is required".tr;
                        }
                        return null;
                      },
                      decoration: InputDecoration(
                        icon: const Icon(Icons.person),
                        border: InputBorder.none,
                        hintText: "Username".tr,
                      ),
                    ),
                  ),

                  /// Password
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.deepPurple.withOpacity(.2)),
                    child: TextFormField(
                      onChanged: (value) => password = value,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "password is required".tr;
                        }
                        return null;
                      },
                      obscureText: !isVisible,
                      decoration: InputDecoration(
                          icon: const Icon(Icons.lock),
                          border: InputBorder.none,
                          hintText: "Password".tr,
                          suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  isVisible = !isVisible;
                                });
                              },
                              icon: Icon(isVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off))),
                    ),
                  ),

                  /// Confirm Password
                  Container(
                    margin: const EdgeInsets.all(8),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.deepPurple.withOpacity(.2)),
                    child: TextFormField(
                      onChanged: (value) => confirmPassword = value,
                      validator: (value) {
                        if (value!.isEmpty) {
                          return "password is required".tr;
                        } else if (value != password) {
                          return "Passwords don't match".tr;
                        }
                        return null;
                      },
                      obscureText: !isVisible,
                      decoration: InputDecoration(
                          icon: const Icon(Icons.lock),
                          border: InputBorder.none,
                          hintText: "Confirm Password".tr,
                          suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  isVisible = !isVisible;
                                });
                              },
                              icon: Icon(isVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off))),
                    ),
                  ),

                  const SizedBox(height: 10),

                  /// Sign Up button
                  Container(
                    height: 55,
                    width: MediaQuery.of(context).size.width * .9,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: Colors.blue[800]),
                    child: TextButton(
                        onPressed: _registerUser,
                        child: Text(
                          "Sign Up".tr,
                          style: const TextStyle(color: Colors.white),
                        )),
                  ),

                  const SizedBox(height: 15),

                  /// Social login buttons
                  ElevatedButton.icon(
                    onPressed: signInWithGoogle,
                    icon: const Icon(Icons.login),
                    label: Text("Sign in with Google".tr),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  ElevatedButton.icon(
                    onPressed: signInWithGithub,
                    icon: const Icon(Icons.code),
                    label: Text("Sign in with GitHub".tr),
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  ElevatedButton.icon(
                    onPressed: signInWithFacebook,
                    icon: const Icon(Icons.facebook),
                    label: Text("Sign in with Facebook".tr),
                  ),

                  const SizedBox(height: 15),

                  /// Already have an account
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Already have an account?".tr),
                      TextButton(
                          onPressed: () => Get.to(() => const SinIn()),
                          child: Text("Login".tr))
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/controll/otppage.dart';
// import 'package:flutter_application_1/screen/sin_in.dart';
// import 'package:get/get.dart';
// import 'package:cloud_functions/cloud_functions.dart';
// import 'package:cloud_firestore/cloud_firestore.dart'; // صفحة OTP بعد الدمج

// class SinUp extends StatefulWidget {
//   static const String sinUpScreenRout = 'SinUp';
//   final String? role;
//   final String? facultyId;
//   final String? departmentId;

//   const SinUp({
//     super.key,
//     this.role,
//     this.facultyId,
//     this.departmentId,
//   });

//   @override
//   State<SinUp> createState() => _SinUpState();
// }

// class _SinUpState extends State<SinUp> {
//   final _formKey = GlobalKey<FormState>();

//   late String userName;
//   late String email;
//   late String password;
//   late String confirmPassword;
//   bool isVisible = false;
//   bool _isLoading = false;

//   Future<void> _sendOtp() async {
//     if (!_formKey.currentState!.validate()) return;

//     setState(() => _isLoading = true);

//     try {
//       // تحقق إذا البريد غير مستخدم في Firestore
//       final emailQuery = await FirebaseFirestore.instance
//           .collection('users')
//           .where('email', isEqualTo: email.trim())
//           .get();
//       if (emailQuery.docs.isNotEmpty) {
//         Get.defaultDialog(
//           title: 'خطاء',
//           backgroundColor: Colors.red,
//           content: const Text("البريد الإلكتروني مستخدم بالفعل"),
//           actions: [
//             TextButton(
//               child: Center(child: const Text("اغلاق")),
//               onPressed: () => Get.back(),
//             ),
//           ],
//         );
//         setState(() => _isLoading = false);
//         return;
//       }

//       // طلب إرسال OTP عبر Cloud Function
//       final callable =
//           FirebaseFunctions.instance.httpsCallable('requestEmailOtp');
//       await callable.call({'email': email.trim()});

//       // الانتقال لصفحة OTP مع تمرير بيانات التسجيل
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => OTPPage(
//             email: email.trim(),
//             password: password.trim(),
//             username: userName.trim(),
//             role: widget.role ?? 'user',
//             facultyId: widget.facultyId,
//             departmentId: widget.departmentId,
//           ),
//         ),
//       );
//     } catch (e) {
//       Get.defaultDialog(
//         title: 'خطاء',
//         backgroundColor: Colors.red,
//         content: Text('حدث خطاء غير متوقع: $e'),
//         actions: [
//           TextButton(
//             child: Center(child: const Text("اغلاق")),
//             onPressed: () => Get.back(),
//           )
//         ],
//       );
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Widget _inputField({
//     required IconData icon,
//     required String hint,
//     bool obscure = false,
//     Widget? suffix,
//     required Function(String) onChanged,
//     required String? Function(String?) validator,
//   }) {
//     return Container(
//       margin: const EdgeInsets.all(8),
//       padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(8),
//         color: Colors.deepPurple.withOpacity(.2),
//       ),
//       child: TextFormField(
//         obscureText: obscure,
//         onChanged: onChanged,
//         validator: validator,
//         decoration: InputDecoration(
//           icon: Icon(icon),
//           border: InputBorder.none,
//           hintText: hint,
//           suffixIcon: suffix,
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Sign Up'.tr),
//         leading: IconButton(
//           onPressed: () {
//             Get.back();
//           },
//           icon: const Icon(Icons.arrow_back),
//         ),
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           child: Form(
//             key: _formKey,
//             child: Padding(
//               padding: const EdgeInsets.all(8.0),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   ListTile(
//                     title: Text(
//                       "Register New Account".tr,
//                       style: const TextStyle(
//                           fontSize: 50, fontWeight: FontWeight.bold),
//                     ),
//                   ),

//                   /// Email
//                   Container(
//                     margin: const EdgeInsets.all(8),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.deepPurple.withOpacity(.2)),
//                     child: TextFormField(
//                       onChanged: (value) => email = value,
//                       validator: (value) {
//                         if (value!.isEmpty) {
//                           return "Email is required".tr;
//                         }
//                         return null;
//                       },
//                       decoration: InputDecoration(
//                         icon: const Icon(Icons.email),
//                         border: InputBorder.none,
//                         hintText: "Email".tr,
//                       ),
//                     ),
//                   ),

//                   /// Username
//                   Container(
//                     margin: const EdgeInsets.all(8),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.deepPurple.withOpacity(.2)),
//                     child: TextFormField(
//                       onChanged: (value) => userName = value,
//                       validator: (value) {
//                         if (value!.isEmpty) {
//                           return "username is required".tr;
//                         }
//                         return null;
//                       },
//                       decoration: InputDecoration(
//                         icon: const Icon(Icons.person),
//                         border: InputBorder.none,
//                         hintText: "Username".tr,
//                       ),
//                     ),
//                   ),

//                   /// Password
//                   Container(
//                     margin: const EdgeInsets.all(8),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.deepPurple.withOpacity(.2)),
//                     child: TextFormField(
//                       onChanged: (value) => password = value,
//                       validator: (value) {
//                         if (value!.isEmpty) {
//                           return "password is required".tr;
//                         }
//                         return null;
//                       },
//                       obscureText: !isVisible,
//                       decoration: InputDecoration(
//                           icon: const Icon(Icons.lock),
//                           border: InputBorder.none,
//                           hintText: "Password".tr,
//                           suffixIcon: IconButton(
//                               onPressed: () {
//                                 setState(() {
//                                   isVisible = !isVisible;
//                                 });
//                               },
//                               icon: Icon(isVisible
//                                   ? Icons.visibility
//                                   : Icons.visibility_off))),
//                     ),
//                   ),

//                   /// Confirm Password
//                   Container(
//                     margin: const EdgeInsets.all(8),
//                     padding:
//                         const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.deepPurple.withOpacity(.2)),
//                     child: TextFormField(
//                       onChanged: (value) => confirmPassword = value,
//                       validator: (value) {
//                         if (value!.isEmpty) {
//                           return "password is required".tr;
//                         } else if (value != password) {
//                           return "Passwords don't match".tr;
//                         }
//                         return null;
//                       },
//                       obscureText: !isVisible,
//                       decoration: InputDecoration(
//                           icon: const Icon(Icons.lock),
//                           border: InputBorder.none,
//                           hintText: "Confirm Password".tr,
//                           suffixIcon: IconButton(
//                               onPressed: () {
//                                 setState(() {
//                                   isVisible = !isVisible;
//                                 });
//                               },
//                               icon: Icon(isVisible
//                                   ? Icons.visibility
//                                   : Icons.visibility_off))),
//                     ),
//                   ),

//                   const SizedBox(height: 10),

//                   /// Sign Up button
//                   Container(
//                     height: 55,
//                     width: MediaQuery.of(context).size.width * .9,
//                     decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(8),
//                         color: Colors.blue[800]),
//                     child: TextButton(
//                         onPressed: _sendOtp,
//                         child: Text(
//                           "Sign Up".tr,
//                           style: const TextStyle(color: Colors.white),
//                         )),
//                   ),

//                   const SizedBox(height: 15),

//                   /// Social login buttons
//                   ElevatedButton.icon(
//                     onPressed: () => {},
//                     // signInWithGoogle,
//                     icon: const Icon(Icons.login),
//                     label: Text("Sign in with Google".tr),
//                   ),
//                   SizedBox(
//                     height: 10,
//                   ),
//                   ElevatedButton.icon(
//                     onPressed: () => {},
//                     // signInWithGithub,
//                     icon: const Icon(Icons.code),
//                     label: Text("Sign in with GitHub".tr),
//                   ),
//                   SizedBox(
//                     height: 10,
//                   ),
//                   ElevatedButton.icon(
//                     onPressed: () => {},
//                     // signInWithFacebook,
//                     icon: const Icon(Icons.facebook),
//                     label: Text("Sign in with Facebook".tr),
//                   ),

//                   const SizedBox(height: 15),

//                   /// Already have an account
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text("Already have an account?".tr),
//                       TextButton(
//                           onPressed: () => Get.to(() => const SinIn()),
//                           child: Text("Login".tr))
//                     ],
//                   )
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
