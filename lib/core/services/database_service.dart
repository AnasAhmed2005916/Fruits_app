import 'package:firebase_course/features/auth/domain/entities/user_entity.dart';

abstract class DatabaseService {
  Future<void> addData({
    required String path,
    required String documentId,
    required Map<String, dynamic> data,
  });

  Future<UserEntity> getData({required String path, required String uid});
}
