// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_application_1/model/modelgraduates.dart'; // تأكد من وجود النموذج المناسب
// import 'package:get/get.dart';

// class GraduatesPage extends StatelessWidget {
//   final String departmentId;
//   final String departmentName;
//   List <Graduate> graduates=[];

//    GraduatesPage(
//       {super.key,
//       required this.departmentId,
//       required this.departmentName,
//     });

//   // تابع لتحميل الخريجين من Firestore بناءً على departmentId
//   // Stream<List<Graduate>> getGraduatesFromFirestore(String departmentName) {
//   //   return FirebaseFirestore.instance
//   //       .collection('graduates')
//   //       .where('department', isEqualTo: departmentName)
//   //       .snapshots()
//   //       .map((snapshot) {
//   //     return snapshot.docs.map((doc) {
//   //       return Graduate.fromMap(doc.data(), doc.id);
//   //     }).toList();
//   //   });
//   // }

//  Future<List<Graduate>> getData(String departmentId) async {
//   CollectionReference graduats = FirebaseFirestore.instance.collection('graduates');
//   QuerySnapshot querySnapshot = await graduats.where('departmentId', isEqualTo: departmentId).get();

//   return querySnapshot.docs.map((doc) {
//     final data = doc.data() as Map<String, dynamic>;
//     return Graduate.fromMap(data, doc.id);
//   }).toList();
// }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Graduates $departmentName'),
//         leading: IconButton(
//             onPressed: () {
//               Get.back();
//             },
//             icon: Icon(Icons.arrow_back)),
//         backgroundColor: Colors.teal,
//       ),
//       body:

//           ListView.builder(
//         padding: EdgeInsets.all(12),
//         itemCount: graduates.length,
//         itemBuilder: (context, index) {
//           final graduate = graduates![index];
//           return Card(
//             margin: const EdgeInsets.symmetric(vertical: 8),
//             shape: RoundedRectangleBorder(
//               side: BorderSide(
//                 color: Colors.teal,
//                 width: 2,
//               ),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: ListTile(
//               title: Text(graduate.name,
//                   style: TextStyle(fontWeight: FontWeight.bold)),
//               subtitle: Padding(
//                 padding: const EdgeInsets.only(top: 8.0),
//                 child: Text(graduate.id),
//               ),
//               trailing: Text(
//                 graduate.graduationYear.toString(),
//               ),
//               leading: const CircleAvatar(
//                 backgroundImage: AssetImage('images/ResearchIcon.png'),
//               ),
//             ),
//           );
//         },
//       ),
//       // },
//       // ),
//     );
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/modelgraduates.dart';
import 'package:get/get.dart';

class GraduatesPage extends StatelessWidget {
  final String departmentId;
  final String departmentName;

  const GraduatesPage({
    super.key,
    required this.departmentId,
    required this.departmentName,
  });

  // **تحسين 1: تحويل جلب البيانات إلى Stream**
  // هذه الدالة تعيد تدفقًا (Stream) من البيانات بدلاً من Future.
  Stream<List<Graduate>> getGraduatesStream(String departmentId) {
    // الحصول على مرجع (reference) للمجموعة
    final CollectionReference graduatesCollection =
        FirebaseFirestore.instance.collection('graduates');

    // إنشاء استعلام (query) لجلب الخريجين حسب القسم، مع ترتيبهم حسب سنة التخرج (اختياري)
    final Query query = graduatesCollection
        .where('departmentId', isEqualTo: departmentId)
        .orderBy('graduationYear',
            descending: true); // الترتيب من الأحدث للأقدم

    // .snapshots() يستمع للتغييرات في الوقت الفعلي
    return query.snapshots().map((querySnapshot) {
      // تحويل الـ snapshots إلى قائمة من كائنات Graduate
      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Graduate.fromMap(data, doc.id);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('خريجو قسم - $departmentName'), // تحسين العنوان
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios_new), // أيقونة أفضل
        ),
      ),
      body: StreamBuilder<List<Graduate>>(
        // **تحسين 2: استخدام StreamBuilder**
        stream: getGraduatesStream(departmentId),
        builder: (context, snapshot) {
          // التعامل مع حالات التحميل والخطأ يبقى كما هو، وهو ممتاز
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            print(snapshot.error); // طباعة الخطأ للمساعدة في التصحيح
            return const Center(child: Text('حدث خطأ في تحميل البيانات'));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school_outlined, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'لا يوجد خريجون مضافون لهذا القسم بعد',
                    style: TextStyle(fontSize: 16, color: Colors.grey[700]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final graduates = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            itemCount: graduates.length,
            // **تحسين 3: استخدام separated لإضافة فواصل بين العناصر**
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final graduate = graduates[index];
              return Card(
                elevation: 4, // إضافة ظل للبطاقة
                shadowColor: Colors.teal.withOpacity(0.3),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: ListTile(
                    // **تحسين 4: تحسين تصميم ListTile**
                    leading: CircleAvatar(
                      radius: 30,
                      // backgroundColor: Colors.teal.withOpacity(0.1),
                      // هنا يمكنك استخدام graduate.imageUrl إذا كان لديك حقل لصورة الخريج
                      // child: graduate.imageUrl != null
                      //   ? ClipOval(child: Image.network(graduate.imageUrl!, fit: BoxFit.cover))
                      //   : Icon(Icons.person, color: Colors.teal, size: 30),
                      child: Icon(Icons.person_outline,
                          // color: Colors.teal,
                          size: 30),
                    ),
                    title: Text(
                      graduate.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        // color: Colors.teal,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Text(
                        "المعدل: ${graduate.gpa}",
                        // style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                    trailing: Chip(
                      label: Text(
                        "دفعة ${graduate.graduationYear.toString()}",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      // backgroundColor: Colors.teal,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
