import 'dart:async';
import 'package:vendas_app/src/data/seed/demo_seed_data.dart';
import 'package:vendas_app/src/models/product_model.dart';
import 'product_local_datasource.dart';

class ProductMemoryLocalDatasource implements ProductLocalDatasource {
  final List<ProductModel> _items = [];
  final _controller = StreamController<List<ProductModel>>.broadcast();

  ProductMemoryLocalDatasource() {
    _items.addAll(DemoSeedData.createProducts());
  }

  @override
  Future<List<ProductModel>> getAll() async {
    return List.unmodifiable(_items);
  }

  @override
  Stream<List<ProductModel>> watchAll() {
    Future.microtask(() => _controller.add(List.unmodifiable(_items)));
    return _controller.stream;
  }

  @override
  Future<void> add(ProductModel product) async {
    _items.add(product);
    _controller.add(List.unmodifiable(_items));
  }

  @override
  Future<void> update(ProductModel product) async {
    final index = _items.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _items[index] = product;
      _controller.add(List.unmodifiable(_items));
    }
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((p) => p.id == id);
    _controller.add(List.unmodifiable(_items));
  }
}
