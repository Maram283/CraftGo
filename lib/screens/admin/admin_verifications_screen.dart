import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';

class AdminVerificationsScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;

  const AdminVerificationsScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
  });

  @override
  State<AdminVerificationsScreen> createState() =>
      _AdminVerificationsScreenState();
}

class _AdminVerificationsScreenState extends State<AdminVerificationsScreen> {
  String t(String ar, String en) => widget.isArabic ? ar : en;

  Color get bgColor =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surfaceColor =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get accentColor =>
      widget.isDarkMode ? const Color(0xFFD4A017) : const Color(0xFF0D1B33);
  Color get textColor =>
      widget.isDarkMode ? Colors.white : Colors.black87;
  Color get subtitleColor =>
      widget.isDarkMode ? Colors.white70 : Colors.black54;

  List<Map<String, dynamic>> _pendingArtisans = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fetchPending();
  }

  Future<void> _fetchPending() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final response = await ApiService.get('/admin/pending-artisans');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _pendingArtisans = List<Map<String, dynamic>>.from(
            (data['data'] as List).map((e) => {
              ...Map<String, dynamic>.from(e),
              'expanded': false,
              'loading': false,
            }),
          );
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = t('فشل تحميل البيانات', 'Failed to load data');
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = t('خطأ في الاتصال بالخادم', 'Connection error');
        _isLoading = false;
      });
    }
  }

  Future<void> _review(int index, String action) async {
    final artisan = _pendingArtisans[index];
    final profileId = artisan['artisanProfileId'];

    setState(() => _pendingArtisans[index]['loading'] = true);

    try {
      final response = await ApiService.patch(
        '/admin/artisans/$profileId/review',
        body: {'action': action},
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() => _pendingArtisans.removeAt(index));
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == 'approve'
              ? t('تم قبول الحرفي بنجاح ✓', 'Artisan approved successfully ✓')
              : t('تم رفض الطلب', 'Request rejected')),
          backgroundColor:
              action == 'approve' ? accentColor : Colors.red.shade600,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ));
      } else {
        setState(() => _pendingArtisans[index]['loading'] = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(t('حدث خطأ، حاول مجدداً', 'Error occurred, try again')),
          backgroundColor: Colors.red,
        ));
      }
    } catch (e) {
      if (mounted) {
        setState(() => _pendingArtisans[index]['loading'] = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
          widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        color: bgColor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 40, 24, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    t('طلبات التوثيق', 'Verification Requests'),
                    style: GoogleFonts.arefRuqaa(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  // Refresh button
                  IconButton(
                    onPressed: _fetchPending,
                    icon: Icon(Icons.refresh_rounded, color: accentColor),
                    tooltip: t('تحديث', 'Refresh'),
                  ),
                ],
              ),
            ),

            // Count badge
            if (!_isLoading && _error == null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: _pendingArtisans.isEmpty
                        ? Colors.green.withValues(alpha: 0.15)
                        : accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _pendingArtisans.isEmpty
                        ? t('لا توجد طلبات معلقة ✓',
                            'No pending requests ✓')
                        : t('${_pendingArtisans.length} طلب معلق',
                            '${_pendingArtisans.length} pending'),
                    style: TextStyle(
                      color: _pendingArtisans.isEmpty
                          ? Colors.green
                          : accentColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 8),

            Expanded(
              child: _isLoading
                  ? Center(
                      child: CircularProgressIndicator(color: accentColor))
                  : _error != null
                      ? _buildError()
                      : _pendingArtisans.isEmpty
                          ? _buildEmpty()
                          : RefreshIndicator(
                              onRefresh: _fetchPending,
                              color: accentColor,
                              child: ListView.builder(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 24.0, vertical: 8.0),
                                itemCount: _pendingArtisans.length,
                                itemBuilder: (context, index) =>
                                    _buildCard(index),
                              ),
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off_rounded, color: subtitleColor, size: 60),
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: subtitleColor, fontSize: 16)),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _fetchPending,
            icon: const Icon(Icons.refresh),
            label: Text(t('إعادة المحاولة', 'Retry')),
            style: ElevatedButton.styleFrom(backgroundColor: accentColor),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.check_circle_outline,
                size: 70, color: Colors.green),
          ),
          const SizedBox(height: 20),
          Text(
            t('لا توجد طلبات معلقة', 'No Pending Requests'),
            style: TextStyle(
              color: textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t('جميع طلبات الحرفيين تمت مراجعتها',
                'All artisan requests have been reviewed'),
            style: TextStyle(color: subtitleColor, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCard(int index) {
    final artisan = _pendingArtisans[index];
    final bool isExpanded = artisan['expanded'] == true;
    final bool isLoading = artisan['loading'] == true;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16.0),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              setState(() {
                _pendingArtisans[index]['expanded'] = !isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Header row ─────────────────────────────────────────
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.person_outline,
                            color: accentColor, size: 28),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              artisan['name'] ?? '—',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${artisan['category'] ?? '—'} • ${artisan['city'] ?? '—'}',
                              style: TextStyle(
                                  fontSize: 13, color: subtitleColor),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: subtitleColor,
                      ),
                    ],
                  ),

                  // ── Expanded details ────────────────────────────────────
                  if (isExpanded) ...[
                    const SizedBox(height: 20),
                    Divider(color: textColor.withValues(alpha: 0.08)),
                    const SizedBox(height: 12),

                    // Info chips
                    Wrap(
                      spacing: 10,
                      runSpacing: 8,
                      children: [
                        _chip(Icons.email_outlined,
                            artisan['email'] ?? '—'),
                        _chip(Icons.phone_outlined,
                            artisan['phone'] ?? '—'),
                        _chip(Icons.workspace_premium_outlined,
                            '${artisan['experienceYears'] ?? 0} ${t('سنة', 'yrs')}'),
                      ],
                    ),

                    if ((artisan['bio'] ?? '').isNotEmpty) ...[
                      const SizedBox(height: 14),
                      Text(
                        t('نبذة:', 'Bio:'),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        artisan['bio'],
                        style: TextStyle(
                            color: subtitleColor, fontSize: 13, height: 1.5),
                      ),
                    ],

                    // Documents
                    const SizedBox(height: 16),
                    Text(
                      t('المستندات المرفقة', 'Attached Documents'),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _buildDocPlaceholder(
                          Icons.badge_outlined,
                          t('الهوية الأمامية', 'ID Front'),
                          artisan['idFrontUrl'],
                        ),
                        const SizedBox(width: 12),
                        _buildDocPlaceholder(
                          Icons.badge_outlined,
                          t('الهوية الخلفية', 'ID Back'),
                          artisan['idBackUrl'],
                        ),
                      ],
                    ),

                    // AI Trust Score
                    if (artisan['aiTrustScore'] != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.purpleAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color:
                                  Colors.purpleAccent.withValues(alpha: 0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.auto_awesome,
                                color: Colors.purpleAccent, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              '${t('ثقة AI:', 'AI Trust:')} ${artisan['aiTrustScore']}%',
                              style: GoogleFonts.cairo(
                                color: Colors.purpleAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 20),

                    // ── Action buttons ────────────────────────────────────
                    isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                                color: accentColor))
                        : Row(
                            children: [
                              // Reject
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: () => _review(index, 'reject'),
                                  icon: const Icon(Icons.close, size: 18),
                                  label: Text(t('رفض', 'Reject')),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red.shade600,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(12)),
                                    elevation: 0,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              // Approve
                              Expanded(
                                flex: 2,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    gradient: LinearGradient(
                                      colors: [
                                        accentColor,
                                        widget.isDarkMode
                                            ? const Color(0xFFE8B632)
                                            : const Color(0xFF1E3A6D),
                                      ],
                                    ),
                                  ),
                                  child: ElevatedButton.icon(
                                    onPressed: () =>
                                        _review(index, 'approve'),
                                    icon: const Icon(Icons.check, size: 18),
                                    label: Text(t('قبول', 'Approve')),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.transparent,
                                      foregroundColor: widget.isDarkMode
                                          ? Colors.black87
                                          : Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      shadowColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accentColor),
          const SizedBox(width: 6),
          Text(label,
              style: TextStyle(
                  color: textColor, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildDocPlaceholder(IconData icon, String label, String? url) {
    return Expanded(
      child: Container(
        height: 90,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: textColor.withValues(alpha: 0.08)),
        ),
        child: url != null && url.isNotEmpty
            ? ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(url, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        _docPlaceholderContent(icon, label)),
              )
            : _docPlaceholderContent(icon, label),
      ),
    );
  }

  Widget _docPlaceholderContent(IconData icon, String label) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 32, color: subtitleColor),
        const SizedBox(height: 6),
        Text(label,
            style: TextStyle(fontSize: 11, color: subtitleColor),
            textAlign: TextAlign.center),
      ],
    );
  }
}
