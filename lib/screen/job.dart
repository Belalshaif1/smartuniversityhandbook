import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:get/get.dart';

class Jobs extends StatefulWidget {
  const Jobs({super.key});

  @override
  State<Jobs> createState() => _JobsState();
}

class _JobsState extends State<Jobs> {
  bool selectedDepartment = false;

  // دالة لجلب اسم الكلية حسب ID
  Future<String> _getCollegeName(String collegeId) async {
    final doc = await FirebaseFirestore.instance
        .collection('colleges')
        .doc(collegeId)
        .get();
    return doc.data()?['collegeName'] ?? 'كلية غير معروفة';
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('jobs')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return const Center(child: Text('حدث خطأ في تحميل البيانات'));
        } else if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(child: Text('لا يوجد وظائف'));
        }

        final jobs = snapshot.data!.docs;

        return ListView.builder(
          padding: const EdgeInsets.all(12.0),
          itemCount: jobs.length,
          itemBuilder: (context, i) {
            final job = jobs[i];
            final title = job['title'];
            final description = job['description'];
            // final createdBy = job['createdBy'] ?? 'مستخدم غير معروف';
            final collegeId = job['collegeId'];
            final requirements = job['requirements'];

            return FutureBuilder<String>(
              future: _getCollegeName(collegeId),
              builder: (context, collegeSnapshot) {
                if (!collegeSnapshot.hasData) {
                  return const SizedBox(); // أو Skeleton
                }

                final collegeName = collegeSnapshot.data!;

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: Colors.teal, width: 2),
                  ),
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  elevation: 3,
                  child: ExpansionTile(
                    leading: const AdvancedAvatar(
                      size: 45,
                      image: AssetImage('images/ResearchIcon.png'),
                    ),
                    title: Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text('Collage:  $collegeName'.tr),
                    children: [
                      ListTile(
                        title: Text('requirements:   $requirements'),
                        subtitle: Text('description:   $description'),
                        // subtitle: Text('أضيف بواسطة: $createdBy'),
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
