// lib/screens/my_orders_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import '../../services/api_service.dart';
import '../../app_state.dart';
import '../custom_order/custom_order_provider.dart';
import '../hire_order/hire_order_provider.dart';
import '../custom_order/custom_order_request.dart';

import 'order_detail_screen.dart';
import 'cart_screen.dart';

class MyOrdersScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const MyOrdersScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<MyOrdersScreen> createState() => _MyOrdersScreenState();
}

class _MyOrdersScreenState extends State<MyOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  List<dynamic> _cartItems = [];
  List<dynamic> _standardOrders = [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _fetchData();
  }
  
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final ordersRes = await ApiService.get('/orders/customer');
      if (ordersRes.statusCode == 200) {
        final body = jsonDecode(ordersRes.body);
        // New API returns { success: true, orders: [...] }
        if (body is Map && body['orders'] != null) {
          _standardOrders = List<dynamic>.from(body['orders']);
        } else if (body is List) {
          _standardOrders = body;
        } else {
          _standardOrders = [];
        }
      } else {
        setState(() => _hasError = true);
      }

      final interactionsRes = await ApiService.get('/interactions');
      if (interactionsRes.statusCode == 200) {
        final data = jsonDecode(interactionsRes.body);
        final interactions = data is List ? data : (data['interactions'] ?? data['data'] ?? []) as List;
        _cartItems = interactions.where((i) => i['type'] == 'cart' || i['interactionType'] == 'cart').toList();
      } else {
        setState(() => _hasError = true);
      }
    } catch (e) {
      debugPrint('Error fetching orders/cart: $e');
      setState(() => _hasError = true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _removeCartItem(String id) async {
    try {
      await ApiService.delete('/interactions/$id');
    } catch (_) {}
    setState(() {
      _cartItems.removeWhere((item) => (item['id']?.toString() == id));
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // Theme colors
  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);

  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;

  Color get dim => widget.isDarkMode ? Colors.white60 : Colors.black54;

  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  // ── Get current user ID from AppState ──────────────────────────────────
  String get _userId => context.read<AppState>().userId ?? '';

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final customProv = context.watch<CustomOrderProvider>();
    final hireProv = context.watch<HireOrderProvider>();

    // Customer's custom orders
    final customRequests = customProv.requestsForCustomer(_userId);
    final hireRequests = hireProv.requestsForCustomer(_userId);

    // Filter by status
    final pendingArtisan = [
      ...customRequests.where((r) => r.status == 'pending_artisan'),
      ...hireRequests.where((r) => r.status == 'pending_artisan'),
      ..._standardOrders.where((r) => r['status'] == 'pending'),
    ];

    final pendingCustomer = [
      ...customRequests.where((r) => r.status == 'pending_customer'),
      ...hireRequests.where((r) => r.status == 'pending_customer'),
    ];

    final inProgress = [
      ...customRequests.where((r) => r.status == 'in_progress'),
      ...hireRequests.where((r) =>
      r.status == 'accepted' || r.status == 'in_progress'),
      ..._standardOrders.where((r) => r['status'] == 'accepted' || r['status'] == 'in_progress'),
    ];

    final completed = [
      ...customRequests.where((r) => r.status == 'completed'),
      ...hireRequests.where((r) => r.status == 'completed'),
      ..._standardOrders.where((r) => r['status'] == 'completed' || r['status'] == 'delivered'),
    ];

    // Cart items (from API)
    final cartItems = _cartItems;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Text(
          t('طلباتي', 'My Orders'),
          style: GoogleFonts.arefRuqaa(
            color: text,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accent,
          labelColor: accent,
          unselectedLabelColor: dim,
          isScrollable: true,
          labelStyle: GoogleFonts.cairo(
              fontWeight: FontWeight.bold, fontSize: 13),
          tabs: [
            Tab(text: t('السلة', 'Cart')),
            Tab(text: t('قيد الرد (${pendingArtisan.length})',
                'Pending (${pendingArtisan.length})')),
            Tab(text: t('بانتظارك (${pendingCustomer.length})',
                'Awaiting (${pendingCustomer.length})')),
            Tab(text: t('قيد التنفيذ (${inProgress.length})',
                'In Progress (${inProgress.length})')),
            Tab(text: t(
                'مكتملة (${completed.length})', 'Done (${completed.length})')),
          ],
        ),
      ),
      body: _hasError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.redAccent.withValues(alpha: 0.7)),
                  const SizedBox(height: 16),
                  Text(t('حدث خطأ', 'Something went wrong'), style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _fetchData,
                    style: ElevatedButton.styleFrom(backgroundColor: accent),
                    child: Text(t('إعادة المحاولة', 'Retry'), style: GoogleFonts.cairo(color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            )
          : TabBarView(
              controller: _tabController,
              children: [
                _isLoading ? Center(child: CircularProgressIndicator(color: accent)) : _buildCartTab(cartItems),
                _isLoading ? Center(child: CircularProgressIndicator(color: accent)) : _buildRequestList(
                  pendingArtisan,
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  type: 'pending_artisan',
                  emptyTitle: t('لا توجد طلبات في انتظار رد الحرفي', 'No orders awaiting artisan response'),
                  emptySub: t('ستظهر هنا الطلبات التي أرسلتها للحرفي', 'Orders you sent to artisans will appear here'),
                ),
                _isLoading ? Center(child: CircularProgressIndicator(color: accent)) : _buildRequestList(
                  pendingCustomer,
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  type: 'pending_customer',
                  emptyTitle: t('لا توجد طلبات بانتظار ردك', 'No orders awaiting your response'),
                  emptySub: t('الحرفي رد على طلبك، يرجى مراجعته', 'Artisan responded, please review it'),
                ),
                _isLoading ? Center(child: CircularProgressIndicator(color: accent)) : _buildRequestList(
                  inProgress,
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  type: 'in_progress',
                  emptyTitle: t('لا توجد طلبات قيد التنفيذ', 'No orders in progress'),
                  emptySub: t('الطلبات المقبولة تظهر هنا', 'Accepted orders appear here'),
                ),
                _isLoading ? Center(child: CircularProgressIndicator(color: accent)) : _buildRequestList(
                  completed,
                  isArabic: widget.isArabic,
                  isDarkMode: widget.isDarkMode,
                  type: 'completed',
                  emptyTitle: t('لا توجد طلبات مكتملة', 'No completed orders'),
                  emptySub: t('الطلبات المنتهية تظهر هنا', 'Completed orders appear here'),
                ),
              ],
            ),
    );
  }

  // ── Cart Tab ──────────────────────────────────────────────────────────────

  Widget _buildCartTab(List<dynamic> cartItems) {
    if (cartItems.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64,
                color: dim.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(t('سلة التسوق فارغة', 'Your cart is empty'),
                style: TextStyle(color: dim, fontSize: 16)),
          ],
        ),
      );
    }

    double total = cartItems.fold(0, (sum, item) {
      final p = item['Product'] ?? item;
      return sum + ((p['price'] as num?)?.toDouble() ?? 0.0);
    });

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cartItems.length,
            itemBuilder: (_, index) {
              final item = cartItems[index];
              final interactionId = item['id']?.toString() ?? '';
              final p = item['Product'] ?? item;
              final nameAr = p['titleAr'] ?? p['nameAr'] ?? p['title'] ?? '—';
              final nameEn = p['titleEn'] ?? p['nameEn'] ?? nameAr;
              final price = (p['price'] as num?)?.toDouble() ?? 0.0;
              final artisan = p['Craftsman']?['name'] ?? p['artisan'] ?? '';
              final imageUrl = p['imageUrl'] as String?;
              
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: widget.isDarkMode ? const Color(0xFF1C2431) : Colors
                      .white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: widget.isDarkMode ? Colors.white12 : Colors
                          .black12),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        image: imageUrl != null ? DecorationImage(image: NetworkImage(imageUrl), fit: BoxFit.cover) : null,
                      ),
                      child: imageUrl == null ? Icon(
                          Icons.inventory_2_outlined, size: 30, color: accent) : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.isArabic ? nameAr : nameEn,
                            style: TextStyle(
                                color: text, fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(artisan, style: TextStyle(
                              color: dim, fontSize: 12)),
                          Text(
                            '${price.toStringAsFixed(2)} JOD',
                            style: TextStyle(
                                color: accent, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                          onPressed: () => _removeCartItem(interactionId),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white,
            border: Border(top: BorderSide(
                color: widget.isDarkMode ? Colors.white12 : Colors.black12)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('المجموع', 'Total'),
                      style: TextStyle(color: dim, fontSize: 12)),
                  Text('${total.toStringAsFixed(2)} JOD', style: TextStyle(
                      color: text, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CartScreen(
                            isArabic: widget.isArabic,
                            isDarkMode: widget.isDarkMode,
                          ),
                    ),
                  );
                },
                child: Container(
                  height: 48,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFF7B500), Color(0xFFD89A00)]),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Center(
                    child: Text(
                      t('إتمام الشراء', 'Checkout'),
                      style: const TextStyle(
                          color: Colors.black, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── Unified Request List ──────────────────────────────────────────────────
  Widget _buildRequestList(List<dynamic> items, {
    required bool isArabic,
    required bool isDarkMode,
    required String type,
    required String emptyTitle,
    required String emptySub,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(_getIconForType(type), size: 64,
                color: dim.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(emptyTitle, style: TextStyle(
                color: text, fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(emptySub, style: TextStyle(color: dim, fontSize: 13)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      physics: const BouncingScrollPhysics(),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return _RequestCard(
          item: item,
          isArabic: isArabic,
          isDarkMode: isDarkMode,
          type: type,
          onTap: () {
            // Navigate to appropriate detail screen
            _navigateToDetail(context, item);
          },
        );
      },
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'pending_artisan':
        return Icons.hourglass_empty;
      case 'pending_customer':
        return Icons.hourglass_top;
      case 'in_progress':
        return Icons.build_outlined;
      case 'completed':
        return Icons.check_circle_outline;
      default:
        return Icons.receipt_long;
    }
  }

  void _navigateToDetail(BuildContext context, dynamic item) {
    // Convert to a map for the OrderDetailScreen
    Map<String, dynamic> orderMap;

    if (item is CustomOrderRequest) {
      orderMap = {
        'id': item.id,
        'nameAr': item.templateTitleAr,
        'nameEn': item.templateTitleEn,
        'artisan': item.artisanName,
        'customerName': item.customerName,
        'status': item.status,
        'date': _formatDate(item.createdAt),
        'price': item.artisanResponse?.total ?? 0,
        'type': 'custom',
        'filledFields': item.filledFields,
        'artisanResponse': item.artisanResponse,
      };
    } else if (item is HireRequest) {
      orderMap = {
        'id': item.id,
        'nameAr': item.jobDescription,
        'nameEn': item.jobDescription,
        'artisan': item.artisanName,
        'customerName': item.customerName,
        'status': item.status,
        'date': _formatDate(item.createdAt),
        'price': item.artisanResponse?.totalPrice ?? 0,
        'type': 'hire',
        'location': item.location,
        'startDate': item.startDate,
        'endDate': item.endDate,
        'dailyHours': item.dailyHours,
        'materials': item.materials,
        'toolsRequired': item.toolsRequired,
        'schedule': item.artisanResponse?.schedule,
      };
    } else {
      orderMap = item as Map<String, dynamic>;
      // New API shape: { id, status, totalAmount, items: [{productName, imageUrl, craftsmanName, quantity, unitPrice}] }
      final firstItem = (orderMap['items'] as List?)?.isNotEmpty == true
          ? (orderMap['items'] as List).first as Map<String, dynamic>
          : <String, dynamic>{};

      orderMap['nameAr'] = firstItem['productName'] ?? '—';
      orderMap['nameEn'] = firstItem['productName'] ?? '—';
      orderMap['price'] = (orderMap['totalAmount'] as num?)?.toDouble() ?? 0.0;
      orderMap['artisan'] = firstItem['craftsmanName'] ?? '';
      orderMap['type'] = 'ready_made';
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            OrderDetailScreen(
              isArabic: widget.isArabic,
              isDarkMode: widget.isDarkMode,
              order: orderMap,
            ),
      ),
    );
  }
}

// ── Request Card Widget ─────────────────────────────────────────────────────
class _RequestCard extends StatelessWidget {
  final dynamic item;
  final bool isArabic;
  final bool isDarkMode;
  final String type;
  final VoidCallback onTap;

  const _RequestCard({
    required this.item,
    required this.isArabic,
    required this.isDarkMode,
    required this.type,
    required this.onTap,
  });

  String t(String ar, String en) => isArabic ? ar : en;

  Color get text => isDarkMode ? Colors.white : Colors.black87;
  Color get dim => isDarkMode ? Colors.white60 : Colors.black54;
  Color get surf => isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get border => isDarkMode ? Colors.white.withValues(alpha: 0.10) : Colors.black.withValues(alpha: 0.08);
  Color get accent => const Color(0xFFD4A017);

  String get _title {
    if (item is CustomOrderRequest) {
      return isArabic ? item.templateTitleAr : item.templateTitleEn;
    } else if (item is HireRequest) {
      return isArabic ? item.jobDescription : item.jobDescription;
    } else {
      return isArabic ? item['nameAr'] : item['nameEn'];
    }
  }

  String get _artisanName {
    if (item is CustomOrderRequest) return item.artisanName;
    if (item is HireRequest) return item.artisanName;
    return item['artisan'] ?? '';
  }

  double get _price {
    if (item is CustomOrderRequest) return item.artisanResponse?.total ?? 0;
    if (item is HireRequest) return item.artisanResponse?.totalPrice ?? 0;
    return (item['price'] as num?)?.toDouble() ?? 0;
  }

  String get _status {
    final status = item is CustomOrderRequest ? item.status : (item is HireRequest ? item.status : item['status'] ?? '');
    final map = {
      'pending_artisan': t('في انتظار الرد', 'Awaiting Response'),
      'pending_customer': t('بانتظار موافقتك', 'Awaiting Your Approval'),
      'in_progress': t('قيد التنفيذ', 'In Progress'),
      'completed': t('مكتمل', 'Completed'),
      'accepted': t('مقبول', 'Accepted'),
      'rejected': t('مرفوض', 'Rejected'),
      'cancelled': t('ملغي', 'Cancelled'),
    };
    return map[status] ?? status;
  }

  Color get _statusColor {
    final status = item is CustomOrderRequest ? item.status : (item is HireRequest ? item.status : item['status'] ?? '');
    final map = {
      'pending_artisan': Colors.orange,
      'pending_customer': Colors.blue,
      'in_progress': const Color(0xFFD4A017),
      'completed': Colors.green,
      'accepted': Colors.teal,
      'rejected': Colors.red,
      'cancelled': Colors.grey,
    };
    return map[status] ?? Colors.grey;
  }

  String get _typeLabel {
    if (item is CustomOrderRequest) return t('طلب مخصص', 'Custom Order');
    if (item is HireRequest) return t('عمل في الموقع', 'On-Site Work');
    return t('منتج جاهز', 'Ready-Made');
  }

  Color get _typeColor {
    if (item is CustomOrderRequest) return Colors.purple;
    if (item is HireRequest) return Colors.teal;
    return const Color(0xFFD4A017);
  }

  String get _imageUrl {
    if (item is CustomOrderRequest) return '';
    if (item is HireRequest) return '';
    // New API: items[0].imageUrl
    final firstItem = (item['items'] as List?)?.isNotEmpty == true
        ? (item['items'] as List).first as Map<String, dynamic>
        : <String, dynamic>{};
    return firstItem['imageUrl'] ?? item['Product']?['imageUrl'] ?? '';
  }

  String get _date {
    if (item is CustomOrderRequest) return '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}';
    if (item is HireRequest) return '${item.createdAt.day}/${item.createdAt.month}/${item.createdAt.year}';
    if (item['createdAt'] != null) {
      final date = DateTime.tryParse(item['createdAt'].toString());
      if (date != null) return '${date.day}/${date.month}/${date.year}';
    }
    return '';
  }

  String get _quantity {
    if (item is CustomOrderRequest) return '';
    if (item is HireRequest) return '';
    final qty = item['quantity'] ?? 1;
    return isArabic ? 'الكمية: $qty' : 'Qty: $qty';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: border),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Type badge + Status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _typeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _typeLabel,
                    style: TextStyle(color: _typeColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _status,
                    style: TextStyle(color: _statusColor, fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Title and Content
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_imageUrl.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(right: 12, left: 12),
                    width: 60, height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    clipBehavior: Clip.hardEdge,
                    child: Image.network(_imageUrl, fit: BoxFit.cover, errorBuilder: (c,e,s) => Icon(Icons.broken_image, color: dim)),
                  ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: text, fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 6),
                      // Artisan name
                      Text(
                        isArabic ? 'بواسطة $_artisanName' : 'By $_artisanName',
                        style: TextStyle(color: dim, fontSize: 13),
                      ),
                      if (_quantity.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(_quantity, style: TextStyle(color: dim, fontSize: 12)),
                      ],
                      if (_date.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(_date, style: TextStyle(color: dim, fontSize: 12)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Price + view details
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_price.toStringAsFixed(0)} JOD',
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold, fontSize: 15),
                ),
                Row(
                  children: [
                    Text(
                      t('عرض التفاصيل', 'View Details'),
                      style: TextStyle(color: dim, fontSize: 12),
                    ),
                    Icon(Icons.arrow_forward_ios, size: 14, color: dim),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
