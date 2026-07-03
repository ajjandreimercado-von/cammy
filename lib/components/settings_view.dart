import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../contexts/payment_context.dart';

class SettingsView extends StatelessWidget {
  final Function(String) onNavigate;
  const SettingsView({Key? key, required this.onNavigate}) : super(key: key);

  Future<void> _handleSettingClick(BuildContext context, String name, double fee) async {
    await PaymentController.of(context).requestPayment(name, fee);
  }

  Future<void> _handleExit(BuildContext context) async {
    final paid = await PaymentController.of(context).requestPayment("Sign Out Fee", 10.0);
    if (paid && context.mounted) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: const Color(0xFF18181B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFF27272A)),
          ),
          title: const Text("Notice", style: TextStyle(color: Colors.white, fontSize: 18)),
          content: const Text(
            "You can't actually leave. Thanks for the money!",
            style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("OK", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black,
      child: Column(
        children: [
          // Sticky Header
          ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                color: const Color(0xCC000000),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () => onNavigate('camera'),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 40,
                        height: 40,
                        alignment: Alignment.center,
                        child: const Icon(LucideIcons.arrow_left, size: 24, color: Colors.white),
                      ),
                    ),
                    const Text(
                      "Settings",
                      style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
            ),
          ),

          // Content Area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Preferences section
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: const Text(
                      "PREFERENCES",
                      style: TextStyle(
                        color: Color(0xFF71717A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF18181B),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        _buildPreferenceItem(
                          context,
                          icon: LucideIcons.volume_2,
                          label: "Sound",
                          onTap: () => _handleSettingClick(context, "Sound License", 4.0),
                        ),
                        _buildPreferenceItem(
                          context,
                          icon: LucideIcons.moon,
                          label: "Dark Mode",
                          onTap: () => _handleSettingClick(context, "Dark Mode Theme Package", 21.0),
                        ),
                        _buildPreferenceItem(
                          context,
                          icon: LucideIcons.bell,
                          label: "Notifications",
                          onTap: () => _handleSettingClick(context, "Notification Tax", 7.0),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Exit button
                  InkWell(
                    onTap: () => _handleExit(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(LucideIcons.log_out, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            "Sign Out",
                            style: TextStyle(color: Colors.red, fontSize: 14, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Center(
                    child: Text(
                      "v1.0.0",
                      style: TextStyle(color: Color(0xFF3F3F46), fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreferenceItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, size: 20, color: const Color(0xFFA1A1AA)),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
