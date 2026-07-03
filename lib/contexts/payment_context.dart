import 'dart:async';
import 'package:flutter/material.dart';
import '../components/payment_modal.dart';

class PaymentRequest {
  final String actionName;
  final double baseFee;
  final Completer<bool> completer;

  PaymentRequest({
    required this.actionName,
    required this.baseFee,
    required this.completer,
  });
}

class PaymentController extends ChangeNotifier {
  PaymentRequest? _currentRequest;
  bool get isOpen => _currentRequest != null;
  PaymentRequest? get currentRequest => _currentRequest;

  Future<bool> requestPayment(String actionName, double baseFee) {
    final completer = Completer<bool>();
    _currentRequest = PaymentRequest(
      actionName: actionName,
      baseFee: baseFee,
      completer: completer,
    );
    notifyListeners();
    return completer.future;
  }

  void handleComplete(bool success) {
    if (_currentRequest != null && !_currentRequest!.completer.isCompleted) {
      _currentRequest!.completer.complete(success);
    }
    _currentRequest = null;
    notifyListeners();
  }

  static PaymentController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_PaymentProviderScope>();
    if (scope == null) {
      throw Exception("PaymentController.of() called with a context that does not contain a PaymentProvider.");
    }
    return scope.controller;
  }
}

class PaymentProvider extends StatefulWidget {
  final Widget child;
  const PaymentProvider({Key? key, required this.child}) : super(key: key);

  @override
  State<PaymentProvider> createState() => _PaymentProviderState();
}

class _PaymentProviderState extends State<PaymentProvider> {
  final PaymentController _controller = PaymentController();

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
        return _PaymentProviderScope(
          controller: _controller,
          child: Stack(
            children: [
              widget.child,
              if (_controller.isOpen && _controller.currentRequest != null)
                PaymentModal(
                  actionName: _controller.currentRequest!.actionName,
                  baseFee: _controller.currentRequest!.baseFee,
                  onComplete: _controller.handleComplete,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PaymentProviderScope extends InheritedWidget {
  final PaymentController controller;

  const _PaymentProviderScope({
    Key? key,
    required this.controller,
    required Widget child,
  }) : super(key: key, child: child);

  @override
  bool updateShouldNotify(_PaymentProviderScope oldWidget) {
    return true;
  }
}
