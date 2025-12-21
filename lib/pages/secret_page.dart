import 'package:flutter/material.dart';
import '../main.dart'; // for primaryColor

class SecretPage extends StatelessWidget {
  const SecretPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Secret Crew Page"),
        backgroundColor: primaryColor,
      ),
      body: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),

            const Text(
              "Matthews Kitchen Secret Founders",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),

            const SizedBox(height: 25),

            _buildName("Vamsi Patnaik"),
            _buildName("Naveen Kishore"),
            _buildName("Sowmya Sundari"),
            _buildName("Karun Kumar"),
            _buildName("Mahesh Patnaik"),
            _buildName("Sravani"),

            const SizedBox(height: 40),

            const Text(
              "Thank you for being part of this journey ❤️",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildName(String name) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Text(
        name,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }
}
