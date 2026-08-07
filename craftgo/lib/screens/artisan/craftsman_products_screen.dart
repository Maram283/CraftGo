import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'add_product_screen.dart';

class CraftsmanProductsScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const CraftsmanProductsScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<CraftsmanProductsScreen> createState() =>
      _CraftsmanProductsScreenState();
}

class _CraftsmanProductsScreenState extends State<CraftsmanProductsScreen> {
  // Theme getters
  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  // Mock products
  List<Map<String, dynamic>> _products = [
    {
      'id': '1',
      'nameAr': 'طاولة خشبية',
      'nameEn': 'Wooden Table',
      'price': 120,
      'categoryAr': 'خشب',
      'categoryEn': 'Wood',
      'image': null,
      'isPublic': true,
      'descriptionAr': 'طاولة طعام خشبية مصنوعة من خشب البلوط',
      'descriptionEn': 'Oak wood dining table',
    },
    {
      'id': '2',
      'nameAr': 'إناء خزفي',
      'nameEn': 'Ceramic Vase',
      'price': 45,
      'categoryAr': 'خزف',
      'categoryEn': 'Ceramics',
      'image': null,
      'isPublic': true,
      'descriptionAr': 'إناء خزفي مزخرف يدوياً',
      'descriptionEn': 'Hand-decorated ceramic vase',
    },
    {
      'id': '3',
      'nameAr': 'سجادة صوف',
      'nameEn': 'Wool Rug',
      'price': 80,
      'categoryAr': 'نسيج',
      'categoryEn': 'Textiles',
      'image': null,
      'isPublic': false,
      'descriptionAr': 'سجادة صوفية منسوجة يدوياً',
      'descriptionEn': 'Hand-woven wool rug',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: null, // shell provides app bar
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AddProductScreen(
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  onProductAdded: (product) {
                    setState(() => _products.add(product));
                  },
                ),
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: Text(t('منتج جديد', 'New Product')),
          backgroundColor: accent,
          foregroundColor: Colors.black,
        ),
        body: _products.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.inventory_2_outlined, size: 64, color: dim),
                    const SizedBox(height: 16),
                    Text(
                      t('لا توجد منتجات مضافة', 'No products added yet'),
                      style: GoogleFonts.cairo(color: dim, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        // Navigate to add product
                      },
                      child: Text(
                        t('أضف منتجك الأول', 'Add your first product'),
                        style: TextStyle(color: accent),
                      ),
                    ),
                  ],
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.85,
                ),
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final p = _products[index];
                  final name = widget.isArabic ? p['nameAr'] : p['nameEn'];
                  final category =
                      widget.isArabic ? p['categoryAr'] : p['categoryEn'];
                  final price = p['price'];
                  final isPublic = p['isPublic'];

                  return Container(
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isPublic
                            ? Colors.green.withValues(alpha: 0.4)
                            : border,
                        width: isPublic ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image placeholder
                        Expanded(
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.05),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(16),
                              ),
                            ),
                            child: Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 40,
                                color: dim,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: TextStyle(
                                  color: text,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                category,
                                style: TextStyle(
                                  color: dim,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '$price JOD',
                                    style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      IconButton(
                                        icon: Icon(
                                          Icons.edit_outlined,
                                          size: 16,
                                          color: accent,
                                        ),
                                        onPressed: () => _editProduct(index),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          size: 16,
                                          color: Colors.redAccent,
                                        ),
                                        onPressed: () => _deleteProduct(index),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  void _editProduct(int index) {
    final p = _products[index];
    final nameCtrl = TextEditingController(
        text: widget.isArabic ? p['nameAr'] : p['nameEn']);
    final priceCtrl = TextEditingController(text: p['price'].toString());
    final category = widget.isArabic ? p['categoryAr'] : p['categoryEn'];

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t('تعديل المنتج', 'Edit Product'),
            style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              style: TextStyle(color: text),
              decoration: InputDecoration(
                labelText: t('اسم المنتج', 'Product Name'),
                labelStyle: TextStyle(color: dim),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: border),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: accent),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceCtrl,
              style: TextStyle(color: text),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: t('السعر (JOD)', 'Price (JOD)'),
                labelStyle: TextStyle(color: dim),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: border),
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: accent),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Text(
                  t('عام', 'Public'),
                  style: TextStyle(color: text),
                ),
                Switch(
                  value: p['isPublic'] ?? true,
                  onChanged: (val) {
                    setState(() => p['isPublic'] = val);
                  },
                  activeColor: accent,
                ),
                Text(
                  t('خاص', 'Private'),
                  style: TextStyle(color: text),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('إلغاء', 'Cancel'), style: TextStyle(color: dim)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () {
              setState(() {
                final name = nameCtrl.text.trim();
                final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
                if (widget.isArabic) {
                  _products[index]['nameAr'] = name;
                  _products[index]['nameEn'] = name;
                } else {
                  _products[index]['nameEn'] = name;
                  _products[index]['nameAr'] = name;
                }
                _products[index]['price'] = price;
              });
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t('تم تحديث المنتج ✅', 'Product updated ✅')),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(t('حفظ', 'Save'),
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _deleteProduct(int index) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        title: Text(t('حذف المنتج', 'Delete Product'),
            style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        content: Text(
          t('هل أنت متأكد من حذف هذا المنتج؟',
              'Are you sure you want to delete this product?'),
          style: TextStyle(color: dim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('إلغاء', 'Cancel'), style: TextStyle(color: dim)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _products.removeAt(index));
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t('تم حذف المنتج', 'Product deleted')),
                  backgroundColor: Colors.redAccent,
                ),
              );
            },
            child: Text(t('حذف', 'Delete'),
                style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
