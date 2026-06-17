import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/product.dart';
import '../service/api_service.dart';
import 'add_product.dart';

class DetailProductPage extends StatefulWidget {
  final Product product;

  const DetailProductPage({super.key, required this.product});

  @override
  State<DetailProductPage> createState() => _DetailProductPageState();
}

class _DetailProductPageState extends State<DetailProductPage> {
  late Product _product;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _product = widget.product;
  }

  String _formatPrice(int price) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return formatter.format(price);
  }

  Color _getStockColor(int stock) {
    if (stock <= 0) return Colors.red;
    if (stock < 10) return Colors.orange;
    return Colors.green;
  }

  String _getStockStatus(int stock) {
    if (stock <= 0) return 'Habis';
    if (stock < 10) return 'Terbatas';
    return 'Tersedia';
  }

  Future<void> _refreshProduct() async {
    try {
      final refreshedProduct = await ApiService.getProductById(_product.id);

      if (mounted) {
        setState(() {
          _product = refreshedProduct;
        });
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Gagal refresh: $e', Colors.red);
      }
    }
  }

  Future<void> _reduceStock() async {
    final controller = TextEditingController();

    final quantity = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Kurangi Stok'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Masukkan jumlah produk yang akan dikurangi:'),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Jumlah',
                  border: OutlineInputBorder(),
                  hintText: 'Contoh: 5',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Stok saat ini: ${_product.stock}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, null),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () {
                final value = int.tryParse(controller.text);

                if (value != null && value > 0) {
                  Navigator.pop(dialogContext, value);
                } else {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Masukkan jumlah yang valid'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              style: TextButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text('Kurangi'),
            ),
          ],
        );
      },
    );

    if (quantity == null || quantity <= 0) return;

    if (_product.stock < quantity) {
      _showSnackBar(
        'Stok tidak mencukupi! Tersisa: ${_product.stock}',
        Colors.red,
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      final updatedProduct = await ApiService.updateProduct(
        id: _product.id,
        stock: _product.stock - quantity,
      );

      if (mounted) {
        setState(() {
          _product = updatedProduct;
          _isProcessing = false;
        });

        _showSnackBar(
          'Stok berhasil dikurangi sebanyak $quantity',
          Colors.green,
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        _showSnackBar('Gagal mengurangi stok: $e', Colors.red);
      }
    }
  }

  Future<void> _deleteProduct() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Produk'),
          content: Text(
            'Apakah Anda yakin ingin menghapus "${_product.name}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      await ApiService.deleteProduct(_product.id);

      if (mounted) {
        ScaffoldMessenger.of(context).clearSnackBars();

        _showSnackBar('Produk berhasil dihapus', Colors.green);

        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });

        _showSnackBar('Gagal menghapus produk: $e', Colors.red);
      }
    }
  }

  Future<void> _navigateToEdit() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddProductPage(product: _product),
      ),
    );

    if (result == true) {
      await _refreshProduct();
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildProductImage() {
    final imageUrl = _product.imageUrl;

    if (imageUrl.isNotEmpty) {
      return Hero(
        tag: 'product_image_${_product.id}',
        child: SizedBox(
          height: 300,
          width: double.infinity,
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              height: 300,
              color: Colors.grey[200],
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 8),
                    Text('Memuat gambar...'),
                  ],
                ),
              ),
            ),
            errorWidget: (context, url, error) => _buildLocalImageOrEmpty(),
          ),
        ),
      );
    }

    return _buildLocalImageOrEmpty();
  }

  Widget _buildLocalImageOrEmpty() {
    if (_product.image.isNotEmpty) {
      final fileName = _product.image.split('/').last;
      final assetPath = 'assets/images/$fileName';

      return Hero(
        tag: 'product_image_${_product.id}',
        child: Image.asset(
          assetPath,
          height: 300,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildEmptyImage();
          },
        ),
      );
    }

    return _buildEmptyImage();
  }

  Widget _buildEmptyImage() {
    return Container(
      height: 300,
      width: double.infinity,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_not_supported, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('Tidak ada gambar', style: TextStyle(color: Colors.grey[600])),
          if (_product.image.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                'Path: ${_product.image}',
                style: TextStyle(fontSize: 10, color: Colors.grey[500]),
              ),
            ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _navigateToEdit,
            icon: const Icon(Icons.add_photo_alternate),
            label: const Text('Tambah Gambar'),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo() {
    final stockColor = _getStockColor(_product.stock);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _product.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            _formatPrice(_product.price),
            style: const TextStyle(
              fontSize: 28,
              color: Colors.green,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: stockColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: stockColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.inventory, color: stockColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${_getStockStatus(_product.stock)} (${_product.stock} pcs)',
                  style: TextStyle(
                    color: stockColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Deskripsi',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),

          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              _product.description.isNotEmpty
                  ? _product.description
                  : 'Tidak ada deskripsi',
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
          ),

          const SizedBox(height: 24),

          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildInfoRow(Icons.code, 'ID Produk', '#${_product.id}'),
                  const Divider(),
                  _buildInfoRow(
                    Icons.image,
                    'Path Gambar',
                    _product.image.isNotEmpty ? _product.image : '-',
                  ),
                  const Divider(),
                  _buildInfoRow(
                    Icons.inventory_2,
                    'Stok Produk',
                    '${_product.stock}',
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _product.stock > 0 ? _reduceStock : null,
                  icon: const Icon(Icons.remove_shopping_cart),
                  label: const Text('Kurangi Stok'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _navigateToEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit Produk'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xffD94F91),
                    side: const BorderSide(color: Color(0xffD94F91)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(color: Colors.grey[600])),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffFFF0F6),
      appBar: AppBar(
        title: Text(_product.name, overflow: TextOverflow.ellipsis),
        backgroundColor: const Color(0xffEFA7C8),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _isProcessing ? null : _navigateToEdit,
            tooltip: 'Edit Produk',
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _isProcessing ? null : _deleteProduct,
            tooltip: 'Hapus Produk',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshProduct,
        child: _isProcessing
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [_buildProductImage(), _buildProductInfo()],
                ),
              ),
      ),
    );
  }
}
