import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import 'delivery_order_detail_screen.dart';
import '../../services/delivery_service.dart';

class DeliveryOrdersScreen extends StatefulWidget {
  const DeliveryOrdersScreen({super.key});

  @override
  State<DeliveryOrdersScreen> createState() => _DeliveryOrdersScreenState();
}

class _DeliveryOrdersScreenState extends State<DeliveryOrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _orders = [];
  bool _isLoading = true;
  String? _errorMessage;

  // ظ¤ظ¤ Theme helpers ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  Color get bg => context.watch<AppState>().isDarkMode
      ? const Color(0xFF0D1420)
      : const Color(0xFFF5F6F8);
  Color get surface => context.watch<AppState>().isDarkMode
      ? const Color(0xFF1C2431)
      : Colors.white;
  Color get text =>
      context.watch<AppState>().isDarkMode ? Colors.white : Colors.black87;
  Color get dim =>
      context.watch<AppState>().isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => context.watch<AppState>().isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.1);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) =>
      context.watch<AppState>().isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _fetchOrders();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchOrders() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final appState = context.read<AppState>();
    final driverId = appState.userId ?? '1';

    try {
      final rawOrders = await DeliveryService.getDriverOrders(driverId);
      final List<Map<String, dynamic>> formatted = rawOrders.map((item) {
        final Map<String, dynamic> map = Map<String, dynamic>.from(item as Map);

        // Normalize database keys to match screen expectation
        return {
          'id': map['orderCode'] ?? map['id']?.toString() ?? 'ORD-0000',
          'rawId': map['id']?.toString(),
          'status': map['status'] ?? 'active',
          'pickup': map['pickupAddress'] ?? map['pickup'] ?? '',
          'pickupEn': map['pickupAddressEn'] ?? map['pickupEn'] ?? '',
          'dropoff': map['dropoffAddress'] ?? map['dropoff'] ?? '',
          'dropoffEn': map['dropoffAddressEn'] ?? map['dropoffEn'] ?? '',
          'posted': _formatDate(map['postedAt'] ?? map['posted']),
          'due': _formatDate(map['dueAt'] ?? map['due']),
          'earnings': (map['earningAmount'] ?? map['earnings'] ?? 0.0) is num
              ? (map['earningAmount'] ?? map['earnings'] ?? 0.0).toDouble()
              : double.tryParse(
                      (map['earningAmount'] ?? map['earnings']).toString()) ??
                  0.0,
          'distance': (map['distanceKm'] ?? map['distance'] ?? 0.0) is num
              ? (map['distanceKm'] ?? map['distance'] ?? 0.0).toDouble()
              : double.tryParse(
                      (map['distanceKm'] ?? map['distance']).toString()) ??
                  0.0,
          'rating': map['rating'] != null
              ? double.tryParse(map['rating'].toString())
              : null,
          'customer': map['customerName'] ?? map['customer'] ?? '',
          'customerEn': map['customerNameEn'] ?? map['customerEn'] ?? '',
          'deliveredAt': map['deliveredAt'] != null
              ? _formatDate(map['deliveredAt'])
              : null,
          'reason': map['reason'] ?? map['cancelReason'],
          'reasonEn': map['reasonEn'] ?? map['cancelReasonEn'],
          'productName': map['productName'],
          'productNameEn': map['productNameEn'],
          'weightKg': map['weightKg'],
          'isFragile': map['isFragile'] ?? false,
          'customerPhone': map['customerPhone'],
          'pickupPhone': map['pickupPhone'],
        };
      }).toList();

      setState(() {
        _orders = formatted;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  String _formatDate(dynamic dateVal) {
    if (dateVal == null) return '';
    if (dateVal is String) {
      if (dateVal.contains('T')) {
        final parsed = DateTime.tryParse(dateVal);
        if (parsed != null) {
          final yr = parsed.year;
          final mo = parsed.month.toString().padLeft(2, '0');
          final dy = parsed.day.toString().padLeft(2, '0');
          final hr = parsed.hour.toString().padLeft(2, '0');
          final mi = parsed.minute.toString().padLeft(2, '0');
          return '$yr-$mo-$dy $hr:$mi';
        }
      }
      return dateVal;
    }
    return dateVal.toString();
  }

  List<Map<String, dynamic>> _filterOrders(String status) {
    final filtered = _orders.where((o) => o['status'] == status).toList();
    if (status == 'upcoming') {
      filtered
          .sort((a, b) => (a['due'] as String).compareTo(b['due'] as String));
    }
    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = context.watch<AppState>().isArabic;
    final isDarkMode = context.watch<AppState>().isDarkMode;

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: bg,
          elevation: 0,
          title: Text(
            t('╪د┘╪╖┘╪ذ╪د╪ز', 'Orders'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh, color: accent),
              onPressed: _fetchOrders,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: accent,
            indicatorWeight: 3,
            labelColor: accent,
            unselectedLabelColor: dim,
            labelStyle: GoogleFonts.cairo(
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
            unselectedLabelStyle: GoogleFonts.cairo(
              fontSize: 13,
            ),
            tabs: [
              Tab(text: t('┘╪┤╪╖', 'Active')),
              Tab(text: t('┘é╪د╪»┘à', 'Upcoming')),
              Tab(text: t('┘à┘â╪ز┘à┘', 'Completed')),
              Tab(text: t('┘à┘╪║┘è', 'Cancelled')),
            ],
          ),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator(color: accent))
            : _errorMessage != null
                ? _buildErrorState()
                : RefreshIndicator(
                    onRefresh: _fetchOrders,
                    color: accent,
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildOrderList('active', isArabic, isDarkMode),
                        _buildOrderList('upcoming', isArabic, isDarkMode),
                        _buildOrderList('completed', isArabic, isDarkMode),
                        _buildOrderList('cancelled', isArabic, isDarkMode),
                      ],
                    ),
                  ),
      ),
    );
  }

  Widget _buildOrderList(String status, bool isArabic, bool isDarkMode) {
    final orders = _filterOrders(status);
    final isCompleted = status == 'completed';
    final isCancelled = status == 'cancelled';
    final isReadOnly = isCompleted || isCancelled;

    if (orders.isEmpty) {
      return _buildEmptyState(isArabic);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      physics: const AlwaysScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final order = orders[index];
        final isUpcoming = status == 'upcoming';
        return _OrderCard(
          order: order,
          isArabic: isArabic,
          isDarkMode: isDarkMode,
          isReadOnly: isReadOnly,
          isUpcoming: isUpcoming,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DeliveryOrderDetailScreen(
                  orderId: order['rawId'] ?? order['id'],
                ),
              ),
            ).then((_) => _fetchOrders());
          },
        );
      },
    );
  }

  Widget _buildEmptyState(bool isArabic) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: dim.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(
              t('┘╪د ╪ز┘ê╪ش╪» ╪╖┘╪ذ╪د╪ز', 'No orders'),
              style: GoogleFonts.cairo(
                color: text,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('╪│╪ز╪╕┘ç╪▒ ╪د┘╪╖┘╪ذ╪د╪ز ┘ç┘╪د', 'Orders will appear here'),
              style: GoogleFonts.cairo(color: dim, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
          const SizedBox(height: 16),
          Text(
            t('┘╪┤┘ ┘┘è ╪ز╪ص┘à┘è┘ ╪د┘╪╖┘╪ذ╪د╪ز', 'Failed to load orders'),
            style: GoogleFonts.cairo(
              color: text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchOrders,
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: Text(
              t('╪ح╪╣╪د╪»╪ر ╪د┘┘à╪ص╪د┘ê┘╪ر', 'Retry'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

// ظ¤ظ¤ظ¤ Order Card ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤

class _OrderCard extends StatelessWidget {
  final Map<String, dynamic> order;
  final bool isArabic;
  final bool isDarkMode;
  final bool isReadOnly;
  final bool isUpcoming;
  final VoidCallback onTap;

  const _OrderCard({
    required this.order,
    required this.isArabic,
    required this.isDarkMode,
    required this.isReadOnly,
    this.isUpcoming = false,
    required this.onTap,
  });

  Color get text => isDarkMode ? Colors.white : Colors.black87;
  Color get dim => isDarkMode ? Colors.white70 : Colors.black54;
  Color get accent => const Color(0xFFD4A017);
  Color get border => isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.1);
  Color get surface => isDarkMode ? const Color(0xFF1C2431) : Colors.white;

  String t(String ar, String en) => isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final isCompleted = order['status'] == 'completed';
    final isCancelled = order['status'] == 'cancelled';
    final hasRating = order['rating'] != null;
    final deliveredAt = order['deliveredAt'] as String?;

    final pickup = isArabic
        ? (order['pickup'].isNotEmpty ? order['pickup'] : order['pickupEn'])
        : (order['pickupEn'].isNotEmpty ? order['pickupEn'] : order['pickup']);
    final dropoff = isArabic
        ? (order['dropoff'].isNotEmpty ? order['dropoff'] : order['dropoffEn'])
        : (order['dropoffEn'].isNotEmpty
            ? order['dropoffEn']
            : order['dropoff']);
    final customer = isArabic
        ? (order['customer'].isNotEmpty
            ? order['customer']
            : order['customerEn'])
        : (order['customerEn'].isNotEmpty
            ? order['customerEn']
            : order['customer']);

    final statusColor = isCompleted
        ? Colors.green
        : isCancelled
            ? Colors.red
            : accent;

    final dueDisplay = isUpcoming ? _formatDue(order['due'], isArabic) : null;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ظ¤ظ¤ Header ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  order['id'],
                  style: GoogleFonts.cairo(
                    color: accent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                    if (isCompleted && hasRating) ...[
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        order['rating'].toString(),
                        style: GoogleFonts.cairo(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                    if (isCompleted && !hasRating)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.grey.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t('┘é┘è╪» ╪د┘╪ز┘é┘è┘è┘à', 'Pending review'),
                          style: GoogleFonts.cairo(
                            color: dim,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    if (isCancelled)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          t('┘à┘╪║┘è', 'Cancelled'),
                          style: GoogleFonts.cairo(
                            color: Colors.red,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (isCompleted && deliveredAt != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle,
                                color: Colors.green, size: 14),
                            const SizedBox(width: 4),
                            Text(
                              t('╪ز┘à ╪د┘╪ز┘ê╪╡┘è┘', 'Delivered'),
                              style: GoogleFonts.cairo(
                                color: Colors.green,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ظ¤ظ¤ Status + Timestamp ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: statusColor,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  isCompleted
                      ? t('┘à┘â╪ز┘à┘', 'Completed')
                      : isCancelled
                          ? t('┘à┘╪║┘è', 'Cancelled')
                          : t('┘é┘è╪» ╪د┘╪ز┘┘┘è╪░', 'In Progress'),
                  style: GoogleFonts.cairo(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  order['posted'],
                  style: GoogleFonts.cairo(
                    color: dim,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // ظ¤ظ¤ Due time (prominent for upcoming) ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            if (isUpcoming && dueDisplay != null) ...[
              Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accent.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.alarm, color: Color(0xFFD4A017), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dueDisplay,
                        style: GoogleFonts.cairo(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                        softWrap: true,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],

            // ظ¤ظ¤ Pickup ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.circle, color: Colors.green, size: 8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    pickup,
                    style: GoogleFonts.cairo(
                      color: text,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

            // ظ¤ظ¤ Dropoff ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
              child: Container(
                width: 2,
                height: 12,
                color: dim.withValues(alpha: 0.3),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.circle, color: Colors.red, size: 8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    dropoff,
                    style: GoogleFonts.cairo(
                      color: text,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ظ¤ظ¤ Footer ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(Icons.person_outline, color: dim, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      customer,
                      style: GoogleFonts.cairo(
                        color: dim,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Icon(Icons.directions_car_outlined, color: dim, size: 14),
                    const SizedBox(width: 4),
                    Text(
                      '${order['distance']} ${t('┘â┘à', 'km')}',
                      style: GoogleFonts.cairo(
                        color: dim,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'ظéز${(order['earnings'] as double).toStringAsFixed(0)}',
                        style: GoogleFonts.cairo(
                          color: accent,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            // ظ¤ظ¤ Cancelled reason ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
            if (isCancelled &&
                (order['reason'] != null || order['reasonEn'] != null)) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.15),
                  ),
                ),
                child: Text(
                  isArabic
                      ? (order['reason'] ?? order['reasonEn'] ?? '')
                      : (order['reasonEn'] ?? order['reason'] ?? ''),
                  style: GoogleFonts.cairo(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDue(String due, bool isArabic) {
    try {
      final parts = due.split(' ');
      if (parts.length == 2) {
        final date = parts[0];
        final time = parts[1];
        final dateObj = DateTime.parse(date);
        final weekdays = isArabic
            ? [
                '╪د┘╪ث╪ص╪»',
                '╪د┘╪ح╪س┘┘è┘',
                '╪د┘╪س┘╪د╪س╪د╪ة',
                '╪د┘╪ث╪▒╪ذ╪╣╪د╪ة',
                '╪د┘╪«┘à┘è╪│',
                '╪د┘╪ش┘à╪╣╪ر',
                '╪د┘╪│╪ذ╪ز'
              ]
            : ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'];
        final weekday = weekdays[dateObj.weekday % 7];
        if (isArabic) {
          return '┘à┘ê╪╣╪» ╪د┘╪ز╪│┘┘è┘à: $weekday╪î $date $time';
        } else {
          return 'Due: $weekday, $date at $time';
        }
      }
      return isArabic ? '╪د┘┘à┘ê╪╣╪»: $due' : 'Due: $due';
    } catch (_) {
      return isArabic ? '╪د┘┘à┘ê╪╣╪»: $due' : 'Due: $due';
    }
  }
}
