import 'package:flutter/material.dart';
import 'package:flutter_app/productcontroller.dart';
import '../widgets/product_card.dart';
import '../models/product_model.dart';

class ProductPage extends StatefulWidget {
  const ProductPage({super.key});

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  final ProductController productController = ProductController();

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future fetchData() async {
    await productController.fetchProduct();
    if (mounted) setState(() {});
  }

  // Modern Add/Update Dialog
  void productDialog({String? id, Data? product, required bool isUpdate}) {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: product?.productName);
    final imgController = TextEditingController(text: product?.img);
    final qtyController = TextEditingController(
      text: product?.qty?.toString() ?? '',
    );
    final unitPriceController = TextEditingController(
      text: product?.unitPrice?.toString() ?? '',
    );
    final totalPriceController = TextEditingController(
      text: product?.totalPrice?.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isUpdate ? 'Update Product' : 'Add Product'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: 'Product Name'),
                  validator: (value) =>
                      value!.isEmpty ? 'Enter a product name' : null,
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: imgController,
                  decoration: InputDecoration(labelText: 'Product Image URL'),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Quantity'),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: unitPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Unit Price'),
                ),
                SizedBox(height: 10),
                TextFormField(
                  controller: totalPriceController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: 'Total Price'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;

              final qty = int.tryParse(qtyController.text) ?? 0;
              final unit = int.tryParse(unitPriceController.text) ?? 0;
              final total = int.tryParse(totalPriceController.text) ?? 0;

              bool success;
              if (isUpdate && id != null) {
                success = await productController.updateProduct(
                  id,
                  nameController.text,
                  imgController.text,
                  qty,
                  unit,
                  total,
                );
              } else {
                success = await productController.createProduct(
                  nameController.text,
                  imgController.text,
                  qty,
                  unit,
                  total,
                );
              }

              if (success) {
                await fetchData();
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isUpdate ? 'Product Updated' : 'Product Added',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Something went wrong...')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Product CRUD', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: SafeArea(
        child: GridView.builder(
          padding: EdgeInsets.all(12),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.7,
          ),
          itemCount: productController.products.length,
          itemBuilder: (context, index) {
            final product = productController.products[index];
            return ProductCard(
              product: product,
              onEdit: () => productDialog(
                id: product.sId,
                product: product,
                isUpdate: true,
              ),
              onDelete: () async {
                if (product.sId != null) {
                  final success = await productController.deleteProduct(
                    product.sId!,
                  );
                  if (success) {
                    await fetchData();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Product Deleted')),
                    );
                  }
                }
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => productDialog(isUpdate: false),
        child: Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
