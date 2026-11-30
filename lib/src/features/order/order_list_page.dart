import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vendas_app/src/application/helpers/currency_helper.dart';
import 'package:vendas_app/src/features/cart/widgets/cart_bottom_banner.dart';
import 'package:vendas_app/src/features/order/order_viewmodel.dart';

class OrderListPage extends StatelessWidget {
  const OrderListPage({super.key});

  String _shortOrderId(String id) => id.length > 8 ? id.substring(0, 8) : id;

  @override
  Widget build(BuildContext context) {
    final orderViewModel = context.watch<OrderViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pedidos Realizados'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: orderViewModel.orders.isEmpty
          ? const Center(child: Text('Nenhum pedido realizado.'))
          : ListView.builder(
              itemCount: orderViewModel.orders.length,
              itemBuilder: (context, index) {
                final order = orderViewModel.orders[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ListTile(
                    title: Text('Pedido #${_shortOrderId(order.id)}'),
                    subtitle: Text(
                      'Cliente: ${order.client.name}\nData: ${order.date.day}/${order.date.month}/${order.date.year}',
                    ),
                    trailing: Text(
                      CurrencyHelper.format(order.totalAmount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/orders/detail',
                        arguments: order,
                      );
                    },
                  ),
                );
              },
            ),
      bottomNavigationBar: const CartBottomBanner(),
    );
  }
}
