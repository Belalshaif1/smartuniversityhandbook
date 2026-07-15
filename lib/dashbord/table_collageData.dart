import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/widget/addadminandgead.dart';
import 'package:get/get.dart';

class CollegeTablePage extends StatefulWidget {
  final String universityId; // يتم تمرير universityId من صفحة الجامعة
  const CollegeTablePage({super.key, required this.universityId});

  @override
  State<CollegeTablePage> createState() => _CollegeTablePageState();
}

class _CollegeTablePageState extends State<CollegeTablePage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // جلب عدد الأقسام المرتبطة بكلية معينة
  Future<int> getNumberOfDepartments(String collegeId) async {
    final snapshot = await firestore
        .collection('departments')
        .where('collegeId', isEqualTo: collegeId)
        .get();
    return snapshot.docs.length;
  }

  void showLoadingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false, // يمنع إغلاقه بالضغط خارج النافذة
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  void showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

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

  final List<Map<String, dynamic>> fields = [
    {
      'label': 'اسم الكلية',
      'controller': TextEditingController(),
    },
    {
      'label': 'اسم العميد',
      'controller': TextEditingController(),
    },
    {
      'label': 'وصف الكلية',
      'controller': TextEditingController(),
    },
    {
      'label': 'كلمة المرور',
      'controller': TextEditingController(),
    },
    {
      'label': 'البريد الألكتروني',
      'controller': TextEditingController(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 600;
    // final Map<String, TextEditingController> fieldsMap = {
    //   'collegeName': fields[0]['controller'],
    //   'deanName': fields[1]['controller'],
    //   'description': fields[2]['controller'],
    //   'password': fields[3]['controller'],
    //   'email': fields[4]['controller'],
    // };
// Create an instance of Custo
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(
          // backgroundColor: Colors.blue[200],
          leading: IconButton(
              onPressed: () {
                Get.back();
              },
              icon: const Icon(Icons.arrow_back)),
          title: const Text('إدارة الكليات'),
          actions: [
            ElevatedButton.icon(
              onPressed: () => {
                Get.dialog(
                  AddAdminAndEntity(
                    fields: {
                      'collegeName': TextEditingController(),
                      'adminName': TextEditingController(),
                      'description': TextEditingController(),
                      'password': TextEditingController(),
                      'email': TextEditingController(),
                    },
                    title: 'إضافة كلية',
                    isEditing: false,
                    collectionName: 'colleges',
                    extraData: {'universityId': widget.universityId},
                  ),
                  barrierDismissible: false,
                )
              },
              icon: const Icon(Icons.add),
              label: const Text('إضافة كلية'),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder<QuerySnapshot>(
            stream: firestore
                .collection('colleges')
                .where('universityId', isEqualTo: widget.universityId)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final data = snapshot.data!.docs;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    DataColumn(label: Text('اسم الكلية')),
                    DataColumn(label: Text('العميد')),
                    if (isWideScreen) DataColumn(label: Text('الوصف')),
                    if (isWideScreen) DataColumn(label: Text('كلمة المرور')),
                    if (isWideScreen) DataColumn(label: Text('الإيميل')),
                    DataColumn(label: Text('عدد الأقسام')),
                    DataColumn(label: Text('تحكم')),
                  ],
                  rows: data.map((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    return DataRow(cells: [
                      DataCell(Text(d['collegeName'] ?? '')),
                      DataCell(Text(d['adminName'] ?? '')),
                      if (isWideScreen)
                        DataCell(Text(d['description'] ?? '',
                            overflow: TextOverflow.ellipsis)),
                      if (isWideScreen) DataCell(Text(d['password'] ?? '')),
                      if (isWideScreen) DataCell(Text(d['email'] ?? '')),
                      DataCell(
                        FutureBuilder<int>(
                          future: getNumberOfDepartments(doc.id),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) return const Text('...');
                            return Text(snapshot.data.toString());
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
                                    title: 'تعديل كلية',
                                    collectionName: 'colleges',
                                    isEditing: true,
                                    docId: doc.id,
                                    fields: {
                                      'collegeName': TextEditingController(
                                          text: d['collegeName']),
                                      'adminName': TextEditingController(
                                          text: d['adminName']),
                                      'description': TextEditingController(
                                          text: d['description']),
                                      'password': TextEditingController(
                                          text: d['password']),
                                      'email': TextEditingController(
                                          text: d['email']),
                                    },
                                  ),
                                );
                              }),
                          IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () async {
                                await AddAdminAndEntity.confirmDelete(
                                  firestore,
                                  'colleges',
                                  doc.id,
                                );
                                // await AddAdminAndEntity.deleteAdminAndEntity(
                                //     firestore, doc.id, 'colleges');
                              })
                        ],
                      )),
                    ]);
                  }).toList(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class deleated extends StatelessWidget {
  final String entityName;
  final DocumentSnapshot doc;
  final String collectionName;
  const deleated({
    super.key,
    required this.firestore,
    required this.entityName,
    required this.doc,
    required this.collectionName,
  });

  final FirebaseFirestore firestore;

  @override
  Widget build(BuildContext context, {String? entityName}) {
    final entityId = collectionName == 'colleges'
        ? 'collegeId'
        : collectionName == 'universities'
            ? 'universityId'
            : collectionName == 'departments'
                ? 'departmentId'
                : "userId";

    return AlertDialog(
      title: const Text('تحذير'),
      content: Text('هل تريد حذف هذه ? $entityName'),
      actions: [
        TextButton(
          child: const Text('نعم'),
          onPressed: () async {
            await firestore.collection(collectionName).doc(doc.id).delete();
            final querySnapshot = await firestore
                .collection('users')
                .where(entityId, isEqualTo: doc.id)
                .get();
            for (var doc in querySnapshot.docs) {
              await doc.reference.delete();
            }
          },
        ),
        TextButton(
          child: const Text('لا'),
          onPressed: () => Get.back(),
        ),
      ],
    );
  }
}
