import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../types.dart';

class WalletController extends ChangeNotifier {
  double _balance = 999999.99;
  UserStats _stats = UserStats();
  List<Receipt> _receipts = [];

  double get balance => _balance;
  UserStats get stats => _stats;
  List<Receipt> get receipts => _receipts;

  void deduct(double amount) {
    _balance = math.max(0.0, _balance - amount);
    _stats.moneyLost += amount;
    notifyListeners();
  }

  void updateStats({
    int? photosTaken,
    int? paymentsMade,
    double? moneyLost,
    int? galleryVisits,
    int? cameraSwitches,
  }) {
    if (photosTaken != null) _stats.photosTaken = photosTaken;
    if (paymentsMade != null) _stats.paymentsMade = paymentsMade;
    if (moneyLost != null) _stats.moneyLost = moneyLost;
    if (galleryVisits != null) _stats.galleryVisits = galleryVisits;
    if (cameraSwitches != null) _stats.cameraSwitches = cameraSwitches;
    notifyListeners();
  }

  void addReceipt(Receipt receipt) {
    _receipts = [receipt, ..._receipts];
    notifyListeners();
  }

  void removeReceipt(String id) {
    _receipts = _receipts.where((r) => r.id != id).toList();
    notifyListeners();
  }

  static WalletController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_WalletProviderScope>();
    if (scope == null) {
      throw Exception("WalletController.of() called with a context that does not contain a WalletProvider.");
    }
    return scope.controller;
  }
}

class WalletProvider extends StatefulWidget {
  final Widget child;
  const WalletProvider({Key? key, required this.child}) : super(key: key);

  @override
  State<WalletProvider> createState() => _WalletProviderState();
}

class _WalletProviderState extends State<WalletProvider> {
  final WalletController _controller = WalletController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return _WalletProviderScope(
          controller: _controller,
          child: widget.child,
        );
      },
    );
  }
}

class _WalletProviderScope extends InheritedWidget {
  final WalletController controller;

  const _WalletProviderScope({
    Key? key,
    required this.controller,
    required Widget child,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(_WalletProviderScope oldWidget) {
    return true;
  }
}
