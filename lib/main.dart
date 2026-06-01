import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/theme/app_theme.dart';
import 'features/wallet/data/repositories/wallet_repository_impl.dart';
import 'features/wallet/domain/usecases/get_wallet_features.dart';
import 'features/wallet/presentation/bloc/wallet_bloc.dart';
import 'features/wallet/presentation/pages/wallet_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFF111111),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(const FlickTVApp());
}

class FlickTVApp extends StatefulWidget {
  const FlickTVApp({super.key});

  @override
  State<FlickTVApp> createState() => _FlickTVAppState();
}

class _FlickTVAppState extends State<FlickTVApp> {
  late final WalletBloc _walletBloc;

  @override
  void initState() {
    super.initState();
    const repository = WalletRepositoryImpl();
    const useCase = GetWalletFeatures(repository);
    _walletBloc = WalletBloc(useCase);
  }

  @override
  void dispose() {
    _walletBloc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Amit Pandey',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      home: WalletScreen(bloc: _walletBloc),
    );
  }
}
