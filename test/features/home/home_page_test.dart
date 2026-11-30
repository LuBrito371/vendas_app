import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/data/datasources/local/order/order_memory_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_memory_local_datasource.dart';
import 'package:vendas_app/src/data/repositories/order/order_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/product/product_repository_impl.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/home/home_page.dart';
import 'package:vendas_app/src/features/home/widgets/product_card.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';

Future<({ProductViewModel productVm, CartViewModel cartVm})> _pumpHomePage(
  WidgetTester tester,
) async {
  final productVm = ProductViewModel(
    ProductRepositoryImpl(ProductMemoryLocalDatasource()),
  );
  final cartVm = CartViewModel(
    OrderRepositoryImpl(OrderMemoryLocalDatasource()),
  );
  await productVm.loadProducts();

  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: productVm),
        ChangeNotifierProvider.value(value: cartVm),
        ChangeNotifierProvider(create: (_) => SettingsViewModel()),
      ],
      child: const MaterialApp(
        home: HomePage(),
      ),
    ),
  );
  await tester.pumpAndSettle();

  return (productVm: productVm, cartVm: cartVm);
}

void main() {
  testWidgets('HomePage renders GridView, Tooltips, and toggles favorite/cart', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = await _pumpHomePage(tester);

    expect(find.byType(GridView), findsOneWidget);
    expect(find.byType(ProductCard), findsWidgets);
    expect(find.byTooltip('Ordenar produtos'), findsOneWidget);
    expect(find.byTooltip('Adicionar aos favoritos'), findsWidgets);
    expect(find.byTooltip('Adicionar ao carrinho'), findsWidgets);

    // Toggle favorite on first visible product
    await tester.tap(find.byTooltip('Adicionar aos favoritos').first);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Remover dos favoritos'), findsOneWidget);
    expect(find.text('Favoritos'), findsOneWidget);

    // Add first visible product to cart
    await tester.tap(find.byTooltip('Adicionar ao carrinho').first);
    await tester.pumpAndSettle();

    expect(state.cartVm.totalItemsCount, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('HomePage SimpleDialog sorts products and preserves category filter', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final state = await _pumpHomePage(tester);

    // Filter to Informática first
    await tester.tap(find.widgetWithText(FilterChip, 'Informática'));
    await tester.pumpAndSettle();
    expect(
      state.productVm.products.every((p) => p.category == 'Informática'),
      isTrue,
    );

    // Open sort SimpleDialog
    await tester.tap(find.byTooltip('Ordenar produtos'));
    await tester.pumpAndSettle();

    expect(find.byType(SimpleDialog), findsOneWidget);
    expect(find.text('Ordenar por:'), findsOneWidget);
    expect(find.text('Nome (A-Z)'), findsOneWidget);
    expect(find.text('Nome (Z-A)'), findsOneWidget);
    expect(find.text('Preço (Menor para Maior)'), findsOneWidget);
    expect(find.text('Preço (Maior para Menor)'), findsOneWidget);

    // Select price ascending
    await tester.tap(find.text('Preço (Menor para Maior)'));
    await tester.pumpAndSettle();

    final sortedPrices = state.productVm.products.map((p) => p.price).toList();
    expect(sortedPrices, [180.0, 450.0, 3200.0, 8500.0]);
    expect(state.productVm.currentCategory, 'Informática');

    // Dismissing dialog (null) keeps current sort unchanged
    await tester.tap(find.byTooltip('Ordenar produtos'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    expect(
      state.productVm.products.map((p) => p.price).toList(),
      [180.0, 450.0, 3200.0, 8500.0],
    );
  });

  testWidgets('ProductCard shows fallback visual when imageUrl is empty or fails to load', (
    tester,
  ) async {
    final productVm = ProductViewModel(
      ProductRepositoryImpl(ProductMemoryLocalDatasource()),
    );
    final cartVm = CartViewModel(
      OrderRepositoryImpl(OrderMemoryLocalDatasource()),
    );
    final allProducts = await ProductMemoryLocalDatasource().getAll();
    final emptyImageProduct = allProducts.first.copyWith(imageUrl: '');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 230,
            child: ProductCard(
              product: emptyImageProduct,
              productViewModel: productVm,
              cartViewModel: cartVm,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Imagem indisponível'), findsOneWidget);
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);

    final brokenImageProduct = allProducts.firstWhere(
      (p) => p.imageUrl.contains('url-invalida-para-demo'),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 180,
            height: 230,
            child: ProductCard(
              product: brokenImageProduct,
              productViewModel: productVm,
              cartViewModel: cartVm,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Imagem indisponível'), findsOneWidget);
    expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
