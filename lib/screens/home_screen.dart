import 'package:flutter/material.dart';
import 'package:qrtrans/screens/receive_screen.dart';
import 'prepare_send_screen.dart';

/// The main/home screen of the app.
///
/// Uses [StatelessWidget] because this screen has no internal state —
/// it just displays two buttons and reacts to taps.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          // Center the buttons vertically and horizontally
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'What would you like to do?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 40),

            // ── Send Button ──────────────────────────────────────────────
            // Navigator.push() adds SendScreen on top of the navigation stack.
            // Pressing the device back button or our custom back button will
            // pop it off and return here automatically.
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const PrepareSendScreen()),
                );
              },
              icon: const Icon(Icons.send),
              label: const Text('Send'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),

            const SizedBox(height: 20),

            // ── Receive Button ───────────────────────────────────────────
            // Placeholder — wired up in a future step.
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ReceiveScreen()),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Receive'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(200, 56),
                textStyle: const TextStyle(fontSize: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}