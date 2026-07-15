import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/widget/addadminandgead.dart';
import 'package:get/get.dart';

class UniversityTablePage extends StatefulWidget {
  const UniversityTablePage({super.key});

  @override
  State<UniversityTablePage> createState() => _UniversityTablePageState();
}

class _UniversityTablePageState extends State<UniversityTablePage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  void showSuccessDialog(String message) {
    Get.dialog(
      AlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 30),
            const SizedBox(width: 10),
            Text(
              message,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    // إغلاق الرسالة تلقائياً بعد 1.5 ثانية
    Future.delayed(const Duration(seconds: 2), () {
      Get.back(); // يغلق الـ dialog
    });
  }

  // جلب عدد الكليات المرتبطة بجامعة معينة
  Future<int> getNumberOfFaculties(String universityId) async {
    final snapshot = await firestore
        .collection(
            'colleges') // أو collection('universities').doc(id).collection('colleges')
        .where('universityId', isEqualTo: universityId)
        .get();
    return snapshot.docs.length;
  }

  // حوار إضافة أو تعديل الجامعة
  void showUniversityDialog({DocumentSnapshot? doc}) {
    final isEditing = doc != null;
    final data = isEditing ? doc.data() as Map<String, dynamic> : {};

    final TextEditingController nameController =
        TextEditingController(text: data['universityName'] ?? '');
    final TextEditingController adminController =
        TextEditingController(text: data['adminName'] ?? '');
    final TextEditingController descController =
        TextEditingController(text: data['description'] ?? '');
    final TextEditingController passwordController =
        TextEditingController(text: data['password'] ?? '');
    final TextEditingController emailController =
        TextEditingController(text: data['email'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'تعديل الجامعة' : 'إضافة جامعة'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'اسم الجامعة'),
              ),
              TextField(
                controller: adminController,
                decoration: const InputDecoration(labelText: 'المدير'),
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'الوصف'),
              ),
              TextField(
                controller: passwordController,
                decoration: const InputDecoration(labelText: 'كلمة المرور'),
              ),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'الإيميل'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () async {
              final universityData = {
                'universityName': nameController.text,
                'adminName': adminController.text,
                'description': descController.text,
                'password': passwordController.text,
                'email': emailController.text,
              };

              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) =>
                    const Center(child: CircularProgressIndicator()),
              );

              try {
                if (isEditing) {
                  await firestore
                      .collection('universities')
                      .doc(doc.id)
                      .update(universityData);

                  final userDocs = await firestore
                      .collection('users')
                      .where('universityId', isEqualTo: doc.id)
                      .get();

                  for (var userDoc in userDocs.docs) {
                    await userDoc.reference.update({
                      'email': emailController.text,
                      'password': passwordController.text,
                    });
                  }
                } else {
                  final userCredential =
                      await _auth.createUserWithEmailAndPassword(
                    email: emailController.text.trim(),
                    password: passwordController.text.trim(),
                  );

                  final univDoc = await firestore
                      .collection('universities')
                      .add(universityData);

                  final userId = userCredential.user!.uid;

                  await firestore.collection('users').doc(userId).set({
                    'role': 'universityAdmin',
                    'username': adminController.text,
                    'universityId': univDoc.id,
                    'email': emailController.text,
                    'password': passwordController.text,
                    'createdAt': FieldValue.serverTimestamp(),
                  });
                }

                Navigator.of(context, rootNavigator: true)
                    .pop(); // Close loading
                showSuccessDialog(
                    Text(isEditing ? 'تم التحديث بنجاح' : 'تمت الإضافة بنجاح')
                        as String);
                Navigator.pop(context); // Close the form page/dialog
              } on FirebaseAuthException catch (e) {
                Navigator.of(context, rootNavigator: true).pop();
                showSuccessDialog(
                  Text(
                    e.code == 'email-already-in-use'
                        ? 'البريد مستخدم مسبقًا'
                        : 'حدث خطأ: ${e.message}',
                  ) as String,
                );
              } catch (e) {
                Navigator.of(context, rootNavigator: true).pop();

                showSuccessDialog(Text('حدث خطأ أثناء العملية: $e') as String);
              }
            },
            child: Text(isEditing ? 'تحديث' : 'إضافة'),
          ),

          // ElevatedButton(
          //   onPressed: () async {
          //     final newData = {
          //       'universityName': nameController.text,
          //       'adminName': adminController.text,
          //       'description': descController.text,
          //       'password': passwordController.text,
          //       'email': emailController.text,
          //     };

          //     if (isEditing) {
          //       await firestore
          //           .collection('universities')
          //           .doc(doc.id)
          //           .update(newData);
          //       final querySnapshot = await firestore
          //           .collection('users')
          //           .where('universityId', isEqualTo: doc.id)
          //           .get();
          //       for (var doc in querySnapshot.docs) {
          //         doc.reference.update({
          //           'email': emailController.text,
          //           'password': passwordController.text,
          //         });
          //       }
          //     } else {
          //       // إنشاء حساب المدير في Firebase Auth
          //       final userCredential =
          //           await _auth.createUserWithEmailAndPassword(
          //         email: emailController.text.trim(),
          //         password: passwordController.text.trim(),
          //       );
          //       final universityDoc =
          //           await firestore.collection('universities').add(newData);

          //       // Use the userCredential variable to get the user's ID
          //       final userId = userCredential.user!.uid;
          //       // إنشاء أدمن للجامعة في مجموعة users
          //       await firestore.collection('users').doc(userId).set({
          //         'role': 'universityAdmin',
          //         'username': adminController.text,
          //         'universityId': universityDoc.id,
          //         'email': emailController.text,
          //         'password': passwordController.text,
          //         'createdAt': FieldValue.serverTimestamp(),
          //       });
          //     }
          //     Navigator.pop(context);
          //   },
          //   child: Text(isEditing ? 'تحديث' : 'إضافة'),
          // ),
        ],
      ),
    );
  }

  final TextEditingController nameController = TextEditingController();
  final TextEditingController adminController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الجامعات'),
        // backgroundColor: Colors.blue[200],
        actions: [
          ElevatedButton.icon(
            onPressed: () {
              Get.dialog(
                AddAdminAndEntity(
                  fields: {
                    'universityName': TextEditingController(),
                    'adminName': TextEditingController(),
                    'description': TextEditingController(),
                    'password': TextEditingController(),
                    'email': TextEditingController(),
                  },
                  title: 'إضافة جامعة',
                  isEditing: false,
                  collectionName: 'universities',

                  // role: 'universityAdmin',
                ),
              );
            },
            // AddAdminAndEntity(
            //   fields: {
            //     'universityName': nameController,
            //     'adminName': adminController,
            //     'description': descController,
            //     'password': passwordController,
            //     'email': emailController,
            //   },
            //   title: 'إضافة جامعة',
            //   isEditing: false,
            //   collectionName: 'universities',
            // ),
            icon: const Icon(Icons.add),
            label: const Text('إضافة جامعة'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<QuerySnapshot>(
          stream: firestore.collection('universities').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final data = snapshot.data!.docs;

            return SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('اسم الجامعة')),
                  DataColumn(label: Text('المدير')),
                  DataColumn(label: Text('الوصف')),
                  DataColumn(label: Text('كلمة المرور')),
                  DataColumn(label: Text('الإيميل')),
                  DataColumn(label: Text('عدد الكليات')),
                  DataColumn(label: Text('تحكم')),
                ],
                rows: data.map((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return DataRow(cells: [
                    DataCell(Text(d['universityName'] ?? '')),
                    DataCell(Text(d['adminName'] ?? '')),
                    DataCell(Text(d['description'] ?? '')),
                    DataCell(Text(d['password'] ?? '')),
                    DataCell(Text(d['email'] ?? '')),
                    DataCell(
                      FutureBuilder<int>(
                        future: getNumberOfFaculties(doc.id),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return const Text('...');
                          return Text(snapshot.data!.toString());
                        },
                      ),
                    ),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () {
                            Get.dialog(
                              AddAdminAndEntity(
                                docId: doc.id,
                                title: 'إضافة جامعة',
                                isEditing: true,
                                collectionName: 'universities',
                                fields: {
                                  'universityName': TextEditingController(),
                                  'adminName': TextEditingController(),
                                  'description': TextEditingController(),
                                  'password': TextEditingController(),
                                  'email': TextEditingController(),
                                },

                                // role: 'universityAdmin',
                              ),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await AddAdminAndEntity.confirmDelete(
                                firestore, doc.id, 'universities');

                            // await firestore
                            //     .collection('universities')
                            //     .doc(doc.id)
                            //     .delete();
                            // final querySnapshot = await firestore
                            //     .collection('users')
                            //     .where('universityId', isEqualTo: doc.id)
                            //     .get();
                            //     final querySnapshot2 = await firestore.collection('colleges').where('universityId', isEqualTo: doc.id).get();
                            //     for (var doc in querySnapshot2.docs) {
                            //       await doc.reference.delete();
                            //     }

                            // for (var doc in querySnapshot.docs) {
                            //   await doc.reference.delete();
                            // }
                          },
                        ),
                      ],
                    )),
                  ]);
                }).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}

// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';

// class UniversityTablePage extends StatefulWidget {
//   const UniversityTablePage({super.key});

//   @override
//   State<UniversityTablePage> createState() => _UniversityTablePageState();
// }

// class _UniversityTablePageState extends State<UniversityTablePage> {
//   final FirebaseFirestore firestore = FirebaseFirestore.instance;
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   // جلب عدد الكليات المرتبطة بجامعة معينة
//   Future<int> getNumberOfFaculties(String universityId) async {
//     final snapshot = await firestore
//         .collection('colleges')
//         .where('universityId', isEqualTo: universityId)
//         .get();
//     return snapshot.docs.length;
//   }

//   // حوار إضافة أو تعديل الجامعة
//   void showUniversityDialog({DocumentSnapshot? doc}) {
//     final isEditing = doc != null;
//     final data = isEditing ? doc.data() as Map<String, dynamic> : {};

//     final TextEditingController nameController =
//         TextEditingController(text: data['universityName'] ?? '');
//     final TextEditingController adminController =
//         TextEditingController(text: data['adminName'] ?? '');
//     final TextEditingController descController =
//         TextEditingController(text: data['description'] ?? '');
//     final TextEditingController passwordController =
//         TextEditingController(text: data['password'] ?? '');
//     final TextEditingController emailController =
//         TextEditingController(text: data['email'] ?? '');

//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: Text(isEditing ? 'تعديل الجامعة' : 'إضافة جامعة'),
//         content: SingleChildScrollView(
//           child: Column(
//             children: [
//               TextField(
//                 controller: nameController,
//                 decoration: const InputDecoration(labelText: 'اسم الجامعة'),
//               ),
//               TextField(
//                 controller: adminController,
//                 decoration: const InputDecoration(labelText: 'المدير'),
//               ),
//               TextField(
//                 controller: descController,
//                 decoration: const InputDecoration(labelText: 'الوصف'),
//               ),
//               TextField(
//                 controller: passwordController,
//                 decoration: const InputDecoration(labelText: 'كلمة المرور'),
//               ),
//               TextField(
//                 controller: emailController,
//                 decoration: const InputDecoration(labelText: 'الإيميل'),
//               ),
//             ],
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('إلغاء'),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               final newData = {
//                 'universityName': nameController.text.trim(),
//                 'adminName': adminController.text.trim(),
//                 'description': descController.text.trim(),
//                 'password': passwordController.text.trim(),
//                 'email': emailController.text.trim(),
//               };

//               if (isEditing) {
//                 await firestore
//                     .collection('universities')
//                     .doc(doc.id)
//                     .update(newData);

//                 final querySnapshot = await firestore
//                     .collection('users')
//                     .where('universityId', isEqualTo: doc.id)
//                     .get();
//                 for (var doc in querySnapshot.docs) {
//                   doc.reference.update({
//                     'email': emailController.text.trim(),
//                     'password': passwordController.text.trim(),
//                   });
//                 }
//               } else {
//                 try {
//                   // إنشاء حساب المدير في Firebase Auth
//                   final userCredential =
//                       await _auth.createUserWithEmailAndPassword(
//                     email: emailController.text.trim(),
//                     password: passwordController.text.trim(),
//                   );

//                   // إضافة الجامعة إلى Firestore
//                   final universityDoc =
//                       await firestore.collection('universities').add(newData);
//                   // إضافة بيانات المستخدم في مجموعة users
//                   await firestore
//                       .collection('users')
//                       .doc(userCredential.user!.uid)
//                       .set({
//                     'role': 'universityAdmin',
//                     'username': adminController.text.trim(),
//                     'email': emailController.text.trim(),
//                     'universityId': universityDoc.id,
//                     'createdAt': FieldValue.serverTimestamp(),
//                   });

//                   // إغلاق الحوار
//                   Navigator.pop(context);
//                 } on FirebaseAuthException catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('خطأ: ${e.message}')),
//                   );
//                 }
//               }
//             },
//             child: Text(isEditing ? 'تحديث' : 'إضافة'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('إدارة الجامعات'),
//         actions: [
//           ElevatedButton.icon(
//             onPressed: () => showUniversityDialog(),
//             icon: const Icon(Icons.add),
//             label: const Text('إضافة جامعة'),
//             style: ElevatedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//             ),
//           ),
//           const SizedBox(width: 12),
//         ],
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: StreamBuilder<QuerySnapshot>(
//           stream: firestore.collection('universities').snapshots(),
//           builder: (context, snapshot) {
//             if (!snapshot.hasData) {
//               return const Center(child: CircularProgressIndicator());
//             }

//             final data = snapshot.data!.docs;

//             return SingleChildScrollView(
//               scrollDirection: Axis.horizontal,
//               child: DataTable(
//                 columns: const [
//                   DataColumn(label: Text('اسم الجامعة')),
//                   DataColumn(label: Text('المدير')),
//                   DataColumn(label: Text('الوصف')),
//                   DataColumn(label: Text('كلمة المرور')),
//                   DataColumn(label: Text('الإيميل')),
//                   DataColumn(label: Text('عدد الكليات')),
//                   DataColumn(label: Text('تحكم')),
//                 ],
//                 rows: data.map((doc) {
//                   final d = doc.data() as Map<String, dynamic>;
//                   return DataRow(cells: [
//                     DataCell(Text(d['universityName'] ?? '')),
//                     DataCell(Text(d['adminName'] ?? '')),
//                     DataCell(Text(d['description'] ?? '')),
//                     DataCell(Text(d['password'] ?? '')),
//                     DataCell(Text(d['email'] ?? '')),
//                     DataCell(
//                       FutureBuilder<int>(
//                         future: getNumberOfFaculties(doc.id),
//                         builder: (context, snapshot) {
//                           if (!snapshot.hasData) return const Text('...');
//                           return Text(snapshot.data!.toString());
//                         },
//                       ),
//                     ),
//                     DataCell(Row(
//                       children: [
//                         IconButton(
//                           icon: const Icon(Icons.edit),
//                           onPressed: () => showUniversityDialog(doc: doc),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.delete, color: Colors.red),
//                           onPressed: () async {
//                             await firestore
//                                 .collection('universities')
//                                 .doc(doc.id)
//                                 .delete();
//                             final querySnapshot = await firestore
//                                 .collection('users')
//                                 .where('universityId', isEqualTo: doc.id)
//                                 .get();
//                             for (var doc in querySnapshot.docs) {
//                               await doc.reference.delete();
//                             }
//                           },
//                         ),
//                       ],
//                     )),
//                   ]);
//                 }).toList(),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
