import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/widget/addadminandgead.dart';
import 'package:get/get.dart';

class DepartmentTablePage extends StatefulWidget {
  // final List<Map<String, dynamic>> departments;
  final String collegeId; // يتم تمرير collegeId من صفحة الكلية
  const DepartmentTablePage({super.key, required this.collegeId});

  @override
  State<DepartmentTablePage> createState() => _DepartmentTablePageState();
}

class _DepartmentTablePageState extends State<DepartmentTablePage> {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  // final FirebaseAuth _auth = FirebaseAuth.instance;

  // حوار إضافة أو تعديل القسم

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 600;
    return Scaffold(
      appBar: AppBar(
        // backgroundColor: Colors.blue[200],
        leading: IconButton(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(Icons.arrow_back)),
        title: const Text('إدارة الأقسام'),
        actions: [
          ElevatedButton.icon(
            onPressed: () => {
              Get.dialog(AddAdminAndEntity(
                  collectionName: 'departments',
                  fields: {
                    'departmentName': TextEditingController(),
                    'headName': TextEditingController(),
                    'description': TextEditingController(),
                    'email': TextEditingController(),
                    'password': TextEditingController(),
                  },
                  title: 'اضافة قسم',
                  isEditing: false,
                  extraData: {
                    'collegeId': widget.collegeId,
                  })),
            },
            icon: const Icon(Icons.add),
            label: const Text('إضافة قسم'),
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
          stream: firestore
              .collection('departments')
              .where('collegeId', isEqualTo: widget.collegeId)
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
                  DataColumn(label: Text('اسم القسم')),
                  DataColumn(label: Text('رئيس القسم')),
                  if (isWideScreen) DataColumn(label: Text('الوصف')),
                  if (isWideScreen) DataColumn(label: Text('ايميل')),
                  if (isWideScreen) DataColumn(label: Text('كلمة المرور')),
                  DataColumn(label: Text('تحكم')),
                ],
                rows: data.map((doc) {
                  final d = doc.data() as Map<String, dynamic>;
                  return DataRow(cells: [
                    DataCell(Text(d['departmentName'] ?? '')),
                    DataCell(Text(d['headName'] ?? '')),
                    if (isWideScreen) DataCell(Text(d['description'] ?? '')),
                    if (isWideScreen) DataCell(Text(d['email'] ?? '')),
                    if (isWideScreen) DataCell(Text(d['password'] ?? '')),
                    DataCell(Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => {
                            Get.dialog(AddAdminAndEntity(
                                docId: doc.id,
                                collectionName: 'departments',
                                fields: {
                                  'departmentName': TextEditingController(
                                      text: d['departmentName']),
                                  'headName': TextEditingController(
                                      text: d['headName']),
                                  'description': TextEditingController(
                                      text: d['description']),
                                  'email':
                                      TextEditingController(text: d['email']),
                                  'password': TextEditingController(
                                      text: d['password']),
                                },
                                title: 'تعديل قسم',
                                isEditing: true,
                                extraData: {
                                  'collegeId': widget.collegeId,
                                }))
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await AddAdminAndEntity.confirmDelete(
                                firestore, doc.id, 'departments');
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
