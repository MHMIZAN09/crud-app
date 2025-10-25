import 'package:flutter/material.dart';
import 'package:flutter_app/product_page.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter CRUD App',
      debugShowCheckedModeBanner: false,
      home: ProductPage(),
    );
  }
}
