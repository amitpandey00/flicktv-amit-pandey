import '../../domain/entities/wallet_feature.dart';

abstract class WalletState {
  const WalletState();
}

class WalletInitial extends WalletState {
  const WalletInitial();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

class WalletLoaded extends WalletState {
  final List<WalletFeature> features;

  const WalletLoaded({required this.features});
}

class WalletError extends WalletState {
  final String message;

  const WalletError({required this.message});
}
