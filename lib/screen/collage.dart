import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_avatar/flutter_advanced_avatar.dart';
import 'package:flutter_application_1/controll/nav_controller.dart';
import 'package:flutter_application_1/model/modeldepartments.dart';
import 'package:flutter_application_1/model/modelresearch.dart';
import 'package:flutter_application_1/screen/graduatespage.dart';
import 'package:flutter_application_1/screen/researchpage.dart';
import 'package:get/get.dart';

class FacultiesPage extends StatefulWidget {
  const FacultiesPage({super.key});

  @override
  State<FacultiesPage> createState() => _FacultiesPageState();
}

class _FacultiesPageState extends State<FacultiesPage> {
  final navController = NavController();
  int?
      expandedFacultyIndex; // تتبع الكلية المفتوحة او لتحديد الكلية المفتوحة حاليًا (expand/collapse).
  final Map<String, bool> _expandedDepartments =
      {}; // لتخزين الأقسام المفتوحة لكل كلية.
  final Map<String, bool> _showFullDesc =
      {}; // تتبع حالة "قراءة المزيد" لكل قسم
  final Map<String, bool> _showFullFacultyDesc =
      {}; // تتبع حالة "قراءة المزيد" لكل كلية
  late Future<List<Faculty>>
      facultiesFuture; //المتغير الذي سيحمل الكليات من قاعدة البيانات أو من دالة fetch.
  List<Faculty> _allItems = [];
  List<Faculty> _filteredItems = [];
  String _query = '';
  bool _isLoading = true;

//عند تحميل الصفحة، يتم تحميل بيانات الكليات باستخدام دالة fetchFacultiesWithDepartments.
  @override
  void initState() {
    super.initState();
    _fetchAndSetData();
    facultiesFuture = fetchFaculties();
    navController.updateSearchFunction(_performSearch);
  }

  // **-- تعديل دالة البحث لتشمل الكليات والأقسام --**
  void _performSearch(String query) {
    if (!mounted) return;
    final lowerCaseQuery = query.toLowerCase();

    setState(() {
      _query = query;
      if (query.isEmpty) {
        _filteredItems = _allItems;
      } else {
        _filteredItems = _allItems.where((faculty) {
          // 1. البحث في اسم الكلية
          final facultyNameMatch =
              faculty.name.toLowerCase().contains(lowerCaseQuery);

          // 2. البحث في أسماء الأقسام التابعة للكلية
          final departmentNameMatch = faculty.departments
              .any((dept) => dept.name.toLowerCase().contains(lowerCaseQuery));

          // إرجاع الكلية إذا تطابق اسمها أو اسم أحد أقسامها
          return facultyNameMatch || departmentNameMatch;
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Faculty>>(
        future: facultiesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('حدث خطأ: ${snapshot.error}'));
          }
          final faculties = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(12.0),
            itemCount: faculties.length,
            itemBuilder: (context, index) {
              final faculty =
                  faculties[index]; //الحصول على بيانات الكلية الحالية.
              final isFacultyExpanded =
                  expandedFacultyIndex == index; //التحقق هل هذه الكلية مفتوحة.

              // خصائص النبذة التعريفية للكلية
              final facultyDesc = faculty.description ?? 'لا توجد نبذة متاحة.';
              final bool facultyNeedsReadMore = facultyDesc.length > 100;
              final bool facultyShowAll =
                  _showFullFacultyDesc[faculty.name] ?? false;
              final String facultyShortDesc = facultyNeedsReadMore
                  ? '${facultyDesc.substring(0, 100)}...'
                  : facultyDesc;

              return Card(
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: Colors.teal, width: 2),
                  borderRadius: BorderRadius.circular(14),
                ),
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                shadowColor: Colors.teal,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // عنوان الكلية
                    InkWell(
                      onTap: () {
                        setState(() {
                          expandedFacultyIndex =
                              isFacultyExpanded ? null : index;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            AdvancedAvatar(
                              size: 45,
                              image: AssetImage(faculty.imagePath),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              faculty.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              isFacultyExpanded
                                  ? Icons.keyboard_arrow_up
                                  : Icons.keyboard_arrow_down,
                              color: Colors.teal,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // النبذة التعريفية للكلية (فوق الأقسام)
                    if (isFacultyExpanded)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        child: Card(
                          elevation: 0,
                          margin: EdgeInsets.zero,
                          color: Colors.blue.shade50.withOpacity(0.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: BorderSide(
                                color: Colors.blue.shade200, width: 1),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  facultyShowAll
                                      ? facultyDesc
                                      : facultyShortDesc,
                                  maxLines: facultyShowAll ? null : 3,
                                  overflow: facultyShowAll
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                                if (facultyNeedsReadMore)
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _showFullFacultyDesc[faculty.name] =
                                              !facultyShowAll;
                                        });
                                      },
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(50, 30),
                                      ),
                                      child: Text(facultyShowAll
                                          ? 'إخفاء'
                                          : 'قراءة المزيد'),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    // الأقسام (تظهر فقط إذا الكلية مفتوحة)
                    if (isFacultyExpanded)
                      ...faculty.departments.map((deptDoc) {
                        final isExpanded =
                            _expandedDepartments[deptDoc.name] ?? false;
                        final desc =
                            deptDoc.description ?? 'لا توجد نبذة متاحة.';
                        final bool needsReadMore = desc.length > 100;
                        final bool showAll =
                            _showFullDesc[deptDoc.name] ?? false;
                        final String shortDescription = needsReadMore
                            ? '${desc.substring(0, 100)}...'
                            : desc;
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Divider(height: 24),
                            // عنوان القسم وزر الفتح
                            InkWell(
                              onTap: () {
                                setState(() {
                                  _expandedDepartments[deptDoc.name] =
                                      !isExpanded;
                                });
                              },
                              child: Row(
                                children: [
                                  Icon(
                                    isExpanded
                                        ? Icons.keyboard_arrow_down
                                        : Icons.keyboard_arrow_right,
                                    color: Colors.teal,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    deptDoc.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // تفاصيل القسم
                            if (isExpanded)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 8),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // النبذة التعريفية في Card مستقل
                                    Card(
                                      elevation: 0,
                                      margin: EdgeInsets.zero,
                                      color:
                                          Colors.blue.shade50.withOpacity(0.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                        side: BorderSide(
                                            color: Colors.blue.shade200,
                                            width: 1),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              showAll ? desc : shortDescription,
                                              maxLines: showAll ? null : 3,
                                              overflow: showAll
                                                  ? TextOverflow.visible
                                                  : TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 15,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            if (needsReadMore)
                                              Align(
                                                alignment: Alignment.centerLeft,
                                                child: TextButton(
                                                  onPressed: () {
                                                    setState(() {
                                                      _showFullDesc[deptDoc
                                                          .name] = !showAll;
                                                    });
                                                  },
                                                  style: TextButton.styleFrom(
                                                    padding: EdgeInsets.zero,
                                                    minimumSize:
                                                        const Size(50, 30),
                                                  ),
                                                  child: Text(showAll
                                                      ? 'إخفاء'
                                                      : 'قراءة المزيد'),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // الأزرار دائماً تظهر أسفل النبذة
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          ElevatedButton.icon(
                                              label: const Column(
                                                children: [
                                                  Icon(Icons.school),
                                                  Text('الخريجين'),
                                                ],
                                              ),
                                              onPressed: () {
                                                Get.to(() => GraduatesPage(
                                                      departmentId: deptDoc.id!,
                                                      departmentName:
                                                          deptDoc.name,
                                                      // graduates: graduates,
                                                    ));
                                              }),
                                          ElevatedButton.icon(
                                            label: const Column(
                                              children: [
                                                Icon(Icons.download),
                                                Text('الخطةالدراسية'),
                                              ],
                                            ),
                                            onPressed: () {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        'تحميل الخطة الدراسية${deptDoc.name}')),
                                              );
                                            },
                                          ),
                                          ElevatedButton.icon(
                                            label: const Column(
                                              children: [
                                                Icon(Icons.menu_book),
                                                Text('الأبحاث'),
                                              ],
                                            ),
                                            onPressed: () async {
                                              Get.to(() => ResearchPage(
                                                    departmentName:
                                                        deptDoc.name,
                                                    departmentId: deptDoc.id!,
                                                  ));
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        );
                      }),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

//   Future<List<Faculty>> fetchFaculties() async {
//     // final snapshot =
//     //     await FirebaseFirestore.instance.collection('colleges').get();
//     final departmentsSnapshot =
//         await FirebaseFirestore.instance.collection('departments').get();
//     final collegesSnapshot =
//         await FirebaseFirestore.instance.collection('colleges').get();
//     final allDepartments = departmentsSnapshot.docs.map((deptDoc) {
//       final data = deptDoc.data();
//       return Department.fromMap(data, deptDoc.id);
//     }).toList();

//     List<Faculty> faculties = [];

//     for (var college in collegesSnapshot.docs) {
//       final data = college.data();
//       final collegeId = college.id;
//       final facultyDepartments =
//           allDepartments.where((dept) => dept.collegeId == collegeId).toList();
//       faculties.add(
//           Faculty.fromMap(data, college.id, departments: facultyDepartments));
//     }
//     return faculties;
//   }

  Future<void> _fetchAndSetData() async {
    try {
      final faculties = await fetchFaculties();
      if (!mounted) return;
      setState(() {
        _allItems = faculties;
        _filteredItems = faculties;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
      print("Error in fetchAndSetData: $e");
      // يمكنك عرض رسالة خطأ هنا
    }
  }

  // **-- الدالة الجديدة والمحورية لجلب البيانات --**
  Future<List<Faculty>> fetchFaculties() async {
    // جلب الأقسام أولاً
    final departmentsSnapshot =
        await FirebaseFirestore.instance.collection('departments').get();
    final allDepartments = departmentsSnapshot.docs.map((deptDoc) {
      final data = deptDoc.data();
      return Department.fromMap(data, deptDoc.id);
    }).toList();

    // جلب الكليات
    final collegesSnapshot =
        await FirebaseFirestore.instance.collection('colleges').get();

    List<Faculty> faculties = [];

    // ربط الأقسام بكل كلية
    for (var college in collegesSnapshot.docs) {
      final data = college.data();
      final collegeId = college.id;
      final facultyDepartments =
          allDepartments.where((dept) => dept.collegeId == collegeId).toList();
      faculties.add(
          Faculty.fromMap(data, college.id, departments: facultyDepartments));
    }
    return faculties;
  }
}
