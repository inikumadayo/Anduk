import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import '../../core/theme/app_theme.dart';

/// Pembungkus App Lock & Privacy Screen:
/// - Menampilkan layar kunci PIN + Biometrik bila App Lock diaktifkan.
/// - Menyamarkan layar (privacy veil) saat aplikasi pindah ke recent apps switcher.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  bool _locked = false;
  bool _privacyBlur = false;
  String _pinInput = '';
  String? _errorText;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final lockSvc = ref.read(appLockServiceProvider);
    _locked = lockSvc.isLockEnabled;
    if (_locked && lockSvc.isBiometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _tryBiometric());
    }
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockEnabled = ref.read(appLockServiceProvider).isLockEnabled;
    if (!lockEnabled) return;

    if (state == AppLifecycleState.inactive) {
      setState(() => _privacyBlur = true);
    } else if (state == AppLifecycleState.paused) {
      setState(() {
        _privacyBlur = true;
        _locked = true;
        _pinInput = '';
        _errorText = null;
      });
    } else if (state == AppLifecycleState.resumed) {
      setState(() => _privacyBlur = false);
      if (_locked && ref.read(appLockServiceProvider).isBiometricEnabled) {
        _tryBiometric();
      }
    }
  }

  Future<void> _tryBiometric() async {
    final ok =
        await ref.read(appLockServiceProvider).authenticateWithBiometrics();
    if (ok && mounted) {
      setState(() {
        _locked = false;
        _pinInput = '';
        _errorText = null;
      });
    }
  }

  Future<void> _submitPin() async {
    final svc = ref.read(appLockServiceProvider);
    if (svc.isInCooldown) {
      _startCooldownTicker();
      setState(() {
        _errorText =
            'Terlalu banyak percobaan. Coba lagi dalam ${svc.remainingCooldown.inSeconds} dtk.';
      });
      return;
    }

    final ok = await svc.verifyPin(_pinInput);
    if (!mounted) return;
    if (ok) {
      setState(() {
        _locked = false;
        _pinInput = '';
        _errorText = null;
      });
    } else {
      if (svc.isInCooldown) _startCooldownTicker();
      setState(() {
        _pinInput = '';
        _errorText = svc.isInCooldown
            ? 'Terkunci sementara (${svc.remainingCooldown.inSeconds} dtk).'
            : 'PIN salah. Sisa percobaan: ${5 - svc.failedAttempts}.';
      });
    }
  }

  void _startCooldownTicker() {
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      final rem = ref.read(appLockServiceProvider).remainingCooldown;
      if (rem <= Duration.zero) {
        t.cancel();
        setState(() => _errorText = null);
      } else {
        setState(() => _errorText = 'Terkunci sementara (${rem.inSeconds} dtk).');
      }
    });
  }

  void _appendDigit(String d) {
    if (_pinInput.length >= 6) return;
    setState(() {
      _pinInput += d;
      _errorText = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    final lockSvc = ref.watch(appLockServiceProvider);
    if (!lockSvc.isLockEnabled) return widget.child;

    return Stack(
      children: [
        widget.child,
        if (_privacyBlur && !_locked)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(color: c.canvas.withValues(alpha: 0.85)),
            ),
          ),
        if (_locked)
          Positioned.fill(
            child: Material(
              color: c.canvas,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: c.accentSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.lock_outline_rounded,
                          size: 28,
                          color: c.accent,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Anduk Terkunci',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Masukkan PIN untuk mengakses data kependudukan',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(6, (idx) {
                          final filled = idx < _pinInput.length;
                          return Container(
                            width: 14,
                            height: 14,
                            margin: const EdgeInsets.symmetric(horizontal: 7),
                            decoration: BoxDecoration(
                              color: filled ? c.primary : c.surfaceMuted,
                              shape: BoxShape.circle,
                              border: Border.all(color: c.border),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 22,
                        child: _errorText != null
                            ? Text(
                                _errorText!,
                                style: TextStyle(
                                  color: c.danger,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              )
                            : null,
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: 260,
                        child: GridView.count(
                          crossAxisCount: 3,
                          shrinkWrap: true,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (var d = 1; d <= 9; d++)
                              _PinDigitKey(
                                label: '$d',
                                onTap: () => _appendDigit('$d'),
                              ),
                            lockSvc.isBiometricEnabled
                                ? _PinIconKey(
                                    icon: Icons.fingerprint_rounded,
                                    onTap: _tryBiometric,
                                  )
                                : const SizedBox.shrink(),
                            _PinDigitKey(
                              label: '0',
                              onTap: () => _appendDigit('0'),
                            ),
                            _PinIconKey(
                              icon: Icons.backspace_outlined,
                              onTap: () {
                                if (_pinInput.isNotEmpty) {
                                  setState(
                                    () => _pinInput = _pinInput.substring(
                                      0,
                                      _pinInput.length - 1,
                                    ),
                                  );
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),
                      SizedBox(
                        width: 220,
                        child: FilledButton(
                          onPressed: _pinInput.length >= 4 ? _submitPin : null,
                          child: const Text('Buka Kunci'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _PinDigitKey extends StatelessWidget {
  const _PinDigitKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Material(
      color: c.surface,
      shape: CircleBorder(side: BorderSide(color: c.border)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const _PinIconKey({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.cozy;
    return Material(
      color: c.surfaceMuted,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Center(child: Icon(icon, color: c.textPrimary)),
      ),
    );
  }
}
