
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../profile/presentation/auth_provider.dart';

class PinSetupScreen extends ConsumerStatefulWidget {
  final String displayName;
  final String pin;

  const PinSetupScreen({
    super.key,
    required this.displayName,
    required this.pin,
  });

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _pinCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting) return;

    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final auth = ref.read(authStateProvider.notifier);

      await auth.createProfileAndLogin(
        displayName: widget.displayName.trim(),
        pin: _pinCtrl.text,
      );

      // Tidak perlu navigasi manual.
      // Router akan menangani perpindahan halaman
      // berdasarkan status autentikasi pengguna.
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = _getErrorMessage(e);
        _submitting = false;
      });
    }
  }

  String _getErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }

    return 'Gagal membuat profil. Silakan coba kembali.';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat PIN'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const SizedBox(height: 20),

                  // Ikon keamanan
                  Center(
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Icon(
                        Icons.lock_outline_rounded,
                        size: 46,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Amankan Akun MoneyTrack',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    'Halo ${widget.displayName}, buat PIN 6 digit '
                        'untuk mengamankan data keuangan kamu.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Input PIN
                  TextFormField(
                    controller: _pinCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    autofocus: true,
                    enabled: !_submitting,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: 'PIN (6 digit)',
                      hintText: 'Masukkan PIN',
                      prefixIcon: const Icon(Icons.lock_outline),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final pin = value ?? '';

                      if (pin.isEmpty) {
                        return 'PIN wajib diisi';
                      }

                      if (pin.length != 6) {
                        return 'PIN harus terdiri dari 6 digit';
                      }

                      if (!RegExp(r'^\d{6}$').hasMatch(pin)) {
                        return 'PIN hanya boleh berisi angka';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 20),

                  // Konfirmasi PIN
                  TextFormField(
                    controller: _confirmCtrl,
                    keyboardType: TextInputType.number,
                    obscureText: true,
                    maxLength: 6,
                    enabled: !_submitting,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    decoration: InputDecoration(
                      labelText: 'Konfirmasi PIN',
                      hintText: 'Masukkan ulang PIN',
                      prefixIcon: const Icon(Icons.verified_user_outlined),
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    validator: (value) {
                      final confirmation = value ?? '';

                      if (confirmation.isEmpty) {
                        return 'Konfirmasi PIN wajib diisi';
                      }

                      if (confirmation != _pinCtrl.text) {
                        return 'PIN tidak cocok';
                      }

                      return null;
                    },
                    onFieldSubmitted: (_) {
                      if (!_submitting) {
                        _submit();
                      }
                    },
                  ),

                  // Pesan kesalahan
                  if (_error != null) ...[
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: colors.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.error_outline,
                            color: colors.onErrorContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _error!,
                              style: TextStyle(
                                color: colors.onErrorContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),

                  // Tombol buat profil
                  SizedBox(
                    height: 54,
                    child: FilledButton(
                      onPressed: _submitting ? null : _submit,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _submitting
                          ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Text(
                        'Buat Profil',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Text(
                    'PIN digunakan untuk membuka aplikasi. '
                        'Jangan bagikan PIN kepada orang lain.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
