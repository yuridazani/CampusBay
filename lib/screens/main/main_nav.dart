import 'package:campusbay/screens/profile/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../../core/theme.dart';
import 'home_screen.dart';
import '../product/add_listing_screen.dart';
import '../search/search_screen.dart';

class MainNav extends StatefulWidget {
  final int userId; // Tambahkan parameter ini
  const MainNav({super.key, required this.userId}); // Tambahkan required

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _selectedIndex = 0;

  // Hapus list _pages yang statis karena kita butuh widget.userId

  @override
  Widget build(BuildContext context) {
    // Tentukan halaman secara dinamis berdasarkan index
    Widget currentBody;
    switch (_selectedIndex) {
      case 0:
        currentBody = const HomeScreen();
        break;
      case 1:
        currentBody = const SearchScreen();
        break;
      case 2:
        currentBody = const AddListingScreen();
        break;
      case 3:
        currentBody = ProfileScreen(
          userId: widget.userId,
        ); // Teruskan ID di sini
        break;
      default:
        currentBody = const HomeScreen();
    }

    return Scaffold(
      body: currentBody, // Gunakan variabel dinamis
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.vanillaCustard,
        destinations: const [
          NavigationDestination(icon: Icon(LucideIcons.home), label: 'Home'),
          NavigationDestination(
            icon: Icon(LucideIcons.search),
            label: 'Browse',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.plusSquare),
            label: 'Jual',
          ),
          NavigationDestination(icon: Icon(LucideIcons.user), label: 'Profile'),
        ],
      ),
    );
  }
}
