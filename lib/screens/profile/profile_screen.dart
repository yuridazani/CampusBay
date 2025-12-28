import 'package:campusbay/screens/profile/my_products_screen.dart';
import 'package:flutter/material.dart';
import '../../services/db_helper.dart';
import '../auth/login_screen.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatefulWidget {
  final int userId;

  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '...';
  String _email = '...';

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final dbHelper = DatabaseHelper.instance;
      final db = await dbHelper.database;
      final List<Map<String, dynamic>> result = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [widget.userId],
      );

      if (result.isNotEmpty && mounted) {
        setState(() {
          _name = result.first['name'] ?? '-';
          _email = result.first['email'] ?? '-';
        });
      }
    } catch (e) {
      debugPrint("Error loading user data: $e");
    }
  }

  void _handleLogout() {
    // Navigasi langsung sesuai desain (tombol keluar merah)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          "Profil Saya",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // 1. HEADER (Avatar & Info)
            _buildProfileHeader(),

            const SizedBox(height: 40),

            // 2. DAFTAR MENU
            _buildMenuTile(
              icon: Icons.person_outline,
              title: "Edit Profil",
              color: Colors.blue.shade50,
              iconColor: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        EditProfileScreen(userId: widget.userId),
                  ),
                ).then((_) => _loadUserData());
              },
            ),
            _buildMenuTile(
              icon: Icons.shopping_bag_outlined,
              title: "Barang Saya",
              color: Colors.blue.shade50,
              iconColor: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        MyProductsScreen(userEmail: _email), // Kirim email user
                  ),
                );
              },
            ),
            _buildMenuTile(
              icon: Icons.settings_outlined,
              title: "Pengaturan",
              color: Colors.blue.shade50,
              iconColor: Colors.blue,
              onTap: () {},
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(thickness: 1),
            ),

            // 3. TOMBOL KELUAR
            _buildMenuTile(
              icon: Icons.logout,
              title: "Keluar",
              color: Colors.red.shade50,
              iconColor: Colors.redAccent,
              textColor: Colors.redAccent,
              onTap: _handleLogout,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.shade300, width: 2),
              ),
              child: const CircleAvatar(
                radius: 60,
                backgroundColor: Color(0xFFE0E0E0),
                // BARIS DIBAWAH INI TELAH DIHAPUS UNTUK MEMPERBAIKI ERROR
                child: Icon(Icons.person, size: 80, color: Colors.grey),
              ),
            ),
            // Ikon Kamera Kecil
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Text(
          _name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(_email, style: const TextStyle(fontSize: 16, color: Colors.grey)),
      ],
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required Color color,
    required Color iconColor,
    Color textColor = Colors.black87,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textColor,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
