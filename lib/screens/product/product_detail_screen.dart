import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'dart:io';
import '../../core/theme.dart';

class ProductDetailScreen extends StatelessWidget {
  final Map<String, dynamic> product;
  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    // Helper untuk Cek Gambar (Asset vs File)
    String imagePath = product['image_path'] ?? '';
    bool isAsset = imagePath.startsWith('assets/');

    // Helper untuk Format Harga
    String formattedPrice = product['price'].toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 350,
                pinned: true,
                backgroundColor: AppColors.background,
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    color: Colors.grey[200],
                    // --- BAGIAN GAMBAR ---
                    child: imagePath.isNotEmpty
                        ? (isAsset
                              ? Image.asset(imagePath, fit: BoxFit.cover)
                              : Image.file(File(imagePath), fit: BoxFit.cover))
                        : Center(
                            child: Icon(
                              LucideIcons.image,
                              size: 60,
                              color: Colors.grey[400],
                            ),
                          ),
                    // -----------------------------
                  ),
                ),
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: IconButton(
                    icon: const Icon(
                      LucideIcons.arrowLeft,
                      color: AppColors.coffeeBean,
                      size: 20,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        LucideIcons.heart,
                        color: AppColors.oxidizedIron,
                        size: 20,
                      ),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge Kategori & Kondisi
                      Row(
                        children: [
                          // Ganti jadi data kategori asli
                          _buildBadge(product['category'] ?? "Umum"),
                          const SizedBox(width: 8),
                          _buildBadge("Kondisi Baik"), // Hardcode dulu gapapa
                        ],
                      ),
                      const SizedBox(height: 16),

                      // JUDUL PRODUK (DINAMIS)
                      Text(
                        product['title'] ?? "Tanpa Nama",
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(height: 1.3),
                      ),
                      const SizedBox(height: 8),

                      // HARGA PRODUK (DINAMIS)
                      Text(
                        "Rp $formattedPrice",
                        style: const TextStyle(
                          fontSize: 26,
                          color: AppColors.oxidizedIron,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Plus Jakarta Sans',
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Seller Info Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.vanillaCustard.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: AppColors.vanillaCustard,
                              radius: 24,
                              child: Icon(
                                LucideIcons.user,
                                color: AppColors.coffeeBean,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // NAMA PENJUAL (DINAMIS)
                                  Text(
                                    product['seller_name'] ??
                                        "Mahasiswa UI", // Data dummy fallback
                                    style: Theme.of(
                                      context,
                                    ).textTheme.labelLarge,
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      // KAMPUS/LOKASI (DINAMIS)
                                      Text(
                                        product['campus'] ??
                                            "Universitas Indonesia",
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(fontSize: 12),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        LucideIcons.badgeCheck,
                                        size: 14,
                                        color: AppColors.tropicalTeal,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),
                      Text(
                        "Deskripsi Barang",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 12),

                      // DESKRIPSI (DINAMIS)
                      Text(
                        product['description'] ??
                            "Tidak ada deskripsi yang tersedia.",
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          height: 1.6,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(
                        height: 120,
                      ), // Space agar tidak tertutup tombol bawah
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bottom Action Bar
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 34),
              decoration: BoxDecoration(
                color: AppColors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
                border: const Border(
                  top: BorderSide(color: AppColors.vanillaCustard, width: 0.5),
                ),
              ),
              child: ElevatedButton.icon(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.coffeeBean,
                  foregroundColor: AppColors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(LucideIcons.messageCircle),
                label: const Text(
                  "HUBUNGI PENJUAL",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.vanillaCustard),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: AppColors.coffeeBean,
        ),
      ),
    );
  }
}
