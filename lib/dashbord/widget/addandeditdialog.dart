import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class CustomFormDialog extends StatefulWidget {
  final String title;
  final String collectionName; // اسم مجموعة Firestore مثل 'graduates' أو 'jobs'
  final Map<String, TextEditingController> fields;
  final String? docId; // للتمييز بين إضافة وتعديل
  final String? existingFilePath;
  final VoidCallback? onSubmitted;
  final bool? isUplodefile;
  final Map<String, dynamic>?
      extraData; // بيانات إضافية مثل userId, collegeId...

  const CustomFormDialog({
    required this.title,
    required this.collectionName,
    required this.fields,
    this.docId,
    this.isUplodefile,
    this.existingFilePath,
    this.extraData,
    this.onSubmitted,
    super.key,
  });

  @override
  State<CustomFormDialog> createState() => _CustomFormDialogState();
}

class _CustomFormDialogState extends State<CustomFormDialog> {
  FirebaseFirestore firestore = FirebaseFirestore.instance;

  bool isLoading = false;
  String? selectedFilePath;
  bool isFetching = false;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    selectedFilePath = widget.existingFilePath;
    if (widget.docId != null) {
      _fetchExistingData();
    }
    isUploading = widget.isUplodefile ?? false;
  }

  /// دالة لعرض رسالة في الـ Snackbar
  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  void showSuccessDialog(String message) {
    Get.dialog(
      AlertDialog(
        content: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 30),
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

  Future<void> _fetchExistingData() async {
    setState(() => isFetching = true);

    try {
      final doc = await FirebaseFirestore.instance
          .collection(widget.collectionName)
          .doc(widget.docId)
          .get();
      final data = doc.data();
      if (data != null) {
        widget.fields.forEach((key, controller) {
          controller.text = data[key]?.toString() ?? '';
        });
        selectedFilePath = data['file']?.toString();
      }
    } catch (e) {
      debugPrint('خطأ في تحميل البيانات: $e');
    }
    setState(() => isFetching = false);
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'txt'],
    );
    if (result != null) {
      selectedFilePath = result.files.single.path;
      setState(() {});
    }
  }

  Future<void> _saveData() async {
    setState(() => isLoading = true);

    final data = {
      ...widget.fields.map((key, controller) => MapEntry(key, controller.text)),
      'file': selectedFilePath,
      ...?widget.extraData,
    };

    // Get.defaultDialog(
    //   title: 'يرجى الانتظار',
    //   titleStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
    //   content: const Column(
    //     children: [
    //       SizedBox(height: 10),
    //       CircularProgressIndicator(),
    //       SizedBox(height: 20),
    //       Text(
    //         'جاري تنفيذ العملية...',
    //         style: TextStyle(fontSize: 14),
    //       ),
    //     ],
    //   ),
    //   barrierDismissible: false, // يمنع إغلاق النافذة بالضغط خارجها
    // );

    try {
      final ref = FirebaseFirestore.instance.collection(widget.collectionName);
      if (widget.docId == null) {
        await ref.add({
          ...data,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        Get.back();
        showSuccessDialog('   تم الحفظ بنجاح');
      } else {
        await ref.doc(widget.docId).update({
          ...data,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        Get.back();
        showSuccessDialog(' تم التعديل بنجاح');
      }
    } catch (e) {
      showSuccessDialog('خطاء في حفظ البيانات: $e');
      //  showSuccessDialog('خطاء في حفظ البيانات');
    }

    widget.onSubmitted?.call();
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, textAlign: TextAlign.center),
      content: SingleChildScrollView(
        child: Column(
          children: [
            for (var entry in widget.fields.entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: TextField(
                  controller: entry.value,
                  maxLines: entry.key == 'description' ? 3 : 1,
                  decoration: InputDecoration(labelText: entry.key),
                ),
              ),
            if (isUploading) ...{
              ElevatedButton(
                onPressed: _pickFile,
                child: const Text('رفع مستند'),
              ),
              if (selectedFilePath != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'تم اختيار: ${selectedFilePath!.split('/').last}',
                    style: const TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
            }

            // if (isLoading)
            //   const Padding(
            //     padding: EdgeInsets.only(top: 12),
            //     child: CircularProgressIndicator(),
            //   ),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء')),
        ElevatedButton(
          onPressed: _saveData,
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : const Text('حفظ'),
        ),
      ],
    );
  }
}
