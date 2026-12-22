import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_course/core/services/database_service.dart';
import 'package:firebase_course/features/auth/data/models/user_model.dart';
import 'package:firebase_course/features/auth/domain/entities/user_entity.dart';

class FirestoreService implements DatabaseService {
  FirebaseFirestore firestore = FirebaseFirestore.instance;
  @override
  Future<void> addData({
    required String path,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    await firestore.collection(path).doc(documentId).set(data);
  }

  Future<UserEntity> getData({
    required String path,
    required String uid,
  }) async {
    var data = await firestore.collection(path).doc(uid).get();
    return UserModel.fromJson(data.data() as Map<String, dynamic>);
  }
}
