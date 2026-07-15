class EntityRelationHelper {
  /// تحديد اسم الحقل الأب (مثل university_id أو collage_id) حسب نوع الكيان
  static String? getParentField(String collectionName) {
    switch (collectionName) {
      case 'colleges':
        return 'university_id';
      case 'departments':
        return 'college_id';
      default:
        return null;
    }
  }

  /// تحديد اسم المجموعة الأب (لأغراض التنقل أو الإسناد)
  static String? getParentCollection(String collectionName) {
    switch (collectionName) {
      case 'colleges':
        return 'universities';
      case 'departments':
        return 'colleges';
      default:
        return null;
    }
  }

  /// تحديد الدور المناسب للكيان
  static String getRole(String collectionName) {
    switch (collectionName) {
      case 'universities':
        return 'universityAdmin';
      case 'colleges':
        return 'facultyDean';
      case 'departments':
        return 'departmentHead';
      default:
        return 'user';
    }
  }

  static String getSingularEntityField(String collectionName) {
    if (collectionName.endsWith('s')) {
      return '${collectionName.substring(0, collectionName.length - 1)}_id';
    }
    return '${collectionName}_id';
  }
}
