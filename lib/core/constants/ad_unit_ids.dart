/// Google sample ad units (safe for development).
/// Also set native **application** IDs:
/// - Android: `AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`
///   (sample: `ca-app-pub-3940256099942544~3347511713`)
/// - iOS: `Info.plist` → `GADApplicationIdentifier`
///   (sample: `ca-app-pub-3940256099942544~1458002511`)
class AdUnitIds {
  // Set to false to use your real production ads.
  // IMPORTANT: Do NOT click your own real ads while testing, or AdMob may ban your account!
  static const bool useTestAds = false;

  static const testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  static const productionBannerAndroid = 'ca-app-pub-9040268910945565/6153183299';
  static const productionBannerIos = 'TODO_IOS_BANNER';
  static const productionInterstitialAndroid = 'ca-app-pub-9040268910945565/1993400250';
  static const productionInterstitialIos = 'TODO_IOS_INTERSTITIAL';
}

