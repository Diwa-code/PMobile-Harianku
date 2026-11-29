import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../pages/login_page.dart';

class SupabaseAuthGate extends StatelessWidget {
  const SupabaseAuthGate({required this.authenticatedBuilder, super.key});

  final Widget Function(User user) authenticatedBuilder;

  @override
  Widget build(BuildContext context) {
    final client = Supabase.instance.client;
    return StreamBuilder<User?>(
      stream: client.auth.onAuthStateChange.map((state) => state.session?.user),
      initialData: client.auth.currentUser,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            snapshot.data == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data ?? client.auth.currentUser;
        if (user == null) return const LoginPage();
        return authenticatedBuilder(user);
      },
    );
  }
}
