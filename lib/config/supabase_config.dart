class SupabaseConfig {
  SupabaseConfig._();

  // The project URL and publishable key are client-side configuration. The
  // publishable key is safe to ship only while every exposed table has RLS.
  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://uyunzdhstzbzecbnupax.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static const authRedirectUri = 'com.pmobile.harianku://auth-callback';

  static bool get isConfigured =>
      publishableKey.trim().isNotEmpty &&
      publishableKey != 'YOUR_SUPABASE_PUBLISHABLE_KEY';
}
