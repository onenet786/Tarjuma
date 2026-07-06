import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../constants/data.dart';
import '../models/service.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  final List<ServiceListing> _services = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  Future<void> _loadServices() async {
    await Future.delayed(const Duration(milliseconds: 600));
    setState(() {
      _services.addAll(AppData.sampleServices);
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddServiceDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: _services.length,
                itemBuilder: (context, index) => _ServiceCard(service: _services[index]),
              ),
      ),
    );
  }

  void _showAddServiceDialog(BuildContext context) {
    final nameController = TextEditingController();
    final titleController = TextEditingController();
    final phoneController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('List Your Service'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Service title')),
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Your name')),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone / WhatsApp')),
              TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Price in PKR'), keyboardType: TextInputType.number),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              final service = ServiceListing(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: titleController.text,
                titleUrdu: titleController.text,
                description: 'Service listed via app',
                descriptionUrdu: 'ایپ کے ذریعے درج کردہ خدمت',
                category: 'Other',
                providerName: nameController.text,
                providerPhone: phoneController.text,
                price: int.tryParse(priceController.text) ?? 0,
                location: 'Pakistan',
                createdAt: DateTime.now(),
              );
              setState(() => _services.insert(0, service));
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final ServiceListing service;

  const _ServiceCard({required this.service});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Chip(label: Text(service.category)),
                if (service.rating != null)
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 18),
                      Text(service.rating!.toStringAsFixed(1)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              service.title,
              style: GoogleFonts.notoSans(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              service.titleUrdu,
              textDirection: TextDirection.rtl,
              style: GoogleFonts.notoSans(fontSize: 16, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(service.description),
            const SizedBox(height: 8),
            Text('Provider: ${service.providerName}'),
            Text('Location: ${service.location}'),
            Text(
              'Price: ${service.price} PKR ${service.priceUnit}',
              style: GoogleFonts.notoSans(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _call(service.providerPhone),
                    icon: const Icon(Icons.phone),
                    label: const Text('Call'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _whatsapp(service.providerWhatsapp ?? service.providerPhone),
                    icon: const Icon(Icons.chat),
                    label: const Text('WhatsApp'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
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
