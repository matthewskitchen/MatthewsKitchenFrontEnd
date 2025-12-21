// import 'dart:async';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
//
// import 'package:barakah_bites_app/main.dart';
// import 'auth_page.dart';
// import 'order_data.dart';
// import 'package:barakah_bites_app/constants.dart'; // 👈 contains AppConstants.baseUrl
//
// class OTPVerificationPage extends StatefulWidget {
//   final String email;
//
//   const OTPVerificationPage({super.key, required this.email});
//
//   @override
//   State<OTPVerificationPage> createState() => _OTPVerificationPageState();
// }
//
// class _OTPVerificationPageState extends State<OTPVerificationPage> {
//   final List<TextEditingController> otpControllers =
//   List.generate(6, (_) => TextEditingController());
//
//   int secondsLeft = 60;
//   bool canResend = false;
//   Timer? timer;
//   bool loading = false;
//
//   @override
//   void initState() {
//     super.initState();
//     debugPrint("✅ OTP page opened for email: ${widget.email}");
//     startTimer();
//   }
//
//   void startTimer() {
//     canResend = false;
//     secondsLeft = 60;
//
//     timer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (secondsLeft == 0) {
//         if (mounted) {
//           setState(() => canResend = true);
//         }
//         timer?.cancel();
//       } else {
//         if (mounted) {
//           setState(() => secondsLeft--);
//         }
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     for (var c in otpControllers) {
//       c.dispose();
//     }
//     timer?.cancel();
//     super.dispose();
//   }
//
//   String getOtp() {
//     return otpControllers.map((c) => c.text.trim()).join();
//   }
//
//   Future<void> verifyOtp() async {
//     final otp = getOtp();
//
//     if (otp.length != 6) {
//       showMsg("Enter full 6-digit OTP");
//       return;
//     }
//
//     if (mounted) {
//       setState(() => loading = true);
//     }
//
//     // 👇 using your Ngrok base URL from AppConstants
//     final url = Uri.parse("${AppConstants.baseUrl}/users/verify-otp");
//     debugPrint("🔗 VERIFY OTP URL: $url");
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({"email": widget.email, "otp": otp}),
//       );
//
//       debugPrint("📡 VERIFY OTP STATUS: ${response.statusCode}");
//       debugPrint("📦 VERIFY OTP BODY: ${response.body}");
//
//       Map<String, dynamic> data = {};
//       try {
//         data = jsonDecode(response.body);
//       } catch (_) {
//         showMsg("Server error: ${response.statusCode}");
//         return;
//       }
//
//       final message = data['message'] ?? "Something went wrong";
//       showMsg(message);
//
// // Only navigate if backend status is 200
//       if (data['status'] == 200) {
//         if (!mounted) return;
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const AuthPage()),
//         );
//       }
//     } catch (e) {
//       debugPrint("❌ VERIFY OTP ERROR: $e");
//       showMsg("Error: $e");
//     } finally {
//       if (mounted) {
//         setState(() => loading = false);
//       }
//     }
//   }
//
//   Future<void> resendOtp() async {
//     if (!canResend) return;
//
//     final url = Uri.parse("${AppConstants.baseUrl}/users/resend-otp");
//     debugPrint("🔗 RESEND OTP URL: $url");
//
//     try {
//       final response = await http.post(
//         url,
//         headers: {"Content-Type": "application/json"},
//         body: jsonEncode({"email": widget.email}),
//       );
//
//       debugPrint("📡 RESEND OTP STATUS: ${response.statusCode}");
//       debugPrint("📦 RESEND OTP BODY: ${response.body}");
//
//       Map<String, dynamic> data = {};
//       try {
//         data = jsonDecode(response.body);
//       } catch (_) {
//         showMsg("Server error: ${response.statusCode}");
//         return;
//       }
//
//       final message = data['message'] ?? "Something went wrong";
//       showMsg(message);
//
//       if (mounted) {
//         startTimer();
//       }
//     } catch (e) {
//       debugPrint("❌ RESEND OTP ERROR: $e");
//       showMsg("Error: $e");
//     }
//   }
//
//   void showMsg(String msg) {
//     if (!mounted) return;
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(msg),
//         backgroundColor: primaryColor.withAlpha((255 * 0.9).round()),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: SafeArea(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               const SizedBox(height: 30),
//
//               // LOGO
//               Image.asset('assets/images/mk.png', height: 120),
//
//               const SizedBox(height: 20),
//
//               Text(
//                 "Verify your Email",
//                 style: Theme.of(context)
//                     .textTheme
//                     .headlineSmall
//                     ?.copyWith(fontWeight: FontWeight.bold),
//               ),
//               const SizedBox(height: 10),
//
//               Text(
//                 "Enter the 6-digit OTP sent to\n${widget.email}",
//                 textAlign: TextAlign.center,
//                 style: Theme.of(context).textTheme.bodyLarge,
//               ),
//
//               const SizedBox(height: 30),
//
//               // OTP BOXES
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: List.generate(6, (index) {
//                   return SizedBox(
//                     width: 45,
//                     child: TextField(
//                       controller: otpControllers[index],
//                       maxLength: 1,
//                       keyboardType: TextInputType.number,
//                       textAlign: TextAlign.center,
//                       style: const TextStyle(
//                           fontSize: 22, fontWeight: FontWeight.bold),
//                       decoration: InputDecoration(
//                         counterText: "",
//                         filled: true,
//                         fillColor:
//                         Theme.of(context).inputDecorationTheme.fillColor,
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(
//                               color: primaryColor, width: 2),
//                         ),
//                       ),
//                       onChanged: (value) {
//                         if (value.isNotEmpty && index < 5) {
//                           FocusScope.of(context).nextFocus();
//                         }
//                       },
//                     ),
//                   );
//                 }),
//               ),
//
//               const SizedBox(height: 30),
//
//               // VERIFY BUTTON
//               ElevatedButton(
//                 onPressed: loading ? null : verifyOtp,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: primaryColor,
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 90, vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: loading
//                     ? const CircularProgressIndicator(color: Colors.white)
//                     : const Text(
//                   "Verify OTP",
//                   style: TextStyle(
//                       fontSize: 18,
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold),
//                 ),
//               ),
//
//               const SizedBox(height: 20),
//
//               // TIMER + RESEND
//               canResend
//                   ? TextButton(
//                 onPressed: resendOtp,
//                 child: const Text(
//                   "Resend OTP",
//                   style: TextStyle(
//                       color: primaryColor,
//                       fontWeight: FontWeight.bold),
//                 ),
//               )
//                   : Text(
//                 "Resend available in $secondsLeft seconds",
//                 style: Theme.of(context)
//                     .textTheme
//                     .bodyMedium
//                     ?.copyWith(color: Colors.grey[700]),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:barakah_bites_app/main.dart';
import 'auth_page.dart';
import 'order_data.dart';
import 'package:barakah_bites_app/constants.dart'; // 👈 base URL

class OTPVerificationPage extends StatefulWidget {
  final String email;

  const OTPVerificationPage({super.key, required this.email});

  @override
  State<OTPVerificationPage> createState() => _OTPVerificationPageState();
}

class _OTPVerificationPageState extends State<OTPVerificationPage> {
  final List<TextEditingController> otpControllers =
  List.generate(6, (_) => TextEditingController());

  int secondsLeft = 60;
  bool canResend = false;
  Timer? timer;
  bool loading = false;

  @override
  void initState() {
    super.initState();
    debugPrint("✅ OTP page opened for email: ${widget.email}");
    startTimer();
  }

  void startTimer() {
    canResend = false;
    secondsLeft = 60;

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft == 0) {
        if (mounted) setState(() => canResend = true);
        timer?.cancel();
      } else {
        if (mounted) setState(() => secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    for (var c in otpControllers) {
      c.dispose();
    }
    timer?.cancel();
    super.dispose();
  }

  String getOtp() {
    return otpControllers.map((c) => c.text.trim()).join();
  }

  Future<void> verifyOtp() async {
    final otp = getOtp();

    if (otp.length != 6) {
      showMsg("Enter full 6-digit OTP");
      return;
    }

    setState(() => loading = true);

    final url = Uri.parse("${AppConstants.baseUrl}/users/verify-otp");
    debugPrint("🔗 VERIFY OTP URL: $url");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email, "otp": otp}),
      );

      debugPrint("📡 VERIFY OTP STATUS: ${response.statusCode}");
      debugPrint("📦 VERIFY OTP BODY: ${response.body}");

      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        showMsg("Server error: ${response.statusCode}");
        return;
      }

      final message = data['message'] ?? "Something went wrong";
      showMsg(message);

      if (data['status'] == 200) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const AuthPage()),
        );
      }
    } catch (e) {
      debugPrint("❌ VERIFY OTP ERROR: $e");
      showMsg("Error: $e");
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> resendOtp() async {
    if (!canResend) return;

    final url = Uri.parse("${AppConstants.baseUrl}/users/resend-otp");
    debugPrint("🔗 RESEND OTP URL: $url");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": widget.email}),
      );

      debugPrint("📡 RESEND OTP STATUS: ${response.statusCode}");
      debugPrint("📦 RESEND OTP BODY: ${response.body}");

      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        showMsg("Server error: ${response.statusCode}");
        return;
      }

      final message = data['message'] ?? "Something went wrong";
      showMsg(message);

      startTimer();
    } catch (e) {
      debugPrint("❌ RESEND OTP ERROR: $e");
      showMsg("Error: $e");
    }
  }

  void showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: primaryColor.withAlpha((255 * 0.9).round()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 30),

              // LOGO
              Image.asset('assets/images/mk.png', height: 120),

              const SizedBox(height: 20),

              Text(
                "Verify your Email",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Text(
                "Enter the 6-digit OTP sent to\n${widget.email}",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),

              const SizedBox(height: 8),

              // ⭐ ADDING SPAM NOTE HERE ⭐
              Text(
                "📩 Didn’t receive the OTP? Check your Spam / Junk folder.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.red.shade400,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 30),

              // OTP BOXES
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 45,
                    child: TextField(
                      controller: otpControllers[index],
                      maxLength: 1,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        counterText: "",
                        filled: true,
                        fillColor:
                        Theme.of(context).inputDecorationTheme.fillColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                          const BorderSide(color: primaryColor, width: 2),
                        ),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty && index < 5) {
                          FocusScope.of(context).nextFocus();
                        }
                      },
                    ),
                  );
                }),
              ),

              const SizedBox(height: 30),

              ElevatedButton(
                onPressed: loading ? null : verifyOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor,
                  padding:
                  const EdgeInsets.symmetric(horizontal: 90, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                  "Verify OTP",
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              canResend
                  ? TextButton(
                onPressed: resendOtp,
                child: const Text(
                  "Resend OTP",
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              )
                  : Text(
                "Resend available in $secondsLeft seconds",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: Colors.grey[700]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

