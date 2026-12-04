import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ag_mall/models/admin_settings_model.dart';
import 'package:ag_mall/notifiers/admin_settings_notifier.dart';

class AdminOrderSettingsScreen extends ConsumerStatefulWidget {
  const AdminOrderSettingsScreen({super.key});

  @override
  ConsumerState<AdminOrderSettingsScreen> createState() => _AdminOrderSettingsScreenState();
}

class _AdminOrderSettingsScreenState extends ConsumerState<AdminOrderSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isCodEnabled = false;
  final _codAmountController = TextEditingController();
  final _platformChargeController = TextEditingController();
  final _gstPercentageController = TextEditingController();
  final _returnWindowDaysController = TextEditingController();
  final _brandSupportDaysController = TextEditingController();
  String _selectedDefaultPolicy = 'no_return';

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    // Pre-fill with existing data
    Future.delayed(Duration.zero, () {
      final currentSettings = ref.read(adminSettingsProvider).value;
      if (currentSettings != null) {
        setState(() {
          _isCodEnabled = currentSettings.isCodChargeEnabled;
          _codAmountController.text = currentSettings.codChargeAmount.toString();
          _platformChargeController.text = currentSettings.platformCharge.toString();
          _gstPercentageController.text = currentSettings.gstPercentage.toString();
          _returnWindowDaysController.text = currentSettings.returnWindowDays.toString();
          _brandSupportDaysController.text = currentSettings.brandSupportDays.toString();
          _selectedDefaultPolicy = currentSettings.defaultReturnPolicy;
        });
      }
    });
  }

  @override
  void dispose() {
    _codAmountController.dispose();
    _platformChargeController.dispose();
    _gstPercentageController.dispose();
    _returnWindowDaysController.dispose();
    _brandSupportDaysController.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final settings = {
        'isCodChargeEnabled': _isCodEnabled,
        'codChargeAmount': double.tryParse(_codAmountController.text) ?? 0.0,
        'platformCharge': double.tryParse(_platformChargeController.text) ?? 0.0,
        'gstPercentage': double.tryParse(_gstPercentageController.text) ?? 0.0,
        'returnWindowDays': int.tryParse(_returnWindowDaysController.text) ?? 5,
        'brandSupportDays': int.tryParse(_brandSupportDaysController.text) ?? 5,
        'defaultReturnPolicy': _selectedDefaultPolicy,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: 'ag-mall',
      ).collection('admin').doc('order_settings').set(settings, SetOptions(merge: true));

      ref.invalidate(adminSettingsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved successfully!')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving settings: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Order Settings'),
        backgroundColor: Colors.blueGrey,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Configure global order charges and policies.',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 32),

              // COD Switch
              SwitchListTile(
                title: const Text('Enable COD Charge', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Add an extra fee when user selects Cash on Delivery'),
                value: _isCodEnabled,
                onChanged: (val) => setState(() => _isCodEnabled = val),
              ),

              if (_isCodEnabled)
                _buildNumberField(
                  controller: _codAmountController,
                  label: 'COD Charge Amount (₹)',
                  hint: 'e.g. 10.0',
                ),

              const Divider(height: 40),

              _buildNumberField(
                controller: _platformChargeController,
                label: 'Platform Charge (₹)',
                hint: 'Fixed fee per order (e.g. 5.0)',
              ),

              const SizedBox(height: 20),

              _buildNumberField(
                controller: _gstPercentageController,
                label: 'GST Percentage (%)',
                hint: 'e.g. 5.0',
              ),

              const Divider(height: 40),

              const Text('Return Policy Settings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              const SizedBox(height: 16),

              _buildNumberField(
                controller: _returnWindowDaysController,
                label: 'Return Window (Days)',
                hint: 'e.g. 5',
              ),

              const SizedBox(height: 20),

              _buildNumberField(
                controller: _brandSupportDaysController,
                label: 'Brand Support (Days)',
                hint: 'e.g. 5',
              ),

              const SizedBox(height: 20),

              const Text('Default Return Policy', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedDefaultPolicy,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                ),
                items: const [
                  DropdownMenuItem(value: '5_days_exchange', child: Text('5-Day Exchange')),
                  DropdownMenuItem(value: '5_days_return', child: Text('5-Day Return')),
                  DropdownMenuItem(value: 'no_return', child: Text('No Return & No Exchange')),
                ],
                onChanged: (val) {
                  if (val != null) setState(() => _selectedDefaultPolicy = val);
                },
              ),

              const SizedBox(height: 48),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isSaving ? null : _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('SAVE SETTINGS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
              ),

              const SizedBox(height: 20),
              const Center(
                child: Text(
                  'Note: This screen is temporary for setup.',
                  style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNumberField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? subtitle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          validator: (val) => (val == null || val.isEmpty) ? 'Required' : null,
        ),
      ],
    );
  }
}
