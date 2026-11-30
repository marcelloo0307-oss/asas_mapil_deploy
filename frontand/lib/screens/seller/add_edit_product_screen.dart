import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../theme/app_theme.dart';
import '../../services/api_service.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart';
import '../../widgets/bakpao_image.dart';

class AddEditProductScreen extends StatefulWidget {
  final ProductModel? product;
  const AddEditProductScreen({super.key, this.product});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _descController = TextEditingController();

  int? _selectedCategoryId;
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  bool _isInitLoading = true;
  bool _isActive = true;

  File? _imageFile;
  Uint8List? _imageBytes;
  String? _imageName;
  final _picker = ImagePicker();

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    try {
      final cats = await ApiService().getCategories();
      if (mounted) {
        setState(() {
          _categories = cats;
          if (isEdit) {
            _nameController.text = widget.product!.name;
            _priceController.text = widget.product!.price.toStringAsFixed(0);
            _stockController.text = widget.product!.stock.toString();
            _descController.text = widget.product!.description ?? '';
            _selectedCategoryId = widget.product!.categoryId;
            _isActive = widget.product!.isActive;
          } else if (cats.isNotEmpty) {
            _selectedCategoryId = cats[0].id;
          }
          _isInitLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isInitLoading = false);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // Modal BottomSheet Upload Foto (Screen 14 Figma)
  void _showImagePickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAD8C0),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Foto produk',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                ),
                const SizedBox(height: 14),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Color(0xFFFFF4E6), shape: BoxShape.circle),
                    child: const Icon(Icons.photo_library_outlined, color: AppTheme.primaryOrange),
                  ),
                  title: const Text('Pilih dari galeri', style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(color: Color(0xFFFFF4E6), shape: BoxShape.circle),
                    child: const Icon(Icons.camera_alt_outlined, color: AppTheme.primaryOrange),
                  ),
                  title: const Text('Ambil foto dari kamera', style: TextStyle(fontWeight: FontWeight.w600)),
                  onTap: () {
                    Navigator.pop(ctx);
                    _pickImage(ImageSource.camera);
                  },
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(source: source, maxWidth: 1000, maxHeight: 1000, imageQuality: 85);
      if (picked != null) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _imageBytes = bytes;
          _imageName = picked.name;
          if (!kIsWeb) {
            _imageFile = File(picked.path);
          }
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e'), backgroundColor: AppTheme.dangerRed),
      );
    }
  }

  Future<void> _saveProduct() async {
    final name = _nameController.text.trim();
    final priceStr = _priceController.text.trim();
    final stockStr = _stockController.text.trim();
    final desc = _descController.text.trim();

    if (name.isEmpty || priceStr.isEmpty || stockStr.isEmpty || _selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama, harga, stok, dan kategori wajib diisi!'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    final price = double.tryParse(priceStr);
    final stock = int.tryParse(stockStr);

    if (price == null || stock == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harga dan stok harus berupa angka valid.'),
          backgroundColor: AppTheme.dangerRed,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      Map<String, dynamic> res;
      if (isEdit) {
        res = await ApiService().updateProduct(
          id: widget.product!.id,
          name: name,
          price: price,
          stock: stock,
          categoryId: _selectedCategoryId,
          description: desc,
          isActive: _isActive,
          imageFile: _imageFile,
          imageBytes: _imageBytes,
          imageName: _imageName,
        );
      } else {
        res = await ApiService().createProduct(
          name: name,
          price: price,
          stock: stock,
          categoryId: _selectedCategoryId!,
          description: desc,
          imageFile: _imageFile,
          imageBytes: _imageBytes,
          imageName: _imageName,
        );
      }

      setState(() => _isLoading = false);

      if (res['success'] == true) {
        if (!mounted) return;
        // Dialog Berhasil Disimpan (Screen 31 Figma)
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                  child: const Icon(Icons.check_circle_rounded, color: AppTheme.successGreen, size: 48),
                ),
                const SizedBox(height: 18),
                Text(
                  isEdit ? 'Perubahan disimpan!' : 'Produk berhasil ditambahkan!',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkBrown),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Produk bakpaomu kini siap dilihat oleh para pembeli.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppTheme.textMuted),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.pop(context);
                    },
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        );
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(res['message'] ?? 'Gagal menyimpan produk.'),
            backgroundColor: AppTheme.dangerRed,
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi error: $e'), backgroundColor: AppTheme.dangerRed),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isInitLoading) {
      return const Scaffold(
        backgroundColor: AppTheme.creamBg,
        body: Center(child: CircularProgressIndicator(color: AppTheme.primaryOrange)),
      );
    }

    final baseUrl = ApiService().baseUrl;
    final existingImageUrl = widget.product?.imageUrl != null
        ? (widget.product!.imageUrl!.startsWith('http')
            ? widget.product!.imageUrl!
            : '$baseUrl/${widget.product!.imageUrl}')
        : null;

    return Scaffold(
      backgroundColor: AppTheme.creamBg,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit produk' : 'Tambah produk'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Upload Foto Box (Screen 11 / 12 Figma)
            const Text('Foto Produk', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkBrown)),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _showImagePickerModal,
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFEAD8C0), width: 1.5),
                ),
                child: (_imageBytes != null || _imageFile != null)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            if (_imageBytes != null)
                              Image.memory(_imageBytes!, fit: BoxFit.cover)
                            else if (_imageFile != null)
                              Image.file(_imageFile!, fit: BoxFit.cover),
                            Positioned(
                              right: 10,
                              top: 10,
                              child: Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.edit, color: Colors.white, size: 16),
                              ),
                            ),
                          ],
                        ),
                      )
                    : existingImageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                BakpaoImage(
                                  imageUrl: existingImageUrl,
                                  productName: widget.product?.name,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  right: 10,
                                  top: 10,
                                  child: Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withValues(alpha: 0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.edit, color: Colors.white, size: 16),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFF4E6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_outlined, color: AppTheme.primaryOrange, size: 28),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Sentuh untuk upload foto bakpao',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.darkBrown),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Format JPG, PNG, WEBP (Maks 5MB)',
                                style: TextStyle(fontSize: 11, color: AppTheme.textMuted),
                              ),
                            ],
                          ),
              ),
            ),
            const SizedBox(height: 20),

            // Nama Produk
            const Text('Nama Produk', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'Misal: Bakpao Cokelat Lumer'),
            ),
            const SizedBox(height: 16),

            // Harga & Stok
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Harga (Rp)', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _priceController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '12000'),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Stok (Pcs)', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _stockController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(hintText: '25'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Kategori Dropdown
            const Text('Kategori', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFEAD8C0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedCategoryId,
                  isExpanded: true,
                  hint: const Text('Pilih Kategori'),
                  items: _categories.map((cat) {
                    return DropdownMenuItem<int>(
                      value: cat.id,
                      child: Text(cat.name),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() => _selectedCategoryId = val);
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Deskripsi
            const Text('Deskripsi Produk', style: TextStyle(fontWeight: FontWeight.w600, color: AppTheme.darkBrown)),
            const SizedBox(height: 6),
            TextField(
              controller: _descController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Tuliskan deskripsi rasa, isian bahan, atau keunikan bakpaomu...',
              ),
            ),

            if (isEdit) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Status Produk Aktif (Tampil di etalase)', style: TextStyle(fontWeight: FontWeight.w600)),
                  Switch(
                    value: _isActive,
                    activeColor: AppTheme.primaryOrange,
                    onChanged: (val) => setState(() => _isActive = val),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 32),

            // Tombol Simpan
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveProduct,
                child: _isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : Text(isEdit ? 'Simpan Perubahan' : 'Simpan Produk'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
