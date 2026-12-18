import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/destination.dart';
import 'destination_page.dart';

class ManageDestinationPage extends StatefulWidget {
  const ManageDestinationPage({super.key});

  @override
  State<ManageDestinationPage> createState() => _ManageDestinationPageState();
}

class _ManageDestinationPageState extends State<ManageDestinationPage> {
  List<Destination> destinations = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadDestinations();
  }

  // READ: Mengambil data dari SQLite
  Future<void> loadDestinations() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await DatabaseHelper.instance.getAllDestinations();
      if (!mounted) return;
      setState(() {
        destinations = data;
        errorMessage = null;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Gagal mengambil data: $e';
        isLoading = false;
      });
    }
  }

  // Membuka form tambah atau edit
  Future<void> openForm({Destination? destination}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => DestinationFormPage(destination: destination),
      ),
    );

    if (result == true) {
      await loadDestinations();
    }
  }

  // DELETE: Menghapus data wisata
  Future<void> deleteDestination(Destination destination) async {
    final confirmation = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Destinasi?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '${destination.name}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirmation != true) return;

    if (destination.id == null) {
      return;
    }

    try {
      final result = await DatabaseHelper.instance.deleteDestination(
        destination.id!,
      );

      if (!mounted) return;

      if (result > 0) {
        await loadDestinations();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Destinasi berhasil dihapus.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus destinasi: $e')));
    }
  }

  // Widget kartu destinasi
  Widget destinationCard(Destination item) {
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
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(
                item.imagePath,
                width: 85,
                height: 85,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 85,
                    height: 85,
                    color: lightBlue,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: primaryBlue,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.category.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 10,
                      color: primaryBlue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: textDark,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    item.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: textGrey, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rating: ${item.rating.toStringAsFixed(1)}',
                    style: const TextStyle(color: textGrey, fontSize: 11),
                  ),
                ],
              ),
            ),

            // Tombol edit dan hapus
            Column(
              children: [
                IconButton(
                  tooltip: 'Edit wisata',
                  onPressed: () {
                    openForm(destination: item);
                  },
                  icon: const Icon(
                    Icons.edit_outlined,
                    color: primaryBlue,
                    size: 21,
                  ),
                ),
                IconButton(
                  tooltip: 'Hapus wisata',
                  onPressed: () {
                    deleteDestination(item);
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 21,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,

      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back_ios_new, color: textDark, size: 20),
        ),
        title: const Text(
          'Manajemen Wisata',
          style: TextStyle(
            color: textDark,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadDestinations,
            icon: const Icon(Icons.refresh, color: primaryBlue),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: primaryBlue))
          : errorMessage != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(errorMessage!, textAlign: TextAlign.center),
              ),
            )
          : destinations.isEmpty
          ? const Center(
              child: Text(
                'Belum ada data wisata.',
                style: TextStyle(color: textGrey, fontSize: 14),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(18),
              itemCount: destinations.length,
              itemBuilder: (context, index) {
                return destinationCard(destinations[index]);
              },
            ),

      // Tombol tambah wisata
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          openForm();
        },
        backgroundColor: primaryBlue,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Wisata'),
      ),
    );
  }
}

// Warna aplikasi
const Color primaryBlue = Color(0xFF3478D4);
const Color lightBlue = Color(0xFFEAF2FF);
const Color backgroundColor = Color(0xFFF6F8FC);
const Color textDark = Color(0xFF202B3C);
const Color textGrey = Color(0xFF8993A3);
