import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/dashbord/widget/addandeditdialog.dart';
import 'package:flutter_application_1/dashbord/widget/deletebutton.dart';

class AddJobPage extends StatefulWidget {
  final String collegeId;

  const AddJobPage({super.key, required this.collegeId});

  @override
  State<AddJobPage> createState() => _AddJobPageState();
}

class _AddJobPageState extends State<AddJobPage> {
  List<Map<String, dynamic>> jobs = [];
  String? currentUserName;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    currentUserName = user?.displayName;
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('jobs')
        .where('collegeId', isEqualTo: widget.collegeId)
        // .orderBy('createdAt')
        .get();

    setState(() {
      jobs = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'title': data['title'],
          'description': data['description'],
          'requirements': data['requirements'],
          'file': data['file'],
          'createdBy': data['createdBy'],
        };
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    Map<String, TextEditingController> fields = {
      'title': TextEditingController(),
      'description': TextEditingController(),
      'requirements': TextEditingController(),
      'file': TextEditingController(),
    };
    final currentUser = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إدارة الوظائف'),
        // backgroundColor: Colors.blue[200],
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('إضافة وظيفة'),
            onPressed: () => showDialog(
                barrierDismissible: false,
                context: context,
                builder: (context) => CustomFormDialog(
                      title: 'إضافة وظيفة',
                      collectionName: 'jobs',
                      fields: fields,
                      isUplodefile: true,
                      extraData: {
                        'collegeId': widget.collegeId,
                      },
                      onSubmitted: _loadJobs,
                    )),
          ),
        ],
      ),
      body: jobs.isEmpty
          ? const Center(child: Text('لا توجد وظائف حالياً'))
          : ListView.builder(
              itemCount: jobs.length,
              itemBuilder: (context, index) {
                final job = jobs[index];

                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(job['title'] ?? ''),
                    subtitle: Text(
                      'الوصف: ${job['description'] ?? ''}\nالمتطلبات: ${job['requirements'] ?? ''}\nالملف: ${job['file'] ?? 'لا يوجد'}',
                      maxLines: 4,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.orange),
                          onPressed: () => showDialog(
                            context: context,
                            builder: (context) => CustomFormDialog(
                              title: 'تعديل وظيفة',
                              collectionName: 'jobs',
                              fields: fields,
                              isUplodefile: true,
                              docId: job['id'],
                              onSubmitted: () => _loadJobs(),
                            ),
                          ),
                        ),
                        // if (isOwner)
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => DeleteHelper.confirmCascadeDelete(
                            context: context,
                            mainCollection: 'jobs',
                            documentId: job['id'],
                            title: 'تأكيد الحذف',
                            message: 'هل تريد حذف هذه الوظيفة؟',
                            onDeleted:
                                _loadJobs, // إعادة تحميل قائمة الوظائف بعد الحذف
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
