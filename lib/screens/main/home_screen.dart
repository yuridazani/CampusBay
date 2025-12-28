import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme.dart';
import '../../services/db_helper.dart';
import '../../widgets/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Map<String, dynamic>> _products = [];
  String _selectedCategory = "Semua";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() => _isLoading = true);

    try {
      List<Map<String, dynamic>> products;
      if (_selectedCategory == "Semua") {
        products = await DatabaseHelper.instance.getAllProducts();
      } else {
        products = await DatabaseHelper.instance.getProductsByCategory(
          _selectedCategory,
        );
      }

      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading products: $e')));
      }
    }
  }

  void _onCategorySelected(String category) {
    setState(() => _selectedCategory = category);
    _loadProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Lokasi Kamu",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Row(
              children: [
                Text(
                  "Universitas Indonesia",
                  style: Theme.of(
                    context,
                  ).textTheme.headlineMedium?.copyWith(fontSize: 16),
                ),
                const SizedBox(width: 4),
                const Icon(
                  LucideIcons.chevronDown,
                  color: AppColors.coffeeBean,
                  size: 18,
                ),
              ],
            ),
          ],
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.coffeeBean.withValues(alpha: 0.08),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const TextField(
                  decoration: InputDecoration(
                    hintText: "Cari barang, buku, kos...",
                    hintStyle: TextStyle(color: Colors.grey),
                    prefixIcon: Icon(
                      LucideIcons.search,
                      color: AppColors.honeyBronze,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Categories
          SliverToBoxAdapter(
            child: SizedBox(
              height: 45,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildCategoryChip("Semua", _selectedCategory == "Semua"),
                  _buildCategoryChip("Buku", _selectedCategory == "Buku"),
                  _buildCategoryChip(
                    "Elektronik",
                    _selectedCategory == "Elektronik",
                  ),
                  _buildCategoryChip("Fashion", _selectedCategory == "Fashion"),
                  _buildCategoryChip("Perabot", _selectedCategory == "Perabot"),
                ],
              ),
            ),
          ),

          // Grid Barang
          _isLoading
              ? const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              : _products.isEmpty
              ? SliverFillRemaining(
                  child: Center(
                    child: Text(
                      "Belum ada produk di kategori ini",
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                )
              : SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.7,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final product = _products[index];
                      return ProductCard(
                        title: product['title'],
                        price:
                            "Rp ${product['price'].toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                        campus: product['campus'],
                        category: product['category'],
                        imageUrl: product['image_path'] ?? "",
                        productData: product,
                      );
                    }, childCount: _products.length),
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return GestureDetector(
      onTap: () => _onCategorySelected(label),
      child: Container(
        margin: const EdgeInsets.only(right: 10),
        child: Chip(
          label: Text(label),
          backgroundColor: isSelected ? AppColors.coffeeBean : AppColors.white,
          labelStyle: TextStyle(
            color: isSelected ? AppColors.white : AppColors.coffeeBean,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 13,
          ),
          side: isSelected
              ? BorderSide.none
              : const BorderSide(color: AppColors.vanillaCustard),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
        ),
      ),
    );
  }
}
