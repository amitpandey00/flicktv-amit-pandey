enum WalletFeatureType { singleTapPayments, zeroFailures, realtimeRefunds }

class WalletFeature {
  final WalletFeatureType type;
  final String title;
  final String subtitle;

  const WalletFeature({
    required this.type,
    required this.title,
    required this.subtitle,
  });
}
