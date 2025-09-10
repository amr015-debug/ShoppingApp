import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ProductsByCategoryScreen extends StatefulWidget {
  final String category;
  const ProductsByCategoryScreen({super.key, required this.category});

  @override
  State<ProductsByCategoryScreen> createState() => _ProductsByCategoryScreenState();
}

class _ProductsByCategoryScreenState extends State<ProductsByCategoryScreen> {
  List<dynamic> products = [];
  bool loading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      // Clean and format category name
      final categoryFormatted = widget.category.toLowerCase().replaceAll(' ', '-');
      final url = "https://dummyjson.com/products/category/$categoryFormatted";
      
      final res = await http.get(Uri.parse(url));
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final productsList = data["products"] as List<dynamic>? ?? [];
        
        setState(() {
          products = productsList;
          loading = false;
          errorMessage = null;
        });
      } else {
        // Try alternative: fetch all categories to see available ones
        await _tryFetchFromAllProducts();
      }
    } catch (e) {
      await _tryFetchFromAllProducts();
    }
  }

  Future<void> _tryFetchFromAllProducts() async {
    try {
      final res = await http.get(Uri.parse("https://dummyjson.com/products"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final allProducts = data["products"] as List<dynamic>? ?? [];
        
        // Filter products by category
        final filteredProducts = allProducts.where((product) {
          final productCategory = (product["category"] ?? "").toString().toLowerCase();
          final searchCategory = widget.category.toLowerCase();
          return productCategory.contains(searchCategory) || 
                 searchCategory.contains(productCategory);
        }).toList();
        
        setState(() {
          products = filteredProducts;
          loading = false;
          errorMessage = filteredProducts.isEmpty ? "No products found for category '${widget.category}'" : null;
        });
      } else {
        throw Exception("Failed to load products");
      }
    } catch (e) {
      setState(() {
        loading = false;
        errorMessage = "Error loading products: $e";
      });
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠ $errorMessage")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
          ? Center(child: Text(errorMessage!))
          : products.isEmpty
          ? const Center(child: Text("No products found"))
          : ListView.builder(
        itemCount: products.length,
        itemBuilder: (context, i) {
          final p = products[i] as Map<String, dynamic>;
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  (p["thumbnail"] ?? "") as String,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported),
                ),
              ),
              title: Text((p["title"] ?? "").toString()),
              subtitle: Text("\$${p["price"]}"),
            ),
          );
        },
      ),
    );
  }
}