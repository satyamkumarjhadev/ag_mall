import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class Privacypolicyscreen extends ConsumerStatefulWidget {
  const Privacypolicyscreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _PrivacypolicyscreenState();
}

class _PrivacypolicyscreenState extends ConsumerState<Privacypolicyscreen> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Privacy Policy"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Privacy Policy",
                  style: textTheme.titleLarge,
                ),
                const SizedBox(height: 12),

                _section(
                  context,
                  "Information We Collect",
                  "We collect basic user information such as name, phone number, "
                      "delivery address, and order details to provide better services.",
                ),

                _section(
                  context,
                  "How We Use Data",
                  "Your information is used for order processing, delivery tracking, "
                      "notifications, and improving app performance.",
                ),

                _section(
                  context,
                  "Security",
                  "We protect your data using secure servers, encryption, and "
                      "modern authentication practices.",
                ),

                _section(
                  context,
                  "Third-Party Services",
                  "We may use trusted services like payment gateways and analytics "
                      "tools to enhance functionality.",
                ),

                _section(
                  context,
                  "Contact Us",
                  "If you have any questions, please contact our support team.",
                ),

                const SizedBox(height: 20),

                Center(
                  child: Text(
                    "Last updated: 2026",
                    style: textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Reusable section widget
  Widget _section(BuildContext context, String title, String body) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(body, style: textTheme.bodyMedium),
        ],
      ),
    );
  }
}
