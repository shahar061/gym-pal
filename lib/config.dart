/// Where accounts live. These values are public: every copy of the app holds
/// them. What protects the data are the rules in `supabase/migrations`.
///
/// While they are empty, the app has no sign-in.
abstract final class Config {
  static const supabaseUrl = '';

  /// The publishable key, never the secret one.
  static const supabaseKey = '';

  /// The client ID of type "Web application". Google hands out tokens for the
  /// server that this one stands for.
  static const googleServerClientId = '';
}
