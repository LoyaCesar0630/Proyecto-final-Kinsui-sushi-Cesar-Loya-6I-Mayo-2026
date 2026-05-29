import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';

class ShopProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  List<Product> _products = [];

  List<Product> get products => _products;

  List<Product> get popularProducts {
    List<Product> sorted = List.from(_products);
    bool hasSales = sorted.any((p) => p.salesCount > 0);
    if (hasSales) {
      sorted.sort((a, b) => b.salesCount.compareTo(a.salesCount));
    } else {
      // Si no hay ventas, devuelve los últimos agregados (id o reversa de lista ficticia)
      sorted = sorted.reversed.toList();
    }
    return sorted.take(5).toList();
  }

  // Obtiene la lista de categorías únicas basadas en tus productos de Firebase
  List<String> get categories {
    final allCats = _products.map((p) => p.category).toList();
    return ['Todos', ...allCats.toSet().toList()];
  }

  Product? get lastAddedProduct {
    return _products.isNotEmpty ? _products.last : null;
  }

  Future<void> fetchProducts() async {
    _db.collection('products').snapshots().listen((snapshot) {
      _products = snapshot.docs.map((doc) => Product.fromFirestore(doc.data(), doc.id)).toList();
      notifyListeners();
    });
  }
}