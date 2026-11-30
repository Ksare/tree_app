class AppConstants {
  // health thresholds for tree stages
  static const int healthDead = 10;
  static const int healthDry = 30;
  static const int healthSprout = 60;
  static const int healthGrown = 85;

  // tree image sizes per stage
  static const double treeSizeDead = 90;
  static const double treeSizeDry = 100;
  static const double treeSizeSprout = 115;
  static const double treeSizeGrown = 130;
  static const double treeSizeBloom = 145;

  // daily progress thresholds
  static const double progressThresholdHigh = 0.8;
  static const double progressThresholdLow = 0.5;

  // health changes per day result
  static const int healthGainHigh = 10;
  static const int healthGainLow = 5;
  static const int healthLoss = 10;
}
