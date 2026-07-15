import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/dashbord/widget/GraduateTableHelper.dart';
import 'package:flutter_application_1/dashbord/widget/addandeditdialog.dart';
import 'package:flutter_application_1/dashbord/widget/deletebutton.dart';
import 'package:flutter_application_1/model/modelgraduates.dart';

class GraduateControlPage extends StatefulWidget {
  final String departmentId; // تمريره من السياق

  const GraduateControlPage({super.key, required this.departmentId});

  @override
  State<GraduateControlPage> createState() => _GraduateControlPageState();
}

class _GraduateControlPageState extends State<GraduateControlPage> {
  List<Graduate> graduates = [];
  bool loading = false;

  final nameController = TextEditingController();
  final gpaController = TextEditingController();
  final graduationYearController = TextEditingController();
  final emailController = TextEditingController();

  late Map<String, TextEditingController> fields;

  @override
  void initState() {
    super.initState();
    fields = {
      'name': nameController,
      'gpa': gpaController,
      'graduationYear': graduationYearController,
      'email': emailController,
    };
    setState(() {
      loadGraduates();
    });
  }

  // تحميل الخريجين من Firebase بناءً على departmentId
  Future<void> loadGraduates() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('graduates')
          .where('departmentId', isEqualTo: widget.departmentId)
          .get();

      setState(() {
        graduates = snapshot.docs
            .map((doc) => Graduate.fromMap(doc.data(), doc.id))
            .toList();
        loading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("خطأ في تحميل الخريجين: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
          // backgroundColor: Colors.blue[200],
          title: const Text('ادارة الخريجين'),
          actions: [
            ElevatedButton.icon(
              icon: const Icon(Icons.add),
              label: const Text('إضافة خريج'),
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (context) => CustomFormDialog(
                          title: 'إضافة خريج',
                          collectionName: 'graduates',
                          extraData: {'departmentId': widget.departmentId},
                          fields: fields,
                          onSubmitted: loadGraduates,
                        ));
              },
            ),
          ]),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: DataTable(
                  columns: GraduateTableHelper.buildColumns(isMobile),
                  rows: List.generate(graduates.length, (index) {
                    final grad = graduates[index];
                    return GraduateTableHelper.buildRow(
                      grad: {
                        'name': grad.name,
                        'id': grad.id,
                        'department': grad.departmentId,
                        'gpa': grad.gpa,
                        'graduationYear': grad.graduationYear,
                        'email': grad.email,
                      },
                      index: index,
                      isMobile: isMobile,
                      onEdit: () {
                        // عرض حوار التعديل
                        showDialog(
                            context: context,
                            builder: (_) => CustomFormDialog(
                                  title: 'تعديل خريج',
                                  collectionName: 'graduates',
                                  fields: fields,
                                  docId: grad.id,
                                  onSubmitted: loadGraduates,
                                ));
                      },
                      onDelete: () async {
                        // عرض حوار الحذف
                        await DeleteHelper.confirmCascadeDelete(
                            context: context,
                            mainCollection: 'graduates',
                            documentId: grad.id,
                            onDeleted: loadGraduates);
                      },
                    );
                  }),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
