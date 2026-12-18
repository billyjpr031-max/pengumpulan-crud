import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import '../database/database_helper.dart';
import '../models/destination.dart';

class DestinationFormPage extends StatefulWidget {
  final Destination? destination;

  const DestinationFormPage({super.key, this.destination});

  @override
  State<DestinationFormPage> createState() => _DestinationFormPageState();
}

class _DestinationFormPageState extends State<DestinationFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController nameController;
  late final TextEditingController descriptionController;
  late final TextEditingController locationController;
  late final TextEditingController hoursController;
  late final TextEditingController ticketController;
  late final TextEditingController addressController;
  late final TextEditingController priceController;
  late final TextEditingController ratingController;

  String selectedCategory = 'Sejarah';
  String selectedImagePath = 'asset/images/lawang sewu.jpg';

  bool isSaving = false;
  bool isPickingImage = false;

  final ImagePicker imagePicker = ImagePicker();

  final List<String> categories = ['Sejarah', 'Budaya', 'Alam'];

  final List<String> imageOptions = [
    'asset/images/lawang sewu.jpg',
    'asset/images/kota_lama.jpg',
    'asset/images/sampokong.jpg',
    'asset/images/ungaran.jpg',
    'asset/images/curug lawe.jpg',
    'asset/images/curug lawe sicepit.jpg',
  ];

  @override
  void initState() {
    super.initState();

    final item = widget.destination;

    nameController = TextEditingController(text: item?.name ?? '');

    descriptionController = TextEditingController(
      text: item?.description ?? '',
    );

    locationController = TextEditingController(text: item?.location ?? '');

    hoursController = TextEditingController(text: item?.hours ?? '');

    ticketController = TextEditingController(text: item?.ticket ?? '');

    addressController = TextEditingController(text: item?.address ?? '');

    priceController = TextEditingController(
      text: item?.ticketPrice.toString() ?? '0',
    );

    ratingController = TextEditingController(
      text: item?.rating.toString() ?? '0.0',
    );

    if (item != null) {
      selectedCategory = item.category;
      selectedImagePath = item.imagePath;

      if (!categories.contains(item.category)) {
        categories.add(item.category);
      }

      if (!imageOptions.contains(item.imagePath)) {
        imageOptions.add(item.imagePath);
      }
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    hoursController.dispose();
    ticketController.dispose();
    addressController.dispose();
    priceController.dispose();
    ratingController.dispose();

    super.dispose();
  }

  // UPLOAD GAMBAR DARI GALERI

  Future<void> pickImageFromGallery() async {
    try {
      setState(() {
        isPickingImage = true;
      });

      final XFile? pickedImage = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );
      if (pickedImage == null) {
        return;
      }
      // Mengambil folder penyimpanan aplikasi
      final directory = await getApplicationDocumentsDirectory();
      // Membuat folder khusus gambar wisata
      final imageDirectory = Directory(
        p.join(directory.path, 'destination_images'),
      );
      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }
      // Membuat nama file baru
      final extension = p.extension(pickedImage.path);
      final fileName =
          'wisata_${DateTime.now().millisecondsSinceEpoch}$extension';
      // Menyalin gambar ke penyimpanan permanen aplikasi
      final savedImage = await File(pickedImage.path)
          .copy(p.join(imageDirectory.path, fileName));
      if (!mounted) return;
      setState(() {
        selectedImagePath = savedImage.path;

        // Memasukkan gambar baru ke pilihan dropdown
        if (!imageOptions.contains(savedImage.path)) {
          imageOptions.add(savedImage.path);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gambar berhasil dipilih!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPickingImage = false;
        });
      }
    }
  }
  // CREATE DAN UPDATE

  Future<void> saveDestination() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    final destination = Destination(
      id: widget.destination?.id,
      name: nameController.text.trim(),
      category: selectedCategory,
      description: descriptionController.text.trim(),
      location: locationController.text.trim(),
      hours: hoursController.text.trim(),
      ticket: ticketController.text.trim(),
      address: addressController.text.trim(),
      ticketPrice: int.parse(priceController.text.trim()),
      rating: double.parse(ratingController.text.trim()),
      imagePath: selectedImagePath,
    );

    try {
      if (widget.destination == null) {
        // CREATE
        await DatabaseHelper.instance.insertDestination(destination);
      } else {
        // UPDATE
        await DatabaseHelper.instance.updateDestination(destination);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.destination == null
                ? 'Wisata berhasil ditambahkan!'
                : 'Data wisata berhasil diperbarui!',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // TEXT FIELD

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        validator:
            validator ??
            (value) {
              if (value == null || value.trim().isEmpty) {
                return '$label tidak boleh kosong';
              }

              return null;
            },
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.all(15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE3EAF3)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFF3478D4), width: 1.5),
          ),
        ),
      ),
    );
  }

  // DROPDOWN KATEGORI

  Widget buildCategoryDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: DropdownButtonFormField<String>(
        initialValue: selectedCategory,
        decoration: InputDecoration(
          labelText: 'Kategori Wisata',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE3EAF3)),
          ),
        ),
        items: categories.map((category) {
          return DropdownMenuItem<String>(
            value: category,
            child: Text(category),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              selectedCategory = value;
            });
          }
        },
      ),
    );
  }

  // DROPDOWN GAMBAR BAWAAN / TERPILIH

  Widget buildImageDropdown() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: DropdownButtonFormField<String>(
        initialValue: selectedImagePath,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: 'Gambar Wisata',
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(13),
            borderSide: const BorderSide(color: Color(0xFFE3EAF3)),
          ),
        ),
        items: imageOptions.map((path) {
          final fileName = path.split('/').last;

          return DropdownMenuItem<String>(
            value: path,
            child: Text(fileName, overflow: TextOverflow.ellipsis),
          );
        }).toList(),
        onChanged: (value) {
          if (value != null) {
            setState(() {
              selectedImagePath = value;
            });
          }
        },
      ),
    );
  }

  // PREVIEW GAMBAR

  Widget buildImagePreview() {
    final isAsset = selectedImagePath.startsWith('asset/');

    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: isAsset
          ? Image.asset(
              selectedImagePath,
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return buildImageError();
              },
            )
          : Image.file(
              File(selectedImagePath),
              height: 180,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return buildImageError();
              },
            ),
    );
  }

  Widget buildImageError() {
    return Container(
      height: 180,
      color: const Color(0xFFEAF2FF),
      alignment: Alignment.center,
      child: const Text(
        'Gambar tidak ditemukan',
        style: TextStyle(color: Color(0xFF3478D4)),
      ),
    );
  }

  // HALAMAN FORM

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.destination != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF202B3C),
            size: 20,
          ),
        ),
        title: Text(
          isEditing ? 'Edit Destinasi' : 'Tambah Destinasi',
          style: const TextStyle(
            color: Color(0xFF202B3C),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            // INFORMASI DESTINASI

            const Text(
              'Informasi Destinasi',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202B3C),
              ),
            ),

            const SizedBox(height: 15),

            buildTextField(
              label: 'Nama Wisata',
              controller: nameController,
              hint: 'Contoh: Lawang Sewu',
            ),

            buildCategoryDropdown(),

            buildTextField(
              label: 'Deskripsi',
              controller: descriptionController,
              maxLines: 4,
              hint: 'Tuliskan deskripsi tempat wisata...',
            ),

            buildTextField(
              label: 'Lokasi',
              controller: locationController,
              hint: 'Contoh: Semarang Tengah',
            ),

            buildTextField(
              label: 'Alamat Lengkap',
              controller: addressController,
              hint: 'Masukkan alamat wisata...',
            ),

            const SizedBox(height: 10),

            // INFORMASI TAMBAHAN
            const Text(
              'Informasi Tambahan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Color(0xFF202B3C),
              ),
            ),

            const SizedBox(height: 15),

            buildTextField(
              label: 'Jam Operasional',
              controller: hoursController,
              hint: 'Contoh: 08.00 - 17.00',
            ),

            buildTextField(
              label: 'Informasi Tiket',
              controller: ticketController,
              hint: 'Contoh: Tiket masuk tersedia',
            ),

            buildTextField(
              label: 'Harga Tiket (Rp)',
              controller: priceController,
              keyboardType: TextInputType.number,
              validator: (value) {
                final price = int.tryParse((value ?? '').trim());

                if (price == null || price < 0) {
                  return 'Masukkan harga berupa angka 0 atau lebih';
                }

                return null;
              },
            ),

            buildTextField(
              label: 'Rating (0 - 5)',
              controller: ratingController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: (value) {
                final rating = double.tryParse((value ?? '').trim());

                if (rating == null || rating < 0 || rating > 5) {
                  return 'Rating harus antara 0 sampai 5';
                }

                return null;
              },
            ),

            // UPLOAD GAMBAR DARI GALERI
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: isPickingImage ? null : pickImageFromGallery,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  isPickingImage
                      ? 'Memilih gambar...'
                      : 'Upload dari Galeri HP',
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3478D4),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Color(0xFF3478D4)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // PILIH GAMBAR BAWAAN
            buildImageDropdown(),

            const SizedBox(height: 12),

            // PREVIEW GAMBAR
            buildImagePreview(),

            const SizedBox(height: 25),

            // TOMBOL SIMPAN
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: isSaving ? null : saveDestination,
                icon: Icon(isEditing ? Icons.save_outlined : Icons.add),
                label: Text(
                  isSaving
                      ? 'Menyimpan...'
                      : isEditing
                      ? 'Simpan Perubahan'
                      : 'Tambah Wisata',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3478D4),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
