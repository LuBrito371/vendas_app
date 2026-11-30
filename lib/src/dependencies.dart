import 'package:cbl_flutter/cbl_flutter.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:vendas_app/src/data/datasources/local/category/category_couchbase_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/client/client_couchbase_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/order/order_couchbase_local_datasource.dart';
import 'package:vendas_app/src/data/datasources/local/product/product_couchbase_local_datasource.dart';
import 'package:vendas_app/src/data/repositories/category/category_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/client/client_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/order/order_repository_impl.dart';
import 'package:vendas_app/src/data/repositories/product/product_repository_impl.dart';
import 'package:vendas_app/src/data/seed/demo_seed_data.dart';
import 'package:vendas_app/src/features/cart/cart_viewmodel.dart';
import 'package:vendas_app/src/features/category/category_viewmodel.dart';
import 'package:vendas_app/src/features/client/client_viewmodel.dart';
import 'package:vendas_app/src/features/order/order_viewmodel.dart';
import 'package:vendas_app/src/features/product/product_viewmodel.dart';
import 'package:vendas_app/src/features/settings/settings_viewmodel.dart';
import 'package:vendas_app/src/services/couchbase_service.dart';

class AppDependencies {
  static late CouchbaseService couchbaseService;

  static Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    await CouchbaseLiteFlutter.init();

    couchbaseService = CouchbaseService();
    await couchbaseService.init();
    await _seedInitialData();
  }

  static Future<void> _seedInitialData() async {
    final categoryDatasource = CategoryCouchbaseLocalDatasource(couchbaseService);
    final clientDatasource = ClientCouchbaseLocalDatasource(couchbaseService);
    final productDatasource = ProductCouchbaseLocalDatasource(couchbaseService);
    final orderDatasource = OrderCouchbaseLocalDatasource(couchbaseService);

    if ((await categoryDatasource.getAll()).isEmpty) {
      for (final category in DemoSeedData.createCategories()) {
        await categoryDatasource.add(category);
      }
    }

    if ((await clientDatasource.getAll()).isEmpty) {
      for (final client in DemoSeedData.createClients()) {
        await clientDatasource.add(client);
      }
    }

    if ((await productDatasource.getAll()).isEmpty) {
      for (final product in DemoSeedData.createProducts()) {
        await productDatasource.add(product);
      }
    }

    if ((await orderDatasource.getAll()).isEmpty) {
      for (final order in DemoSeedData.createOrders()) {
        await orderDatasource.add(order);
      }
    }
  }

  static List<SingleChildWidget> get providers {
    // Inicialização de DataSources
    final clientDatasource = ClientCouchbaseLocalDatasource(couchbaseService);
    final productDatasource = ProductCouchbaseLocalDatasource(couchbaseService);
    final orderDatasource = OrderCouchbaseLocalDatasource(couchbaseService);
    final categoryDatasource = CategoryCouchbaseLocalDatasource(couchbaseService);

    // Inicialização de Repositories
    final clientRepository = ClientRepositoryImpl(clientDatasource);
    final productRepository = ProductRepositoryImpl(productDatasource);
    final orderRepository = OrderRepositoryImpl(orderDatasource);
    final categoryRepository = CategoryRepositoryImpl(categoryDatasource);

    return [
      ChangeNotifierProvider(
        create: (_) => ClientViewModel(clientRepository)..loadClients(),
      ),
      ChangeNotifierProvider(
        create: (_) => CategoryViewModel(categoryRepository)..loadCategories(),
      ),
      ChangeNotifierProvider(
        create: (_) => ProductViewModel(productRepository)..loadProducts(),
      ),
      ChangeNotifierProvider(
        create: (_) => OrderViewModel(orderRepository)..loadOrders(),
      ),
      ChangeNotifierProvider(
        create: (_) => CartViewModel(orderRepository),
      ),
      ChangeNotifierProvider(
        create: (_) => SettingsViewModel(),
      ),
    ];
  }
}
