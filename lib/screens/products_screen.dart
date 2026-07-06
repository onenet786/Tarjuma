import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/data.dart';
import '../models/product.dart';

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() {
      _products.addAll(AppData.sampleProducts);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddProductDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _products.length,
                itemBuilder: (context, index) => _ProductCard(product: _products[index]),
              ),
      ),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    final titleController = TextEditingController();
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sell a Product'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Product title')),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Seller name')),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone / WhatsApp')),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price in PKR'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final product = Product(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text,
                titleUrdu: titleController.text,
                description: 'Product listed via app',
                descriptionUrdu: 'ایپ کے ذریعے درج کردہ مصنوع',
                category: 'Other',
                sellerName: nameController.text,
                sellerPhone: phoneController.text,
                images: ['product_default'],
                price: int.tryParse(priceController.text) ?? 0,
                location: 'Pakistan',
                createdAt: DateTime.now(),
              );
              setState(() => _products.insert(0, product));
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 160,
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Icon(
              _iconFromImage(product.images.isNotEmpty ? product.images.first : null),
              size: 80,
              color: theme.colorScheme.primary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Chip(label: Text(product.category)),
                    if (product.stock != null)
                      Text('Stock: ${product.stock}'),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.title,
                  style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  product.titleUrdu,
                  textDirection: TextDirection.rtl,
                  style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary),
                ),
                const SizedBox(height: 8),
                Text(product.description),
                const SizedBox(height: 8),
                Text(
                  'Price: ${product.price} PKR ${product.negotiable ? "(Negotiable)" : ""}',
                  style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
                ),
                Text('Seller: ${product.sellerName} • ${product.location}'),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _call(product.sellerPhone),
                        icon: const Icon(Icons.phone),
                        label: const Text('Call'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _whatsapp(product.sellerWhatsapp ?? product.sellerPhone),
                        icon: const Icon(Icons.chat),
                        label: const Text('WhatsApp'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _iconFromImage(String? image) {
    switch (image) {
      case 'shawl_1':
        return Icons.checkroom;
      case 'honey_1':
        return Icons.breakfast_dining;
      default:
        return Icons.shopping_bag;
    }
  }

  Future<void> _call(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }

  Future<void> _whatsapp(String phone) async {
    final uri = Uri.parse('https://wa.me/${phone.replaceAll('+', '')}');
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}
