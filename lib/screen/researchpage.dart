import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/controll/nav_controller.dart';
import 'package:flutter_application_1/model/modelresearch.dart';
import 'package:get/get.dart';

class ResearchPage extends StatelessWidget {
  final String departmentId;
  final String departmentName;

  ResearchPage(
      {super.key, required this.departmentId, required this.departmentName});

  final NavController navController = Get.put(NavController());

  // تحميل الأبحاث من Firestore حسب القسم
  Future<List<Research>> getResearches(String departmentId) async {
    QuerySnapshot querySnapshot = await FirebaseFirestore.instance
        .collection('researches')
        .where('departmentId', isEqualTo: departmentId)
        .get();

    return querySnapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Research.fromMap(data, doc.id);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('أبحاث $departmentName'),
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back),
        ),
        // backgroundColor: Colors.teal,
      ),
      body: FutureBuilder<List<Research>>(
        future: getResearches(departmentId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ أثناء تحميل الأبحاث'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('لا توجد أبحاث لهذا القسم'));
          }

          final researches = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: researches.length,
            itemBuilder: (context, index) {
              final research = researches[index];
              return Card(
                // shadowColor: Colors.blueGrey,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.teal, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  title: Text('${research.title}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text('${research.summary}'),
                  ),
                  trailing: IconButton(
                    icon:
                        const Icon(Icons.download_rounded, color: Colors.teal),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content:
                                Text('جاري تحميل البحث: ${research.title}')),
                      );
                      // يمكنك هنا فتح رابط PDF باستخدام url_launcher
                    },
                  ),
                  leading: Text('${research.year}'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
