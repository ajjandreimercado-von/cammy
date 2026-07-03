import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../contexts/payment_context.dart';
import '../contexts/wallet_context.dart';
import '../types.dart';

class CameraView extends StatefulWidget {
  final Function(String) onNavigate;
  const CameraView({Key? key, required this.onNavigate}) : super(key: key);

  @override
  State<CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<CameraView> {
  CameraController? _cameraController;
  bool _isCameraReady = false;
  bool _showFlash = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty) {
        final controller = CameraController(
          cameras.first,
          ResolutionPreset.high,
          enableAudio: false,
        );
        await controller.initialize();
        if (mounted) {
          setState(() {
            _cameraController = controller;
            _isCameraReady = true;
          });
        }
      }
    } catch (e) {
      debugPrint("Camera unavailable: $e");
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _handleCapture() async {
    final payment = PaymentController.of(context);
    final paid = await payment.requestPayment("Capture Photo", 38.0);
    if (paid && mounted) {
      final wallet = WalletController.of(context);
      final randomStr = math.Random().nextInt(999999).toRadixString(36).toUpperCase().padLeft(6, '0');
      final now = DateTime.now();
      final timeStr = '${now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour)}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';
      
      wallet.addReceipt(Receipt(
        id: 'IMG-$randomStr',
        action: 'Photo',
        date: timeStr,
        fees: [],
        total: 0.0,
      ));

      setState(() => _showFlash = true);
      Timer(const Duration(milliseconds: 50), () {
        if (mounted) {
          setState(() => _showFlash = false);
        }
      });
    }
  }

  Future<void> _handleGallery() async {
    final payment = PaymentController.of(context);
    final paid = await payment.requestPayment("Gallery Access", 25.0);
    if (paid && mounted) {
      widget.onNavigate('gallery');
    }
  }

  Future<void> _handleSettings() async {
    final payment = PaymentController.of(context);
    final paid = await payment.requestPayment("Settings Access", 14.0);
    if (paid && mounted) {
      widget.onNavigate('settings');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Camera Feed / Fallback
        Positioned.fill(
          child: Container(
            color: Colors.black,
            child: _isCameraReady && _cameraController != null && _cameraController!.value.isInitialized
                ? SizedBox.expand(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _cameraController!.value.previewSize?.height ?? 1,
                        height: _cameraController!.value.previewSize?.width ?? 1,
                        child: CameraPreview(_cameraController!),
                      ),
                    ),
                  )
                : Container(
                    color: const Color(0xFF18181B),
                    alignment: Alignment.center,
                    child: const Text(
                      "Camera Feed Unavailable",
                      style: TextStyle(
                        color: Color(0xFFA1A1AA),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
          ),
        ),

        // Grid Lines overlay (3x3 grid)
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: 0.3,
              child: Column(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white), right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white), right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white))))),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white), right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white), right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Colors.white))))),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container(decoration: const BoxDecoration(border: Border(right: BorderSide(color: Colors.white))))),
                        Expanded(child: Container()),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Header
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x99000000), Colors.transparent],
              ),
            ),
            child: const Row(
              children: [
                Text(
                  "Cammy",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Footer Controls
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: ClipRect(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                height: 128,
                padding: const EdgeInsets.symmetric(horizontal: 40),
                color: const Color(0x99000000),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Gallery Button
                    InkWell(
                      onTap: _handleGallery,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xCC27272A),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(LucideIcons.image, size: 20, color: Colors.white),
                      ),
                    ),

                    // Capture / Shutter Button
                    InkWell(
                      onTap: _handleCapture,
                      borderRadius: BorderRadius.circular(32),
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFE4E4E7)),
                          ),
                        ),
                      ),
                    ),

                    // Settings Button
                    InkWell(
                      onTap: _handleSettings,
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: const Color(0xCC27272A),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(LucideIcons.settings, size: 20, color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Visual flash effect on photo capture
        AnimatedOpacity(
          opacity: _showFlash ? 1.0 : 0.0,
          duration: Duration(milliseconds: _showFlash ? 50 : 300),
          child: IgnorePointer(
            child: Container(color: Colors.white),
          ),
        ),
      ],
    );
  }
}
