import 'package:flutter/material.dart';

class SupabaseSetupPage extends StatelessWidget {
  const SupabaseSetupPage({super.key, this.initializationFailed = false});

  final bool initializationFailed;

  @override
  Widget build(BuildContext context) {
    final title = initializationFailed
        ? 'Supabase belum dapat dimulai'
        : 'Konfigurasi Supabase belum tersedia';

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.cloud_off_rounded, size: 42),
                  const SizedBox(height: 16),
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 12),
                  const Text(
                    'Build aplikasi dengan SUPABASE_PUBLISHABLE_KEY dari '
                    'Supabase Dashboard. Gunakan publishable key, bukan '
                    'password database, service_role, atau secret key.',
                  ),
                  const SizedBox(height: 16),
                  const SelectableText(
                    'flutter run --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_... ',
                    style: TextStyle(fontFamily: 'monospace'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Jangan tempelkan password PostgreSQL ke aplikasi atau '
                    'unggahnya ke GitHub.',
                    style: TextStyle(color: Color(0xFF667085)),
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
