/// Hosted legal pages (Google Sites). Slugs must match the published site path.
class HostedLegalUrls {
  HostedLegalUrls._();

  /// Public site path (verified; `tambolamaster-…` redirects to sign-in).
  static const String privacyPolicy =
      'https://sites.google.com/view/tabmolamaster-privacypolicy';
  static const String termsOfService =
      'https://sites.google.com/view/tambolamaster-termsofservice';
}

/// Store listing links for “Rate the app”.
class AppStoreListing {
  AppStoreListing._();

  static const String androidApplicationId =
      'com.tambolamaster.tambola_master_house';

  static const String playStoreListingUrl =
      'https://play.google.com/store/apps/details?id=com.tambolamaster.tambola_master_house';

  /// Fallback before the app is live or if the details page fails to open.
  static const String playStoreSearchUrl =
      'https://play.google.com/store/search?q=com.tambolamaster.tambola_master_house&c=apps';

  static const String iosAppStoreId = '';

  static const String iosAppStoreSearchUrl =
      'https://apps.apple.com/search?term=Tambola%20Master%20Housie%20Bingo';
}
