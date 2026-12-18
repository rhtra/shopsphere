import 'package:flutter/material.dart';

void main() => runApp(const ShopSphereApp());

class ShopSphereApp extends StatelessWidget {
  const ShopSphereApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5B5CE2);
    return MaterialApp(
      title: 'ShopSphere',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F7FB),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
      ),
      home: const ShopHomePage(),
    );
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.icon,
    required this.color,
    this.oldPrice,
    this.tag,
  });

  final int id;
  final String name;
  final String category;
  final double price;
  final double? oldPrice;
  final String description;
  final IconData icon;
  final Color color;
  final String? tag;
}

const products = <Product>[
  Product(id: 1, name: 'Wireless Headphones', category: 'Gadgets', price: 2499,
    oldPrice: 3299, description: 'Immersive sound, comfortable ear cushions, and long battery life for everyday listening.',
    icon: Icons.headphones_rounded, color: Color(0xFFE7E7FF), tag: 'BEST SELLER'),
  Product(id: 2, name: 'Smart Watch Series', category: 'Gadgets', price: 3899,
    description: 'Track your activity, check notifications, and stay connected throughout your day.',
    icon: Icons.watch_rounded, color: Color(0xFFE1F2F0), tag: 'NEW'),
  Product(id: 3, name: 'Bluetooth Speaker', category: 'Gadgets', price: 1599,
    description: 'A compact portable speaker with punchy sound for home or outdoor listening.',
    icon: Icons.speaker_rounded, color: Color(0xFFFFEBD9)),
  Product(id: 4, name: 'Everyday Hoodie', category: 'Clothing', price: 1299,
    oldPrice: 1599, description: 'A soft, relaxed-fit hoodie made for comfortable everyday wear.',
    icon: Icons.checkroom_rounded, color: Color(0xFFFFE6EC), tag: 'SALE'),
  Product(id: 5, name: 'Classic Sneakers', category: 'Clothing', price: 2199,
    description: 'Versatile low-top sneakers that pair easily with casual outfits.',
    icon: Icons.directions_run_rounded, color: Color(0xFFE6EFFB)),
  Product(id: 6, name: 'Canvas Backpack', category: 'Clothing', price: 999,
    description: 'A lightweight everyday backpack with room for your daily essentials.',
    icon: Icons.backpack_rounded, color: Color(0xFFECE7DD)),
  Product(id: 7, name: 'Air Fryer 4L', category: 'Appliances', price: 3499,
    oldPrice: 4299, description: 'Cook crispy favorites with less oil using easy temperature and timer controls.',
    icon: Icons.kitchen_rounded, color: Color(0xFFFFE8D9), tag: 'POPULAR'),
  Product(id: 8, name: 'Electric Kettle', category: 'Appliances', price: 899,
    description: 'A fast-boiling kettle with automatic shut-off and a clean, simple design.',
    icon: Icons.coffee_maker_rounded, color: Color(0xFFE3F0FF)),
  Product(id: 9, name: 'Desk Fan', category: 'Appliances', price: 1199,
    description: 'A quiet compact fan with adjustable tilt for your desk or bedside table.',
    icon: Icons.toys_rounded, color: Color(0xFFE5F3E9)),
];

String peso(double value) => '₱${value.toStringAsFixed(0)}';

class ShopHomePage extends StatefulWidget {
  const ShopHomePage({super.key});

  @override
  State<ShopHomePage> createState() => _ShopHomePageState();
}

class _ShopHomePageState extends State<ShopHomePage> {
  final _searchController = TextEditingController();
  final Map<int, int> _cart = {};
  String _category = 'All';
  int _tab = 0;

  int get _cartCount => _cart.values.fold(0, (sum, quantity) => sum + quantity);
  double get _cartTotal {
    return products.fold(0, (sum, product) => sum + product.price * (_cart[product.id] ?? 0));
  }

  List<Product> get _visibleProducts {
    final query = _searchController.text.trim().toLowerCase();
    return products.where((product) {
      final matchesCategory = _category == 'All' || product.category == _category;
      final matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.category.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _addToCart(Product product) {
    setState(() => _cart[product.id] = (_cart[product.id] ?? 0) + 1);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${product.name} added to cart'),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ));
  }

  void _changeQuantity(Product product, int delta) {
    setState(() {
      final next = (_cart[product.id] ?? 0) + delta;
      if (next <= 0) {
        _cart.remove(product.id);
      } else {
        _cart[product.id] = next;
      }
    });
  }

  void _openProduct(Product product) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ProductDetailsPage(
        product: product,
        onAdd: () => _addToCart(product),
      ),
    ));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.shopping_bag_rounded, color: Color(0xFF5B5CE2), size: 25),
            SizedBox(width: 8),
            Text('ShopSphere', style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.5)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cart',
            onPressed: () => setState(() => _tab = 1),
            icon: Badge(
              isLabelVisible: _cartCount > 0,
              label: Text('$_cartCount'),
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _tab == 1 ? _buildCart() : _buildShop(),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (value) => setState(() => _tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: 'Shop'),
          NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), selectedIcon: Icon(Icons.shopping_bag), label: 'Cart'),
        ],
      ),
    );
  }

  Widget _buildShop() {
    final items = _visibleProducts;
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5556D9), Color(0xFF8585F3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('THE EVERYDAY SALE', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.4)),
                      SizedBox(height: 9),
                      Text('Find your next favorite thing.', style: TextStyle(color: Colors.white, fontSize: 27, height: 1.12, fontWeight: FontWeight.w800)),
                      SizedBox(height: 10),
                      Text('Gadgets, style, and home essentials in one place.', style: TextStyle(color: Colors.white, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'Search products...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isEmpty
                        ? null
                        : IconButton(icon: const Icon(Icons.close), onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          }),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
                const SizedBox(height: 21),
                const Text('Shop by category', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: ['All', 'Gadgets', 'Clothing', 'Appliances'].map((category) {
                      final selected = _category == category;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: selected,
                          onSelected: (_) => setState(() => _category = category),
                          showCheckmark: false,
                          selectedColor: const Color(0xFF5B5CE2),
                          backgroundColor: Colors.white,
                          labelStyle: TextStyle(color: selected ? Colors.white : const Color(0xFF555568), fontWeight: FontWeight.w600),
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Featured products', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                    Text('${items.length} items', style: const TextStyle(color: Colors.black45, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (items.isEmpty)
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: Text('No products found. Try another search.')),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) => ProductCard(
                  product: items[index],
                  onTap: () => _openProduct(items[index]),
                  onAdd: () => _addToCart(items[index]),
                ),
                childCount: items.length,
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 13,
                crossAxisSpacing: 13,
                childAspectRatio: 0.68,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCart() {
    final cartProducts = products.where((product) => (_cart[product.id] ?? 0) > 0).toList();
    if (cartProducts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.shopping_bag_outlined, size: 64, color: Color(0xFFB8B8C8)),
            SizedBox(height: 12),
            Text('Your cart is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            SizedBox(height: 5),
            Text('Add something you love from the shop.', style: TextStyle(color: Colors.black54)),
          ],
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text('Your cart', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              ...cartProducts.map((product) => Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ProductArtwork(product: product, size: 76),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(product.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                            const SizedBox(height: 5),
                            Text(peso(product.price), style: const TextStyle(color: Color(0xFF5B5CE2), fontWeight: FontWeight.w800)),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                _quantityButton(Icons.remove, () => _changeQuantity(product, -1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text('${_cart[product.id]}', style: const TextStyle(fontWeight: FontWeight.w700)),
                                ),
                                _quantityButton(Icons.add, () => _changeQuantity(product, 1)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() => _cart.remove(product.id)),
                        icon: const Icon(Icons.delete_outline, color: Colors.black45),
                      ),
                    ],
                  ),
                ),
              )),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
          child: SafeArea(
            top: false,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    Text(peso(_cartTotal), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF5B5CE2))),
                  ],
                ),
                const SizedBox(height: 13),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Checkout demo'),
                        content: Text('Your order total is ${peso(_cartTotal)}. Connect a backend and payment provider to accept real orders.'),
                        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Got it'))],
                      ),
                    ),
                    child: const Padding(padding: EdgeInsets.all(13), child: Text('Proceed to checkout')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _quantityButton(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(color: const Color(0xFFF0F0F8), borderRadius: BorderRadius.circular(8)),
      child: Icon(icon, size: 16),
    ),
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap, required this.onAdd});
  final Product product;
  final VoidCallback onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(child: ProductArtwork(product: product, size: double.infinity)),
                  if (product.tag != null)
                    Positioned(
                      top: 10, left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.92), borderRadius: BorderRadius.circular(7)),
                        child: Text(product.tag!, style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.category.toUpperCase(), style: const TextStyle(fontSize: 9, color: Colors.black45, fontWeight: FontWeight.w800, letterSpacing: 0.7)),
                  const SizedBox(height: 4),
                  Text(product.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(child: Text(peso(product.price), style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF5B5CE2), fontSize: 14))),
                      InkWell(
                        onTap: onAdd,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(color: const Color(0xFF5B5CE2), borderRadius: BorderRadius.circular(9)),
                          child: const Icon(Icons.add, color: Colors.white, size: 17),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductArtwork extends StatelessWidget {
  const ProductArtwork({super.key, required this.product, required this.size});
  final Product product;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      color: product.color,
      child: Center(
        child: Icon(product.icon, size: size == double.infinity ? 72 : size * 0.48, color: const Color(0xFF34344D).withOpacity(0.78)),
      ),
    );
  }
}

class ProductDetailsPage extends StatelessWidget {
  const ProductDetailsPage({super.key, required this.product, required this.onAdd});
  final Product product;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Product details')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: ProductArtwork(product: product, size: double.infinity),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.category.toUpperCase(), style: const TextStyle(color: Color(0xFF5B5CE2), fontWeight: FontWeight.w800, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  Text(product.name, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 10),
                  Text(peso(product.price), style: const TextStyle(fontSize: 23, color: Color(0xFF5B5CE2), fontWeight: FontWeight.w900)),
                  const SizedBox(height: 16),
                  Text(product.description, style: const TextStyle(color: Colors.black54, height: 1.5)),
                  const Spacer(),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        onAdd();
                        Navigator.pop(context);
                      },
                      icon: const Icon(Icons.add_shopping_cart),
                      label: const Padding(padding: EdgeInsets.all(13), child: Text('Add to cart')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
