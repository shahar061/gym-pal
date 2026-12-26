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

  /// RevenueCat's public key for Google Play. It starts with "goog_". While it
  /// is empty nothing is for sale, and everything in the app is open.
  static const revenueCatKey = '';

  /// Shown on the page that sells Pro. Google asks for both before release.
  static const termsUrl = '';
  static const privacyUrl = '';

  /// Where Google Play lets you cancel.
  static const subscriptionsUrl =
      'https://play.google.com/store/account/subscriptions'
      '?package=com.shahar061.gym_pal';

  static bool get isComplete =>
      supabaseUrl.isNotEmpty &&
      supabaseKey.isNotEmpty &&
      googleServerClientId.isNotEmpty;
}
