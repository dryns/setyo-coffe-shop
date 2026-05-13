import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/order.dart';
import '../models/product.dart';
import '../widgets/coffee_background.dart';

class CheckoutPage extends StatefulWidget {
  final List<Product> cart;
  final String buyerName;
  final ValueChanged<Order> onCheckoutSuccess;

  const CheckoutPage({
    super.key,
    required this.cart,
    required this.buyerName,
    required this.onCheckoutSuccess,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  String _paymentMethod = 'Transfer BCA';

  static const String _bankInfo = 'BCA - 1234567890 a.n Setyo Coffee Shop';
  static const String _qrisInfo = 'Scan barcode QRIS Setyo Coffee Shop';
  static const List<String> _paymentMethods = [
    'Transfer BCA',
    'QRIS',
    'COD / Bayar di Tempat',
  ];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.buyerName;
  }

  int get totalPrice {
    return widget.cart.fold(0, (total, product) => total + product.price);
  }

  Map<int, _CheckoutEntry> get _groupedCart {
    final Map<int, _CheckoutEntry> items = {};

    for (final product in widget.cart) {
      final current = items[product.id];
      items[product.id] = _CheckoutEntry(
        product: product,
        quantity: (current?.quantity ?? 0) + 1,
      );
    }

    return items;
  }

  Future<void> _checkout() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final orderItems = _groupedCart.values
        .map(
          (item) => OrderItem(product: item.product, quantity: item.quantity),
        )
        .toList();

    final orderLines = orderItems
        .map((item) => '• ${item.product.name} (${item.quantity}x)')
        .join('\n');

    final paymentInfo = switch (_paymentMethod) {
      'Transfer BCA' => _bankInfo,
      'QRIS' => _qrisInfo,
      _ => 'COD / Bayar di tempat saat pesanan diterima',
    };

    final message =
        '''*PESANAN BARU - SETYO COFFEE SHOP*

*Nama:* ${_nameController.text.trim()}
*Alamat:* ${_addressController.text.trim()}

*Pesanan:*
$orderLines

*Catatan:*
${_noteController.text.trim().isEmpty ? '-' : _noteController.text.trim()}

*Total:* Rp $totalPrice

*Metode Pembayaran:* $_paymentMethod
$paymentInfo
''';

    final encodedMessage = Uri.encodeComponent(message);
    final url = Uri.parse('https://wa.me/6282135774100?text=$encodedMessage');

    final opened = await launchUrl(url, mode: LaunchMode.externalApplication);

    if (!mounted) return;

    if (opened) {
      final order = Order(
        buyerName: _nameController.text.trim(),
        address: _addressController.text.trim(),
        note: _noteController.text.trim(),
        paymentMethod: _paymentMethod,
        items: orderItems,
        total: totalPrice,
        createdAt: DateTime.now(),
      );

      widget.onCheckoutSuccess(order);
      Navigator.popUntil(context, (route) => route.isFirst);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tidak dapat membuka WhatsApp')),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(title: const Text('Checkout')),
      body: CoffeeBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pembeli',
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama pembeli wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.home),
                  ),
                  maxLines: 2,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Alamat wajib diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noteController,
                  decoration: const InputDecoration(
                    labelText: 'Pesan / Catatan',
                    prefixIcon: Icon(Icons.notes),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: _paymentMethod,
                  decoration: const InputDecoration(
                    labelText: 'Metode Pembayaran',
                    prefixIcon: Icon(Icons.payments),
                  ),
                  items: _paymentMethods
                      .map(
                        (method) => DropdownMenuItem(
                          value: method,
                          child: Text(method),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      _paymentMethod = value;
                    });
                  },
                ),
                const SizedBox(height: 24),
                Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Pesanan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ..._groupedCart.values.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${item.product.name} (${item.quantity})',
                                  ),
                                ),
                                Text(
                                  'Rp ${item.product.price * item.quantity}',
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Rp $totalPrice',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4E342E),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _PaymentInfo(method: _paymentMethod),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _checkout,
                  icon: const Icon(Icons.chat),
                  label: const Text('Checkout via WhatsApp'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PaymentInfo extends StatelessWidget {
  final String method;

  const _PaymentInfo({required this.method});

  @override
  Widget build(BuildContext context) {
    if (method == 'QRIS') {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Metode Pembayaran: QRIS'),
          const SizedBox(height: 10),
          Center(
            child: Image.asset(
              'assets/images/qris.png',
              width: 220,
              height: 220,
              fit: BoxFit.contain,
            ),
          ),
        ],
      );
    }

    if (method == 'COD / Bayar di Tempat') {
      return const Text(
        'Metode Pembayaran: COD / Bayar di tempat saat pesanan diterima',
      );
    }

    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Metode Pembayaran: Transfer BCA'),
        SizedBox(height: 6),
        Text('BCA - 1234567890 a.n Setyo Coffee Shop'),
      ],
    );
  }
}

class _CheckoutEntry {
  final Product product;
  final int quantity;

  const _CheckoutEntry({required this.product, required this.quantity});
}
