import 'package:flutter/material.dart';
import 'dart:io'; // PENTING: Tambahkan ini untuk membaca file gambar
import '../../services/db_helper.dart';
import 'edit_product_screen.dart'; // Import halaman edit

class MyProductsScreen extends StatefulWidget {
  final String userEmail;

  const MyProductsScreen({super.key, required this.userEmail});

  @override
  State<MyProductsScreen> createState() => _MyProductsScreenState();
}

class _MyProductsScreenState extends State<MyProductsScreen> {
  late Future<List<Map<String, dynamic>>> _myProducts;

  @override
  void initState() {
    super.initState();
    _refreshProducts();
  }

  void _refreshProducts() {
    setState(() {
      _myProducts = DatabaseHelper.instance.getProductsByEmail(
        widget.userEmail,
      );
    });
  }

  // Fungsi untuk menghapus
  Future<void> _deleteItem(int id) async {
    await DatabaseHelper.instance.deleteProduct(id);
    _refreshProducts();
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Produk dihapus')));
    }
  }

  // Fungsi navigasi ke halaman edit
  void _navigateToEdit(Map<String, dynamic> product) async {
    // Menunggu hasil dari halaman edit
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditProductScreen(product: product),
      ),
    );

    // Jika result == true (artinya berhasil simpan), refresh daftar
    if (result == true) {
      _refreshProducts();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Barang Saya", style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _myProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Anda belum menjual barang apapun."),
            );
          }

          final products = snapshot.data!;

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final item = products[index];
              // Ambil path gambar dari database
              String? imagePath = item['image_path'];

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 4,
                ),
                // --- PERBAIKAN TAMPILAN GAMBAR ---
                leading: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Cek apakah path ada DAN filenya benar-benar ada di HP
                  child:
                      (imagePath != null &&
                          imagePath.isNotEmpty &&
                          File(imagePath).existsSync())
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(
                              imagePath,
                            ), // Gunakan Image.file untuk path lokal
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(
                          Icons.image,
                          color: Colors.grey,
                        ), // Placeholder jika tidak ada gambar
                ),
                // ---------------------------------
                title: Text(
                  item['title'],
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                subtitle: Text(
                  "Rp ${item['price']}",
                  style: TextStyle(color: Colors.blue[700]),
                ),
                // --- TOMBOL EDIT DAN HAPUS ---
                trailing: Row(
                  mainAxisSize:
                      MainAxisSize.min, // Agar Row tidak memakan tempat
                  children: [
                    // Tombol Edit (Biru)
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () =>
                          _navigateToEdit(item), // Kirim data produk
                      tooltip: 'Edit Barang',
                    ),
                    // Tombol Hapus (Merah)
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () =>
                          _showDeleteDialog(item['id'], item['title']),
                      tooltip: 'Hapus Barang',
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showDeleteDialog(int id, String title) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Barang?"),
        content: Text("Apakah Anda yakin ingin menghapus '$title'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Batal"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteItem(id);
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
