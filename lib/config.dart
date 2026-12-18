/// Supabase project credentials for the «يومية» backend.
///
/// These are the public anon key and project URL — they are meant to ship in a
/// web client. Access is enforced by row level security in Postgres, never by
/// hiding this file.
class AppConfig {
  static const supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://REPLACE.supabase.co',
  );
  static const supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'REPLACE_ANON_KEY',
  );
  static const appVersion = '1.0.0';
}
