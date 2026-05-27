import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sure_wholesaler/core/constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

class HelpAndSupportScreen extends ConsumerStatefulWidget {
  const HelpAndSupportScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _HelpAndSupportState();
}

class _HelpAndSupportState extends ConsumerState<HelpAndSupportScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _submitSupportForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => isLoading = false);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Support request submitted successfully")),
    );

    nameController.clear();
    emailController.clear();
    subjectController.clear();
    messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Help & Support"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// =========================
            /// HEADER
            /// =========================
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(.08),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: theme.colorScheme.primary,
                    child: const Icon(
                      Icons.support_agent,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    "Need Help?",
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Our support team is available 24/7 to help you.",
                    textAlign: TextAlign.center,
                    style: textTheme.bodyMedium,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// =========================
            /// QUICK CONTACT CARDS
            /// =========================
            Row(
              children: [
                Expanded(
                  child: _actionCard(
                    context,
                    icon: Icons.call,
                    title: "Call Us",
                    subtitle: AppConfig.supportPhone,
                    onTap: () => _launch('tel:${AppConfig.supportPhone}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionCard(
                    context,
                    icon: Icons.email,
                    title: "Email",
                    subtitle: AppConfig.supportEmail,
                    onTap: () =>
                        _launch('mailto:${AppConfig.supportEmail}'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _actionCard(
                    context,
                    icon: Icons.chat,
                    title: "WhatsApp",
                    subtitle: "Chat with us",
                    onTap: () => _launch(
                        'https://wa.me/${AppConfig.supportPhone.replaceAll('+', '')}'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _actionCard(
                    context,
                    icon: Icons.location_on_outlined,
                    title: "Address",
                    subtitle: AppConfig.businessAddress,
                    onTap: () => _launch(
                        'https://maps.google.com/?q=${Uri.encodeComponent(AppConfig.businessAddress)}'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            /// =========================
            /// CONTACT DETAILS CARD
            /// =========================
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Contact Details",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _contactTile(
                    context,
                    icon: Icons.business,
                    title: AppConfig.legalCompanyName,
                    subtitle: "Legal Company Name",
                  ),
                  _divider(),
                  _contactTile(
                    context,
                    icon: Icons.location_on_outlined,
                    title: AppConfig.businessAddress,
                    subtitle: "Business Address",
                    onTap: () => _launch(
                        'https://maps.google.com/?q=${Uri.encodeComponent(AppConfig.businessAddress)}'),
                  ),
                  _divider(),
                  _contactTile(
                    context,
                    icon: Icons.phone_outlined,
                    title: AppConfig.supportPhone,
                    subtitle: "Phone",
                    onTap: () => _launch('tel:${AppConfig.supportPhone}'),
                  ),
                  _divider(),
                  _contactTile(
                    context,
                    icon: Icons.email_outlined,
                    title: AppConfig.supportEmail,
                    subtitle: "Email",
                    onTap: () =>
                        _launch('mailto:${AppConfig.supportEmail}'),
                  ),
                  _divider(),
                  _contactTile(
                    context,
                    icon: Icons.privacy_tip_outlined,
                    title: "Privacy Policy",
                    subtitle: "View our privacy policy",
                    onTap: () => _launch(AppConfig.privacyPolicyUrl),
                    trailing: const Icon(Icons.open_in_new, size: 16),
                  ),
                  _divider(),
                  _contactTile(
                    context,
                    icon: Icons.gavel_outlined,
                    title: "Terms of Service",
                    subtitle: "View our terms & conditions",
                    onTap: () => _launch(AppConfig.termsOfServiceUrl),
                    trailing: const Icon(Icons.open_in_new, size: 16),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            /// =========================
            /// SUPPORT FORM
            /// =========================
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Submit a Support Request",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 16),

            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: nameController,
                        label: "Full Name",
                        icon: Icons.person_outline,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: emailController,
                        label: "Email Address",
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: subjectController,
                        label: "Subject",
                        icon: Icons.subject,
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: messageController,
                        label: "Describe your issue",
                        icon: Icons.message_outlined,
                        maxLines: 5,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _submitSupportForm,
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 22,
                                  width: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Submit Request",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 28),

            /// =========================
            /// FAQ SECTION
            /// =========================
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Frequently Asked Questions",
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 12),

            _faqTile(
              "How do I place an order?",
              "Browse products, add to cart and checkout using your preferred payment method.",
            ),
            _faqTile(
              "How can I track my order?",
              "Go to My Orders → Order Details → Track delivery status.",
            ),
            _faqTile(
              "How do I cancel an order?",
              "Open order details and tap cancel before it is shipped.",
            ),
            _faqTile(
              "How do I contact support?",
              "Use call or email options above. Our team responds quickly.",
            ),

            const SizedBox(height: 30),

            Text(
              "We're here to help you 24/7 ❤️",
              style: textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 16, endIndent: 16);

  Widget _contactTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      leading: CircleAvatar(
        radius: 20,
        backgroundColor: theme.colorScheme.primary.withValues(alpha: .1),
        child: Icon(icon, color: theme.colorScheme.primary, size: 20),
      ),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
      subtitle: Text(subtitle,
          style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      trailing: trailing ??
          (onTap != null
              ? Icon(Icons.chevron_right, color: Colors.grey.shade400)
              : null),
      onTap: onTap,
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      validator: (value) {
        if (value == null || value.trim().isEmpty) return "Required field";
        return null;
      },
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  Widget _actionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: theme.colorScheme.primary.withValues(alpha: .1),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 12),
              Text(title,
                  style:
                      textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _faqTile(String title, String body) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [Text(body)],
      ),
    );
  }
}
