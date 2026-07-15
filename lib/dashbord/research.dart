import 'package:flutter/material.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
// import 'package:file_picker/file_picker.dart';
import 'package:flutter_application_1/dashbord/widget/addandeditdialog.dart';
import 'package:flutter_application_1/dashbord/widget/deletebutton.dart';
// import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/modelresearch.dart';
import 'package:url_launcher/url_launcher.dart';

class ResearchControlPage extends StatefulWidget {
  final String departmentId;
  const ResearchControlPage({super.key, required this.departmentId});

  @override
  State<ResearchControlPage> createState() => _ResearchControlPageState();
}

class _ResearchControlPageState extends State<ResearchControlPage> {
  List<Research> researches = [];
  bool loading = false;
  final titleController = TextEditingController();
  final teamController = TextEditingController();
  final yearController = TextEditingController();
  final summaryController = TextEditingController();
  late Map<String, TextEditingController> fields;
  File? selectedFile;

  @override
  void initState() {
    super.initState();
    fields = {
      'title': titleController,
      'team': teamController,
      'year': yearController,
      'summary': summaryController,
    };

    setState(() {
      loadResearches();
    });
  }

  Future<void> loadResearches() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('researches')
          .where('departmentId', isEqualTo: widget.departmentId)
          .get();

      setState(() {
        researches = snapshot.docs
            .map((doc) => Research.fromMap(doc.data(), doc.id))
            .toList();
        loading = false;
      });
    } catch (e) {
      print('Error loading researches: $e');
    }
  }

  Future<String> uploadFile(File file) async {
    final ref = FirebaseStorage.instance
        .ref('research_files/${DateTime.now().millisecondsSinceEpoch}.pdf');
    await ref.putFile(file);
    return await ref.getDownloadURL();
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
        title: const Text('إدارة الأبحاث'),
        // backgroundColor: Colors.blue[200],
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('إضافة بحث'),
            onPressed: () => showDialog(
                context: context,
                builder: (context) => CustomFormDialog(
                      title: 'إضافة بحث',
                      collectionName: 'researches',
                      fields: fields,
                      isUplodefile: true,
                      extraData: {'departmentId': widget.departmentId},
                      onSubmitted: loadResearches,
                      // onSubmitted: loadResearches,
                    )),
          )
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('العنوان')),
            DataColumn(label: Text('الفريق')),
            DataColumn(label: Text('السنة')),
            DataColumn(label: Text('الملخص')),
            DataColumn(label: Text('الملف')),
            DataColumn(label: Text('تحكم')),
            // DataColumn(label: Text('حذف')),
          ],
          rows: researches.map((r) {
            return DataRow(cells: [
              DataCell(Text(r.title)),
              DataCell(Text(r.team, overflow: TextOverflow.ellipsis)),
              DataCell(Text(r.year)),
              DataCell(Text(r.summary,
                  maxLines: 1, overflow: TextOverflow.ellipsis)),
              DataCell(
                TextButton(
                  child: const Text('عرض'),
                  onPressed: () => launchUrl(Uri.parse(r.fileUrl)),
                ),
              ),
              DataCell(Row(
                children: [
                  IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => showDialog(
                            context: context,
                            builder: (context) => CustomFormDialog(
                              title: 'تعديل بحث',
                              collectionName: 'researches',
                              docId: r.id,
                              fields: fields,
                              isUplodefile: true,
                              extraData: {'departmentId': widget.departmentId},
                              onSubmitted: loadResearches,
                              // onSubmitted: addOrUpdateResearch,
                            ),
                          )),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => DeleteHelper.confirmCascadeDelete(
                      context: context,
                      mainCollection: 'researches',
                      documentId: r.id,
                      onDeleted: () => loadResearches(),
                    ),
                  ),
                ],
              )),
              // DataCell(IconButton(icon: const Icon(Icons.edit), onPressed: () => showResearchDialog(research: r))),
              // DataCell(IconButton(icon: const Icon(Icons.delete), onPressed: () => deleteResearch(r.id))),
            ]);
          }).toList(),
        ),
      ),
    );
  }
}
