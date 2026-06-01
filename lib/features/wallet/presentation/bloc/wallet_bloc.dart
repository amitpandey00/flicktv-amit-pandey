import 'dart:async';

import '../../domain/usecases/get_wallet_features.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc {
  final GetWalletFeatures _getWalletFeatures;

  final _eventController = StreamController<WalletEvent>();
  final _stateController = StreamController<WalletState>.broadcast();

  WalletState _currentState = const WalletInitial();
  WalletState get state => _currentState;
  Stream<WalletState> get stream => _stateController.stream;

  WalletBloc(this._getWalletFeatures) {
    _eventController.stream.listen(_handleEvent);
  }

  void add(WalletEvent event) {
    if (!_eventController.isClosed) _eventController.add(event);
  }

  Future<void> _handleEvent(WalletEvent event) async {
    if (event is LoadWallet) {
      _emit(const WalletLoading());
      try {
        final features = await _getWalletFeatures.call();
        _emit(WalletLoaded(features: features));
      } catch (e) {
        _emit(WalletError(message: e.toString()));
      }
    }
  }

  void _emit(WalletState state) {
    _currentState = state;
    if (!_stateController.isClosed) _stateController.add(state);
  }

  void dispose() {
    _eventController.close();
    _stateController.close();
  }
}
