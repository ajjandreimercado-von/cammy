import 'dart:async';
import 'package:flutter/material.dart';

class ShutterAnimation extends StatefulWidget {
  final VoidCallback onComplete;
  const ShutterAnimation({Key? key, required this.onComplete}) : super(key: key);

  @override
  State<ShutterAnimation> createState() => _ShutterAnimationState();
}

class _ShutterAnimationState extends State<ShutterAnimation> with SingleTickerProviderStateMixin {
  String _stage = 'closed';
  Timer? _t1;
  Timer? _t2;
  Timer? _t3;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );

    _t1 = Timer(const Duration(milliseconds: 200), () {
      if (mounted) {
        setState(() => _stage = 'logo');
        _animController.forward();
      }
    });

    _t2 = Timer(const Duration(milliseconds: 1000), () {
      if (mounted) {
        _animController.reverse().then((_) {
          if (mounted) setState(() => _stage = 'open');
        });
      }
    });

    _t3 = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) {
        widget.onComplete();
      }
    });
  }

  @override
  void dispose() {
    _t1?.cancel();
    _t2?.cancel();
    _t3?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_stage == 'open') {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: _stage == 'logo'
            ? FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF18181B),
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFF27272A)),
                        ),
                        alignment: Alignment.center,
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF71717A), width: 2),
                          ),
                        ),
                      ),
                      const Text(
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
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
