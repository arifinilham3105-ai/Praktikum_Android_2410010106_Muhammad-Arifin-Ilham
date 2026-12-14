
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_router.dart';

class CreateProfileScreen extends StatefulWidget {
  const CreateProfileScreen({super.key});

  @override
  State<CreateProfileScreen> createState() =>
      _CreateProfileScreenState();
}

class _CreateProfileScreenState extends State<CreateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();

  bool _submitting = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    // Mencegah tombol ditekan berulang kali.
    if (_submitting) return;

    // Validasi nama.
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    final name = _nameCtrl.text.trim();

    // Encode nama agar aman dikirim melalui URL.
    final encodedName = Uri.encodeComponent(name);

    if (!mounted) return;

    // Pindah ke halaman PIN Setup.
    context.go(
      '${Routes.pinSetup}?name=$encodedName',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Profil'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _submitting
              ? null
              : () {
            context.go(Routes.welcome);
          },
        ),
      ),

      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Siapa yang akan menggunakan MoneyTrack?',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium,
              ),

              const SizedBox(height: 8),

              Text(
                'Nama ini akan tampil di aplikasi.',
                style: Theme.of(context)
                    .textTheme
                    .bodySmall,
              ),

              const SizedBox(height: 24),

              // Input nama profil.
              TextFormField(
                controller: _nameCtrl,
                autofocus: true,
                enabled: !_submitting,
                textInputAction: TextInputAction.done,
                maxLength: 32,

                decoration: const InputDecoration(
                  labelText: 'Nama',
                  hintText: 'Contoh: Budi',
                  prefixIcon: Icon(
                    Icons.person_outline,
                  ),
                ),

                validator: (value) {
                  final name = value?.trim() ?? '';

                  if (name.isEmpty) {
                    return 'Nama wajib diisi';
                  }

                  if (name.length < 2) {
                    return 'Minimal 2 karakter';
                  }

                  return null;
                },

                onFieldSubmitted: (_) => _next(),
              ),

              const SizedBox(height: 24),

              // Tombol Lanjut.
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _submitting ? null : _next,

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
                    'Lanjut',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
