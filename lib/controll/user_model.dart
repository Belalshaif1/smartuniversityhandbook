
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String username;
  final String email;
  final String role;
  final String? universityId;
  final String? collegeId;
  final String? departmentId;

  UserModel({required this.uid, required this.username, required this.email, required this.role, this.universityId, this.collegeId, this.departmentId});

  factory UserModel.fromSnap(DocumentSnapshot snap) {
    var data = snap.data() as Map<String, dynamic>;
    return UserModel(
      uid: snap.id,
      username: data['username'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'guest',
      universityId: data['universityId'],
      collegeId: data['collegeId'],
      departmentId: data['departmentId'],
    );
  }
}