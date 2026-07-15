import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/dashbord/table_collageData.dart';
// import 'package:flutter_application_1/dashbord/table_collegeData.dart';
import 'package:flutter_application_1/dashbord/managetostion.dart';
import 'package:get/get.dart';

class ManageUnvirsity extends StatefulWidget {
  final String universityId; // معرف الجامعة
  const ManageUnvirsity({super.key, required this.universityId});

  @override
  State<ManageUnvirsity> createState() => _ManageUnvirsityState();
}

class _ManageUnvirsityState extends State<ManageUnvirsity> {
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String universityName = '';
  int collegeCount = 0;
  int deartmentCount = 0;

  String adminName = '';
  String adminUid = '';
  bool isLoading = false;
  Future<int> getNumberOfColleges(String UniversityId) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('colleges')
        .where('universityId', isEqualTo: UniversityId)
        .get();

    for (var doc in snapshot.docs) {
      final collegeId = doc.id;
      final departmentsSnapshot = await FirebaseFirestore.instance
          .collection('departments')
          .where('collegeId', isEqualTo: collegeId)
          .get();
      deartmentCount += departmentsSnapshot.docs.length;
    }

    return snapshot.docs.length;
  }

  @override
  void initState() {
    super.initState();
    loaduniversityInfo();
  }

  Future<void> loaduniversityInfo() async {
    final doc = await FirebaseFirestore.instance
        .collection('universities')
        .doc(widget.universityId)
        .get();
    collegeCount = await getNumberOfColleges(widget.universityId);
    // deartmentCount = deartmentCount;
    if (doc.exists) {
      final data = doc.data()!;
      setState(() {
        universityName = data['universityName'] ?? '';
        _descController.text = data['description'] ?? '';
        // collegeCount = data['collegeCount'] ?? 0;
        // deartmentCount = data['deartmentCount'] ?? 0;
        adminName = data['adminName'] ?? '';
        _emailController.text = data['ُemail'] ?? '';
        adminUid = data['adminUid'] ?? '';
        isLoading = false;
      });
    }
  }

  Future<void> updateuniversityInfo() async {
    // تحديث بيانات الجامعة
    await FirebaseFirestore.instance
        .collection('universities')
        .doc(widget.universityId)
        .update({
      'description': _descController.text,
      'email': _emailController.text,
    });

    // تحديث بيانات حساب Firebase Auth إذا كان المستخدم الحالي هو العميد
    if (_passwordController.text.isNotEmpty &&
        FirebaseAuth.instance.currentUser?.uid == adminUid) {
      try {
        await FirebaseAuth.instance.currentUser!
            .updatePassword(_passwordController.text);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تغيير كلمة المرور: $e')),
        );
      }
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('تم التحديث بنجاح')));
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('صفحة ادارة الجامعة'),
        // backgroundColor: Colors.blue[200],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text('اسم الجامعة: $universityName',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('عدد الكليات: $collegeCount', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Text('عدد الاقسام: $deartmentCount',
                style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            Text(' رئيس الجامعة: $adminName', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            TextFormField(
              controller: _descController,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: 'وصف الجامعة', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                  labelText: 'البريد الإلكتروني', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(
                  labelText: 'كلمة المرور الجديدة (اختياري)',
                  border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: updateuniversityInfo,
              child: Text('تحديث المعلومات'),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Get.to(
                    () => CollegeTablePage(universityId: widget.universityId));
              },
              icon: Icon(Icons.account_tree),
              label: Text('إدارة الكليات'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Get.to(() => ManageTostion(universityId: widget.universityId));
              },
              icon: Icon(Icons.work),
              label: Text('إدارة الرسوم الدراسية'),
            ),
          ],
        ),
      ),
    );
  }
}
