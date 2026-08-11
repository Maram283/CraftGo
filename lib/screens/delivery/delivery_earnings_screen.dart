import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import '../../services/delivery_service.dart';

class DeliveryEarningsScreen extends StatefulWidget {
  const DeliveryEarningsScreen({super.key});

  @override
  State<DeliveryEarningsScreen> createState() => _DeliveryEarningsScreenState();
}

class _DeliveryEarningsScreenState extends State<DeliveryEarningsScreen> {
  String _selectedPeriod = 'Today';
  bool _isLoading = true;
  String? _errorMessage;

  // Real data state variables
  double _balance = 0.0;
  List<Map<String, dynamic>> _weeklyEarnings = [];
  List<Map<String, dynamic>> _breakdown = [];
  List<Map<String, dynamic>> _payoutHistory = [];
  Map<String, dynamic>? _bankAccount;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchEarningsData();
    });
  }

  Future<void> _fetchEarningsData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final appState = context.read<AppState>();
    final driverId = appState.userId ?? '';

    if (driverId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Driver ID not found.';
      });
      return;
    }

    final data = await DeliveryService.getEarnings(driverId);

    if (!mounted) return;

    if (data != null) {
      setState(() {
        _balance = (data['balance'] as num?)?.toDouble() ?? 0.0;

        _weeklyEarnings = List<Map<String, dynamic>>.from(
          data['weeklyEarnings'] ?? [],
        );

        _breakdown = List<Map<String, dynamic>>.from(
          (data['breakdown'] as List? ?? []).map((e) => {
                'label': e['label'] ?? '',
                'labelEn': e['labelEn'] ?? '',
                'amount': (e['amount'] as num?)?.toDouble() ?? 0.0,
                'color': _parseColor(e['color']),
              }),
        );

        _payoutHistory = List<Map<String, dynamic>>.from(
          data['payoutHistory'] ?? [],
        );

        _bankAccount = data['bankAccount'] as Map<String, dynamic>?;

        _isLoading = false;
      });
    } else {
      setState(() {
        _isLoading = false;
        _errorMessage = context.read<AppState>().isArabic
            ? '┘╪┤┘ ┘┘è ╪ز╪ص┘à┘è┘ ╪ذ┘è╪د┘╪د╪ز ╪د┘╪ث╪▒╪ذ╪د╪ص'
            : 'Failed to load earnings data.';
      });
    }
  }

  Color _parseColor(dynamic colorValue) {
    if (colorValue is int) return Color(colorValue);
    if (colorValue is String) {
      final hex = colorValue.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
    }
    return const Color(0xFFD4A017);
  }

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
  Color get accentDark => const Color(0xFFB8860B);

  String t(String ar, String en) =>
      context.watch<AppState>().isArabic ? ar : en;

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
            t('╪د┘╪ث╪▒╪ذ╪د╪ص', 'Earnings'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          actions: [
            IconButton(
              icon: Icon(Icons.refresh_rounded, color: text),
              onPressed: _fetchEarningsData,
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? _buildErrorWidget()
                : RefreshIndicator(
                    onRefresh: _fetchEarningsData,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildWalletCard(isArabic, isDarkMode),
                          const SizedBox(height: 24),
                          _buildPeriodToggle(isArabic),
                          const SizedBox(height: 16),
                          _buildEarningsChart(isArabic, isDarkMode),
                          const SizedBox(height: 24),
                          _buildEarningsBreakdown(isArabic, isDarkMode),
                          const SizedBox(height: 24),
                          _buildPayoutHistory(isArabic, isDarkMode),
                          const SizedBox(height: 24),
                          _buildBankAccount(isArabic, isDarkMode),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline_rounded, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(_errorMessage!, style: GoogleFonts.cairo(color: text)),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _fetchEarningsData,
            style: ElevatedButton.styleFrom(backgroundColor: accent),
            child: Text(t('╪ح╪╣╪د╪»╪ر ╪د┘┘à╪ص╪د┘ê┘╪ر', 'Retry'),
                style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(bool isArabic, bool isDarkMode) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accent.withValues(alpha: 0.2),
            accent.withValues(alpha: 0.05)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('╪د┘┘à╪ص┘╪╕╪ر', 'Wallet'),
                style: GoogleFonts.cairo(color: dim, fontSize: 14),
              ),
              Icon(Icons.account_balance_wallet_rounded,
                  color: accent, size: 24),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'ظéز ${_balance.toStringAsFixed(2)}',
            style: GoogleFonts.cairo(
              color: accent,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            t('╪د┘╪▒╪╡┘è╪» ╪د┘┘à╪ز╪د╪ص ┘┘╪│╪ص╪ذ', 'Available Balance'),
            style: GoogleFonts.cairo(color: dim, fontSize: 13),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () => _showPayoutDialog(context, isArabic, isDarkMode),
            icon: const Icon(Icons.arrow_circle_down_rounded, size: 18),
            label: Text(
              t('╪│╪ص╪ذ ╪د┘╪▒╪╡┘è╪»', 'Request Payout'),
              style:
                  GoogleFonts.cairo(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodToggle(bool isArabic) {
    final periods = ['Today', 'Week', 'Month'];
    final labels = isArabic
        ? ['╪د┘┘è┘ê┘à', '┘ç╪░╪د ╪د┘╪ث╪│╪ذ┘ê╪╣', '┘ç╪░╪د ╪د┘╪┤┘ç╪▒']
        : ['Today', 'This Week', 'This Month'];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border),
      ),
      child: Row(
        children: List.generate(periods.length, (index) {
          final isSelected = _selectedPeriod == periods[index];
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedPeriod = periods[index]),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cairo(
                    color: isSelected ? Colors.black : dim,
                    fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEarningsChart(bool isArabic, bool isDarkMode) {
    final double maxAmount = _weeklyEarnings.fold(
        0.0,
        (max, e) => (e['amount'] as num).toDouble() > max
            ? (e['amount'] as num).toDouble()
            : max);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('╪د┘╪ث╪▒╪ذ╪د╪ص ╪د┘┘è┘ê┘à┘è╪ر', 'Daily Earnings'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          _weeklyEarnings.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                        t('┘╪د ╪ز┘ê╪ش╪» ╪ذ┘è╪د┘╪د╪ز ┘à╪ز╪د╪ص╪ر', 'No chart data available'),
                        style: GoogleFonts.cairo(color: dim)),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: _weeklyEarnings.map((item) {
                    final day = item['day']?.toString() ?? '';
                    final double amount =
                        (item['amount'] as num?)?.toDouble() ?? 0.0;
                    final double height =
                        maxAmount > 0 ? (amount / maxAmount) * 80 : 0;

                    return Column(
                      children: [
                        Text(
                          'ظéز${amount.toStringAsFixed(0)}',
                          style: GoogleFonts.cairo(color: dim, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          width: 24,
                          height: height + 10,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Container(
                              height: height,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [accent, accentDark],
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          day,
                          style: GoogleFonts.cairo(color: dim, fontSize: 11),
                        ),
                      ],
                    );
                  }).toList(),
                ),
        ],
      ),
    );
  }

  Widget _buildEarningsBreakdown(bool isArabic, bool isDarkMode) {
    double netTotal = 0;
    for (var item in _breakdown) {
      netTotal += (item['amount'] as num?)?.toDouble() ?? 0.0;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('╪ز┘╪د╪╡┘è┘ ╪د┘╪ث╪▒╪ذ╪د╪ص', 'Earnings Breakdown'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          ..._breakdown.map((item) {
            final label = isArabic
                ? (item['label'] ?? '')
                : (item['labelEn'] ?? item['label'] ?? '');
            final double amount = (item['amount'] as num?)?.toDouble() ?? 0.0;
            final color = item['color'] as Color? ?? accent;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: color,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: GoogleFonts.cairo(color: text, fontSize: 14),
                      ),
                    ],
                  ),
                  Text(
                    amount >= 0
                        ? '+ظéز${amount.toStringAsFixed(2)}'
                        : '-ظéز${amount.abs().toStringAsFixed(2)}',
                    style: GoogleFonts.cairo(
                      color: amount >= 0 ? Colors.green : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }),
          const Divider(color: Colors.grey),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('╪╡╪د┘┘è ╪د┘╪ث╪▒╪ذ╪د╪ص', 'Net Earnings'),
                style: GoogleFonts.cairo(
                  color: text,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                'ظéز${netTotal.toStringAsFixed(2)}',
                style: GoogleFonts.cairo(
                  color: accent,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPayoutHistory(bool isArabic, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('╪│╪ش┘ ╪د┘╪│╪ص┘ê╪ذ╪د╪ز', 'Payout History'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          if (_payoutHistory.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                t('┘╪د ┘è┘ê╪ش╪» ╪│╪ش┘ ╪│╪ص┘ê╪ذ╪د╪ز ╪│╪د╪ذ┘é', 'No payout history found'),
                style: GoogleFonts.cairo(color: dim, fontSize: 12),
              ),
            )
          else
            ..._payoutHistory.map((item) {
              final statusRaw = item['status']?.toString() ?? 'Pending';
              final status = isArabic
                  ? statusRaw == 'Completed'
                      ? '┘à┘â╪ز┘à┘'
                      : '┘é┘è╪» ╪د┘┘à╪╣╪د┘╪ش╪ر'
                  : statusRaw;
              final statusColor =
                  statusRaw == 'Completed' ? Colors.green : Colors.amber;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item['date']?.toString() ?? '',
                          style: GoogleFonts.cairo(color: dim, fontSize: 12),
                        ),
                        const SizedBox(height: 2),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            status,
                            style: GoogleFonts.cairo(
                              color: statusColor,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'ظéز${item['amount']}',
                      style: GoogleFonts.cairo(
                        color: text,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildBankAccount(bool isArabic, bool isDarkMode) {
    final bankName = _bankAccount?['bankName'] ??
        t('╪د┘╪ذ┘┘â ╪د┘╪╣╪▒╪ذ┘è - ╪ص╪│╪د╪ذ ╪ز┘ê┘┘è╪▒', 'Arab Bank - Savings Account');
    final accountNumber =
        _bankAccount?['accountNumber'] ?? '**** **** **** 1234';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.account_balance_rounded,
                color: Colors.blueAccent, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bankName,
                  style: GoogleFonts.cairo(
                    color: text,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Text(
                  accountNumber,
                  style: GoogleFonts.cairo(color: dim, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              icon: Icon(Icons.edit_rounded, color: accent, size: 18),
              onPressed: () =>
                  _showEditBankDialog(context, isArabic, isDarkMode),
            ),
          ),
        ],
      ),
    );
  }

  // ظ¤ظ¤ظ¤ Dialogs ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤

  void _showPayoutDialog(BuildContext context, bool isArabic, bool isDarkMode) {
    final amountCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t('╪│╪ص╪ذ ╪د┘╪▒╪╡┘è╪»', 'Request Payout'),
          style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t('╪ث╪»╪«┘ ╪د┘┘à╪ذ┘╪║ ╪د┘╪░┘è ╪ز╪▒┘è╪» ╪│╪ص╪ذ┘ç',
                  'Enter the amount you want to withdraw'),
              style: GoogleFonts.cairo(color: dim, fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              style: TextStyle(color: text),
              decoration: InputDecoration(
                hintText: '0.00',
                hintStyle: TextStyle(color: dim),
                prefixIcon: Icon(Icons.attach_money, color: accent),
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: accent, width: 2),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              t('╪د┘╪▒╪╡┘è╪» ╪د┘┘à╪ز╪د╪ص: ظéز${_balance.toStringAsFixed(2)}',
                  'Available: ظéز${_balance.toStringAsFixed(2)}'),
              style: GoogleFonts.cairo(color: dim, fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('╪ح┘╪║╪د╪ة', 'Cancel'), style: TextStyle(color: dim)),
          ),
          ElevatedButton(
            onPressed: () async {
              final amountStr = amountCtrl.text.trim();
              final amount = double.tryParse(amountStr);
              if (amount == null || amount <= 0 || amount > _balance) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      t('╪د┘╪▒╪ش╪د╪ة ╪ح╪»╪«╪د┘ ┘à╪ذ┘╪║ ╪╡╪ص┘è╪ص',
                          'Please enter a valid amount'),
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              Navigator.pop(ctx);

              // Refreshes data after submission
              _fetchEarningsData();

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    t('╪ز┘à ╪ح╪▒╪│╪د┘ ╪╖┘╪ذ ╪د┘╪│╪ص╪ذ ╪ذ┘╪ش╪د╪ص',
                        'Payout request sent successfully'),
                  ),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: Text(
              t('╪ز╪ث┘â┘è╪»', 'Confirm'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditBankDialog(
      BuildContext context, bool isArabic, bool isDarkMode) {
    final bankNameCtrl = TextEditingController(
      text: _bankAccount?['bankName'] ?? '',
    );
    final accountCtrl = TextEditingController(
      text: _bankAccount?['accountNumber'] ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          t('╪ز╪╣╪»┘è┘ ╪د┘╪ص╪│╪د╪ذ ╪د┘╪ذ┘┘â┘è', 'Edit Bank Account'),
          style: GoogleFonts.cairo(color: text, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: bankNameCtrl,
              style: TextStyle(color: text),
              decoration: InputDecoration(
                labelText: t('╪د╪│┘à ╪د┘╪ذ┘┘â', 'Bank Name'),
                labelStyle: TextStyle(color: dim),
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: accountCtrl,
              style: TextStyle(color: text),
              decoration: InputDecoration(
                labelText: t('╪▒┘é┘à ╪د┘╪ص╪│╪د╪ذ', 'Account Number'),
                labelStyle: TextStyle(color: dim),
                filled: true,
                fillColor: isDarkMode
                    ? Colors.white.withValues(alpha: 0.04)
                    : Colors.black.withValues(alpha: 0.02),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('╪ح┘╪║╪د╪ة', 'Cancel'), style: TextStyle(color: dim)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _bankAccount = {
                  'bankName': bankNameCtrl.text,
                  'accountNumber': accountCtrl.text,
                };
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text(t('╪ز┘à ╪ز╪ص╪»┘è╪س ╪د┘╪ص╪│╪د╪ذ ╪د┘╪ذ┘┘â┘è', 'Bank account updated')),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              foregroundColor: Colors.black,
            ),
            child: Text(
              t('╪ص┘╪╕', 'Save'),
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
