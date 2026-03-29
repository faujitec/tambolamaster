import 'dart:io';

import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:tambola_master_house/core/constants/ad_unit_ids.dart';

class AdService {
  AdService._();
  static final instance = AdService._();

  Future<void> initialize() => MobileAds.instance.initialize();

  String bannerUnitId() {
    if (AdUnitIds.useTestAds) return AdUnitIds.testBanner;
    if (Platform.isAndroid) return AdUnitIds.productionBannerAndroid;
    return AdUnitIds.productionBannerIos;
  }

  String interstitialUnitId() {
    if (AdUnitIds.useTestAds) return AdUnitIds.testInterstitial;
    if (Platform.isAndroid) return AdUnitIds.productionInterstitialAndroid;
    return AdUnitIds.productionInterstitialIos;
  }
}

