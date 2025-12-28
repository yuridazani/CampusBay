import 'package:flutter/material.dart';
// Pastikan import ini mengarah ke file db_helper yang baru diperbaiki di atas
import '../../services/db_helper.dart';
import '../product/product_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  // PERBAIKAN 1: Gunakan Singleton instance, bukan constructor 'new'
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  bool _isLoading = true;
  List<Map<String, dynamic>> _foundProducts = [];
  final List<String> _searchHistory = ["Kalkulus", "Meja Lipat", "Helm Bogo"];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  void _loadInitialData() async {
    final data = await _dbHelper.getAllProducts();
    setState(() {
      _foundProducts = data;
      _isLoading = false;
    });
  }

  void _runFilter(String enteredKeyword) async {
    setState(() {
      _isLoading = true;
    });

    // 1. Ambil SEMUA data
    final allProducts = await _dbHelper.getAllProducts();

    List<Map<String, dynamic>> results = [];
    if (enteredKeyword.isEmpty) {
      results = allProducts;
    } else {
      // 2. Filter manual
      results = allProducts
          .where(
            (item) => item["title"].toString().toLowerCase().contains(
              enteredKeyword.toLowerCase(),
            ),
          )
          .toList();
    }

    setState(() {
      _foundProducts = results;
      _isLoading = false;
    });
  }

  void _addToHistory(String value) {
    if (value.isNotEmpty && !_searchHistory.contains(value)) {
      setState(() {
        _searchHistory.insert(0, value);
        if (_searchHistory.length > 5) {
          _searchHistory.removeLast();
        }
      });
    }
  }

  void _deleteHistoryItem(String item) {
    setState(() {
      _searchHistory.remove(item);
    });
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFFE0A96D);
    const Color backgroundColor = Color(0xFFFAFAFA);
    bool isSearching = _searchController.text.isNotEmpty;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Cari Barang",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (value) => _runFilter(value),
                onSubmitted: (value) => _addToHistory(value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari barang, buku, kos...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  suffixIcon: isSearching
                      ? IconButton(
                          icon: const Icon(Icons.cancel, color: Colors.grey),
                          onPressed: () {
                            _searchController.clear();
                            _runFilter('');
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade200),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: primaryColor),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : isSearching
                    ? _buildSearchResults()
                    : _buildSearchHistory(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchHistory() {
    if (_searchHistory.isEmpty) {
      return Center(
        child: Text(
          "Belum ada riwayat pencarian",
          style: TextStyle(color: Colors.grey[400]),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Terakhir Dicari",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (_searchHistory.isNotEmpty)
              TextButton(
                onPressed: () => setState(() => _searchHistory.clear()),
                child: const Text(
                  "Hapus Semua",
                  style: TextStyle(color: Colors.red),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Expanded(
          child: ListView.builder(
            itemCount: _searchHistory.length,
            itemBuilder: (context, index) {
              final keyword = _searchHistory[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.history, color: Colors.grey),
                title: Text(keyword),
                trailing: IconButton(
                  icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                  onPressed: () => _deleteHistoryItem(keyword),
                ),
                onTap: () {
                  _searchController.text = keyword;
                  _runFilter(keyword);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchResults() {
    return _foundProducts.isNotEmpty
        ? GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _foundProducts.length,
            itemBuilder: (context, index) =>
                _buildProductCard(_foundProducts[index]),
          )
        : Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 64, color: Colors.grey[300]),
                const SizedBox(height: 10),
                Text(
                  "Barang tidak ditemukan",
                  style: TextStyle(color: Colors.grey[500]),
                ),
              ],
            ),
          );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    // PERBAIKAN 2: Sesuaikan nama kolom dengan tabel DB baru (image_path)
    String imagePath = product['image_path'] ?? '';
    bool isAsset = imagePath.startsWith('assets/');

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ProductDetailScreen(product: product),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withValues(alpha: 0.05),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                ),
                child: Center(
                  child: isAsset
                      ? Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                          errorBuilder: (c, o, s) => Icon(
                            Icons.image,
                            color: Colors.grey[300],
                            size: 40,
                          ),
                        )
                      : Icon(Icons.image, color: Colors.grey[300], size: 40),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      product['category'] ?? 'Umum',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF8D6E63),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product['title'] ?? 'Tanpa Nama',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  // PERBAIKAN 3: Harga di DB adalah int, harus diconvert ke String biar ga error
                  Text(
                    "Rp ${product['price'].toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]}.')}",
                    style: const TextStyle(
                      color: Color(0xFFBF360C),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 12,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      // PERBAIKAN 4: Sesuaikan nama kolom (campus)
                      Text(
                        product['campus'] ?? '-',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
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
