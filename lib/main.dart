import 'dart:io';
import 'package:flutter/material.dart';
import 'database/database_helper.dart';
import 'models/destination.dart';
import 'pages/manage_destination_page.dart' as manage;
 
void main() {
  runApp(const WisataSemarangApp());
}
const Color primaryBlue = Color(0xFF3478D4);
const Color darkBlue = Color(0xFF174A86);
const Color lightBlue = Color(0xFFEAF2FF);
const Color backgroundColor = Color(0xFFF6F8FC);
const Color textDark = Color(0xFF202B3C);
const Color textGrey = Color(0xFF8993A3);

List<Destination> destinations = [];
 
final Set<int> favoriteIds = {};
 
class WisataSemarangApp extends StatelessWidget {
  const WisataSemarangApp({super.key});
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Wisata Semarang',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: backgroundColor,
        primaryColor: primaryBlue,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(seedColor: primaryBlue),
      ),
      home: const HomePage(),
    );
  }
}

// TOMBOL KEMBALI

Widget backButton(BuildContext context) {
  return IconButton(
    onPressed: () {
      Navigator.pop(context);
    },
    icon: const Icon(Icons.arrow_back_ios_new, size: 20, color: textDark),
  );
}
 
// GAMBAR DESTINASI (ASSET ATAU GALERI)

Widget destinationImage(
  String imagePath, {
  double? height,
  double? width,
  BoxFit fit = BoxFit.cover,
}) {
  Widget errorBox(BuildContext context, Object error, StackTrace? stack) {
    return Container(
      height: height,
      width: width,
      color: lightBlue,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        size: 40,
        color: primaryBlue,
      ),
    );
  }
 
  if (imagePath.startsWith('asset/')) {
    return Image.asset(
      imagePath,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: errorBox,
    );
  }
 
  return Image.file(
    File(imagePath),
    height: height,
    width: width,
    fit: fit,
    errorBuilder: errorBox,
  );
}
 
// BOTTOM NAVIGATION
 
Widget bottomNavigation({
  required BuildContext context,
  required int selectedIndex,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 15),
    decoration: const BoxDecoration(
      color: Colors.white,
      boxShadow: [
        BoxShadow(
          color: Color(0x10000000),
          blurRadius: 12,
          offset: Offset(0, -3),
        ),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        navButton(context, Icons.home_outlined, 'Home', 0, selectedIndex),
        navButton(context, Icons.favorite_border, 'Favorit', 1, selectedIndex),
        navButton(context, Icons.person_outline, 'User', 2, selectedIndex),
      ],
    ),
  );
}
 
Widget navButton(
  BuildContext context,
  IconData icon,
  String label,
  int index,
  int selectedIndex,
) {
  final bool active = selectedIndex == index;
 
  return InkWell(
    borderRadius: BorderRadius.circular(15),
    onTap: () {
      if (index == selectedIndex) return;
 
      if (index == 0) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const HomePage()),
          (route) => false,
        );
      } else if (index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const FavoritePage()),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => const UserPage()),
        );
      }
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: active ? primaryBlue : textGrey, size: 23),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              color: active ? primaryBlue : textGrey,
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    ),
  );
}
 
// HALAMAN HOME
 
class HomePage extends StatefulWidget {
  const HomePage({super.key});
 
  @override
  State<HomePage> createState() => _HomePageState();
}
 
class _HomePageState extends State<HomePage> {
  String searchText = '';
  String selectedCategory = 'Semua';
 
  bool isLoading = true;
  String? errorMessage;
 
  final List<String> categories = ['Semua', 'Sejarah', 'Budaya', 'Alam'];
 
  // Controller agar kotak pencarian bisa dikosongkan
  final TextEditingController searchController = TextEditingController();
 
  @override
  void initState() {
    super.initState();
    loadDestinations();
  }
 
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
 
  // READ: MENGAMBIL DATA DARI SQLITE

  Future<void> loadDestinations() async {
    try {
      final data = await DatabaseHelper.instance.getAllDestinations();
 
      if (!mounted) return;
 
      setState(() {
        destinations = data;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      debugPrint('Gagal mengambil data wisata: $e');
 
      if (!mounted) return;
 
      setState(() {
        isLoading = false;
        errorMessage = 'Gagal mengambil data dari database.';
      });
    }
  }
 
  // MEMBUKA DETAIL WISATA

  void openDetail(Destination destination) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => DetailPage(destination: destination),
      ),
    ).then((_) {
      if (mounted) {
        setState(() {});
      }
    });
  }
 
  // DESTINASI UNGGULAN

  Widget featuredDestination() {
    if (destinations.isEmpty) {
      return const SizedBox.shrink();
    }
 
    final item = destinations[0];
 
    return GestureDetector(
      onTap: () {
        openDetail(item);
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(18),
              ),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: destinationImage(item.imagePath, width: double.infinity),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'PILIHAN POPULER',
                        style: TextStyle(
                          fontSize: 10,
                          color: primaryBlue,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Icon(Icons.arrow_forward, color: primaryBlue, size: 19),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    item.name,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: textGrey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.location,
                          style: const TextStyle(color: textGrey, fontSize: 12),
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
 
  @override
  Widget build(BuildContext context) {
    final filteredDestinations = destinations.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(
        searchText.toLowerCase(),
      );
 
      final matchesCategory =
          selectedCategory == 'Semua' || item.category == selectedCategory;
 
      return matchesSearch && matchesCategory;
    }).toList();
 
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // HEADER
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
              decoration: const BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat Datang 👋',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Jelajah Semarang!',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 23,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: Colors.white24,
                        child: Icon(
                          Icons.explore_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: searchController,
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                    decoration: InputDecoration(
                      hintText: 'Cari tempat wisata...',
                      hintStyle: const TextStyle(color: textGrey, fontSize: 13),
                      prefixIcon: const Icon(Icons.search, color: primaryBlue),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
 
            // KONTEN HOME
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  if (isLoading) const LinearProgressIndicator(),
 
                  if (errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.all(15),
                      child: Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
 
                  const Text(
                    'Kategori Wisata',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
 
                  const SizedBox(height: 12),
 
                  SizedBox(
                    height: 42,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: categories.map((category) {
                        final active = selectedCategory == category;
 
                        return Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: ChoiceChip(
                            label: Text(category),
                            selected: active,
                            onSelected: (_) {
                              setState(() {
                                selectedCategory = category;
                              });
                            },
                            selectedColor: primaryBlue,
                            backgroundColor: Colors.white,
                            side: BorderSide.none,
                            labelStyle: TextStyle(
                              color: active ? Colors.white : textDark,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
 
                  const SizedBox(height: 24),
 
                  // DESTINASI UNGGULAN
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Destinasi Unggulan',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          searchController.clear();
                          setState(() {
                            selectedCategory = 'Semua';
                            searchText = '';
                          });
                        },
                        child: const Text(
                          'Lihat semua',
                          style: TextStyle(color: primaryBlue, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
 
                  const SizedBox(height: 8),
 
                  if (destinations.isNotEmpty) featuredDestination(),
 
                  if (!isLoading && destinations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'Belum ada destinasi wisata.',
                          style: TextStyle(color: textGrey),
                        ),
                      ),
                    ),
 
                  const SizedBox(height: 25),
 
                  // DAFTAR DESTINASI
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Jelajahi Destinasi',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      Text(
                        '${filteredDestinations.length} tempat',
                        style: const TextStyle(color: textGrey, fontSize: 11),
                      ),
                    ],
                  ),
 
                  const SizedBox(height: 13),
 
                  if (!isLoading &&
                      filteredDestinations.isEmpty &&
                      destinations.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.all(30),
                      child: Center(
                        child: Text(
                          'Destinasi tidak ditemukan.',
                          style: TextStyle(color: textGrey),
                        ),
                      ),
                    ),
 
                  ...filteredDestinations.map((item) {
                    return DestinationCard(
                      destination: item,
                      onTap: () {
                        openDetail(item);
                      },
                      isFavorite: favoriteIds.contains(item.id),
                      onFavoriteTap: () {
                        setState(() {
                          if (favoriteIds.contains(item.id)) {
                            favoriteIds.remove(item.id);
                          } else {
                            favoriteIds.add(item.id!);
                          }
                        });
                      },
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),

      // TOMBOL KELOLA WISATA

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const manage.ManageDestinationPage(),
            ),
          );
 
          if (!mounted) return;
 
          // Memuat ulang data setelah kembali
          await loadDestinations();
        },
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.manage_accounts),
        label: const Text('Kelola Wisata'),
      ),
 
      bottomNavigationBar: bottomNavigation(context: context, selectedIndex: 0),
    );
  }
}
 
// KARTU DESTINASI

class DestinationCard extends StatelessWidget {
  final Destination destination;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
 
  const DestinationCard({
    super.key,
    required this.destination,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
  });
 
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: destinationImage(
                  destination.imagePath,
                  width: 105,
                  height: 95,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.category.toUpperCase(),
                      style: const TextStyle(
                        color: primaryBlue,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      destination.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: textGrey,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            destination.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: textGrey,
                              fontSize: 10,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onFavoriteTap,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : textGrey,
                  size: 22,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// HALAMAN DETAIL WISATA
 
class DetailPage extends StatefulWidget {
  final Destination destination;
 
  const DetailPage({super.key, required this.destination});
 
  @override
  State<DetailPage> createState() => _DetailPageState();
}
 
class _DetailPageState extends State<DetailPage> {
  @override
  Widget build(BuildContext context) {
    final item = widget.destination;
    final isFavorite = favoriteIds.contains(item.id);
 
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                backButton(context),
                const SizedBox(width: 5),
                const Text(
                  'Detail Wisata',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () {
                    setState(() {
                      if (favoriteIds.contains(item.id)) {
                        favoriteIds.remove(item.id);
                      } else {
                        favoriteIds.add(item.id!);
                      }
                    });
                  },
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : textDark,
                  ),
                ),
              ],
            ),
 
            const SizedBox(height: 12),
 
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: AspectRatio(
                aspectRatio: 16 / 10,
                child: destinationImage(
                  item.imagePath,
                  width: double.infinity,
                ),
              ),
            ),
 
            const SizedBox(height: 20),
 
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: lightBlue,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  item.category,
                  style: const TextStyle(
                    color: primaryBlue,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
 
            const SizedBox(height: 10),
 
            Text(
              item.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
 
            const SizedBox(height: 8),
 
            Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: primaryBlue,
                  size: 17,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    item.location,
                    style: const TextStyle(fontSize: 12, color: textGrey),
                  ),
                ),
              ],
            ),
 
            const SizedBox(height: 22),
 
            const Text(
              'Informasi Wisata',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
 
            const SizedBox(height: 12),
 
            Row(
              children: [
                Expanded(
                  child: informationCard(
                    Icons.access_time,
                    'Jam Buka',
                    item.hours,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: informationCard(
                    Icons.confirmation_number_outlined,
                    'Tiket Masuk',
                    item.ticket,
                  ),
                ),
              ],
            ),
 
            const SizedBox(height: 12),
 
            Row(
              children: [
                Expanded(
                  child: informationCard(
                    Icons.location_on_outlined,
                    'Alamat',
                    item.address,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: informationCard(
                    Icons.payments_outlined,
                    'Harga Tiket',
                    'Rp${item.ticketPrice}',
                  ),
                ),
              ],
            ),
 
            const SizedBox(height: 12),
 
            informationCard(
              Icons.star_outline,
              'Rating',
              item.rating.toStringAsFixed(1),
            ),
 
            const SizedBox(height: 22),
 
            const Text(
              'Tentang Tempat Ini',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: textDark,
              ),
            ),
 
            const SizedBox(height: 10),
 
            Text(
              item.description,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontSize: 13,
                height: 1.7,
                color: Color(0xFF596477),
              ),
            ),
 
            const SizedBox(height: 25),
 
            SizedBox(
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GalleryPage(destination: item),
                    ),
                  );
                },
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text(
                  'Lihat Galeri Wisata',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: bottomNavigation(
        context: context,
        selectedIndex: -1,
      ),
    );
  }
}
 
// KARTU INFORMASI WISATA
 
Widget informationCard(IconData icon, String title, String value) {
  return Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(15),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: primaryBlue, size: 22),
        const SizedBox(height: 10),
        Text(title, style: const TextStyle(color: textGrey, fontSize: 11)),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ],
    ),
  );
}
 
// HALAMAN GALERI WISATA

class GalleryPage extends StatelessWidget {
  final Destination destination;
 
  const GalleryPage({super.key, required this.destination});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor,
        elevation: 0,
        leading: backButton(context),
        title: const Text(
          'Galeri Wisata',
          style: TextStyle(
            color: textDark,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            destination.name,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
 
          const SizedBox(height: 5),
 
          const Text(
            'Lihat foto destinasi wisata pilihanmu.',
            style: TextStyle(fontSize: 12, color: textGrey),
          ),
 
          const SizedBox(height: 20),
 
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: destinationImage(
              destination.imagePath,
              width: double.infinity,
              height: 250,
            ),
          ),
 
          const SizedBox(height: 15),
 
          const Text(
            'Foto Destinasi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
 
          const SizedBox(height: 10),
 
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: destinations.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.15,
            ),
            itemBuilder: (context, index) {
              final item = destinations[index];
 
              return GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => GalleryPage(destination: item),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(13),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      destinationImage(item.imagePath),
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(8),
                          color: Colors.black54,
                          child: Text(
                            item.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
 
// HALAMAN FAVORIT
 
class FavoritePage extends StatefulWidget {
  const FavoritePage({super.key});
 
  @override
  State<FavoritePage> createState() => _FavoritePageState();
}
 
class _FavoritePageState extends State<FavoritePage> {
  @override
  Widget build(BuildContext context) {
    final favorites = destinations
        .where((item) => favoriteIds.contains(item.id))
        .toList();
 
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Wisata Favorit',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: favorites.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 75,
                    color: Colors.grey.shade300,
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    'Belum Ada Wisata Favorit',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tambahkan tempat wisata yang kamu sukai.',
                    style: TextStyle(fontSize: 12, color: textGrey),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: favorites.length,
              itemBuilder: (context, index) {
                final item = favorites[index];
 
                return DestinationCard(
                  destination: item,
                  isFavorite: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetailPage(destination: item),
                      ),
                    ).then((_) {
                      if (mounted) {
                        setState(() {});
                      }
                    });
                  },
                  onFavoriteTap: () {
                    setState(() {
                      favoriteIds.remove(item.id);
                    });
                  },
                );
              },
            ),
      bottomNavigationBar: bottomNavigation(context: context, selectedIndex: 1),
    );
  }
}
 
// HALAMAN PROFIL PENGGUNA

class UserPage extends StatelessWidget {
  const UserPage({super.key});
 
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Profil Pengguna',
          style: TextStyle(
            color: textDark,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: primaryBlue,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              children: [
                CircleAvatar(
                  radius: 42,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person, color: primaryBlue, size: 48),
                ),
                SizedBox(height: 12),
                Text(
                  'Ahmad Jazuli Fi Sabililkhoir',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'NPM: 25670015 • Kelas R5F',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
 
          const SizedBox(height: 25),
 
          const Text(
            'Informasi Pengguna',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textDark,
            ),
          ),
 
          const SizedBox(height: 12),

          userInformation(Icons.email_outlined, 'Email', 'email@example.com'),
 
          const SizedBox(height: 10),
 
          userInformation(Icons.phone_outlined, 'Nomor Telepon', 'Belum diisi'),
 
          const SizedBox(height: 25),
 
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: textDark,
            ),
          ),
 
          const SizedBox(height: 10),
 
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Text(
              'Wisata Semarang merupakan aplikasi informasi '
              'destinasi wisata yang membantu pengguna '
              'mengenal berbagai tempat menarik di Semarang '
              'dan sekitarnya. Aplikasi ini menyediakan '
              'informasi tempat wisata, kategori, foto, '
              'serta fitur untuk menyimpan destinasi favorit.',
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontSize: 12,
                height: 1.7,
                color: Color(0xFF596477),
              ),
            ),
          ),
 
          const SizedBox(height: 25),
 
          const Center(
            child: Text(
              'Wisata Semarang App',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: primaryBlue,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: bottomNavigation(context: context, selectedIndex: 2),
    );
  }
}
 
// INFORMASI PENGGUNA

Widget userInformation(IconData icon, String title, String value) {
  return Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      children: [
        Icon(icon, color: primaryBlue, size: 22),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: textGrey),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textDark,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}