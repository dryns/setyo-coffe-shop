import 'dart:async';

import 'package:flutter/material.dart';

import '../data/product_categories.dart';
import '../models/product.dart';
import '../services/json_service.dart';
import '../widgets/coffee_background.dart';
import '../widgets/product_card.dart';

class HomePage extends StatefulWidget {
  final ValueChanged<Product> onAddToCart;
  final ValueChanged<Product> onToggleFavorite;
  final List<int> favoriteProductIds;

  const HomePage({
    super.key,
    required this.onAddToCart,
    required this.onToggleFavorite,
    required this.favoriteProductIds,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final JsonService _jsonService = JsonService();
  final List<String> _categories = ProductCategories.values;
  late final Future<List<Product>> _productsFuture;
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    _productsFuture = _jsonService.loadProducts();
  }

  String get _greeting {
    final hour = DateTime.now().hour;

    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _addToCart(Product product) {
    widget.onAddToCart(product);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${product.name} ditambahkan ke keranjang')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFFBF4),
      appBar: AppBar(
        elevation: 0,
        toolbarHeight: 82,
        titleSpacing: 20,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _greeting,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFFD7CCC8),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Setyo Coffee Shop',
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w700,
                color: Color(0xFFFFF8E1),
              ),
            ),
          ],
        ),
      ),
      body: CoffeeBackground(
        child: FutureBuilder<List<Product>>(
          future: _productsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(child: Text('Gagal memuat menu kopi'));
            }

            final products = snapshot.data ?? [];
            final filteredProducts = products.where((product) {
              if (_selectedCategory == 'All') return true;
              return product.category == _selectedCategory;
            }).toList();

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _PromoBannerCarousel(),
                  const SizedBox(height: 18),
                  _CategorySection(
                    categories: _categories,
                    selectedCategory: _selectedCategory,
                    onSelected: (category) {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Menu Pilihan',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF2F1B12),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (filteredProducts.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'Menu kategori ini belum tersedia',
                          style: TextStyle(color: Color(0xFF8A5A44)),
                        ),
                      ),
                    )
                  else
                    GridView.builder(
                      itemCount: filteredProducts.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 18,
                            crossAxisSpacing: 16,
                            childAspectRatio: 0.72,
                          ),
                      itemBuilder: (context, index) {
                        final product = filteredProducts[index];

                        return ProductCard(
                          product: product,
                          onAddToCart: () => _addToCart(product),
                          onToggleFavorite: () =>
                              widget.onToggleFavorite(product),
                          isFavorite: widget.favoriteProductIds.contains(
                            product.id,
                          ),
                        );
                      },
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CategorySection extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onSelected;

  const _CategorySection({
    required this.categories,
    required this.selectedCategory,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isActive = category == selectedCategory;

          return GestureDetector(
            onTap: () => onSelected(category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isActive
                    ? const Color(0xFF6D4C41)
                    : const Color(0xFFF4E6D3),
                borderRadius: BorderRadius.circular(999),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: const Color(
                            0xFF6D4C41,
                          ).withValues(alpha: 0.18),
                          blurRadius: 14,
                          offset: const Offset(0, 7),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isActive ? Colors.white : const Color(0xFF6D4C41),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PromoBannerCarousel extends StatefulWidget {
  const _PromoBannerCarousel();

  @override
  State<_PromoBannerCarousel> createState() => _PromoBannerCarouselState();
}

class _PromoBannerCarouselState extends State<_PromoBannerCarousel> {
  final PageController _controller = PageController();
  final List<_PromoBannerData> _banners = const [
    _PromoBannerData(
      title: 'Weekend Coffee Deal',
      subtitle: 'Beli 2 kopi, hemat sampai 15%',
      icon: Icons.local_cafe,
      color: Color(0xFF6D4C41),
    ),
    _PromoBannerData(
      title: 'Sweet Dessert Combo',
      subtitle: 'Pasangkan latte dengan dessert favoritmu',
      icon: Icons.cake,
      color: Color(0xFF8A5A44),
    ),
    _PromoBannerData(
      title: 'QRIS Ready',
      subtitle: 'Checkout cepat dan praktis dari WhatsApp',
      icon: Icons.qr_code_2,
      color: Color(0xFFB85C38),
    ),
  ];
  int _currentPage = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted || !_controller.hasClients) return;
      final nextPage = (_currentPage + 1) % _banners.length;
      _controller.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 128,
          child: PageView.builder(
            controller: _controller,
            itemCount: _banners.length,
            onPageChanged: (index) {
              setState(() => _currentPage = index);
            },
            itemBuilder: (context, index) {
              final banner = _banners[index];

              return Container(
                margin: const EdgeInsets.only(right: 2),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: banner.color,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: banner.color.withValues(alpha: 0.22),
                      blurRadius: 22,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            banner.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFFFF8E1),
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            banner.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xFFE9D8C4),
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        banner.icon,
                        color: const Color(0xFFFFF8E1),
                        size: 31,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _banners.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: _currentPage == index ? 18 : 7,
              height: 7,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: _currentPage == index
                    ? const Color(0xFF6D4C41)
                    : const Color(0xFFD7CCC8),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PromoBannerData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _PromoBannerData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}
