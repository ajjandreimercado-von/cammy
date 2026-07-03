import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../contexts/payment_context.dart';
import '../contexts/wallet_context.dart';

class GalleryView extends StatelessWidget {
  final Function(String) onNavigate;
  const GalleryView({Key? key, required this.onNavigate}) : super(key: key);

  Future<void> _handleDelete(BuildContext context, String id) async {
    final payment = PaymentController.of(context);
    final paid = await payment.requestPayment("Trash Disposal", 8.0);
    if (paid && context.mounted) {
      WalletController.of(context).removeReceipt(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wallet = WalletController.of(context);
    final receipts = wallet.receipts;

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
                      "Gallery",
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
            child: receipts.isEmpty
                ? Opacity(
                    opacity: 0.5,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(LucideIcons.receipt, size: 32, color: Colors.white),
                          SizedBox(height: 16),
                          Text(
                            "No photos found",
                            style: TextStyle(color: Colors.white, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 128),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 4,
                      mainAxisSpacing: 4,
                    ),
                    itemCount: receipts.length,
                    itemBuilder: (context, index) {
                      final r = receipts[index];
                      return Container(
                        color: const Color(0xFF18181B),
                        child: Stack(
                          children: [
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  r.action.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF71717A),
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: InkWell(
                                onTap: () => _handleDelete(context, r.id),
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: const BoxDecoration(
                                    color: Color(0x80000000),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(LucideIcons.trash_2, size: 12, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
