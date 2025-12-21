// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:barakah_bites_app/main.dart';
// import 'package:barakah_bites_app/constants.dart'; // ✅ base URL
//
// import 'home_page.dart';
// import 'admin_home_page.dart';
// import 'otp_verification_page.dart';
// import 'order_data.dart';
// import 'forgot_reset_page.dart';
//
// class AuthPage extends StatefulWidget {
//   const AuthPage({super.key});
//
//   @override
//   State<AuthPage> createState() => _AuthPageState();
// }
//
// class _AuthPageState extends State<AuthPage> {
//   bool isLogin = true;
//   bool loading = false;
//
//   final TextEditingController emailCtrl = TextEditingController();
//   final TextEditingController passCtrl = TextEditingController();
//   final TextEditingController confirmCtrl = TextEditingController();
//
//   Future<void> submit() async {
//     final email = emailCtrl.text.trim();
//     final password = passCtrl.text.trim();
//     final confirmPassword = confirmCtrl.text.trim();
//
//     if (email.isEmpty || password.isEmpty) {
//       _showMessage("Email and Password are required");
//       return;
//     }
//
//     if (!isLogin && password != confirmPassword) {
//       _showMessage("Passwords do not match");
//       return;
//     }
//
//     if (mounted) {
//       setState(() => loading = true);
//     }
//
//     // ✅ Use AppConstants.baseUrl instead of apiBase
//     final Uri url = Uri.parse(
//       isLogin
//           ? "${AppConstants.baseUrl}/users/login"
//           : "${AppConstants.baseUrl}/users/register",
//     );
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({"email": email, "password": password}),
//       );
//
//       if (response.statusCode == 200) {
//         final responseBody = jsonDecode(response.body);
//
//         final String message =
//             responseBody['message'] ?? 'An unknown error occurred.';
//         final String role = responseBody['role'] ?? 'USER';
//         final int status = responseBody['status'] ?? 400;
//
//         _showMessage(message);
//
//         if (status == 200) {
//           if (!mounted) return;
//           if (isLogin) {
//             // LOGIN SUCCESS
//             if (role == 'ADMIN') {
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                     builder: (context) => const AdminHomePage()),
//               );
//             } else {
//               OrderData().setUserEmail(email);
//               Navigator.pushReplacement(
//                 context,
//                 MaterialPageRoute(
//                     builder: (context) => HomePage(userEmail: email)),
//               );
//             }
//           } else {
//             // REGISTER SUCCESS → SHOW OTP PAGE
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => OTPVerificationPage(email: email),
//               ),
//             );
//           }
//         }
//       } else {
//         _showMessage(
//           "Server Error: ${response.statusCode} - ${response.reasonPhrase}",
//         );
//       }
//     } catch (e) {
//       _showMessage("Network or Parsing Error: $e");
//     } finally {
//       if (mounted) {
//         setState(() => loading = false);
//       }
//     }
//   }
//
//   void _showMessage(String msg) {
//     if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(msg),
//           backgroundColor: primaryColor.withAlpha((255 * 0.9).round()),
//           behavior: SnackBarBehavior.floating,
//         ),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       // The background color is now handled by the global theme
//       body: SafeArea(
//         child: SingleChildScrollView(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 24.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               crossAxisAlignment: CrossAxisAlignment.stretch,
//               children: [
//                 SizedBox(height: MediaQuery.of(context).size.height * 0.1),
//                 Image.asset('assets/images/mk.png', height: 150),
//                 const SizedBox(height: 24),
//                 Text(
//                   isLogin ? 'Welcome Back!' : 'Create Account',
//                   textAlign: TextAlign.center,
//                   style: Theme.of(context)
//                       .textTheme
//                       .headlineSmall
//                       ?.copyWith(fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 8),
//                 Text(
//                   isLogin ? 'Login to continue' : 'Sign up to get started',
//                   textAlign: TextAlign.center,
//                   style: Theme.of(context).textTheme.bodyLarge,
//                 ),
//                 const SizedBox(height: 40),
//                 _buildTextField(emailCtrl, "Email Address"),
//                 const SizedBox(height: 16),
//                 _buildTextField(passCtrl, "Password", isObscure: true),
//                 if (isLogin)
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (context) => const ForgotResetPage(),
//                           ),
//                         );
//                       },
//                       child: const Text(
//                         'Forgot Password?',
//                         style: TextStyle(color: primaryColor),
//                       ),
//                     ),
//                   ),
//                 if (!isLogin) ...[
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     confirmCtrl,
//                     "Confirm Password",
//                     isObscure: true,
//                   ),
//                 ],
//                 const SizedBox(height: 24),
//                 ElevatedButton(
//                   onPressed: loading ? null : submit,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: primaryColor,
//                     padding: const EdgeInsets.symmetric(vertical: 16),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                   ),
//                   child: loading
//                       ? const SizedBox(
//                     height: 24,
//                     width: 24,
//                     child: CircularProgressIndicator(
//                       color: Colors.white,
//                     ),
//                   )
//                       : Text(
//                     isLogin ? "Login" : "Register",
//                     style: const TextStyle(
//                       fontSize: 18,
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 16),
//                 Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       isLogin
//                           ? "Don't have an account?"
//                           : "Already have an account?",
//                       style: Theme.of(context).textTheme.bodyMedium,
//                     ),
//                     TextButton(
//                       onPressed: () {
//                         setState(() {
//                           isLogin = !isLogin;
//                         });
//                       },
//                       child: Text(
//                         isLogin ? 'Register' : 'Login',
//                         style: const TextStyle(
//                           color: primaryColor,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//                 SizedBox(height: MediaQuery.of(context).size.height * 0.05),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField(
//       TextEditingController controller,
//       String label, {
//         bool isObscure = false,
//       }) {
//     return TextFormField(
//       controller: controller,
//       obscureText: isObscure,
//       decoration: InputDecoration(
//         labelText: label,
//         filled: true,
//         fillColor: Theme.of(context).inputDecorationTheme.fillColor,
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide.none,
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: primaryColor),
//         ),
//       ),
//     );
//   }
// }

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:barakah_bites_app/main.dart';
import 'package:barakah_bites_app/constants.dart';

import 'home_page.dart';
import 'admin_home_page.dart';
import 'otp_verification_page.dart';
import 'order_data.dart';
import 'forgot_reset_page.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool isLogin = true;
  bool loading = false;

  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();
  final TextEditingController confirmCtrl = TextEditingController();

  // 🔥 SAVE LOGIN SESSION
  Future<void> saveLoginSession(String email) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool("isLoggedIn", true);
    await prefs.setString("email", email);
  }

  Future<void> submit() async {
    final email = emailCtrl.text.trim();
    final password = passCtrl.text.trim();
    final confirmPassword = confirmCtrl.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage("Email and Password are required");
      return;
    }

    if (!isLogin && password != confirmPassword) {
      _showMessage("Passwords do not match");
      return;
    }

    if (mounted) setState(() => loading = true);

    final Uri url = Uri.parse(
      isLogin
          ? "${AppConstants.baseUrl}/users/login"
          : "${AppConstants.baseUrl}/users/register",
    );

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"email": email, "password": password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        final String message = data['message'] ?? 'An unknown error occurred.';
        final String role = data['role'] ?? 'USER';
        final int status = data['status'] ?? 400;

        _showMessage(message);

        if (status == 200) {
          if (!mounted) return;

          if (isLogin) {
            // LOGIN SUCCESS
            if (role == "ADMIN") {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (context) => const AdminHomePage(),
                ),
              );
              return;
            }

            // 🔥 Save session for USER
            await saveLoginSession(email);
            OrderData().setUserEmail(email);

            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => HomePage(userEmail: email),
              ),
            );
          } else {
            // REGISTER SUCCESS → GO TO OTP
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OTPVerificationPage(email: email),
              ),
            );
          }
        }
      } else {
        _showMessage("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      _showMessage("Network Error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: primaryColor.withOpacity(0.9),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(height: MediaQuery.of(context).size.height * 0.1),

              // Logo
              Image.asset('assets/images/mk.png', height: 150),

              const SizedBox(height: 24),

              Text(
                isLogin ? 'Welcome Back!' : 'Create Account',
                textAlign: TextAlign.center,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 8),

              Text(
                isLogin ? 'Login to continue' : 'Sign up to get started',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              const SizedBox(height: 40),

              _buildTextField(emailCtrl, "Email Address"),
              const SizedBox(height: 16),

              _buildTextField(passCtrl, "Password", isObscure: true),

              if (isLogin)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    child: const Text('Forgot Password?',
                        style: TextStyle(color: primaryColor)),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ForgotResetPage(),
                        ),
                      );
                    },
                  ),
                ),

              if (!isLogin) ...[
                const SizedBox(height: 16),
                _buildTextField(confirmCtrl, "Confirm Password",
                    isObscure: true),
              ],

              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: loading ? null : submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                  isLogin ? "Login" : "Register",
                  style: const TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isLogin
                        ? "Don't have an account?"
                        : "Already have an account?",
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() => isLogin = !isLogin);
                    },
                    child: Text(
                      isLogin ? 'Register' : 'Login',
                      style: const TextStyle(
                          color: primaryColor, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),

              SizedBox(height: MediaQuery.of(context).size.height * 0.05),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        bool isObscure = false,
      }) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Theme.of(context).cardColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor),
        ),
      ),
    );
  }
}

