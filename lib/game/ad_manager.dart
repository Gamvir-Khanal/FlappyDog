import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class RewardedAdManager {
  RewardedAdManager._();
  static final RewardedAdManager instance = RewardedAdManager._();

  // static const String rewardedAdUnitId =
  //     'ca-app-pub-4133896244393222/6367117278';
  static const String rewardedAdUnitId =
      'ca-app-pub-3940256099942544/5224354917'; // Google test rewarded unit

  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  bool get isAdReady => _rewardedAd != null;

  void loadAd() {
    if (_isLoading || _rewardedAd != null) return;
    _isLoading = true;

    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _isLoading = false;
          _rewardedAd = ad;
        },
        onAdFailedToLoad: (error) {
          _isLoading = false;
          _rewardedAd = null;
          debugPrint('RewardedAd failed to load: $error');
        },
      ),
    );
  }

  void showAd({
    required VoidCallback onUserEarnedReward,
    VoidCallback? onAdUnavailable,
    VoidCallback? onAdClosed,
  }) {
    final ad = _rewardedAd;
    if (ad == null) {
      onAdUnavailable?.call();
      loadAd();
      return;
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        onAdClosed?.call();
        loadAd(); // Preload the next one.
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        onAdUnavailable?.call();
        loadAd();
      },
    );

    ad.show(
      onUserEarnedReward: (ad, reward) {
        onUserEarnedReward();
      },
    );
  }
}
