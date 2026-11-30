import 'package:vendas_app/src/models/category_model.dart';
import 'package:vendas_app/src/models/client_model.dart';
import 'package:vendas_app/src/models/order_model.dart';
import 'package:vendas_app/src/models/product_model.dart';

class DemoSeedData {
  DemoSeedData._();

  static List<CategoryModel> createCategories() {
    return [
      CategoryModel(id: 'cat-informatica', name: 'Informática'),
      CategoryModel(id: 'cat-moveis', name: 'Móveis'),
      CategoryModel(id: 'cat-geral', name: 'Geral'),
    ];
  }

  static List<ClientModel> createClients() {
    return [
      ClientModel(
        id: 'cli-joao',
        name: 'João Silva',
        email: 'joao.silva@example.com',
        phone: '11999999999',
      ),
      ClientModel(
        id: 'cli-maria',
        name: 'Maria Souza',
        email: 'maria.souza@example.com',
        phone: '21988888888',
      ),
    ];
  }

  static List<ProductModel> createProducts() {
    return [
      ProductModel(
        id: 'prod-notebook-pro-15',
        name: 'Notebook Pro 15',
        price: 8500.0,
        imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?q=80&w=600&auto=format&fit=crop',
        category: 'Informática',
      ),
      ProductModel(
        id: 'prod-cadeira-ergonomica',
        name: 'Cadeira Ergonômica',
        price: 1250.0,
        imageUrl: 'https://images.unsplash.com/photo-1505843490538-5133c6c7d0e1?q=80&w=600&auto=format&fit=crop',
        category: 'Móveis',
      ),
      ProductModel(
        id: 'prod-teclado-mecanico-rgb',
        name: 'Teclado Mecânico RGB',
        price: 450.0,
        imageUrl: 'https://images.unsplash.com/photo-1595225476474-87563907a212?q=80&w=600&auto=format&fit=crop',
        category: 'Informática',
      ),
      ProductModel(
        id: 'prod-monitor-ultrawide-34',
        name: 'Monitor UltraWide 34"',
        price: 3200.0,
        imageUrl: 'https://images.unsplash.com/photo-1527443224154-c4a3942d3acf?q=80&w=600&auto=format&fit=crop',
        category: 'Informática',
      ),
      ProductModel(
        id: 'prod-mouse-sem-fio',
        name: 'Mouse Sem Fio',
        price: 180.0,
        imageUrl: 'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?q=80&w=600&auto=format&fit=crop',
        category: 'Informática',
      ),
      ProductModel(
        id: 'prod-mesa-escritorio-l',
        name: 'Mesa de Escritório L',
        price: 980.0,
        imageUrl: 'https://url-invalida-para-demo.local/imagem-quebrada.png',
        category: 'Móveis',
      ),
      ProductModel(
        id: 'prod-headset-bluetooth',
        name: 'Headset Bluetooth',
        price: 320.0,
        imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?q=80&w=600&auto=format&fit=crop',
        category: 'Geral',
      ),
    ];
  }

  static List<OrderModel> createOrders() {
    final clients = createClients();
    final products = createProducts();

    return [
      OrderModel(
        id: 'ord-0001-demo',
        client: clients[0],
        date: DateTime(2026, 11, 20, 14, 30),
        items: [
          OrderItem(product: products[0], quantity: 1),
          OrderItem(product: products[2], quantity: 2),
          OrderItem(product: products[4], quantity: 3),
        ],
      ),
      OrderModel(
        id: 'ord-0002-demo',
        client: clients[1],
        date: DateTime(2026, 11, 18, 10, 15),
        items: [
          OrderItem(product: products[1], quantity: 2),
          OrderItem(product: products[3], quantity: 1),
        ],
      ),
    ];
  }
}
