import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'review_submission_screen.dart';
import '../../services/api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
// OrderDetailScreen — تفاصيل الطلب (يدعم جميع الأنواع)
//
// Supported order types:
//   • Ready-Made: Standard product purchase
//   • Custom Order: Made-to-order with template fields + artisan response
//   • Hire/On-Site: Job with location, schedule, materials, tools
// ─────────────────────────────────────────────────────────────────────────────

class OrderDetailScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final Map<String, dynamic> order;

  const OrderDetailScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  // ── Theme Colors ──────────────────────────────────────────────────────────
  Color get bg => widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface => widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white60 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);
  Color get accent => const Color(0xFFD4A017);
  Color get gold => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  // ── Order Type Detection ──────────────────────────────────────────────────
  String get _orderType {
    final type = widget.order['type'] ?? '';
    if (type == 'custom') return 'custom';
    if (type == 'hire') return 'hire';
    return 'ready_made';
  }

  bool get isCustomOrder => _orderType == 'custom';
  bool get isHireOrder => _orderType == 'hire';
  bool get isReadyMade => _orderType == 'ready_made';

  // ── Status Helpers ────────────────────────────────────────────────────────
  String get _status => widget.order['status'] ?? 'pending';

  int get _currentStep {
    final status = _status;
    if (status == 'completed' || status == 'delivered') return 4;
    if (status == 'ready' || status == 'ready_for_delivery') return 3;
    if (status == 'in_progress' || status == 'accepted') return 2;
    if (status == 'pending_customer') return 1;
    return 0;
  }

  Color get _statusColor {
    final status = _status;
    final map = {
      'pending_artisan': Colors.orange,
      'pending_customer': Colors.blue,
      'in_progress': gold,
      'accepted': Colors.teal,
      'completed': Colors.green,
      'delivered': Colors.green,
      'ready': Colors.purple,
      'cancelled': Colors.grey,
      'rejected': Colors.red,
    };
    return map[status] ?? Colors.grey;
  }

  String get _statusText {
    final status = _status;
    final map = {
      'pending_artisan': t('في انتظار الرد', 'Awaiting Response'),
      'pending_customer': t('بانتظار موافقتك', 'Awaiting Your Approval'),
      'in_progress': t('قيد التنفيذ', 'In Progress'),
      'accepted': t('مقبول', 'Accepted'),
      'completed': t('مكتمل', 'Completed'),
      'delivered': t('تم التسليم', 'Delivered'),
      'ready': t('جاهز للتسليم', 'Ready for Delivery'),
      'cancelled': t('ملغي', 'Cancelled'),
      'rejected': t('مرفوض', 'Rejected'),
    };
    return map[status] ?? status;
  }

  // ── Get Display Name ──────────────────────────────────────────────────────
  String get _displayName {
    if (isCustomOrder) {
      return widget.isArabic
          ? widget.order['nameAr'] ?? widget.order['templateTitleAr'] ?? 'طلب مخصص'
          : widget.order['nameEn'] ?? widget.order['templateTitleEn'] ?? 'Custom Order';
    } else if (isHireOrder) {
      return widget.isArabic
          ? widget.order['nameAr'] ?? 'عمل في الموقع'
          : widget.order['nameEn'] ?? 'On-Site Work';
    } else {
      return widget.isArabic
          ? widget.order['nameAr'] ?? 'منتج'
          : widget.order['nameEn'] ?? 'Product';
    }
  }

  // ── Get Artisan Name ──────────────────────────────────────────────────────
  // _artisanName removed as it was unused

  // ── Get Price ─────────────────────────────────────────────────────────────
  // _totalPrice removed as it was unused

  // ── Get Customer Fields (Custom Orders) ──────────────────────────────────
  Map<String, dynamic> get _filledFields {
    return widget.order['filledFields'] ?? {};
  }

  // ── Get Artisan Response ──────────────────────────────────────────────────
  Map<String, dynamic>? get _artisanResponse {
    return widget.order['artisanResponse'] as Map<String, dynamic>?;
  }

  // ── Get Hire Schedule ─────────────────────────────────────────────────────
  List<dynamic> get _schedule {
    return widget.order['schedule'] ?? [];
  }

  // ── Get Materials (Hire Orders) ──────────────────────────────────────────
  List<dynamic> get _materials {
    return widget.order['materials'] ?? [];
  }

  // ── Get Tools (Hire Orders) ──────────────────────────────────────────────
  List<String> get _tools {
    return (widget.order['toolsRequired'] as List?)?.cast<String>() ?? [];
  }

  // ── UI ──────────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(widget.isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios, color: text, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('تفاصيل الطلب', 'Order Details'),
            style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header Card ────────────────────────────────────────────────
              _buildHeaderCard(),
              const SizedBox(height: 24),

              // ── Timeline ──────────────────────────────────────────────────
              Text(
                t('حالة الطلب', 'Order Status'),
                style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildTimeline(),
              const SizedBox(height: 24),

              // ── Service Details ───────────────────────────────────────────
              Text(
                _orderType == 'hire'
                    ? t('تفاصيل العمل', 'Job Details')
                    : t('تفاصيل الخدمة', 'Service Details'),
                style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildDetailsSection(),
              const SizedBox(height: 24),

              // ── Pricing ───────────────────────────────────────────────────
              Text(
                t('ملخص الدفع', 'Payment Summary'),
                style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildPricing(),
              const SizedBox(height: 40),
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomActions(),
      ),
    );
  }

  // ── Header Card ──────────────────────────────────────────────────────────
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isCustomOrder ? Icons.edit_outlined : (isHireOrder ? Icons.handshake_outlined : Icons.shopping_bag_outlined),
              color: _statusColor,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.order['id'] ?? '#CR-2026-001',
                  style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  widget.order['date'] ?? _formatDate(DateTime.now()),
                  style: GoogleFonts.cairo(color: dim, fontSize: 13),
                ),
                // Order type badge
                Container(
                  margin: const EdgeInsets.only(top: 4),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: _orderType == 'custom'
                        ? Colors.purple.withValues(alpha: 0.12)
                        : (_orderType == 'hire'
                        ? Colors.teal.withValues(alpha: 0.12)
                        : gold.withValues(alpha: 0.12)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _orderType == 'custom'
                        ? t('طلب مخصص', 'Custom Order')
                        : (_orderType == 'hire'
                        ? t('عمل في الموقع', 'On-Site')
                        : t('منتج جاهز', 'Ready-Made')),
                    style: TextStyle(
                      color: _orderType == 'custom'
                          ? Colors.purple
                          : (_orderType == 'hire' ? Colors.teal : gold),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              _statusText,
              style: GoogleFonts.cairo(color: _statusColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  // ── Timeline ─────────────────────────────────────────────────────────────
  Widget _buildTimeline() {
    // Different timeline stages based on order type
    final List<Map<String, String>> steps;

    if (isHireOrder) {
      steps = [
        {'ar': 'تم استلام الطلب', 'en': 'Job Received', 'time': _formatTime(widget.order['createdAt'] as DateTime? ?? DateTime.now())},
        {'ar': 'تم قبول العرض', 'en': 'Proposal Accepted', 'time': '--:--'},
        {'ar': 'قيد التنفيذ في الموقع', 'en': 'On-Site Work', 'time': '--:--'},
        {'ar': 'تم الانتهاء من العمل', 'en': 'Work Completed', 'time': '--:--'},
      ];
    } else if (isCustomOrder) {
      steps = [
        {'ar': 'تم استلام الطلب', 'en': 'Request Received', 'time': _formatTime(widget.order['createdAt'] as DateTime? ?? DateTime.now())},
        {'ar': 'تم رد الحرفي', 'en': 'Artisan Responded', 'time': '--:--'},
        {'ar': 'قيد التنفيذ', 'en': 'In Progress', 'time': '--:--'},
        {'ar': 'جاهز للتسليم', 'en': 'Ready for Delivery', 'time': '--:--'},
        {'ar': 'تم التسليم', 'en': 'Delivered', 'time': '--:--'},
      ];
    } else {
      steps = [
        {'ar': 'تم استلام الطلب', 'en': 'Order Received', 'time': _formatTime(widget.order['createdAt'] as DateTime? ?? DateTime.now())},
        {'ar': 'تم قبول الطلب', 'en': 'Order Accepted', 'time': '--:--'},
        {'ar': 'قيد التنفيذ', 'en': 'In Progress', 'time': '--:--'},
        {'ar': 'جاهز للتسليم', 'en': 'Ready for Delivery', 'time': '--:--'},
        {'ar': 'تم التسليم', 'en': 'Delivered', 'time': '--:--'},
      ];
    }

    final maxStep = _currentStep > steps.length - 1 ? steps.length - 1 : _currentStep;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        children: List.generate(steps.length, (index) {
          final isDone = index <= maxStep;
          final isCurrent = index == maxStep;
          final isLast = index == steps.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and Line
              Column(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isDone ? accent : Colors.transparent,
                      border: Border.all(color: isDone ? accent : border, width: 2),
                    ),
                    child: isDone
                        ? const Icon(Icons.check, color: Colors.black, size: 14)
                        : null,
                  ),
                  if (!isLast)
                    Container(
                      width: 2,
                      height: 40,
                      color: isDone && !isCurrent ? accent : border,
                    ),
                ],
              ),
              const SizedBox(width: 16),
              // Text
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t(steps[index]['ar']!, steps[index]['en']!),
                        style: GoogleFonts.cairo(
                          color: isDone ? text : dim,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        steps[index]['time']!,
                        style: GoogleFonts.cairo(color: dim, fontSize: 12),
                      ),
                      if (!isLast) const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  // ── Details Section ──────────────────────────────────────────────────────
  Widget _buildDetailsSection() {
    if (isCustomOrder) {
      return _buildCustomOrderDetails();
    } else if (isHireOrder) {
      return _buildHireOrderDetails();
    } else {
      return _buildReadyMadeDetails();
    }
  }

  // ── Custom Order Details ──────────────────────────────────────────────────
  Widget _buildCustomOrderDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Customer's filled fields
          Text(
            t('متطلبات العميل', 'Customer Requirements'),
            style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ..._filledFields.entries.map((entry) {
            final key = entry.key;
            final value = entry.value.toString();
            if (value.isEmpty) return const SizedBox.shrink();
            // Try to get a nicer label
            final label = key.replaceAll('_', ' ');
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 4,
                    margin: const EdgeInsets.only(top: 6, right: 8),
                    decoration: BoxDecoration(color: gold, shape: BoxShape.circle),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          widget.isArabic ? label : _toEnglish(label),
                          style: TextStyle(color: dim, fontSize: 13),
                        ),
                        Text(
                          value,
                          style: TextStyle(color: text, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 16),
          Divider(color: border),
          const SizedBox(height: 16),

          // Artisan Response
          if (_artisanResponse != null) ...[
            Text(
              t('رد الحرفي', 'Artisan Response'),
              style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // Price breakdown
            if (_artisanResponse!['breakdown'] != null)
              ...(_artisanResponse!['breakdown'] as List).map((row) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isArabic ? row['labelAr'] ?? row['label'] : row['labelEn'] ?? row['label'],
                        style: TextStyle(color: dim, fontSize: 13),
                      ),
                      Text(
                        '${row['amount'].toStringAsFixed(0)} JOD',
                        style: TextStyle(color: text, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 8),
            // Tasks
            if (_artisanResponse!['tasks'] != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t('المهام', 'Tasks'),
                    style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  ...(_artisanResponse!['tasks'] as List).map((task) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF4CAF50)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task,
                              style: TextStyle(color: text, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            const SizedBox(height: 8),
            if (_artisanResponse!['deliveryDate'] != null)
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 14, color: dim),
                  const SizedBox(width: 8),
                  Text(
                    '${t('تاريخ التسليم:', 'Delivery:')} ${_artisanResponse!['deliveryDate']}',
                    style: TextStyle(color: dim, fontSize: 13),
                  ),
                ],
              ),
            if (_artisanResponse!['notesAr'] != null)
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  widget.isArabic
                      ? _artisanResponse!['notesAr'] ?? ''
                      : _artisanResponse!['notesEn'] ?? '',
                  style: TextStyle(color: dim, fontStyle: FontStyle.italic, fontSize: 13),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ── Hire Order Details ────────────────────────────────────────────────────
  Widget _buildHireOrderDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Job Description
          Text(
            t('وصف العمل', 'Job Description'),
            style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            widget.order['jobDescription'] ?? '',
            style: TextStyle(color: text, fontSize: 14, height: 1.5),
          ),
          const SizedBox(height: 16),

          // Location
          Row(
            children: [
              Icon(Icons.location_on, color: gold, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  widget.order['location'] ?? '',
                  style: TextStyle(color: text, fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Dates
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: dim, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      t('من:', 'From:'),
                      style: TextStyle(color: dim, fontSize: 13),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.order['startDate'] != null
                          ? _formatDate(DateTime.parse(widget.order['startDate']))
                          : '--',
                      style: TextStyle(color: text, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    Icon(Icons.calendar_today, color: dim, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      t('إلى:', 'To:'),
                      style: TextStyle(color: dim, fontSize: 13),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.order['endDate'] != null
                          ? _formatDate(DateTime.parse(widget.order['endDate']))
                          : '--',
                      style: TextStyle(color: text, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.access_time, color: dim, size: 14),
              const SizedBox(width: 6),
              Text(
                '${t('ساعات العمل اليومية:', 'Daily hours:')} ${widget.order['dailyHours'] ?? 8}',
                style: TextStyle(color: dim, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: border),
          const SizedBox(height: 16),

          // Materials
          if (_materials.isNotEmpty) ...[
            Text(
              t('المواد المطلوبة', 'Required Materials'),
              style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            ..._materials.map((m) {
              final name = m['name'] ?? '';
              final qty = m['quantity'] ?? 0;
              final unit = m['unit'] ?? '';
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 6, color: gold),  // fixed: removed const
                    const SizedBox(width: 8),
                    Text(
                      '$name ($qty ${unit.isNotEmpty ? unit : ''})',
                      style: TextStyle(color: text, fontSize: 13),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
          ],

          // Tools
          if (_tools.isNotEmpty) ...[
            Text(
              t('الأدوات المطلوبة', 'Required Tools'),
              style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _tools.map((tool) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: gold.withValues(alpha: 0.2)),
                ),
                child: Text(tool, style: TextStyle(color: text, fontSize: 12)),
              )).toList(),
            ),
            const SizedBox(height: 12),
          ],

          // Artisan Response (Schedule)
          if (_schedule.isNotEmpty) ...[
            Divider(color: border),
            const SizedBox(height: 12),
            Text(
              t('جدول العمل المقترح', 'Proposed Work Schedule'),
              style: TextStyle(color: dim, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            ..._schedule.map((day) {
              final dayNum = day['day'] ?? 0;
              final tasks = (day['tasks'] as List?)?.cast<String>() ?? [];
              final hours = day['hours'] ?? 0;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${t('اليوم', 'Day')} $dayNum',
                          style: TextStyle(color: text, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          '$hours ${t('ساعة', 'hours')}',
                          style: TextStyle(color: dim, fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ...tasks.map((task) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 1),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle_outline, size: 12, color: Color(0xFF4CAF50)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(task, style: TextStyle(color: dim, fontSize: 12)),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  // ── Ready-Made Details ────────────────────────────────────────────────────
  Widget _buildReadyMadeDetails() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Info
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  widget.order['icon'] as IconData? ?? Icons.inventory_2_outlined,
                  color: accent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName,
                      style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    Text(
                      widget.order['category'] ?? '',
                      style: GoogleFonts.cairo(color: dim, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: border),
          const SizedBox(height: 16),

          // Quantity
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(t('الكمية', 'Quantity'), style: TextStyle(color: dim, fontSize: 14)),
              Text(
                '${widget.order['quantity'] ?? 1}',
                style: TextStyle(color: text, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(t('السعر للوحدة', 'Unit Price'), style: TextStyle(color: dim, fontSize: 14)),
              Text(
                '${(widget.order['unitPrice'] ?? widget.order['price'] ?? 0).toStringAsFixed(0)} JOD',
                style: TextStyle(color: text, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(color: border),
          const SizedBox(height: 16),

          // Shipping Info
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.local_shipping_outlined, color: dim, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('معلومات الشحن', 'Shipping Info'), style: TextStyle(color: dim, fontSize: 13)),
                    Text(
                      t('نابلس، فلسطين', 'Nablus, Palestine'),
                      style: TextStyle(color: text, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.schedule_outlined, color: dim, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t('وقت التوصيل المتوقع', 'Estimated Delivery'), style: TextStyle(color: dim, fontSize: 13)),
                    Text(
                      t('٣-٥ أيام عمل', '3-5 business days'),
                      style: TextStyle(color: text, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Pricing ───────────────────────────────────────────────────────────────
  Widget _buildPricing() {
    double subtotal = 0;
    double delivery = 0;
    double total = 0;

    if (isCustomOrder && _artisanResponse != null) {
      final breakdown = _artisanResponse!['breakdown'] as List? ?? [];
      for (final row in breakdown) {
        subtotal += (row['amount'] as num?)?.toDouble() ?? 0;
      }
      total = subtotal;
    } else if (isHireOrder && _artisanResponse != null) {
      final dailyRate = (_artisanResponse!['dailyRate'] as num?)?.toDouble() ?? 0;
      final materialCost = (_artisanResponse!['materialCost'] as num?)?.toDouble() ?? 0;
      final schedule = _artisanResponse!['schedule'] as List? ?? [];
      final days = schedule.length;
      subtotal = (dailyRate * days) + materialCost;
      total = subtotal;
    } else {
      subtotal = (widget.order['price'] ?? 0).toDouble() * (widget.order['quantity'] ?? 1);
      delivery = 15.0;
      total = subtotal + delivery;
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        children: [
          _buildPriceRow(t('المجموع الفرعي', 'Subtotal'), '${subtotal.toStringAsFixed(0)} JOD'),
          const SizedBox(height: 12),
          if (!isCustomOrder && !isHireOrder) ...[
            _buildPriceRow(t('التوصيل', 'Delivery'), '${delivery.toStringAsFixed(0)} JOD'),
            const SizedBox(height: 12),
          ],
          Divider(color: border),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('الإجمالي', 'Total'),
                style: GoogleFonts.cairo(color: text, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                '${total.toStringAsFixed(0)} JOD',
                style: GoogleFonts.cairo(color: const Color(0xFF4CAF50), fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          // Escrow badge
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: gold.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.shield_outlined, color: gold, size: 14),
                const SizedBox(width: 6),
                Text(
                  t('المبلغ محمي بنظام الضمان (Escrow)', 'Amount protected by Escrow'),
                  style: TextStyle(color: gold, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: GoogleFonts.cairo(color: dim, fontSize: 14)),
        Text(amount, style: GoogleFonts.cairo(color: text, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  // ── Bottom Actions ────────────────────────────────────────────────────────
  Widget _buildBottomActions() {
    final isCompleted = _status == 'completed' || _status == 'delivered';
    final isPendingArtisan = _status == 'pending_artisan';
    final isPendingCustomer = _status == 'pending_customer';
    final isInProgress = _status == 'in_progress' || _status == 'accepted';

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: surface,
        border: Border(top: BorderSide(color: border)),
      ),
      child: Row(
        children: [
          if (isPendingArtisan || isPendingCustomer) ...[
            // Cancel button
            Expanded(
              child: OutlinedButton(
                onPressed: () => _showCancelDialog(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('إلغاء الطلب', 'Cancel Order'),
                  style: GoogleFonts.cairo(color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (isPendingCustomer)
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => _showAcceptDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: gold,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: Text(
                    t('موافقة ودفع', 'Accept & Pay'),
                    style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ] else if (isInProgress) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: () {},
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('مراسلة الحرفي', 'Message Artisan'),
                  style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('تتبع التقدم', 'Track Progress'),
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ] else if (isCompleted) ...[
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewSubmissionScreen(
                        isArabic: widget.isArabic,
                        isDarkMode: widget.isDarkMode,
                        order: widget.order,
                      ),
                    ),
                  );
                },
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  side: BorderSide(color: border),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('تقييم', 'Rate'),
                  style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('إعادة الطلب', 'Reorder'),
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ] else ...[
            // Default fallback
            Expanded(
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  t('اتصل بالحرفي', 'Contact Artisan'),
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── Dialogs ────────────────────────────────────────────────────────────────
  void _showCancelDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t('إلغاء الطلب', 'Cancel Order'), style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        content: Text(
          t('هل أنت متأكد من رغبتك في إلغاء هذا الطلب؟', 'Are you sure you want to cancel this order?'),
          style: TextStyle(color: dim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('إلغاء', 'Cancel'), style: TextStyle(color: dim)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              
              if (isReadyMade) {
                try {
                  final orderId = widget.order['id'];
                  final response = await ApiService.patch('/orders/$orderId/status', body: {'status': 'cancelled'});
                  if (response.statusCode == 200) {
                    if (mounted) {
                      setState(() => widget.order['status'] = 'cancelled');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(t('تم إلغاء الطلب', 'Order cancelled')), backgroundColor: Colors.red),
                      );
                    }
                  } else {
                    throw Exception('Failed to cancel');
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(t('حدث خطأ', 'An error occurred')), backgroundColor: Colors.red),
                    );
                  }
                }
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(t('تم إلغاء الطلب', 'Order cancelled')), backgroundColor: Colors.red),
                );
              }
            },
            child: Text(t('نعم، إلغاء', 'Yes, Cancel'), style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showAcceptDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(t('تأكيد الطلب', 'Confirm Order'), style: TextStyle(color: text, fontWeight: FontWeight.bold)),
        content: Text(
          t('سيتم تحويل المبلغ إلى نظام الضمان (Escrow) لحماية الطرفين.', 'The amount will be transferred to Escrow to protect both parties.'),
          style: TextStyle(color: dim),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('إلغاء', 'Cancel'), style: TextStyle(color: dim)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: gold,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t('✅ تم تأكيد الطلب وإرسال المبلغ للضمان', '✅ Order confirmed and amount sent to Escrow')),
                  backgroundColor: Colors.green,
                ),
              );
            },
            child: Text(t('تأكيد', 'Confirm'), style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _toEnglish(String arText) {
    // Simple transliteration map for common Arabic field names
    final map = {
      'نوع القطعة': 'Piece Type',
      'نوع الخشب': 'Wood Type',
      'الأبعاد ط ع ار': 'Dimensions',
      'هل تريد نقشاً': 'Add engraving',
      'نص النقش اختياري': 'Engraving text',
      'صور مرجعية': 'Reference images',
      'ملاحظات إضافية': 'Additional notes',
      'المقاس': 'Size',
      'اللون الرئيسي': 'Primary color',
      'نمط التطريز': 'Embroidery pattern',
      'ملاحظات': 'Notes',
    };
    return map[arText] ?? arText.replaceAll('_', ' ');
  }
}
