import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignOutAction extends StatelessWidget {
  const SignOutAction({super.key});

  Future<void> _signOut(BuildContext context) async {
    try {
      await Supabase.instance.client.auth.signOut();
    } on AuthException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal keluar: ${error.message}')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Keluar akun',
      onPressed: () => _signOut(context),
      icon: const Icon(Icons.logout_rounded),
    );
  }
}
