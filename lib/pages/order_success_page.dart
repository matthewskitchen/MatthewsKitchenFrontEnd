import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'dart:async';
import 'home_page.dart';
import 'package:barakah_bites_app/main.dart'; // For primaryColor
import 'order_data.dart';

class OrderSuccessPage extends StatefulWidget {
  const OrderSuccessPage({super.key});

  @override
  State<OrderSuccessPage> createState() => _OrderSuccessPageState();
}

// Add TickerProviderStateMixin for the animation
class _OrderSuccessPageState extends State<OrderSuccessPage> with TickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 20));
    _confettiController.play(); // Start the confetti animation

    // Animation controller for the checkmark
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    // Bouncy-style animation
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut, // This curve gives the bouncy effect
    );

    // Start the animation after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _animationController.forward();
    });

    // Automatically navigate back home after a few seconds
    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        final userEmail = OrderData().userEmail;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => HomePage(userEmail: userEmail)),
          (route) => false,
        );
      }
    });
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose(); // Dispose the new controller
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: primaryColor,
      body: Stack(
        children: [
          // This aligns the confetti to the top center
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive, // Rain down
              shouldLoop: false,
              colors: const [
                Colors.green, Colors.blue, Colors.pink, Colors.orange, Colors.purple
              ],
            ),
          ),
          // The main content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Wrap the CircleAvatar with ScaleTransition
                ScaleTransition(
                  scale: _scaleAnimation,
                  child: const CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.check_rounded, color: Colors.green, size: 80),
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  'Yay, Ordered Successfully!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Your order will be delivered soon.',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
