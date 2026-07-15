import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';

class DeleteHelper {
  static Future<void> confirmCascadeDelete({
    required BuildContext context,
    required String mainCollection,
    required String documentId,
    String title = 'تأكيد الحذف',
    String message = 'هل تريد حذف هذا العنصر وكل ما يرتبط به؟',
    List<CascadeDeleteRule> relatedDeletes = const [],
    VoidCallback? onDeleted,
  }) async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('إلغاء'),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context); // إغلاق مربع التأكيد
              final messenger = ScaffoldMessenger.of(context);

              // إظهار حوار "جاري الحذف"
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => const Center(
                  child: CircularProgressIndicator(),
                ),
              );

              try {
                // حذف البيانات المرتبطة
                for (var rule in relatedDeletes) {
                  final relatedDocs = await FirebaseFirestore.instance
                      .collection(rule.collection)
                      .where(rule.foreignKey, isEqualTo: documentId)
                      .get();

                  for (var doc in relatedDocs.docs) {
                    if (rule.storageField != null &&
                        doc.data().containsKey(rule.storageField)) {
                      final fileUrl = doc.get(rule.storageField!);
                      await _deleteFileFromStorage(fileUrl);
                    }
                    await doc.reference.delete();
                  }
                }

                // حذف المستند الأساسي
                final mainDocRef = FirebaseFirestore.instance
                    .collection(mainCollection)
                    .doc(documentId);
                final mainDoc = await mainDocRef.get();

                for (var rule in relatedDeletes) {
                  if (rule.applyToMainDoc &&
                      rule.storageField != null &&
                      mainDoc.data()!.containsKey(rule.storageField)) {
                    final fileUrl = mainDoc.get(rule.storageField!);
                    await _deleteFileFromStorage(fileUrl);
                  }
                }

                await mainDocRef.delete();

                Navigator.pop(context); // إغلاق مؤشر التحميل

                Get.defaultDialog(
                    title: 'تحذير',
                    titleStyle: const TextStyle(color: Colors.red),
                    content: const Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 40),
                        SizedBox(height: 10),
                        Text('تم حذف العنصر بنجاح'),
                      ],
                    ),
                    barrierDismissible: false);

                Future.delayed(const Duration(seconds: 2), () {
                  Get.back(); // يغلق الـ dialog
                });

                onDeleted?.call();
              } catch (e) {
                Navigator.pop(context); // إغلاق مؤشر التحميل
                Get.defaultDialog(
                    title: 'خطاء',
                    content: Text('حدث خطأ أثناء الحذف: $e'),
                    barrierDismissible: false);
                Future.delayed(const Duration(seconds: 2), () => Get.back());
              }
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }

  static Future<void> _deleteFileFromStorage(String fileUrl) async {
    try {
      final ref = FirebaseStorage.instance.refFromURL(fileUrl);
      await ref.delete();
    } catch (e) {
      print('فشل حذف الملف من Storage: $e');
      //  return SnackBar.content('فشل حذف الملف من Storage: $e');
    }
  }
}

class CascadeDeleteRule {
  final String collection;
  final String foreignKey;
  final String? storageField;
  final bool applyToMainDoc;

  const CascadeDeleteRule({
    required this.collection,
    required this.foreignKey,
    this.storageField,
    this.applyToMainDoc = false,
  });
}
