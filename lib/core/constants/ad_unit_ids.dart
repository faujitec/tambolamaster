/// Google sample ad units (safe for development).
/// Also set native **application** IDs:
/// - Android: `AndroidManifest.xml` → `com.google.android.gms.ads.APPLICATION_ID`
///   (sample: `ca-app-pub-3940256099942544~3347511713`)
/// - iOS: `Info.plist` → `GADApplicationIdentifier`
///   (sample: `ca-app-pub-3940256099942544~1458002511`)
class AdUnitIds {
  static const bool useTestAds = true;

  static const testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const testInterstitial = 'ca-app-pub-3940256099942544/1033173712';

  static const productionBannerAndroid = 'TODO_ANDROID_BANNER';
  static const productionBannerIos = 'TODO_IOS_BANNER';
  static const productionInterstitialAndroid = 'TODO_ANDROID_INTERSTITIAL';
  static const productionInterstitialIos = 'TODO_IOS_INTERSTITIAL';
}

