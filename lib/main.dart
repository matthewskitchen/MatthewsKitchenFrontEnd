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

void main() async {
  // 🔴 REQUIRED for Flutter Web async init
  WidgetsFlutterBinding.ensureInitialized();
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

  /// 🔥 Load login state safely (WEB + MOBILE)
  Future<void> _loadLoginState() async {
    final prefs = await SharedPreferences.getInstance();
    isLoggedIn = prefs.getBool("isLoggedIn") ?? false;
    savedEmail = prefs.getString("email") ?? "";
  }

  /// Theme toggle
  void toggleTheme(bool isDark) {
    setState(() {
      isDarkMode = isDark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _loadLoginState(),
      builder: (context, snapshot) {
        // 🔄 Loading state (VERY IMPORTANT for Web)
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          );
        }

        return MaterialApp(
          title: 'Mathews Kitchen',
          debugShowCheckedModeBanner: false,

          theme: ThemeData(
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              brightness: Brightness.light,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: primaryColor,
            ),
          ),

          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: primaryColor,
              brightness: Brightness.dark,
            ),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.grey.shade900,
            ),
          ),

          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

          // 🔥 Auto-login works safely on Web now
          home: isLoggedIn
              ? HomePage(userEmail: savedEmail)
              : const AuthPage(),
        );
      },
    );
  }
}
