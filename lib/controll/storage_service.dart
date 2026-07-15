// // import 'dart:io';
// // import 'package:firebase_storage/firebase_storage.dart';
// // import 'package:flutter/foundation.dart';

// // class StorageService {
// //   final FirebaseStorage _storage = FirebaseStorage.instance;

// //   /// دالة لرفع ملف إلى Firebase Storage
// //   /// 
// //   /// @param file: الملف المُراد رفعه من جهاز المستخدم.
// //   /// @param path: المسار الذي سيتم حفظ الملف فيه على Storage (مثال: 'images/profile/user_id.jpg').
// //   /// @param onProgress: دالة اختيارية لتتبع تقدم عملية الرفع (تُرجع قيمة من 0.0 إلى 1.0).
// //   /// @return: رابط التحميل العام للملف بعد رفعه، أو null في حالة حدوث خطأ.
// //   Future<String?> uploadFile({
// //     required File file,
// //     required String path,
// //     Function(double progress)? onProgress,
// //   }) async {
// //     try {
// //       final ref = _storage.ref(path);
// //       UploadTask uploadTask = ref.putFile(
// //         file,
// //         // يمكنك إضافة بيانات وصفية هنا إذا أردت
// //         // SettableMetadata(contentType: 'image/jpeg'), 
// //       );

// //       // الاستماع لتغيرات حالة الرفع لتحديث شريط التقدم
// //       uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
// //         if (onProgress != null) {
// //           final double progress = snapshot.bytesTransferred / snapshot.totalBytes;
// //           onProgress(progress);
// //         }
// //       });

// //       // انتظار اكتمال الرفع
// //       final TaskSnapshot snapshot = await uploadTask;

// //       // الحصول على رابط التحميل
// //       final String downloadUrl = await snapshot.ref.getDownloadURL();
// //       return downloadUrl;
// //     } on FirebaseException catch (e) {
// //       // يمكنك التعامل مع الأخطاء بشكل أفضل هنا (مثل أخطاء الصلاحيات)
// //       debugPrint("فشل رفع الملف: ${e.message}");
// //       return null;
// //     }
// //   }


// //   /// دالة لتنزيل ملف من Firebase Storage إلى جهاز المستخدم
// //   /// 
// //   /// @param cloudPath: مسار الملف على Storage (مثال: 'documents/report.pdf').
// //   /// @param localPath: المسار الكامل على جهاز المستخدم الذي سيتم حفظ الملف فيه.
// //   /// @param onProgress: دالة اختيارية لتتبع تقدم عملية التنزيل.
// //   /// @return: الملف الذي تم تنزيله (File)، أو null في حالة حدوث خطأ.
// //   Future<File?> downloadFile({
// //     required String cloudPath,
// //     required String localPath,
// //     Function(double progress)? onProgress,
// //   }) async {
// //     try {
// //       final ref = _storage.ref(cloudPath);
// //       final file = File(localPath);
      
// //       final downloadTask = ref.writeToFile(file);

// //       // الاستماع لتغيرات حالة التنزيل لتحديث شريط التقدم
// //       downloadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
// //          if (onProgress != null) {
// //           final double progress = snapshot.bytesTransferred / snapshot.totalBytes;
// //           onProgress(progress);
// //         }
// //       });

// //       // انتظار اكتمال التنزيل
// //       await downloadTask;

// //       debugPrint("تم تنزيل الملف بنجاح إلى: $localPath");
// //       return file;
// //     } on FirebaseException catch (e) {
// //       debugPrint("فشل تنزيل الملف: ${e.message}");
// //       return null;
// //     }
// //   }

// //   /// دالة لحذف ملف من Firebase Storage
// //   /// 
// //   /// @param path: مسار الملف المُراد حذفه.
// //   Future<void> deleteFile(String path) async {
// //     try {
// //       await _storage.ref(path).delete();
// //       debugPrint("تم حذف الملف بنجاح: $path");
// //     } on FirebaseException catch (e) {
// //       debugPrint("فشل حذف الملف: ${e.message}");
// //     }
// //   }
// // }

// // // ### الخطوة 3: مثال عملي للاستخدام في واجهة المستخدم

// // // الآن، لنستخدم هذه الدوال في صفحة Flutter. هذا مثال لصفحة تسمح للمستخدم باختيار صورة، رفعها، عرضها بعد الرفع، ثم تنزيلها.

// // // ```dart

// // import 'package:flutter/material.dart';
// // import 'package:image_picker/image_picker.dart';
// // import 'package:firebase_auth/firebase_auth.dart';
// // import 'package:path_provider/path_provider.dart';
// // import 'storage_service.dart'; // استيراد الخدمة التي أنشأناها

// // class UploadScreen extends StatefulWidget {
// //   const UploadScreen({super.key});

// //   @override
// //   State<UploadScreen> createState() => _UploadScreenState();
// // }

// // class _UploadScreenState extends State<UploadScreen> {
// //   final StorageService _storageService = StorageService();
// //   final ImagePicker _picker = ImagePicker();
  
// //   File? _pickedFile;
// //   bool _isLoading = false;
// //   double? _uploadProgress;
// //   String? _downloadUrl;

// //   // دالة لاختيار صورة من معرض الصور
// //   Future<void> _pickImage() async {
// //     final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
// //     if (image != null) {
// //       setState(() {
// //         _pickedFile = File(image.path);
// //         _downloadUrl = null; // إعادة تعيين الرابط عند اختيار صورة جديدة
// //       });
// //     }
// //   }

// //   // دالة لاستدعاء خدمة الرفع
// //   Future<void> _uploadImage() async {
// //     if (_pickedFile == null) return;
    
// //     // استخدام UID الخاص بالمستخدم لإنشاء مسار فريد
// //     final userId = FirebaseAuth.instance.currentUser?.uid;
// //     if (userId == null) return;

// //     setState(() {
// //       _isLoading = true;
// //       _uploadProgress = 0.0;
// //     });

// //     final filePath = 'profile_pictures/$userId.jpg';

// //     final downloadUrl = await _storageService.uploadFile(
// //       file: _pickedFile!,
// //       path: filePath,
// //       onProgress: (progress) {
// //         setState(() {
// //           _uploadProgress = progress;
// //         });
// //       },
// //     );
    
// //     setState(() {
// //       _isLoading = false;
// //       if (downloadUrl != null) {
// //         _downloadUrl = downloadUrl;
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('تم رفع الصورة بنجاح!')),
// //         );
// //       } else {
// //          ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('فشل رفع الصورة')),
// //         );
// //       }
// //     });
// //   }

// //   // دالة لاستدعاء خدمة التنزيل
// //   Future<void> _downloadImage() async {
// //       if (_downloadUrl == null) return;

// //       final userId = FirebaseAuth.instance.currentUser?.uid;
// //       if (userId == null) return;

// //       final Directory appDocDir = await getApplicationDocumentsDirectory();
// //       final String localPath = '${appDocDir.path}/downloaded_profile_$userId.jpg';
// //       final String cloudPath = 'profile_pictures/$userId.jpg';
      
// //       setState(() { _isLoading = true; _uploadProgress = 0.0; });

// //       final downloadedFile = await _storageService.downloadFile(
// //         cloudPath: cloudPath,
// //         localPath: localPath,
// //         onProgress: (progress){
// //           setState(() {
// //             _uploadProgress = progress;
// //           });
// //         },
// //       );

// //       setState(() { _isLoading = false; });

// //       if (downloadedFile != null) {
// //          ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text('تم تنزيل الصورة إلى: ${downloadedFile.path}')),
// //         );
// //       } else {
// //          ScaffoldMessenger.of(context).showSnackBar(
// //           const SnackBar(content: Text('فشل تنزيل الصورة')),
// //         );
// //       }
// //   }


// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text('رفع وتنزيل الملفات')),
// //       body: Center(
// //         child: Padding(
// //           padding: const EdgeInsets.all(16.0),
// //           child: Column(
// //             mainAxisAlignment: MainAxisAlignment.center,
// //             children: [
// //               if (_pickedFile != null)
// //                 Image.file(_pickedFile!, height: 150, width: 150, fit: BoxFit.cover),
              
// //               const SizedBox(height: 20),

// //               ElevatedButton.icon(
// //                 onPressed: _pickImage,
// //                 icon: const Icon(Icons.photo_library),
// //                 label: const Text('اختيار صورة'),
// //               ),

// //               const SizedBox(height: 10),

// //               ElevatedButton.icon(
// //                 onPressed: _pickedFile != null ? _uploadImage : null,
// //                 icon: const Icon(Icons.cloud_upload),
// //                 label: const Text('رفع الصورة'),
// //               ),
              
// //               const SizedBox(height: 20),

// //               // عرض شريط التقدم أثناء الرفع أو التنزيل
// //               if (_isLoading)
// //                 Column(
// //                   children: [
// //                     LinearProgressIndicator(value: _uploadProgress),
// //                     const SizedBox(height: 8),
// //                     Text('${(_uploadProgress! * 100).toStringAsFixed(0)}%'),
// //                   ],
// //                 ),
                
// //               const SizedBox(height: 20),

// //               // عرض الصورة بعد رفعها بنجاح
// //               if (_downloadUrl != null)
// //                 Column(
// //                   children: [
// //                      const Text("الصورة بعد الرفع:", style: TextStyle(fontWeight: FontWeight.bold)),
// //                      const SizedBox(height: 10),
// //                      Image.network(_downloadUrl!, height: 150, width: 150, fit: BoxFit.cover,),
// //                      const SizedBox(height: 10),
// //                       ElevatedButton.icon(
// //                         onPressed: _downloadImage,
// //                         icon: const Icon(Icons.cloud_download),
// //                         label: const Text('تنزيل الصورة للجهاز'),
// //                       ),
// //                   ],
// //                 )

// //             ],
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }


// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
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
//   String otpCode = '';
//   bool _isLoading = false;

//   Future<void> _verifyOtp() async {
//     if (otpCode.isEmpty) {
//       Get.defaultDialog(title: "خطاء", content: Text("أدخل رمز التحقق"));
//       return;
//     }

//     setState(() => _isLoading = true);

//     try {
//       final doc = await FirebaseFirestore.instance
//           .collection('emailOtps')
//           .doc(widget.email)
//           .get();

//       if (!doc.exists || doc['code'] != otpCode) {
//         Get.defaultDialog(title: "خطاء", content: Text("رمز التحقق غير صحيح"));
//         setState(() => _isLoading = false);
//         return;
//       }

//       UserCredential userCredential =
//           await FirebaseAuth.instance.createUserWithEmailAndPassword(
//         email: widget.email,
//         password: widget.password,
//       );

//       await FirebaseFirestore.instance
//           .collection('users')
//           .doc(userCredential.user!.uid)
//           .set({
//         'username': widget.username,
//         'role': widget.role,
//         'email': widget.email,
//         'facultyId': widget.facultyId,
//         'departmentId': widget.departmentId,
//         'createdAt': FieldValue.serverTimestamp(),
//       });

//       await FirebaseFirestore.instance
//           .collection('emailOtps')
//           .doc(widget.email)
//           .delete();

//       Get.offAll(() => ChatScreen());

//     } catch (e) {
//       Get.defaultDialog(title: "خطاء", content: Text(e.toString()));
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("أدخل رمز التحقق")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             Text("تم إرسال كود التحقق إلى: ${widget.email}"),
//             TextField(
//               onChanged: (v) => otpCode = v,
//               keyboardType: TextInputType.number,
//               decoration: InputDecoration(labelText: "رمز التحقق"),
//             ),
//             const SizedBox(height: 20),
//             _isLoading
//                 ? CircularProgressIndicator()
//                 : ElevatedButton(
//                     onPressed: _verifyOtp,
//                     child: Text("تأكيد"),
//                   ),
//           ],
//         ),
//       ),
//     );
//   }
// }
