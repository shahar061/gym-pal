/// Where accounts live. These values are public: every copy of the app holds
/// them. What protects the data are the rules in `supabase/migrations`.
///
/// While any of them is empty, the app has no sign-in.
abstract final class Config {
  static const supabaseUrl = 'https://tcfyugbpbzoedehqchum.supabase.co';

  /// The publishable key, never the secret one.
  static const supabaseKey = 'sb_publishable__ySaUWdldzwAjoZ90tiyVw_BJM5Ivse';

  /// The client ID of type "Web application". Google hands out tokens for the
  /// server that this one stands for.
  static const googleServerClientId =
      '552031162851-kq0ab5euoosp4pco6dcmiul94if8c4rg.apps.googleusercontent.com';

  static bool get isComplete =>
      supabaseUrl.isNotEmpty &&
      supabaseKey.isNotEmpty &&
      googleServerClientId.isNotEmpty;
}
