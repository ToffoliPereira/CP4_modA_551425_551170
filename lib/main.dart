import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

// ---------------------------
// ROTAS
// ---------------------------

class AppRoutes {
  static const home = '/';
  static const details = '/details';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(builder: (_) => const ProductListScreen());
      case details:
        final product = settings.arguments as Product;
        return MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        );
      default:
        return MaterialPageRoute(
          builder: (_) =>
              const Scaffold(body: Center(child: Text('Rota não encontrada!'))),
        );
    }
  }
}

// ---------------------------
// MODELO DE PRODUTO
// ---------------------------
class Product {
  final int id;
  final String nome;
  final String descricao;
  final String imagem;
  final String preco;

  Product({
    required this.id,
    required this.nome,
    required this.descricao,
    required this.imagem,
    required this.preco,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      nome: json['nome'],
      descricao: json['descricao'],
      imagem: json['imagem'],
      preco: json['preco'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'descricao': descricao,
    'imagem': imagem,
    'preco': preco,
  };
}

// ---------------------------
// APP PRINCIPAL
// ---------------------------

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Itens Genéricos',
      theme: ThemeData(primarySwatch: Colors.purple),
      initialRoute: AppRoutes.home,
      onGenerateRoute: AppRoutes.generateRoute,
      debugShowCheckedModeBanner: false,
    );
  }
}

// ---------------------------
// TELA DE LISTA
// ---------------------------
class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  List<Product> products = [];
  Product? lastViewed;
  static const _keyRecente = 'Recente';

  @override
  void initState() {
    super.initState();
    _loadProducts();
    _loadLastViewed();
  }

  Future<void> _loadProducts() async {
    final jsonString = await rootBundle.loadString("assets/pratos.json");
    final List<dynamic> jsonList = json.decode(jsonString);
    setState(() {
      products = jsonList.map((json) => Product.fromJson(json)).toList();
    });
  }

  Future<void> _loadLastViewed() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyRecente);
    if (jsonStr != null) {
      final map = jsonDecode(jsonStr) as Map<String, dynamic>;
      setState(() {
        lastViewed = Product.fromJson(map);
      });
    }
  }

  Future<void> _saveLastViewed(Product product) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyRecente, jsonEncode(product.toJson()));
    setState(() {
      lastViewed = product;
    });
  }

  void _openDetails(Product product) async {
    await _saveLastViewed(product);
    if (!mounted) return;
    Navigator.pushNamed(
      context,
      AppRoutes.details,
      arguments: product,
    ).then((_) => _loadLastViewed());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      appBar: AppBar(
        backgroundColor: Colors.pink[100],
        title: const Text(
          "Itens Genéricos",
          style: TextStyle(color: Colors.black87),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          if (lastViewed != null) ...[
            const Row(
              children: [
                Icon(Icons.history, color: Colors.black87),
                SizedBox(width: 6),
                Text(
                  "Último item visto",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 8),
            LastViewedCard(
              product: lastViewed!,
              onTap: () => _openDetails(lastViewed!),
            ),
            const SizedBox(height: 16),
          ],
          const Row(
            children: [
              Icon(Icons.local_fire_department, color: Colors.red),
              SizedBox(width: 6),
              Text(
                "Em alta",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...products.map(
            (p) => ProductCard(product: p, onTap: () => _openDetails(p)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD ÚLTIMO PRODUTO
// ---------------------------
class LastViewedCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const LastViewedCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.pink[50],
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                product.imagem,
                width: 200,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nome,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      product.descricao,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Text(
                "R\$ ${product.preco}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------
// WIDGET: CARD PRODUTO
// ---------------------------
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      color: Colors.pink[50],
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                product.imagem,
                width: 100,
                height: 100,
                fit: BoxFit.cover,
              ),
            ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.nome,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      product.descricao,
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
              ),
              Text(
                "R\$ ${product.preco}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(width: 12),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------
// TELA DE DETALHES
// ---------------------------
class ProductDetailScreen extends StatelessWidget {
  final Product product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.pink[50],
      appBar: AppBar(
        backgroundColor: Colors.pink[100],
        title: Text(
          product.nome,
          style: const TextStyle(color: Colors.black87),
        ),
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 50),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                product.imagem,
                width: 450,
                height: 300,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              product.nome,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              product.descricao,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
              decoration: BoxDecoration(
                color: Colors.pink[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                "Preço: R\$ ${product.preco}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
