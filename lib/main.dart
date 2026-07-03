import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'components/camera_view.dart';
import 'components/gallery_view.dart';
import 'components/settings_view.dart';
import 'components/shutter_animation.dart';
import 'contexts/payment_context.dart';
import 'contexts/wallet_context.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CammyApp());
}

class CammyApp extends StatelessWidget {
  const CammyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cammy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme),
      ),
      home: const WalletProvider(
        child: PaymentProvider(
          child: AppContainer(),
        ),
      ),
    );
  }
}

class AppContainer extends StatefulWidget {
  const AppContainer({Key? key}) : super(key: key);

  @override
  State<AppContainer> createState() => _AppContainerState();
}

class _AppContainerState extends State<AppContainer> {
  bool _showShutter = true;
  String _currentView = 'camera';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 448),
          decoration: const BoxDecoration(
            color: Colors.black,
            border: Border(
              left: BorderSide(color: Color(0xFF18181B)),
              right: BorderSide(color: Color(0xFF18181B)),
            ),
          ),
          child: Stack(
            children: [
              _buildMainView(),
              if (_showShutter)
                ShutterAnimation(
                  onComplete: () {
                    if (mounted) {
                      setState(() => _showShutter = false);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainView() {
    Widget child;
    switch (_currentView) {
      case 'gallery':
        child = GalleryView(key: const ValueKey('gallery'), onNavigate: _navigate);
        break;
      case 'settings':
        child = SettingsView(key: const ValueKey('settings'), onNavigate: _navigate);
        break;
      case 'camera':
      default:
        child = CameraView(key: const ValueKey('camera'), onNavigate: _navigate);
        break;
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (Widget child, Animation<double> animation) {
        final key = child.key as ValueKey<String>?;
        if (key?.value == 'gallery') {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(-0.15, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: FadeTransition(opacity: animation, child: child),
          );
        } else if (key?.value == 'settings') {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.15, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
            child: FadeTransition(opacity: animation, child: child),
          );
        } else {
          return ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOut),
            ),
            child: FadeTransition(opacity: animation, child: child),
          );
        }
      },
      child: child,
    );
  }

  void _navigate(String view) {
    setState(() {
      _currentView = view;
    });
  }
}
