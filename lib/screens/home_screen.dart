import 'package:flutter/material.dart';
import 'package:ocr/screens/screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text("OCR Scanner"), backgroundColor: Colors.teal,),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Select Document Type",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            _buildMenuButton(
              context,
              title: "Card Scanner",
              icon: Icons.credit_card,
              mode: ScanMode.card,
              color: Colors.deepPurple,
            ),
            const SizedBox(height: 20),
            _buildMenuButton(
              context,
              title: "Passbook Scanner",
              icon: Icons.account_balance,
              mode: ScanMode.passbook,
              color: Colors.blueAccent,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuButton(BuildContext context,
      {required String title, required IconData icon, required ScanMode mode, required Color color}) {
    return SizedBox(
      width: double.infinity,
      height: 80,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ScannerScreen(initialMode: mode),
            ),
          );
        },
        icon: Icon(icon, size: 30),
        label: Text(title, style: const TextStyle(fontSize: 18)),
      ),
    );
  }
}