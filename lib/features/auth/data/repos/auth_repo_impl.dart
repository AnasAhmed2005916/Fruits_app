import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_course/core/services/database_service.dart';
import 'package:firebase_course/core/utils/backend_endpoint.dart';
import 'package:flutter/foundation.dart';
import 'package:dartz/dartz.dart';
import 'package:firebase_course/core/errors/exceptions.dart';
import 'package:firebase_course/core/errors/failures.dart';
import 'package:firebase_course/core/services/firebase_auth_service.dart';
import 'package:firebase_course/features/auth/data/models/user_model.dart';
import 'package:firebase_course/features/auth/domain/entities/user_entity.dart';
import 'package:firebase_course/features/auth/domain/repos/auth_repo.dart';

class AuthRepoImpl extends AuthRepo {
  final FirebaseAuthService firebaseAuthService;
  final DatabaseService databaseService;
  AuthRepoImpl({
    required this.firebaseAuthService,
    required this.databaseService,
  });

  Future<Either<Failure, UserEntity>> createUserWithEmailAndPassword(
    String email,
    String password,
    String name,
  ) async {
    UserCredential? userCredential;

    try {
      userCredential = await firebaseAuthService.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = userCredential.user!;

      final userEntity = UserEntity(name: name, email: email, uId: user.uid);

      await addUserData(user: userEntity);

      return right(userEntity);
    } on CustomException catch (e, stackTrace) {
      debugPrint('Sign Up Error: ${e.message}');
      debugPrintStack(stackTrace: stackTrace);

      if (userCredential != null) {
        await _rollbackUser();
      }

      return left(ServerFailure(e.message));
    } catch (e, stackTrace) {
      debugPrint('Unexpected Sign Up Error: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (userCredential != null) {
        await _rollbackUser();
      }

      return left(
        ServerFailure('حدث خطأ أثناء إنشاء الحساب، برجاء المحاولة مرة أخرى'),
      );
    }
  }

  Future<Either<Failure, UserEntity>> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      final userCredential = await firebaseAuthService
          .signInWithEmailAndPassword(email: email, password: password);

      var userEntity = await getUserData(uid: userCredential.user!.uid);
      return right(UserModel.fromFirebaseUser(userCredential.user!));
    } on CustomException catch (e) {
      return left(ServerFailure(e.message));
    } catch (e) {
      debugPrint(
        'Exception in Auth Repo in signInWithEmailAndPassword Method : ${e.toString()}',
      );
      return left(ServerFailure('حدث خطأ ما الرجاء المحاولة مرة أخرى '));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> signInWithGoogle() async {
    try {
      final userCredential = await firebaseAuthService.signInWithGoogle();

      return right(UserModel.fromFirebaseUser(userCredential.user!));
    } on CustomException catch (e) {
      return left(ServerFailure(e.message));
    } catch (e) {
      debugPrint(
        'Exception in Auth Repo in signInWithGoogle Method : ${e.toString()}',
      );

      return left(ServerFailure('حدث خطأ ما الرجاء المحاولة مرة أخرى'));
    }
  }

  @override
  Future<void> addUserData({required UserEntity user}) async {
    await databaseService.addData(
      path: BackendEndpoint.addUserData,
      documentId: user.uId,
      data: user.toMap(),
    );
  }

  Future<void> _rollbackUser() async {
    try {
      await firebaseAuthService.deleteUser();
    } catch (e, stackTrace) {
      debugPrint('Rollback Error: $e');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<UserEntity> getUserData({required String uid}) async {
    var userData = await databaseService.getData(
      path: BackendEndpoint.getUserData,
      uid: uid,
    );
    return UserModel.fromJson(userData as Map<String, dynamic>);
  }
}
