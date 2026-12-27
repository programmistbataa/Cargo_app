import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:shared_preferences/shared_preferences.dart';
import 'db.dart';

class Auth extends ChangeNotifier {
  Auth(this.repo, this.prefs);
  final Repo repo;
  final SharedPreferences prefs;
  User? user;

  Future<void> restore() async {
    final id = prefs.getInt('uid');
    if (id != null && firebase_auth.FirebaseAuth.instance.currentUser != null) {
      user = await repo.userById(id);
    }
    if (user == null && id != null) await prefs.remove('uid');
  }

  Future<void> authenticate({
    required String phone,
    required String password,
    String? name,
  }) async {
    late User account;
    if (name != null) {
      if (phone == '99999999') {
        throw 'Туршилтын админы утсыг бүртгэх боломжгүй';
      }
      if (await repo.userByPhone(phone) != null) {
        throw 'Энэ утас бүртгэлтэй байна';
      }
    } else {
      account = await repo.login(phone, password);
    }

    final email = '$phone@cargo-app-e3cba.firebaseapp.com';
    try {
      await firebase_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      if (error.code == 'user-not-found' || error.code == 'invalid-credential') {
        try {
          await firebase_auth.FirebaseAuth.instance.createUserWithEmailAndPassword(
            email: email,
            password: password,
          );
        } on firebase_auth.FirebaseAuthException catch (createError) {
          if (createError.code != 'email-already-in-use') rethrow;
          await firebase_auth.FirebaseAuth.instance.signInWithEmailAndPassword(
            email: email,
            password: password,
          );
        }
      } else if (error.code == 'operation-not-allowed') {
        throw 'Firebase Console дээр Email/Password нэвтрэлтийг идэвхжүүлнэ үү';
      } else {
        rethrow;
      }
    }

    if (name != null) account = await repo.register(name, phone, password);
    await repo.syncProfile(account);
    if (account.isAdmin && !await repo.cloudProfileIsAdmin()) {
      throw 'Firebase Console-ийн Firestore users цуглуулгад админы UID-ийн role утгыг admin болгож тохируулна уу';
    }
    user = account;
    await prefs.setInt('uid', user!.id);
    notifyListeners();
  }

  Future<void> logout() async {
    await firebase_auth.FirebaseAuth.instance.signOut();
    await prefs.remove('uid');
    user = null;
    notifyListeners();
  }
}

class CargoList extends ChangeNotifier {
  CargoList(this.repo, this.user) {
    load();
  }
  final Repo repo;
  final User user;
  List<DbRow> items = [];
  bool loading = true;
  String? error;
  bool _disposed = false;

  Future<void> load() async {
    try {
      items = await repo.list(user);
      error = null;
    } catch (e) {
      error = '$e';
    }
    loading = false;
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
