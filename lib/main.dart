import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_screen.dart';
import 'db.dart';
import 'detail_screen.dart';
import 'firebase_options.dart';
import 'home_screen.dart';
import 'rules.dart';
import 'state.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  final auth = Auth(await Repo.open(), await SharedPreferences.getInstance());
  await auth.restore();

  Widget home() => ChangeNotifierProvider(
      create: (c) => CargoList(auth.repo, auth.user!),
      child: const HomeScreen());
  GoRoute homeRoute(String path) =>
      GoRoute(path: path, builder: (c, s) => home(), routes: [
        GoRoute(
            path: 'cargo/:id',
            builder: (c, s) =>
                DetailScreen(int.tryParse(s.pathParameters['id']!) ?? -1)),
      ]);

  final router = GoRouter(
    initialLocation: '/login',
    refreshListenable: auth,
    redirect: (c, s) => redirectFor(auth.user?.isAdmin, s.uri.path),
    routes: [
      GoRoute(path: '/login', builder: (c, s) => const AuthScreen()),
      GoRoute(
          path: '/register',
          builder: (c, s) => const AuthScreen(register: true)),
      homeRoute('/user'),
      homeRoute('/admin'),
    ],
  );
  runApp(ChangeNotifierProvider.value(
      value: auth,
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: CargoTheme.dark,
        routerConfig: router,
      )));
}
