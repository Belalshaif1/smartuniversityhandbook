import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
// import 'package:flutter_application_1/model/modelgraduates.dart';
import 'package:get/get.dart';

class TostionPage extends StatelessWidget {
  const TostionPage({
    super.key,
  });

  // تحميل الخريجين حسب departmentId
  Future<List<Map<String, dynamic>>> getTostions() async {
    final snapshot =
        await FirebaseFirestore.instance.collection('tostions').get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        // 'id': doc.id,
        'collegeName': data['collegeName'] ?? '',
        'departmentName': data['departmentName'] ?? '',
        'regularFee': data['regularFee'] ?? 0,
        'parallelFee': data['parallelFee'] ?? 0,
        'specialFee': data['specialFee'] ?? 0,
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getTostions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('حدث خطأ في تحميل البيانات'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('لا توجد رسوم مسجلة'));
          }

          final tostions = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: tostions.length,
            itemBuilder: (context, index) {
              final t = tostions[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.teal, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListTile(
                  title: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${t['collegeName']} ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '${t['departmentName']} ',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(
                                ' النظامي   \n     ${t['regularFee']}   ')),
                        Expanded(
                            child: Text(
                                ' الموازي   \n     ${t['parallelFee']}    ')),
                        Expanded(
                          child: Text(
                              ' النفقة الخاصة   \n       ${t['specialFee']}    '),
                        ),
                      ],
                    ),
                  ),
                  leading: const Icon(Icons.school, color: Colors.teal),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
