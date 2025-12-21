// import 'package:barakah_bites_app/pages/auth_page.dart';
// import 'package:flutter/material.dart';
//
// void main() {
//   runApp(const MyApp());
// }
//
// const Color primaryColor = Color(0xFFFFA000);
//
// class MyApp extends StatefulWidget {
//   const MyApp({super.key});
//
//   static MyAppState? of(BuildContext context) =>
//       context.findAncestorStateOfType<MyAppState>();
//
//   @override
//   State<MyApp> createState() => MyAppState();
// }
//
// class MyAppState extends State<MyApp> {
//   bool isDarkMode = false;
//
//   void toggleTheme(bool isDark) {
//     setState(() {
//       isDarkMode = isDark;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'Mathews Kitchen',
//       debugShowCheckedModeBanner: false,
//
//       theme: ThemeData(
//         brightness: Brightness.light,
//         colorScheme: ColorScheme.fromSeed(seedColor: primaryColor, brightness: Brightness.light),
//         appBarTheme: const AppBarTheme(backgroundColor: primaryColor),
//       ),
//       darkTheme: ThemeData(
//         brightness: Brightness.dark,
//         colorScheme: ColorScheme.fromSeed(seedColor: primaryColor, brightness: Brightness.dark),
//         appBarTheme: AppBarTheme(backgroundColor: Colors.grey[850]),
//       ),
//       themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
//
//       home: const AuthPage(),
//     );
//   }
// }
//
//

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/auth_page.dart';
import 'pages/home_page.dart';

void main() {
  runApp(const MyApp());
}

const Color primaryColor = Color(0xFFFFA000);

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  static MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<MyAppState>();

  @override
  State<MyApp> createState() => MyAppState();
}

class MyAppState extends State<MyApp> {
  bool isDarkMode = false;
  bool isLoggedIn = false;
  String savedEmail = "";

  @override
  void initState() {
    super.initState();
    _loadLoginState();
  }

  // 🔥 loads saved login from SharedPreferences
  Future<void> _loadLoginState() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
      savedEmail = prefs.getString("email") ?? "";
    });
  }

  // Theme toggle (your original)
  void toggleTheme(bool isDark) {
    setState(() {
      isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mathews Kitchen',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(backgroundColor: primaryColor),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          brightness: Brightness.dark,
        ),
        appBarTheme: AppBarTheme(backgroundColor: Colors.grey[850]),
      ),

      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

      // 🔥 Auto-login handled here
      home: isLoggedIn
          ? HomePage(userEmail: savedEmail)
          : const AuthPage(),
    );
  }
}

