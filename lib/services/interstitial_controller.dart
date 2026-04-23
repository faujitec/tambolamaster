import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:tambola_master_house/services/ad_service.dart';

class InterstitialController {
  InterstitialAd? _ad;
  bool _loading = false;
  final Map<String, int> _counts = {};

  // Count-based interstitial policy (tune as needed).
  static const int ticketsGenerateEvery = 2; // Show ad every 2nd time a ticket is generated
  static const int ticketsExportEvery = 1; // Save/Share/PDF
  static const int rulesAddEvery = 1; // Add custom rule
  static const int meaningsEditEvery = 1; // Edit meaning (can be frequent)

  void preload() {
    if (_loading || _ad != null) return;
    _loading = true;
    InterstitialAd.load(
      adUnitId: AdService.instance.interstitialUnitId(),
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _loading = false;
          _ad = ad;
        },
        onAdFailedToLoad: (_) {
          _loading = false;
          _ad = null;
        },
      ),
    );
  }

  void registerEvent(String placement) {
    final next = (_counts[placement] ?? 0) + 1;
    _counts[placement] = next;

    final every = switch (placement) {
      'tickets_generate' => ticketsGenerateEvery,
      'tickets_save' ||
      'tickets_share' ||
      'tickets_pdf' =>
        ticketsExportEvery,
      'rules_add' => rulesAddEvery,
      'meanings_edit' => meaningsEditEvery,
      _ => 4,
    };

    if (every <= 0) return;
    if (next % every != 0) return;
    showIfAvailable();
  }

  void showIfAvailable() {
    final ad = _ad;
    if (ad == null) return;
    _ad = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        preload();
      },
      onAdFailedToShowFullScreenContent: (ad, _) {
        ad.dispose();
        preload();
      },
    );
    ad.show();
  }
}

