import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Splash de arranque com a logo completa aprovada, centrada em branco.
///
/// A logo completa não cabe no splash circular imposto pelo Android 12+
/// (seria cortada), por isso o sistema mostra apenas branco e a marca
/// aparece aqui, já no Flutter. Ver docs/brand/approved/README.txt.
class SplashGate extends StatefulWidget {
  const SplashGate({
    super.key,
    required this.child,
    this.hold = const Duration(milliseconds: 900),
  });

  final Widget child;

  /// Tempo com a logo visível antes de desvanecer para a app.
  final Duration hold;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  Timer? _holdTimer;
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    _holdTimer = Timer(widget.hold, _hide);
  }

  Future<void> _hide() async {
    await _fade.reverse();
    if (!mounted) return;
    setState(() => _visible = false);
  }

  @override
  void dispose() {
    _holdTimer?.cancel();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        if (_visible)
          FadeTransition(opacity: _fade, child: const _SplashView()),
      ],
    );
  }
}

class _SplashView extends StatelessWidget {
  const _SplashView();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: Center(
        child: Image.asset(
          'assets/brand/girls-health-logo-splash.png',
          width: 220,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.high,
          semanticLabel: 'Girls Health — Cuida de ti. Vive melhor.',
        ),
      ),
    );
  }
}
