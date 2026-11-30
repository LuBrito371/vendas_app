import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:vendas_app/src/features/order/order_detail_page.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';

void main() {
  testWidgets('OrderDetailPage renders DataTable with formatted Brazilian currency and no overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final order = OrderModel(
      id: 'ord-0001-demo',
      client: ClientModel(
        name: 'João Silva',
        email: 'joao.silva@example.com',
        phone: '11999999999',
      ),
      items: [
        OrderItem(
          product: ProductModel(
            name: 'Notebook Pro 15',
            price: 8500.0,
            imageUrl: '',
            category: 'Informática',
          ),
          quantity: 1,
        ),
        OrderItem(
          product: ProductModel(
            name: 'Teclado Mecânico RGB',
            price: 450.0,
            imageUrl: '',
            category: 'Informática',
          ),
          quantity: 2,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: RouteSettings(name: '/orders/detail', arguments: order),
          builder: (_) => const OrderDetailPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is SingleChildScrollView && w.scrollDirection == Axis.horizontal,
      ),
      findsOneWidget,
    );
    expect(find.text('Produto'), findsOneWidget);
    expect(find.text('Qtd'), findsOneWidget);
    expect(find.text('Preço Unitário'), findsOneWidget);
    expect(find.text('Subtotal'), findsOneWidget);

    expect(find.text('Notebook Pro 15'), findsOneWidget);
    expect(find.text('Teclado Mecânico RGB'), findsOneWidget);
    expect(find.text(CurrencyHelper.format(8500.0)), findsNWidgets(2));
    expect(find.text(CurrencyHelper.format(450.0)), findsOneWidget);
    expect(find.text(CurrencyHelper.format(900.0)), findsOneWidget);
    expect(find.text(CurrencyHelper.format(9400.0)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
