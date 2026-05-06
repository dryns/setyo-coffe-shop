import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/json_service.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  final int cartCount;
  final ValueChanged<Product> onAddToCart;

  const HomePage({
    super.key,
    required this.cartCount,
    required this.onAddToCart,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final JsonService _jsonService = JsonService();
  void _addToCart(Product product) {
    widget.onAddToCart(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} ditambahkan ke keranjang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      appBar: AppBar(
        title: const Row(
          children: [
            Image(
              image: AssetImage('assets/images/setyo_logo.png'),
              width: 32,
              height: 32,
            ),
            SizedBox(width: 8),
            Text('Setyo Coffee Shop'),
          ],
        ),
      ),
      body: FutureBuilder<List<Product>>(
        future: _jsonService.loadProducts(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat menu kopi'));
          }

          final products = snapshot.data ?? [];

          return Column(
            children: [
              const _PromoTicker(),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];

                    return ProductCard(
                      product: product,
                      onAddToCart: () => _addToCart(product),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PromoTicker extends StatefulWidget {
  const _PromoTicker();

  @override
  State<_PromoTicker> createState() => _PromoTickerState();
}

class _PromoTickerState extends State<_PromoTicker>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const promo =
        'Setyo: Setia menemani setiap prosesmu. | Diskon 5% untuk Transfer BCA | Satu tegukan, selamanya setia.  | Rasa yang tak pernah berkhianat.  | Bukan sekadar kedai, tapi ruang untuk kembali menjadi diri sendiri. |Setyo Coffee Shop';

    return Container(
      height: 38,
      color: const Color(0xFF3E2723),
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return FractionalTranslation(
              translation: Offset(1.2 - (_controller.value * 2.4), 0),
              child: child,
            );
          },
          child: const Center(
            child: Text(
              promo,
              maxLines: 1,
              style: TextStyle(
                color: Color(0xFFFFF8E1),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
