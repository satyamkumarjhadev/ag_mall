import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:sure_wholesaler/core/routing/app_routes.dart';
import 'package:sure_wholesaler/features/business_kyc/models/business_kyc_model.dart';
import 'package:sure_wholesaler/features/business_kyc/providers/business_kyc_providers.dart';

class KycStatusScreen extends ConsumerWidget {
  const KycStatusScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      return const Scaffold(
        body: Center(child: Text('Not logged in')),
      );
    }

    final kycAsync = ref.watch(businessKycByUserIdProvider(uid));

    return kycAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('KYC Status')),
        body: Center(child: Text('Error: $error')),
      ),
      data: (kyc) {
        return Scaffold(
          appBar: AppBar(title: const Text('KYC Status'), centerTitle: true),
          body: kyc == null
              ? _buildNoKycBody(context)
              : KycStatusScreenContent(kyc: kyc),
        );
      },
    );
  }

  Widget _buildNoKycBody(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.info_outline, size: 72, color: Colors.blue),
          const SizedBox(height: 24),
          const Text(
            'No KYC record found yet.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text(
            'Start the business KYC process to get your account verified. Status updates will appear here automatically once submitted.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => context.push(AppRoutes.kycStepper),
              child: const Text('Start KYC'),
            ),
          ),
        ],
      ),
    );
  }
}

class KycStatusScreenContent extends StatelessWidget {
  final BusinessKycModel kyc;

  const KycStatusScreenContent({super.key, required this.kyc});

  @override
  Widget build(BuildContext context) {
    final status = kyc.verification.kycStatus;
    final submittedAt = kyc.verification.submittedAt;
    final updatedAt = kyc.updatedAt;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 24),
          _buildStatusIcon(status),
          const SizedBox(height: 24),
          Text(
            _statusTitle(status),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            _statusMessage(status),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Live updates are shown automatically from Firestore.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
          const SizedBox(height: 20),
          _buildTimeCard(submittedAt, updatedAt),
          const SizedBox(height: 20),
          _buildSummaryCard(),
          const SizedBox(height: 20),
          if (status == KycStatus.rejected) ...[
            _buildRejectionCard(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => context.go(AppRoutes.kycStepper),
                child: const Text('Resubmit KYC'),
              ),
            ),
          ],
          if (status == KycStatus.approved) ...[
            _buildApprovedInfoCard(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () => context.pop(),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
          if (status == KycStatus.pending) ...[
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton(
                onPressed: () => context.pop(),
                child: const Text('Back to Profile'),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIcon(String status) {
    switch (status) {
      case KycStatus.approved:
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.verified_rounded,
              size: 84, color: Colors.green.shade700),
        );
      case KycStatus.rejected:
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.red.shade50,
            shape: BoxShape.circle,
          ),
          child:
              Icon(Icons.cancel_rounded, size: 84, color: Colors.red.shade700),
        );
      default:
        return Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.hourglass_top_rounded,
              size: 84, color: Colors.orange),
        );
    }
  }

  Widget _buildTimeCard(Timestamp? submittedAt, Timestamp? updatedAt) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Timeline',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            _timeRow('Submitted', submittedAt),
            const SizedBox(height: 8),
            _timeRow('Last updated', updatedAt),
          ],
        ),
      ),
    );
  }

  Widget _timeRow(String label, Timestamp? timestamp) {
    final value = timestamp == null
        ? 'Not available'
        : DateFormat.yMMMd().add_jm().format(timestamp.toDate());

    return Row(
      children: [
        Expanded(
          child: Text(label,
              style: const TextStyle(fontSize: 14, color: Colors.black54)),
        ),
        Text(value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSummaryCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('KYC Summary',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            _detailRow('Business', kyc.identity.businessName),
            _detailRow('Owner', kyc.identity.ownerName),
            _detailRow('GST', kyc.legalDocuments.gstNumber),
            _detailRow('PAN', kyc.legalDocuments.panNumber),
            _detailRow('City', '${kyc.address.city}, ${kyc.address.state}'),
          ],
        ),
      ),
    );
  }

  Widget _buildRejectionCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rejection reason',
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                    fontSize: 15)),
            const SizedBox(height: 12),
            Text(
              kyc.verification.rejectionReason ??
                  'Your submission was rejected. Please resubmit with corrected details.',
              style: TextStyle(color: Colors.red.shade800, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildApprovedInfoCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Verified Business',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 12),
            _detailRow('Business', kyc.identity.businessName),
            _detailRow('Owner', kyc.identity.ownerName),
            _detailRow('GST', kyc.legalDocuments.gstNumber),
            _detailRow('PAN', kyc.legalDocuments.panNumber),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style: const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
          Expanded(
            child: Text(value.isEmpty ? '—' : value,
                style: const TextStyle(fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  String _statusTitle(String status) {
    switch (status) {
      case KycStatus.approved:
        return 'KYC Approved';
      case KycStatus.rejected:
        return 'KYC Rejected';
      default:
        return 'KYC Pending';
    }
  }

  String _statusMessage(String status) {
    switch (status) {
      case KycStatus.approved:
        return 'Congratulations! Your business has been verified. You can now access all features.';
      case KycStatus.rejected:
        return 'Unfortunately, your KYC submission was rejected. Please review the rejection reason and resubmit.';
      default:
        return 'Your KYC is currently under review. This process typically takes 1-3 business days. We will notify you once it\'s complete.';
    }
  }
}
