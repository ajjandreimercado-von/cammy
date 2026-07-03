import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import '../constants.dart';
import '../types.dart';
import '../contexts/wallet_context.dart';

enum PaymentStage { details, loading, success, receipt }

class PaymentModal extends StatefulWidget {
  final String actionName;
  final double baseFee;
  final Function(bool) onComplete;

  const PaymentModal({
    Key? key,
    required this.actionName,
    required this.baseFee,
    required this.onComplete,
  }) : super(key: key);

  @override
  State<PaymentModal> createState() => _PaymentModalState();
}

class _PaymentModalState extends State<PaymentModal> with SingleTickerProviderStateMixin {
  PaymentStage _stage = PaymentStage.details;
  List<Fee> _fees = [];
  double _total = 0.0;
  String _loadingMsg = '';
  String _successMsg = '';
  String _receiptId = '';
  String _receiptDate = '';
  String _selectedMethod = 'GCash';

  Timer? _msgTimer;
  Timer? _stageTimer;

  late AnimationController _animController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOut),
    );
    _animController.forward();

    _generateFees();
  }

  void _generateFees() {
    final random = math.Random();
    final numExtraFees = random.nextInt(4) + 2; // 2 to 5 extra fees
    final extraFees = <Fee>[];
    final shuffledNames = List<String>.from(randomFeeNames)..shuffle(random);

    for (int i = 0; i < numExtraFees; i++) {
      extraFees.add(Fee(
        name: shuffledNames[i],
        amount: (random.nextInt(20) + 1).toDouble(),
      ));
    }

    final allFees = [
      Fee(name: widget.actionName, amount: widget.baseFee),
      ...extraFees,
    ];

    double sum = 0.0;
    for (var f in allFees) {
      sum += f.amount;
    }

    setState(() {
      _fees = allFees;
      _total = sum;
    });
  }

  @override
  void dispose() {
    _msgTimer?.cancel();
    _stageTimer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  void _handlePay() {
    final random = math.Random();
    final shuffledMsgs = List<String>.from(loadingMessages)..shuffle(random);
    int msgIndex = 0;

    setState(() {
      _stage = PaymentStage.loading;
      _loadingMsg = shuffledMsgs[0];
    });

    _msgTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      msgIndex++;
      if (msgIndex < shuffledMsgs.length && mounted) {
        setState(() {
          _loadingMsg = shuffledMsgs[msgIndex];
        });
      }
    });

    _stageTimer = Timer(const Duration(milliseconds: 3000), () {
      _msgTimer?.cancel();
      if (!mounted) return;

      final wallet = WalletController.of(context);
      wallet.deduct(_total);

      final randomStr = math.Random().nextInt(999999999).toRadixString(36).toUpperCase().padLeft(9, '0');
      _receiptId = 'TXN-$randomStr';
      final now = DateTime.now();
      _receiptDate = '${now.month}/${now.day}/${now.year}, ${now.hour > 12 ? now.hour - 12 : (now.hour == 0 ? 12 : now.hour)}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}';

      final receipt = Receipt(
        id: _receiptId,
        date: _receiptDate,
        action: widget.actionName,
        fees: _fees,
        total: _total,
      );
      wallet.addReceipt(receipt);
      wallet.updateStats(paymentsMade: wallet.stats.paymentsMade + 1);

      final shuffledSuccess = List<String>.from(successMessages)..shuffle(random);

      setState(() {
        _successMsg = shuffledSuccess[0];
        _stage = PaymentStage.success;
      });

      _stageTimer = Timer(const Duration(milliseconds: 2000), () {
        if (mounted) {
          setState(() {
            _stage = PaymentStage.receipt;
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Material(
        color: const Color(0x99000000),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(maxWidth: 384),
                  decoration: BoxDecoration(
                    color: const Color(0xFF18181B),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFF27272A), width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.5),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: _buildStageContent(),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStageContent() {
    switch (_stage) {
      case PaymentStage.details:
        return _buildDetailsStage();
      case PaymentStage.loading:
        return _buildLoadingStage();
      case PaymentStage.success:
        return _buildSuccessStage();
      case PaymentStage.receipt:
        return _buildReceiptStage();
    }
  }

  Widget _buildDetailsStage() {
    return Column(
      key: const ValueKey('details'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Color(0xFF18181B),
            border: Border(bottom: BorderSide(color: Color(0xFF27272A))),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Payment Required",
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.actionName,
                    style: const TextStyle(color: Color(0xFF71717A), fontSize: 12),
                  ),
                ],
              ),
              InkWell(
                onTap: () => widget.onComplete(false),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF27272A),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(LucideIcons.x, size: 20, color: Color(0xFFA1A1AA)),
                ),
              ),
            ],
          ),
        ),

        // Fees body
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(
            color: Color(0xFF18181B),
            border: Border(bottom: BorderSide(color: Color(0xFF27272A))),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ..._fees.map((fee) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Text(
                        fee.name,
                        style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ),
                    Text(
                      "₱${fee.amount.toStringAsFixed(2)}",
                      style: const TextStyle(color: Color(0xFFE4E4E7), fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              )),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.only(top: 16),
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Color(0xFF27272A))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "₱${_total.toStringAsFixed(2)}",
                      style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Payment Methods & Pay Button
        Container(
          padding: const EdgeInsets.all(24),
          color: const Color(0xFF151518),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 2.8,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: ['GCash', 'Maya', 'Card', 'Cash'].map((method) {
                  final isSelected = _selectedMethod == method;
                  return InkWell(
                    onTap: () => setState(() => _selectedMethod = method),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.white : const Color(0xFF18181B),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF27272A)),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        method,
                        style: TextStyle(
                          color: isSelected ? Colors.black : Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _handlePay,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  "Pay with $_selectedMethod",
                  style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingStage() {
    return Container(
      key: const ValueKey('loading'),
      constraints: const BoxConstraints(minHeight: 400),
      padding: const EdgeInsets.all(48),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(
            width: 40,
            height: 40,
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 32),
          Text(
            _loadingMsg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessStage() {
    return Container(
      key: const ValueKey('success'),
      constraints: const BoxConstraints(minHeight: 400),
      padding: const EdgeInsets.all(48),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
            ),
            alignment: Alignment.center,
            child: const Icon(LucideIcons.circle_check, size: 32, color: Colors.green),
          ),
          const SizedBox(height: 24),
          const Text(
            "Done",
            style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 8),
          Text(
            _successMsg,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptStage() {
    return Container(
      key: const ValueKey('receipt'),
      constraints: const BoxConstraints(minHeight: 400),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Column(
                    children: [
                      Text(
                        "Receipt",
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
                      ),
                      SizedBox(height: 4),
                      Text(
                        "Customer Copy",
                        style: TextStyle(color: Color(0xFF71717A), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  "ID: $_receiptId",
                  style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA1A1AA), fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  "DT: $_receiptDate",
                  style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA1A1AA), fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  "AC: ${widget.actionName}",
                  style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFA1A1AA), fontSize: 13),
                ),
                const SizedBox(height: 16),
                CustomPaint(
                  painter: _DashedLinePainter(),
                  child: const SizedBox(height: 1),
                ),
                const SizedBox(height: 16),
                ..._fees.map((fee) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        fee.name,
                        style: const TextStyle(color: Color(0xFFA1A1AA), fontSize: 14),
                      ),
                      Text(
                        "₱${fee.amount.toStringAsFixed(2)}",
                        style: const TextStyle(color: Color(0xFFE4E4E7), fontSize: 14),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 8),
                CustomPaint(
                  painter: _DashedLinePainter(),
                  child: const SizedBox(height: 1),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text(
                      "Total",
                      style: TextStyle(color: Color(0xFFA1A1AA), fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                    Text(
                      "₱${_total.toStringAsFixed(2)}",
                      style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Color(0xFF151518),
              border: Border(top: BorderSide(color: Color(0xFF27272A))),
            ),
            child: ElevatedButton(
              onPressed: () => widget.onComplete(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF27272A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text(
                "Done",
                style: TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF27272A)
      ..strokeWidth = 1;
    double dashWidth = 4;
    double dashSpace = 4;
    double startX = 0;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
