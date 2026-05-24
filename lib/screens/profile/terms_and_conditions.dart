import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class TermsAndConditions extends ConsumerWidget {
  const TermsAndConditions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Terms & Conditions"),
        centerTitle: true,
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
                  "Terms of Service",
                  style: textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                _section(
                  context,
                  "1. Acceptance of Terms",
                  "By accessing and using this application, you agree to be bound by these Terms and Conditions. If you do not agree, please refrain from using the service.",
                ),
                _section(
                  context,
                  "2. Business Eligibility",
                  "This app is intended for wholesale business transactions. Users must provide valid business documentation (GST/PAN) during the KYC process to access wholesale pricing.",
                ),
                _section(
                  context,
                  "3. Pricing & Orders",
                  "All prices are wholesale rates and are subject to change based on market conditions. Orders are subject to availability and confirmation by the warehouse.",
                ),
                _section(
                  context,
                  "4. Payments & Credit",
                  "Payments must be made via approved methods. Credit limits, if provided, are subject to business verification and timely repayment history.",
                ),
                _section(
                  context,
                  "5. Delivery & Shipping",
                  "Deliveries are made to the registered business address. Delivery timelines are estimates and may vary based on location and logistics.",
                ),
                _section(
                  context,
                  "6. Returns & Refunds",
                  "Returns are only accepted for damaged or incorrect items reported within the stipulated timeframe from the moment of delivery.",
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

  Widget _section(BuildContext context, String title, String body) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(
            body,
            style: textTheme.bodyMedium?.copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}
