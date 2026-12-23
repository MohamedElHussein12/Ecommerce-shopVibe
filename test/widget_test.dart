import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:final_app/core/storage/local_storage_service.dart';
import 'package:final_app/core/utils/validators.dart';
import 'package:final_app/features/cart/presentation/cubit/cart_cubit.dart';
import 'package:final_app/features/home/data/models/product_model.dart';
import 'package:material_ui/material_ui.dart';
import 'package:final_app/features/home/presentation/widgets/offers_carousel.dart';
import 'package:final_app/main.dart';

void main() {
  group('Validators', () {
    test('validates email addresses correctly', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email(''), isNotNull);
    });

    test('validates prices correctly', () {
      expect(Validators.price('19.99'), isNull);
      expect(Validators.price('0'), isNotNull);
      expect(Validators.price('-5'), isNotNull);
      expect(Validators.price('abc'), isNotNull);
    });
  });

  group('CartCubit', () {
    const sampleProduct = ProductModel(
      id: 1,
      title: 'Test Headphones',
      description: 'Wireless studio sound',
      category: 'electronics',
      price: 100.0,
      discountPercentage: 20.0,
      rating: 4.5,
      stock: 10,
    );

    test('computes subtotal, discount, and total accurately', () {
      final cubit = CartCubit();
      cubit.addToCart(sampleProduct, quantity: 2);

      expect(cubit.state.totalQuantity, 2);
      expect(cubit.state.subtotal, closeTo(200.0, 0.001));
      expect(cubit.state.totalDiscount, closeTo(40.0, 0.001));
      expect(cubit.state.totalPrice, closeTo(160.0, 0.001));

      cubit.decrementQuantity(sampleProduct.id);
      expect(cubit.state.totalQuantity, 1);
      expect(cubit.state.totalPrice, closeTo(80.0, 0.001));

      cubit.clearCart();
      expect(cubit.state.isEmpty, isTrue);
      cubit.close();
    });
  });

  testWidgets('ShopVibeApp renders splash branding and navigates to onboarding',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = await LocalStorageService.create();

    await tester.pumpWidget(ShopVibeApp(storage: storage));
    expect(find.text('ShopVibe'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1800));
    await tester.pumpAndSettle();

    expect(find.text('Discover Curated Picks'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('OffersCarousel does not overflow on long Rolex price',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const watch = ProductModel(
      id: 98,
      title: 'Rolex Cellini Moonphase',
      description: 'Luxury watch',
      category: 'mens-watches',
      price: 12999.99,
      discountPercentage: 17.52,
      rating: 4.9,
      stock: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OffersCarousel(
            offers: const [watch],
            onTapOffer: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Rolex Cellini Moonphase'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
