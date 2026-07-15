import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/widget/addandeditdialog.dart';
import 'package:flutter_application_1/dashbord/widget/deletebutton.dart';
import 'package:get/get.dart';

class ManageTostion extends StatefulWidget {
  final String universityId; // يتم تمرير universityId من صفحة الجامعة
  const ManageTostion({super.key, required this.universityId});

  @override
  State<ManageTostion> createState() => _TostionState();
}

class _TostionState extends State<ManageTostion> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  List<Map<String, dynamic>> tostions = [];
  String? currentUserName;

  // جلب عدد الأقسام المرتبطة بكلية معينة
  // Future<int> getNumberOfDepartments(String universityId) async {
  //   final snapshot = await firestore
  //       .collection('departments')
  //       .where('collegeId', isEqualTo: collegeId)
  //       .get();
  //   return snapshot.docs.length;
  // }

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

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    currentUserName = user?.displayName;
    _loadTostion();
  }

  Future<void> _loadTostion() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('tostions')
        .where('universityId', isEqualTo: widget.universityId)
        // .orderBy('createdAt')
        .get();

    setState(() {
      tostions = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'collegeName': data['collegeName'],
          'departmentName': data['departmentName'],
          'regularFee': data['regularFee'],
          'parallelFee': data['parallelFee'],
          'specialFee': data['specialFee'],
          'createdBy': data['createdBy'],
        };
      }).toList();
    });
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
      'label': 'اسم القسم',
      'controller': TextEditingController(),
    },
    {
      'label': ' النظامي',
      'controller': TextEditingController(),
    },
    {
      'label': 'الموازي ',
      'controller': TextEditingController(),
    },
    {
      'label': ' النفقة  الخاصة',
      'controller': TextEditingController(),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final Map<String, TextEditingController> fieldsMap = {
      'collegeName': fields[0]['controller'],
      'departmentName': fields[1]['controller'],
      'regularFee': fields[2]['controller'],
      'parallelFee': fields[3]['controller'],
      'specialFee': fields[4]['controller'],
    };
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
          title: const Text('إدارة الرسوم الدراسية'),
          actions: [
            ElevatedButton.icon(
              onPressed: () => showDialog(
                  barrierDismissible: false,
                  context: context,
                  builder: (context) => CustomFormDialog(
                        title: 'إضافة رسوم دراسية',
                        collectionName: 'tostions',
                        fields: fieldsMap,
                        isUplodefile: false,
                        extraData: {
                          'universityId': widget.universityId,
                        },
                        onSubmitted: _loadTostion,
                      )),
              icon: const Icon(Icons.add),
              label: const Text('إضافة رسوم دراسية'),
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
                .collection('tostions')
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
                  columns: const [
                    DataColumn(label: Text(' الكلية')),
                    DataColumn(label: Text('القسم')),
                    DataColumn(label: Text('النظامي')),
                    DataColumn(label: Text('الموازي ')),
                    DataColumn(label: Text(' النفقة  الخاصة')),
                    // DataColumn(label: Text('عدد الأقسام')),
                    DataColumn(label: Text('تحكم')),
                  ],
                  rows: data.map((doc) {
                    final d = doc.data() as Map<String, dynamic>;
                    return DataRow(cells: [
                      DataCell(Text(d['collegeName'] ?? '')),
                      DataCell(Text(d['departmentName'] ?? '')),
                      DataCell(Text(d['regularFee'] ?? '',
                          overflow: TextOverflow.ellipsis)),
                      DataCell(Text(d['parallelFee'] ?? '')),
                      DataCell(Text(d['specialFee'] ?? '')),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            onPressed: () => showDialog(
                              context: context,
                              builder: (context) => CustomFormDialog(
                                title: 'تعديل الرسوم الدراسية',
                                collectionName: 'tostions',
                                fields: fieldsMap,
                                isUplodefile: true,
                                docId: doc.id,
                                onSubmitted: _loadTostion,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => DeleteHelper.confirmCascadeDelete(
                              context: context,
                              mainCollection: 'tostions',
                              documentId: doc.id,
                              title: 'تأكيد الحذف',
                              message: 'هل تريد حذف هذه الرسوم؟',
                              onDeleted:
                                  _loadTostion, // إعادة تحميل قائمة الوظائف بعد الحذف
                            ),
                          )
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
