import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'db.dart';

class Auth extends ChangeNotifier {
  Auth(this.repo, this.prefs);
  final Repo repo;
  final SharedPreferences prefs;
  User? user;

  Future<void> restore() async {
    final id = prefs.getInt('uid');
    if (id != null) user = await repo.userById(id);
  }

  Future<void> signIn(Future<User> request) async {
    user = await request;
    await prefs.setInt('uid', user!.id);
    notifyListeners();
  }

  Future<void> logout() async {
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
