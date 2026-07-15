import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/modelgraduates.dart';
import 'package:flutter_application_1/widget/my_button.dart'; // تأكد من إضافة MyButton.

class Addbutton {
  static void ShowCustomDilalog({
    required BuildContext context,
    required String title,
    required TextEditingController controller,
    required TextEditingController admin,
    required TextEditingController password,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        titlePadding: const EdgeInsets.symmetric(horizontal: 30),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Text Field for "Name collage"
            _buildTextField(controller, 'Name collage'),
            SizedBox(height: 5),
            // Text Field for "Admin Name"
            _buildTextField(admin, 'Admin Name'),
            SizedBox(height: 5),
            // Text Field for "Admin Password"
            _buildTextField(password, 'Admin Password', obscureText: true),
          ],
        ),
        actions: [
          Row(
            children: [
              // Save Button
              MyButton(
                color: Colors.blue,
                titel: 'Save',
                onpressed: () {
                  print(controller.text);
                  print(admin.text);
                  print(password.text);
                },
              ),
              Spacer(),
              // Cancel Button
              MyButton(
                color: Colors.red,
                titel: 'Cancel',
                onpressed: () {
                  // Navigator.pop(context);
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  // Create a reusable TextField widget
  static Widget _buildTextField(
      TextEditingController controller, String labelText,
      {bool obscureText = false}) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        labelText: labelText,
        contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.orange, width: 1),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.blue, width: 2),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    );
  }
}


class AddGraduateDialog extends StatefulWidget {
  final String departmentId;
  final Function(Graduate) onAdd;

  const AddGraduateDialog({
    super.key,
    required this.departmentId,
    required this.onAdd,
  });

  @override
  State<AddGraduateDialog> createState() => _AddGraduateDialogState();
}

class _AddGraduateDialogState extends State<AddGraduateDialog> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController gpaController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController emailController = TextEditingController();

  bool isSaving = false;

  Future<void> saveGraduate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);

    try {
      final docRef = FirebaseFirestore.instance.collection('graduates').doc();

      final newGraduate = Graduate(
  id: docRef.id,
  name: nameController.text.trim(),
  gpa: gpaController.text.trim(),
  graduationYear: yearController.text.trim(),
  email: emailController.text.trim(),
  departmentId: widget.departmentId,
  createdAt: DateTime.now(), // <-- تاريخ الإضافة
);
      await docRef.set(newGraduate.toMap());
      widget.onAdd(newGraduate);
      Navigator.of(context).pop(); // إغلاق النافذة بعد الإضافة
    } catch (e) {
      print("خطأ أثناء إضافة الخريج: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("حدث خطأ أثناء الإضافة")),
      );
    }

    setState(() => isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("إضافة خريج جديد"),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'الاسم'),
                validator: (value) => value!.isEmpty ? 'أدخل الاسم' : null,
              ),
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
                validator: (value) => value!.isEmpty ? 'أدخل البريد الإلكتروني' : null,
              ),
              TextFormField(
                controller: gpaController,
                decoration: const InputDecoration(labelText: 'المعدل'),
                validator: (value) => value!.isEmpty ? 'أدخل المعدل' : null,
              ),
              TextFormField(
                controller: yearController,
                decoration: const InputDecoration(labelText: 'سنة التخرج'),
                validator: (value) => value!.isEmpty ? 'أدخل سنة التخرج' : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isSaving ? null : () => Navigator.of(context).pop(),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: isSaving ? null : saveGraduate,
          child: isSaving
              ? const SizedBox(
                  width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
              : const Text('حفظ'),
        ),
      ],
    );
  }
}

class GraduateDialogManager extends StatelessWidget {
  final String dialogType;
  final Graduate graduate;
  final Function(Graduate) onSave;
  final VoidCallback onDelete;

  const GraduateDialogManager({
    required this.dialogType,
    required this.graduate,
    required this.onSave,
    required this.onDelete,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextEditingController nameController =
        TextEditingController(text: graduate.name);
    final TextEditingController idController =
        TextEditingController(text: graduate.id);
    final TextEditingController deptController =
        TextEditingController(text: graduate.departmentId);
    final TextEditingController gpaController =
        TextEditingController(text: graduate.gpa);
    final TextEditingController yearController =
        TextEditingController(text: graduate.graduationYear);
    final TextEditingController emailController =
        TextEditingController(text: graduate.email);

    return AlertDialog(
      title: Text(dialogType == 'edit' ? 'تعديل بيانات الخريج' : 'تأكيد الحذف'),
      content: dialogType == 'edit'
          ? Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                TextField(
                  controller: idController,
                  decoration: const InputDecoration(labelText: 'الرقم الجامعي'),
                ),
                TextField(
                  controller: deptController,
                  decoration: const InputDecoration(labelText: 'القسم'),
                ),
                TextField(
                  controller: gpaController,
                  decoration: const InputDecoration(labelText: 'المعدل'),
                ),
                TextField(
                  controller: yearController,
                  decoration: const InputDecoration(labelText: 'سنة التخرج'),
                ),
                TextField(
                  controller: emailController,
                  decoration:
                      const InputDecoration(labelText: 'البريد الإلكتروني'),
                ),
              ],
            )
          : const Text('هل أنت متأكد أنك تريد حذف هذا الخريج؟'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        ElevatedButton(
          onPressed: () {
            if (dialogType == 'edit') {
              onSave(Graduate(
                id: graduate.id,
                name: nameController.text,
                gpa: gpaController.text,
                graduationYear: yearController.text,
                email: emailController.text,
                departmentId: deptController.text, 
                createdAt: DateTime.now(),
              ));
            } else {
              onDelete();
            }
            Navigator.pop(context);
          },
          child: Text(dialogType == 'edit' ? 'حفظ' : 'حذف'),
        ),
      ],
    );
  }
}
