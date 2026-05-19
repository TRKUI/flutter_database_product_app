import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

void main() {
  runApp(MyApp());
}

class Product {
  final int? id;
  final String name;
  final String description;
  final int price;

  Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
    };
  }
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ProductPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ProductPage extends StatefulWidget {
  @override
  _ProductPageState createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {

  late Database database;
  List<Product> products = [];

  @override
  void initState() {
    super.initState();
    initDB();
  }

  Future<void> initDB() async {
    database = await openDatabase(
      join(await getDatabasesPath(), 'products.db'),
      onCreate: (db, version) async {
        await db.execute(
          "CREATE TABLE products(id INTEGER PRIMARY KEY, name TEXT, description TEXT, price INTEGER)",
        );

        // 🔥 إدخال بيانات أولية
        await db.insert('products', {
          'name': 'iPhone',
          'description': 'Apple phone',
          'price': 1000
        });

        await db.insert('products', {
          'name': 'Samsung',
          'description': 'Samsung phone',
          'price': 900
        });

        await db.insert('products', {
          'name': 'Huawei',
          'description': 'Huawei phone',
          'price': 700
        });
      },
      version: 1,
    );

    loadProducts();
  }

  Future<void> loadProducts() async {
    final List<Map<String, dynamic>> maps =
        await database.query('products');

    setState(() {
      products = List.generate(maps.length, (i) {
        return Product(
          id: maps[i]['id'],
          name: maps[i]['name'],
          description: maps[i]['description'],
          price: maps[i]['price'],
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Products from Database"),
      ),
      body: ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];

          return Card(
            margin: EdgeInsets.all(10),
            child: ListTile(
              leading: Icon(Icons.phone_android),
              title: Text(product.name),
              subtitle: Text(product.description),
              trailing: Text("\$${product.price}"),
            ),
          );
        },
      ),
    );
  }
}