// import 'package:flutter/material.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter_application_1/screen/chat_screen.dart';
// import 'package:get/get.dart';

// class OTPPage extends StatefulWidget {
//   final String email;
//   final String password;
//   final String username;
//   final String role;
//   final String? facultyId;
//   final String? departmentId;

//   const OTPPage({
//     super.key,
//     required this.email,
//     required this.password,
//     required this.username,
//     required this.role,
//     this.facultyId,
//     this.departmentId,
//   });

//   @override
//   State<OTPPage> createState() => _OTPPageState();
// }

// class _OTPPageState extends State<OTPPage> {
//   final _otpController = TextEditingController();
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   bool _loading = false;

//   Future<void> _verifyOtp() async {
//     setState(() => _loading = true);

//     try {
//       // قراءة الكود من Firestore
//       final doc =
//           await _firestore.collection('emailOtps').doc(widget.email).get();
//       if (!doc.exists) {
//         Get.defaultDialog(title: "خطاء", content: Text("لم يتم ارسال رمز التحقق"));
//         setState(() => _loading = false);
//         return;
//       }

//       final savedOtp = doc['otp'];
//       if (_otpController.text.trim() != savedOtp) {
//         Get.defaultDialog(title: "خطاء", content: Text("رمز التحقق غير صحيح"));
//         setState(() => _loading = false);
//         return;
//       }

//       // إذا الكود صحيح → إنشاء الحساب
//       final userCredential =
//           await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: widget.email,
//         password: widget.password,
//       );

//       await _firestore.collection('users').doc(userCredential.user!.uid).set({
//         'username': widget.username,
//         'email': widget.email,
//         'role': widget.role,
//         'facultyId': widget.facultyId,
//         'departmentId': widget.departmentId,
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       // حذف الكود بعد الاستخدام
//       await _firestore.collection('emailOtps').doc(widget.email).delete();

//       Get.defaultDialog(title: "تم", content: Text("تم تسجيل الدخول بنجاح"));
//       Get.to(() => ChatScreen()); // الانتقال للشات
//     } catch (e) {
//       Get.defaultDialog(title: "خطاء", content: Text(e.toString()));
//     }

//     setState(() => _loading = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("التحقق من البريد")),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           children: [
//             Text("أدخل رمز التحقق المرسل إلى ${widget.email}"),
//             TextField(
//               controller: _otpController,
//               decoration: InputDecoration(labelText: "رمز التحقق"),
//               keyboardType: TextInputType.number,
//             ),
//             SizedBox(height: 20),
//             _loading
//                 ? CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: _verifyOtp,
//                     child: Text("تحقق"),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }
