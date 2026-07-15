import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/severs/entity_relation_helper.dart';
import 'package:get/get.dart';

class AddAdminAndEntity extends StatelessWidget {
  final Map<String, TextEditingController> fields;
  final Map<String, dynamic>? extraData;
  final String title;
  final String collectionName;
  final bool isEditing;
  final String? docId;

  static var instance;
  const AddAdminAndEntity({
    super.key,
    required this.fields,
    required this.title,
    required this.collectionName,
    this.extraData,
    this.isEditing = false,
    this.docId,
    // required String role,
  });

  @override
  Widget build(BuildContext context) {
    // bool isLoading = false;
    return AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var entry in fields.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: TextField(
                  controller: entry.value,
                  decoration: InputDecoration(labelText: entry.key),
                ),
              ),
          ],
        ),
      ),
      actions: [
        ElevatedButton(
          onPressed: () => Get.back(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () async {
            await _addOrUpdateAdminEntity();
          },
          child: const Text('حفظ'),
        ),
      ],
    );
  }

  Future<void> _addOrUpdateAdminEntity() async {
    final firestore = FirebaseFirestore.instance;
    final auth = FirebaseAuth.instance;
    final data = {
      ...fields.map((key, controller) => MapEntry(key, controller.text)),
      ...?extraData,
    };
    final email = data['email'];
    final password = data['password'];
    final adminName = data['adminName'];

    if ((email?.isEmpty ?? true) || (password?.isEmpty ?? true)) {
      _showSuccessDialog('يرجى إدخال البريد وكلمة المرور');
      return;
    }
    final ref = firestore.collection(collectionName);

    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
    late String entityIdField = '${collectionName}Id';
    if (collectionName == 'universities') {
      entityIdField = 'universityId';
    } else if (collectionName == 'colleges') {
      entityIdField = 'collegeId';
    } else if (collectionName == 'departments') {
      entityIdField = 'departmentId';
    }
    User? newUser;
    try {
      if (!isEditing) {
        // التأكد من عدم تكرار البريد
        final emailQuery = await firestore
            .collection('users')
            .where('email', isEqualTo: email)
            .get();
        if (emailQuery.docs.isNotEmpty) {
          Get.back();
          _showFailureDialog('البريد مستخدم مسبقًا');
          return;
        }
      }
      if (isEditing) {
        // 1. تحميل معرف المستخدم المرتبط بالكيان
        final querySnapshot = await firestore
            .collection('users')
            .where(entityIdField, isEqualTo: docId)
            .limit(1)
            .get();

        if (querySnapshot.docs.isEmpty) {
          Get.back();
          _showFailureDialog('تعذر العثور على حساب الأدمن المرتبط');
          return;
        }

        final userDocRef = querySnapshot.docs.first.reference;

        // 2. إنشاء batch للتعديل
        final batch = firestore.batch();

        // تحديث بيانات الكيان
        final entityDocRef = firestore.collection(collectionName).doc(docId);
        try {
          batch.update(entityDocRef, data);
        } catch (e) {
          print(e.toString());
        }
        // batch.update(entityDocRef, data);

        // تحديث بيانات المستخدم المرتبط
        try {
          batch.update(
            userDocRef,
            {},
          );
        } catch (e) {
          print(e.toString());
        }
        // batch.update(userDocRef, {
        //   'email': email,
        //   'password': password,
        //   'username': adminName,
        // });

        await batch.commit();

        Get.back();
        _showSuccessDialog('تم التحديث بنجاح');
        return;
      }

      // ---------- إنشاء جديد ----------

      // 1. إنشاء المستخدم في Auth
      final userCredential = await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      newUser = userCredential.user;
      if (newUser == null) {
        _showFailureDialog("فشل إنشاء المستخدم");
        throw Exception("فشل إنشاء المستخدم");
      }

      // 2. إنشاء batch
      final batch = firestore.batch();

      // 3. إنشاء الكيان داخل batch
      final entityDoc = ref.doc(); // إنشاء doc يدويًا بدل add()
      final entityId = entityDoc.id;
      batch.set(entityDoc, data);

      // 4. إضافة المستخدم إلى Firestore وربطه بالكيان داخل batch
      final role = EntityRelationHelper.getRole(collectionName);
      final userDoc = firestore.collection('users').doc(newUser.uid);

      batch.set(
          userDoc,
          {
            'email': email,
            'username': adminName,
            'role': role,
            entityIdField: entityId,
            'password': password,
            'created_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));

      // 5. تنفيذ العمليات
      await batch.commit();

      Get.back();
      _showSuccessDialog(' تم الإضافة بنجاح');
    } catch (e) {
      // حذف المستخدم الذي تم إنشاؤه فقط عند الخطأ
      if (!isEditing && newUser != null) {
        try {
          await newUser.delete();
        } catch (_) {}
      }

      Get.back();
      _showFailureDialog('فشل العملية: $e');
    }
  }

  static Future<void> confirmDelete(firestore, collectionName, docId) async {
    // final entity = collectionName == 'universities'
    //     ? 'الجامعة'
    //     : collectionName == 'colleges'
    //         ? 'الكلية'
    //         : 'القسم';
    final confirmed = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text(
            'هل أنت متأكد أنك تريد حذف هذا الكيان ؟  سيتم حذف حساب الأدمن المرتبط أيضًا.'),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final firestore = FirebaseFirestore.instance;
      await deleteAdminAndEntity(firestore, docId!, collectionName);
    }
  }

  static Future<void> deleteAdminAndEntity(
    FirebaseFirestore firestore,
    String docId,
    String collectionName,
  ) async {
    // final firestore = FirebaseFirestore.instance;

    Get.dialog(const Center(child: CircularProgressIndicator()),
        barrierDismissible: false);

    final batch = firestore.batch(); // ← نستخدم Batch هنا

    try {
      // حذف الوثيقة الأصلية (الكيان نفسه)
      final mainDocRef = firestore.collection(collectionName).doc(docId);
      batch.delete(mainDocRef);

      final entityIdField = collectionName == 'universities'
          ? 'universityId'
          : collectionName == 'colleges'
              ? 'collegeId'
              : 'departmentId';

      // حذف المستخدمين المرتبطين بالكيان
      final userQuery = await firestore
          .collection('users')
          .where(entityIdField, isEqualTo: docId)
          .get();
      if (userQuery.docs.isNotEmpty) {
        for (final doc in userQuery.docs) {
          try {
            batch.delete(firestore.collection('users').doc(doc.id));
          } catch (e) {
            _showFailureDialog('❌ فشل حذف المستخدم: $e');
          }
        }
      }

      // حذف العناصر الفرعية:
      if (collectionName == 'universities') {
        final colleges = await firestore
            .collection('colleges')
            .where('universityId', isEqualTo: docId)
            .get();
        if (colleges.docs.isNotEmpty) {
          for (final college in colleges.docs) {
            try {
              deleteSubEntityInBatch(batch, college, 'colleges');
            } catch (e) {
              _showFailureDialog('❌ فشل حذف كلية: $e');
            }
          }
        }
      } else if (collectionName == 'colleges') {
        final departments = await firestore
            .collection('departments')
            .where('collegeId', isEqualTo: docId)
            .get();

        if (departments.docs.isNotEmpty) {
          for (final dept in departments.docs) {
            try {
              deleteSubEntityInBatch(batch, dept, 'departments');
            } catch (e) {
              _showFailureDialog('❌ فشل حذف قسم: $e');
            }
          }
        }
        final job = await firestore
            .collection('jobs')
            .where('collegeId', isEqualTo: docId)
            .get();
        if (job.docs.isNotEmpty) {
          for (final job in job.docs) {
            try {
              deleteSubEntityInBatch(batch, job, 'jobs');
            } catch (e) {
              _showFailureDialog('❌ فشل حذف وظيفة: $e');
            }
          }
        }
      } else if (collectionName == 'departments') {
        final grads = await firestore
            .collection('graduates')
            .where('departmentId', isEqualTo: docId)
            .get();
        if (grads.docs.isNotEmpty) {
          for (final grad in grads.docs) {
            try {
              batch.delete(firestore.collection('graduates').doc(grad.id));
            } catch (e) {
              _showFailureDialog('❌ فشل حذف خريج: $e');
            }
          }
        }

        final research = await firestore
            .collection('researches')
            .where('departmentId', isEqualTo: docId)
            .get();
        if (research.docs.isNotEmpty) {
          for (final res in research.docs) {
            try {
              batch.delete(firestore.collection('researches').doc(res.id));
            } catch (e) {
              _showFailureDialog('❌ فشل حذف بحث: $e');
            }

            // print('Deleting research: ${res.id}');
          }
        }
      }

      // تنفيذ كل عمليات الحذف دفعة واحدة
      await batch.commit();

      Get.back(); // إغلاق التحميل
      _showSuccessDialog('تم الحذف بنجاح');
      Get.back();
    } catch (e) {
      Get.back();
      _showFailureDialog('حدث خطأ أثناء الحذف: $e');
    }
  }

  static Future<void> deleteSubEntityInBatch(
      WriteBatch batch, QueryDocumentSnapshot doc, String subCollection) async {
    final firestore = FirebaseFirestore.instance;
    final docId = doc.id;

    // حذف الكيان نفسه
    batch.delete(firestore.collection(subCollection).doc(docId));

    // حذف المستخدم المرتبط إن وُجد
    final entityIdField = subCollection == 'colleges'
        ? 'collegeId'
        : subCollection == 'departments'
            ? 'departmentId'
            : null;

    if (entityIdField != null) {
      final userQuery = await firestore
          .collection('users')
          .where(entityIdField, isEqualTo: docId)
          .get();
      if (userQuery.docs.isNotEmpty) {
        for (final userDoc in userQuery.docs) {
          try {
            batch.delete(firestore.collection('users').doc(userDoc.id));
          } catch (e) {
            _showSuccessDialog('❌ فشل حذف المستخدم: $e');
          }
        }
      }
    }

    // حذف العناصر التابعة إذا كان قسم
    if (subCollection == 'departments') {
      // حذف الخريجين
      final graduateQuery = await firestore
          .collection('graduates')
          .where('departmentId', isEqualTo: docId)
          .get();
      if (graduateQuery.docs.isNotEmpty) {
        for (final grad in graduateQuery.docs) {
          try {
            batch.delete(firestore.collection('graduates').doc(grad.id));
          } catch (e) {
            _showSuccessDialog('❌ فشل حذف الخريج: $e');
          }
          // batch.delete(firestore.collection('graduates').doc(grad.id));
        }
      }

      // حذف الأبحاث
      final researchQuery = await firestore
          .collection('researches')
          .where('departmentId', isEqualTo: docId)
          .get();
      if (researchQuery.docs.isNotEmpty) {
        for (final res in researchQuery.docs) {
          try {
            batch.delete(firestore.collection('researches').doc(res.id));
          } catch (e) {
            _showSuccessDialog('❌ فشل حذف الابحاث: $e');
          }
        }
      }
    }
  }

  static void _showSuccessDialog(String message) {
    if (Get.isDialogOpen == true) Get.back();

    Get.dialog(
      AlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green),
            const SizedBox(width: 10),
            Expanded(child: Text(message, textAlign: TextAlign.center)),
          ],
        ),
      ),
      barrierDismissible: false,
    );

    Future.delayed(const Duration(seconds: 2), () {
      if (Get.isDialogOpen == true) Get.back();
    });
  }

  static void _showFailureDialog(String message) {
    Get.dialog(
      AlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 30),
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

  Future<bool?> showConfirmDialog(String title, String content) {
    return Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('إلغاء')),
          ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('تأكيد')),
        ],
      ),
    );
  }

  void _showLoading() {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );
  }

  void _hideLoading() {
    if (Get.isDialogOpen == true) Get.back();
  }
}
