// lib/features/auth/screens/auth_screen.dart
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/theme/lumen_tokens.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

enum AuthMode { splash, login, register }

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    this.startAtLogin = false,
    this.startAtRegister = false,
  });

  final bool startAtLogin;
  final bool startAtRegister;

  static const loginRoute = '/login';
  static const homeRoute = '/home';
  static const registerRoute = '/register';

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  static const _gifAsset = 'assets/images/splash_animation.gif';
  static const _ringSplash = 200.0;
  static const _archHeight = 70.0;
  static const _minGifLength = Duration(seconds: 3);
  static const _endPause = Duration(milliseconds: 400);
  static const _morphCurve = Cubic(0.22, 1, 0.36, 1);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _introFade = CurvedAnimation(
    parent: _intro,
    curve: Curves.easeOut,
  );
  late final Animation<double> _introScale = Tween(
    begin: 0.88,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _intro, curve: Curves.easeOutBack));

  // 0 = splash, 1 = login/register
  late final AnimationController _morph = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );
  late final AnimationController _modeTransition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 500),
    value: widget.startAtRegister ? 1 : 0,
  );

  AuthMode _mode = AuthMode.splash;
  bool _formEnabled = false;

  @override
  void initState() {
    super.initState();
    if (widget.startAtLogin || widget.startAtRegister) {
      _intro.value = 1;
      _morph.value = 1;
      _modeTransition.value = widget.startAtRegister ? 1 : 0;
      _formEnabled = true;
      _mode = widget.startAtRegister ? AuthMode.register : AuthMode.login;
    } else {
      _intro.forward();
      _boot();
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _morph.dispose();
    _modeTransition.dispose();
    super.dispose();
  }

  Future<Duration> _gifLength() async {
    try {
      final data = await rootBundle.load(_gifAsset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      var total = Duration.zero;
      for (var i = 0; i < codec.frameCount; i++) {
        final frame = await codec.getNextFrame();
        total += frame.duration;
        frame.image.dispose();
      }
      codec.dispose();
      return total;
    } catch (_) {
      return Duration.zero;
    }
  }

  Future<bool> _hasSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') != null;
  }

  Future<void> _boot() async {
    final computed = await _gifLength();
    final gifLength = computed > _minGifLength ? computed : _minGifLength;

    final minDelay = Future<void>.delayed(gifLength + _endPause);
    final loggedIn = await _hasSession();
    await minDelay;
    if (!mounted) return;

    if (loggedIn) {
      Navigator.of(context).pushReplacementNamed(AuthScreen.homeRoute);
      return;
    }

    setState(() {
      _formEnabled = true;
      _mode = AuthMode.login;
    });
    _morph.forward();
  }

  void _goToRegister() {
    setState(() => _mode = AuthMode.register);
    _modeTransition.forward(from: 0);
  }

  void _goToLogin() {
    setState(() => _mode = AuthMode.login);
    _modeTransition.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.lumen;
    final text = Theme.of(context).textTheme;

    final topPad = MediaQuery.paddingOf(context).top;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: t.bg,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final fullHeight = constraints.maxHeight;

            return TweenAnimationBuilder<double>(
              tween: Tween(end: keyboardOpen ? 1.0 : 0.0),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeOutCubic,
              builder: (context, compact, _) {
                // Login vs Register heights (Register is shorter as in HTML)
                final isRegister = _mode == AuthMode.register;
                final loginHero = ui.lerpDouble(196, 100, compact)! + topPad;
                final registerHero = ui.lerpDouble(148, 90, compact)! + topPad;
                final loginRing = ui.lerpDouble(92, 56, compact)!;
                final registerRing = ui.lerpDouble(60, 44, compact)!;
                final loginTitle = ui.lerpDouble(28, 22, compact)!;
                final registerTitle = ui.lerpDouble(26, 20, compact)!;

                return AnimatedBuilder(
                  animation: Listenable.merge([_morph, _modeTransition]),
                  builder: (context, _) {
                    final m = _morphCurve
                        .transform(_morph.value)
                        .clamp(0.0, 1.0);
                    final modeProgress = Curves.easeOutCubic.transform(
                      _modeTransition.value,
                    );

                    // Header height
                    final finalHero = ui.lerpDouble(
                      loginHero,
                      registerHero,
                      modeProgress,
                    )!;
                    final heroHeight = ui.lerpDouble(fullHeight, finalHero, m)!;
                    final ringSize = ui.lerpDouble(
                      _ringSplash,
                      ui.lerpDouble(loginRing, registerRing, modeProgress)!,
                      m,
                    )!;
                    final titleSize = ui.lerpDouble(
                      42,
                      ui.lerpDouble(loginTitle, registerTitle, modeProgress)!,
                      m,
                    )!;

                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        // ===== Form Area =====
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          top: finalHero + _archHeight,
                          child: IgnorePointer(
                            ignoring: !_formEnabled,
                            child: SingleChildScrollView(
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.fromLTRB(24, 6, 24, 24),
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 350),
                                switchInCurve: Curves.easeOutCubic,
                                switchOutCurve: Curves.easeInCubic,
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: animation.drive(
                                          Tween(
                                            begin: const Offset(0, 0.08),
                                            end: Offset.zero,
                                          ),
                                        ),
                                        child: child,
                                      ),
                                    ),
                                child: isRegister
                                    ? RegisterForm(
                                        key: const ValueKey(AuthMode.register),
                                        reveal: _modeTransition,
                                        onBackToLogin: _goToLogin,
                                        onRegistered: () =>
                                            Navigator.of(context)
                                                .pushReplacementNamed(
                                                  AuthScreen.homeRoute,
                                                ),
                                      )
                                    : LoginForm(
                                        key: const ValueKey(AuthMode.login),
                                        reveal: _morph,
                                        onCreateAccount: _goToRegister,
                                        onSignedIn: () => Navigator.of(context)
                                            .pushReplacementNamed(
                                              AuthScreen.homeRoute,
                                            ),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        // ===== Gradient Header =====
                        Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          height: heroHeight,
                          child: Container(
                            padding: EdgeInsets.only(top: topPad * m),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: const Alignment(-0.27, -1),
                                end: const Alignment(0.27, 1),
                                colors: [t.heroStart, t.heroEnd],
                              ),
                            ),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: FadeTransition(
                                  opacity: _introFade,
                                  child: ScaleTransition(
                                    scale: _introScale,
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: ringSize,
                                          height: ringSize,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.background,
                                            border: Border.all(
                                              color: AppColors.secondary,
                                              width: ui.lerpDouble(3, 2.5, m)!,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: const Color(0xFF282322)
                                                    .withValues(alpha: 0.28),
                                                blurRadius: ui.lerpDouble(
                                                  32,
                                                  24,
                                                  m,
                                                )!,
                                                offset: Offset(
                                                  0,
                                                  ui.lerpDouble(14, 10, m)!,
                                                ),
                                              ),
                                              BoxShadow(
                                                color: AppColors.secondary
                                                    .withValues(alpha: 0.16),
                                                spreadRadius: ui.lerpDouble(
                                                  8,
                                                  5,
                                                  m,
                                                )!,
                                              ),
                                            ],
                                          ),
                                          child: ClipOval(
                                            child: Image.asset(
                                              _gifAsset,
                                              fit: BoxFit.cover,
                                              gaplessPlayback: true,
                                              errorBuilder: (_, _, _) =>
                                                  const Icon(
                                                    Icons.menu_book_rounded,
                                                    size: 48,
                                                    color: AppColors.primary,
                                                  ),
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: ui.lerpDouble(24, 8, m)!,
                                        ),
                                        Text(
                                          'Lumen',
                                          style:
                                              (text.headlineLarge ??
                                                      const TextStyle())
                                                  .copyWith(
                                                    fontSize: titleSize,
                                                    height: 1,
                                                    letterSpacing: 0.6,
                                                    color: AppColors.secondary,
                                                  ),
                                        ),
                                        ClipRect(
                                          child: Align(
                                            alignment: Alignment.topCenter,
                                            heightFactor: 1 - m,
                                            child: Opacity(
                                              opacity: 1 - m,
                                              child: Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8,
                                                ),
                                                child: Text(
                                                  'YOUR WARM LIBRARY',
                                                  textAlign: TextAlign.center,
                                                  style:
                                                      (text.bodySmall ??
                                                              const TextStyle())
                                                          .copyWith(
                                                            fontSize: 11,
                                                            letterSpacing: 1.8,
                                                            color: AppColors
                                                                .background
                                                                .withValues(
                                                                  alpha: 0.85,
                                                                ),
                                                          ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        // ===== Pointed Arch =====
                        if (m > 0.001)
                          Positioned(
                            left: 0,
                            right: 0,
                            top: heroHeight - 1,
                            height: _archHeight,
                            child: Opacity(
                              opacity: m,
                              child: Transform(
                                alignment: Alignment.topCenter,
                                transform: Matrix4.diagonal3Values(1, m, 1),
                                child: CustomPaint(
                                  painter: _ArchPainter(
                                    fill: t.heroEnd,
                                    line: AppColors.secondary.withValues(
                                      alpha: 0.75,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  _ArchPainter({required this.fill, required this.line});
  final Color fill;
  final Color line;

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 360;
    final sy = size.height / 100;

    final body = Path()
      ..moveTo(0, 0)
      ..lineTo(360 * sx, 0)
      ..lineTo(360 * sx, 10 * sy)
      ..cubicTo(325 * sx, 56 * sy, 224 * sx, 72 * sy, 180 * sx, 96 * sy)
      ..cubicTo(136 * sx, 72 * sy, 35 * sx, 56 * sy, 0, 10 * sy)
      ..close();

    canvas.drawShadow(body, Colors.black.withValues(alpha: 0.4), 8, false);
    canvas.drawPath(body, Paint()..color = fill);

    final edge = Path()
      ..moveTo(0, 10 * sy)
      ..cubicTo(35 * sx, 56 * sy, 136 * sx, 72 * sy, 180 * sx, 96 * sy)
      ..cubicTo(224 * sx, 72 * sy, 325 * sx, 56 * sy, 360 * sx, 10 * sy);
    canvas.drawPath(
      edge,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = line,
    );
  }

  @override
  bool shouldRepaint(covariant _ArchPainter old) =>
      old.fill != fill || old.line != line;
}
