import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:barakah_bites_app/main.dart';
import 'auth_page.dart';

const String apiBase = 'http://10.0.2.2:8081';

class ForgotResetPage extends StatefulWidget {
  const ForgotResetPage({super.key});

  @override
  State<ForgotResetPage> createState() => _ForgotResetPageState();
}

class _ForgotResetPageState extends State<ForgotResetPage> {
  final TextEditingController emailCtrl = TextEditingController();
  final List<TextEditingController> otpBoxes =
  List.generate(6, (_) => TextEditingController());

  final TextEditingController newPassCtrl = TextEditingController();
  final TextEditingController confirmCtrl = TextEditingController();

  bool loading = false;
  int step = 1;

  // -----------------------------
  // SEND OTP
  // -----------------------------
  Future<void> sendOtp() async {
    final email = emailCtrl.text.trim();

    if (email.isEmpty) {
      toast("Enter email");
      return;
    }

    setState(() => loading = true);

    try {
      final res = await http.post(
        Uri.parse("$apiBase/users/forgot-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email}),
      );

      final data = jsonDecode(res.body);

      if (data["status"] == 200) {
        toast("OTP sent to email");
        setState(() => step = 2);
      } else {
        toast(data["message"]);
      }
    } catch (e) {
      toast("Network Error: $e");
    }

    setState(() => loading = false);
  }

  String get otpValue => otpBoxes.map((c) => c.text.trim()).join();

  // -----------------------------
  // VERIFY OTP
  // -----------------------------
  Future<void> verifyOtp() async {
    if (otpValue.length != 6) {
      toast("Enter full OTP");
      return;
    }

    setState(() => loading = true);

    try {
      final res = await http.post(
        Uri.parse("$apiBase/users/verify-reset-otp"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": emailCtrl.text.trim(),
          "otp": otpValue,
        }),
      );

      final data = jsonDecode(res.body);

      if (data["status"] == 200) {
        toast("OTP Verified");
        setState(() => step = 3);
      } else {
        toast(data["message"]);
      }
    } catch (e) {
      toast("Error: $e");
    }

    setState(() => loading = false);
  }

  // -----------------------------
  // RESET PASSWORD
  // -----------------------------
  Future<void> resetPassword() async {
    final pass = newPassCtrl.text.trim();
    final confirm = confirmCtrl.text.trim();

    if (pass.isEmpty || confirm.isEmpty) {
      toast("Fill all fields");
      return;
    }

    if (pass != confirm) {
      toast("Passwords do not match");
      return;
    }

    setState(() => loading = true);

    try {
      final res = await http.post(
        Uri.parse("$apiBase/users/reset-password"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": emailCtrl.text.trim(),
          "otp": otpValue,
          "newPassword": pass,
        }),
      );

      final data = jsonDecode(res.body);

      if (data["status"] == 200) {
        toast("Password reset successful!");

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const AuthPage()),
              (_) => false,
        );
      } else {
        toast(data["message"]);
      }
    } catch (e) {
      toast("Error: $e");
    }

    setState(() => loading = false);
  }

  // -----------------------------
  // UI HELPERS
  // -----------------------------
  void toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: primaryColor),
    );
  }

  Widget input(String label, TextEditingController c, {bool obscure = false}) {
    return TextField(
      controller: c,
      obscureText: obscure,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Theme.of(context).inputDecorationTheme.fillColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: primaryColor),
        ),
      ),
    );
  }

  Widget otpUI() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        6,
            (i) => SizedBox(
          width: 48,
          height: 48,
          child: TextField(
            controller: otpBoxes[i],
            maxLength: 1,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            style: Theme.of(context).textTheme.titleLarge,
            decoration: InputDecoration(
              counterText: "",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor),
              ),
            ),
            onChanged: (v) {
              if (v.isNotEmpty && i < 5) {
                FocusScope.of(context).nextFocus();
              }
              if (v.isEmpty && i > 0) {
                FocusScope.of(context).previousFocus();
              }
            },
          ),
        ),
      ),
    );
  }

  // -----------------------------
  // SCREENS
  // -----------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(step == 1
            ? "Forgot Password"
            : step == 2
            ? "Verify OTP"
            : "Reset Password"),
        backgroundColor: primaryColor,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: step == 1
              ? emailScreen()
              : step == 2
              ? otpScreen()
              : passwordScreen(),
        ),
      ),
    );
  }

  Widget emailScreen() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Forgot Your Password?",
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          "Enter your email address and we will send you an OTP to reset your password.",
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        input("Email Address", emailCtrl),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: loading ? null : sendOtp,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: loading
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          )
              : const Text("Send OTP", style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget otpScreen() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Enter Verification Code",
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          "Enter the 6-digit code sent to${emailCtrl.text}",
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        otpUI(),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: loading ? null : verifyOtp,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: loading
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          )
              : const Text("Verify OTP", style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }

  Widget passwordScreen() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          "Create New Password",
          style: Theme.of(context)
              .textTheme
              .headlineSmall
              ?.copyWith(fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          "Your new password must be different from previously used passwords.",
          style: Theme.of(context).textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        input("New Password", newPassCtrl, obscure: true),
        const SizedBox(height: 16),
        input("Confirm Password", confirmCtrl, obscure: true),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: loading ? null : resetPassword,
          style: ElevatedButton.styleFrom(
            backgroundColor: primaryColor,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: loading
              ? const SizedBox(
            height: 24,
            width: 24,
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 3,
            ),
          )
              : const Text("Reset Password", style: TextStyle(fontSize: 16)),
        ),
      ],
    );
  }
}