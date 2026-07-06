import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  RewardedAd? _rewardedAd;
  bool _isLoading = false;

  // Test Rewarded Ad Unit ID for Android
  static const String _rewardedAdUnitId = 'ca-app-pub-3940256099942544/5224354917';

  bool get isAdLoaded => _rewardedAd != null;
  bool get isLoading => _isLoading;

  void loadRewardedAd({
    VoidCallback? onAdLoaded,
    VoidCallback? onAdFailedToLoad,
  }) {
    if (_rewardedAd != null || _isLoading) {
      onAdLoaded?.call();
      return;
    }

    _isLoading = true;
    RewardedAd.load(
      adUnitId: _rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isLoading = false;
          onAdLoaded?.call();
        },
        onAdFailedToLoad: (error) {
          debugPrint('Rewarded ad failed to load: $error');
          _rewardedAd = null;
          _isLoading = false;
          onAdFailedToLoad?.call();
        },
      ),
    );
  }

  void showRewardedAd({
    required Function(int coinsEarned) onRewardEarned,
    required VoidCallback onAdClosed,
    VoidCallback? onAdFailedToShow,
  }) {
    if (_rewardedAd == null) {
      onAdFailedToShow?.call();
      return;
    }

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        onAdClosed();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        debugPrint('Rewarded ad failed to show: $error');
        ad.dispose();
        _rewardedAd = null;
        onAdFailedToShow?.call();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        // Fallback to 10 if amount is unspecified
        final amount = reward.amount.toInt() > 0 ? reward.amount.toInt() : 10;
        onRewardEarned(amount);
      },
    );
  }
}
