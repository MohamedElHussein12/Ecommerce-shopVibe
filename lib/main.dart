import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/cart/presentation/cubit/cart_cubit.dart';
import 'features/home/data/repositories/dummy_json_product_repository.dart';
import 'features/home/data/repositories/product_repository.dart';
import 'features/home/presentation/cubit/home_cubit.dart';
import 'features/onboarding/presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = await LocalStorageService.create();
  runApp(ShopVibeApp(storage: storage));
}

/// Root widget configuring dependency injection, BLoC providers, and Material 3 themes.
class ShopVibeApp extends StatelessWidget {
  const ShopVibeApp({super.key, required this.storage});

  final LocalStorageService storage;

  @override
  Widget build(BuildContext context) {
    final apiClient = ApiClient(storage: storage);
    final authRepository = AuthRepository(
      apiClient: apiClient,
      storage: storage,
    );
    // To switch backends (e.g. accessories-eshop.runasp.net), swap this instance.
    final ProductRepository productRepository =
        DummyJsonProductRepository(apiClient);

    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<LocalStorageService>.value(value: storage),
        RepositoryProvider<ApiClient>.value(value: apiClient),
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ProductRepository>.value(value: productRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit(storage)),
          BlocProvider<AuthCubit>(create: (_) => AuthCubit(authRepository)),
          BlocProvider<HomeCubit>(create: (_) => HomeCubit(productRepository)),
          BlocProvider<CartCubit>(create: (_) => CartCubit()),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp(
              title: AppConstants.appName,
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              home: const SplashScreen(),
            );
          },
        ),
      ),
    );
  }
}
