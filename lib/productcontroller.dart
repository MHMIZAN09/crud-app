import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_app/utils/api_service.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';

class ProductController {
  List<Data> products = [];

  // Fetch products
  Future<void> fetchProduct() async {
    try {
      final response = await http.get(Uri.parse(ApiService.readProduct));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        ProductModel model = ProductModel.fromJson(data);
        products = model.data ?? [];
      } else {
        if (kDebugMode) {
          print('Failed to fetch products. Status: ${response.statusCode}');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching products: $e');
      }
    }
  }

  // Create product
  Future<bool> createProduct(
    String name,
    String img,
    int qty,
    int unitPrice,
    int totalPrice,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiService.createProduct),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "ProductName": name,
          "ProductCode": DateTime.now().microsecondsSinceEpoch,
          "Img": img,
          "Qty": qty,
          "UnitPrice": unitPrice,
          "TotalPrice": totalPrice,
        }),
      );

      if (response.statusCode == 200) {
        await fetchProduct();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to create product: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error creating product: $e');
      }
      return false;
    }
  }

  // Update product
  Future<bool> updateProduct(
    String productId,
    String name,
    String img,
    int qty,
    int unitPrice,
    int totalPrice,
  ) async {
    try {
      final response = await http.post(
        Uri.parse(ApiService.updateProduct(productId)),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "ProductName": name,
          "ProductCode": DateTime.now().microsecondsSinceEpoch,
          "Img": img,
          "Qty": qty,
          "UnitPrice": unitPrice,
          "TotalPrice": totalPrice,
        }),
      );

      if (response.statusCode == 200) {
        await fetchProduct();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to update product: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error updating product: $e');
      }
      return false;
    }
  }

  // Delete product
  Future<bool> deleteProduct(String productId) async {
    try {
      final response = await http.get(
        Uri.parse(ApiService.deleteProduct(productId)),
      );

      if (response.statusCode == 200) {
        await fetchProduct();
        return true;
      } else {
        if (kDebugMode) {
          print('Failed to delete product: ${response.body}');
        }
        return false;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting product: $e');
      }
      return false;
    }
  }
}
