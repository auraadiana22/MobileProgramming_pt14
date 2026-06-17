import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../model/product.dart';
import '../service/api_service.dart';

class AddProductPage extends StatefulWidget {
  final Product? product;

  const AddProductPage({super.key, this.product});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();

  XFile? imageFile;
  Uint8List? _webImageBytes;

  bool _isLoading = false;
  bool _isImageChanged = false;

  final ImagePicker _picker = ImagePicker();

  bool get isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();

    if (widget.product != null) {
      _nameController.text = widget.product!.name;
      _descriptionController.text = widget.product!.description;
      _priceController.text = widget.product!.price.toString();
      _stockController.text = widget.product!.stock.toString();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();

        setState(() {
          imageFile = image;
          _webImageBytes = bytes;
          _isImageChanged = true;
        });
      }
    } catch (e) {
      _showSnackBar('Gagal memilih gambar: $e', Colors.red);
    }
  }

  Future<void> _takePhoto() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );

      if (image != null) {
        final bytes = await image.readAsBytes();

        setState(() {
          imageFile = image;
          _webImageBytes = bytes;
          _isImageChanged = true;
        });
      }
    } catch (e) {
      _showSnackBar('Gagal mengambil foto: $e', Colors.red);
    }
  }

  void _removeImage() {
    setState(() {
      imageFile = null;
      _webImageBytes = null;
      _isImageChanged = true;
    });
  }

  Widget _buildImagePreview() {
    if (_webImageBytes != null) {
      return Image.memory(
        _webImageBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

    if (!_isImageChanged &&
        widget.product?.image != null &&
        widget.product!.image.isNotEmpty) {
      final fileName = widget.product!.image.split('/').last;
      final assetPath = 'assets/images/$fileName';

      return Image.asset(
        assetPath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.broken_image, size: 50, color: Colors.grey),
              SizedBox(height: 8),
              Text('Gagal memuat gambar', style: TextStyle(color: Colors.grey)),
            ],
          );
        },
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_photo_alternate, size: 50, color: Colors.grey[600]),
        const SizedBox(height: 8),
        Text(
          'Tap untuk pilih gambar',
          style: TextStyle(color: Colors.grey[600]),
        ),
        const SizedBox(height: 4),
        Text(
          'Format: JPG, PNG',
          style: TextStyle(fontSize: 10, color: Colors.grey[500]),
        ),
      ],
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            ListTile(
              leading: const Icon(Icons.photo_library, color: Colors.blue),
              title: const Text('Pilih dari Galeri'),
              onTap: () {
                Navigator.pop(context);
                _pickImage();
              },
            ),

            ListTile(
              leading: const Icon(Icons.camera_alt, color: Colors.green),
              title: const Text('Ambil Foto'),
              onTap: () {
                Navigator.pop(context);
                _takePhoto();
              },
            ),

            if (imageFile != null ||
                _webImageBytes != null ||
                (widget.product?.image != null && !_isImageChanged))
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Hapus Gambar',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _removeImage();
                },
              ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final int price = int.parse(_priceController.text);
      final int stock = int.parse(_stockController.text);
      final String description = _descriptionController.text.trim().isEmpty
          ? '-'
          : _descriptionController.text.trim();

      String imagePath =
          widget.product?.image ?? 'products/nasi-goreng-spesial.png';

      if (widget.product == null) {
        final newProduct = await ApiService.createProduct(
          name: _nameController.text.trim(),
          description: description,
          price: price,
          stock: stock,
          image: imagePath,
        );

        if (imageFile != null) {
          if (kIsWeb) {
            await ApiService.uploadImageBytes(
              newProduct.id,
              _webImageBytes!,
              imageFile!.name,
            );
          } else {
            await ApiService.uploadImagePath(newProduct.id, imageFile!.path);
          }
        }

        if (mounted) {
          _showSnackBar('Produk berhasil ditambahkan', Colors.green);
          Navigator.pop(context, true);
        }
      } else {
        await ApiService.updateProduct(
          id: widget.product!.id,
          name: _nameController.text.trim(),
          description: description,
          price: price,
          stock: stock,
          image: imagePath,
        );

        if (_isImageChanged && imageFile != null) {
          if (kIsWeb) {
            await ApiService.uploadImageBytes(
              widget.product!.id,
              _webImageBytes!,
              imageFile!.name,
            );
          } else {
            await ApiService.uploadImagePath(
              widget.product!.id,
              imageFile!.path,
            );
          }
        }

        if (mounted) {
          _showSnackBar('Produk berhasil diperbarui', Colors.green);
          Navigator.pop(context, true);
        }
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Gagal menyimpan produk: $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hintText,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    int? maxLength,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      maxLength: maxLength,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(icon),
        hintText: hintText,
        alignLabelWithHint: maxLines > 1,
      ),
      validator: validator,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFF0F6),
      appBar: AppBar(
        title: Text(widget.product == null ? 'Tambah Produk' : 'Edit Produk'),
        backgroundColor: const Color(0xffEFA7C8),
        foregroundColor: Colors.white,
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  GestureDetector(
                    onTap: _showImagePickerDialog,
                    child: Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _buildImagePreview(),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black54,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.edit,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _buildInputField(
                    controller: _nameController,
                    label: 'Nama Produk *',
                    icon: Icons.label,
                    hintText: 'Contoh: Baju Batik Modern',
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Nama produk tidak boleh kosong';
                      }

                      if (value.length < 3) {
                        return 'Nama produk minimal 3 karakter';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInputField(
                    controller: _descriptionController,
                    label: 'Deskripsi',
                    icon: Icons.description,
                    hintText: 'Deskripsi produk (opsional)',
                    maxLines: 3,
                    maxLength: 500,
                  ),

                  const SizedBox(height: 8),

                  _buildInputField(
                    controller: _priceController,
                    label: 'Harga *',
                    icon: Icons.attach_money,
                    hintText: 'Contoh: 50000',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Harga tidak boleh kosong';
                      }

                      final price = int.tryParse(value);

                      if (price == null) {
                        return 'Masukkan angka yang valid';
                      }

                      if (price < 0) {
                        return 'Harga tidak boleh negatif';
                      }

                      if (price == 0) {
                        return 'Harga tidak boleh 0';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  _buildInputField(
                    controller: _stockController,
                    label: 'Stok *',
                    icon: Icons.inventory,
                    hintText: 'Contoh: 100',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Stok tidak boleh kosong';
                      }

                      final stock = int.tryParse(value);

                      if (stock == null) {
                        return 'Masukkan angka yang valid';
                      }

                      if (stock < 0) {
                        return 'Stok tidak boleh negatif';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _saveProduct,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xffEFA7C8),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          widget.product == null ? Icons.save : Icons.update,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          widget.product == null
                              ? 'Simpan Produk'
                              : 'Update Produk',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  if (widget.product != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xffEFA7C8).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.info_outline, color: Color(0xffD94F91)),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Biarkan gambar kosong jika tidak ingin mengubah gambar',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xffD94F91),
                              ),
                            ),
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
