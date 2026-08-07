import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import '../../services/exhibitions_service.dart';

class ExhibitionRegistrationScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final Map<String, dynamic> exhibition;
  final String?
      craftCategory; // Optional ظô will fetch from profile if not provided

  const ExhibitionRegistrationScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.exhibition,
    this.craftCategory,
  });

  @override
  State<ExhibitionRegistrationScreen> createState() =>
      _ExhibitionRegistrationScreenState();
}

class _ExhibitionRegistrationScreenState
    extends State<ExhibitionRegistrationScreen> {
  int _currentStep = 0;
  int _selectedBoothIndex = 0;
  bool _agreeTerms = false;
  bool _isSubmitting = false;
  String _craftCategory = 'Handicrafts';
  bool _loadingCraft = true;

  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  List<Map<String, dynamic>> get _booths {
    final layout = widget.exhibition['boothLayout'];
    if (layout != null && layout is List && layout.isNotEmpty) {
      return layout.map<Map<String, dynamic>>((b) {
        return {
          'id': b['id']?.toString() ?? 'A1',
          'price': (b['price'] is num) ? (b['price'] as num).toDouble() : 25.0,
          'available': b['available'] ?? true,
        };
      }).toList();
    }
    // Fallback if no boothLayout provided
    return [
      {'id': 'A1', 'price': 25.0, 'available': true},
      {'id': 'A2', 'price': 25.0, 'available': true},
    ];
  }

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

  @override
  void initState() {
    super.initState();
    if (_booths.isNotEmpty) {
      final firstAvailable = _booths.indexWhere((b) => b['available'] == true);
      if (firstAvailable != -1) {
        _selectedBoothIndex = firstAvailable;
      } else {
        _selectedBoothIndex = 0;
      }
    }
    _loadCraftCategory();
  }

  Future<void> _loadCraftCategory() async {
    if (widget.craftCategory != null) {
      setState(() {
        _craftCategory = widget.craftCategory!;
        _loadingCraft = false;
      });
      return;
    }

    // Fetch from current user's artisan profile
    try {
      final appState = context.read<AppState>();
      final userId = appState.userId;
      if (userId != null) {
        final profile = await ExhibitionsService.getCraftsmanProfile(userId);
        if (profile != null && mounted) {
          final artisanProfile =
              profile['ArtisanProfile'] as Map<String, dynamic>?;
          final specialty = artisanProfile?['specialty'] ?? 'Handicrafts';
          setState(() {
            _craftCategory = specialty;
            _loadingCraft = false;
          });
        } else {
          setState(() => _loadingCraft = false);
        }
      } else {
        setState(() => _loadingCraft = false);
      }
    } catch (e) {
      debugPrint('Error loading craft category: $e');
      setState(() => _loadingCraft = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final exhibitionName = widget.isArabic
        ? widget.exhibition['name']
        : widget.exhibition['nameEn'];
    final selectedBooth =
        _booths.isNotEmpty ? _booths[_selectedBoothIndex] : null;

    return Directionality(
      textDirection:
          widget.isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              widget.isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
              color: text,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('╪د┘╪ز╪│╪ش┘è┘ ┘┘è ╪د┘┘à╪╣╪▒╪╢', 'Register for Exhibition'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / 3,
              backgroundColor: border,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
              minHeight: 4,
            ),
          ),
        ),
        body: IndexedStack(
          index: _currentStep,
          children: [
            _buildBoothSelectionStep(exhibitionName),
            _buildPaymentStep(selectedBooth),
            _buildConfirmationStep(selectedBooth),
          ],
        ),
        bottomNavigationBar: _currentStep == 2
            ? null
            : Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _currentStep--),
                          child: Text(t('╪د┘╪│╪د╪ذ┘é', 'Back')),
                        ),
                      ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _currentStep == 0
                            ? _canProceedStep0
                                ? () => setState(() => _currentStep = 1)
                                : null
                            : _canProceedStep1
                                ? _processPayment
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              (_currentStep == 0 && _canProceedStep0) ||
                                      (_currentStep == 1 && _canProceedStep1)
                                  ? accent
                                  : Colors.grey,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          _currentStep == 0
                              ? t('╪د┘╪ز╪د┘┘è', 'Next')
                              : t('╪ز╪ث┘â┘è╪» ╪د┘╪»┘╪╣', 'Confirm Payment'),
                          style: TextStyle(
                            color: (_currentStep == 0 && _canProceedStep0) ||
                                    (_currentStep == 1 && _canProceedStep1)
                                ? Colors.black
                                : Colors.white70,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  bool get _canProceedStep0 {
    return _agreeTerms &&
        _booths.isNotEmpty &&
        _booths[_selectedBoothIndex]['available'];
  }

  bool get _canProceedStep1 {
    return _cardNumberController.text.trim().length >= 16 &&
        _expiryController.text.trim().length >= 5 &&
        _cvvController.text.trim().length >= 3 &&
        _cardHolderController.text.trim().isNotEmpty;
  }

  Widget _buildBoothSelectionStep(String exhibitionName) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exhibitionName,
            style: GoogleFonts.cairo(
              color: text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t('╪د╪«╪ز╪▒ ┘â╪┤┘â┘â ┘ê╪│╪ش┘ ╪ص╪╢┘ê╪▒┘â ┘┘è ┘ç╪░╪د ╪د┘┘à╪╣╪▒╪╢',
                'Choose your booth and register for this exhibition'),
            style: TextStyle(color: dim, fontSize: 14),
          ),
          const SizedBox(height: 24),
          Text(
            t('╪د╪«╪ز╪▒ ┘â╪┤┘â┘â', 'Choose Your Booth'),
            style: GoogleFonts.cairo(
              color: text,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _booths.map((booth) {
              final isAvailable = booth['available'];
              final isSelected = _selectedBoothIndex == _booths.indexOf(booth);
              return GestureDetector(
                onTap: isAvailable
                    ? () => setState(
                        () => _selectedBoothIndex = _booths.indexOf(booth))
                    : null,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? accent
                        : isAvailable
                            ? surface
                            : Colors.grey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? accent
                          : isAvailable
                              ? border
                              : Colors.grey.withValues(alpha: 0.3),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        booth['id'],
                        style: TextStyle(
                          color: isSelected
                              ? Colors.black
                              : isAvailable
                                  ? text
                                  : Colors.grey,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${booth['price']} JOD',
                        style: TextStyle(
                          color: isSelected
                              ? Colors.black
                              : isAvailable
                                  ? dim
                                  : Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                      if (!isAvailable)
                        Text(
                          t('┘à╪ص╪ش┘ê╪▓', 'Taken'),
                          style: TextStyle(color: Colors.grey, fontSize: 10),
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Checkbox(
                value: _agreeTerms,
                onChanged: (v) => setState(() => _agreeTerms = v ?? false),
                activeColor: accent,
              ),
              Expanded(
                child: Text(
                  t('╪ث┘ê╪د┘┘é ╪╣┘┘ë ╪┤╪▒┘ê╪╖ ╪د┘┘à╪┤╪د╪▒┘â╪ر ┘┘è ╪د┘┘à╪╣╪▒╪╢',
                      'I agree to the exhibition participation terms'),
                  style: TextStyle(color: text, fontSize: 13),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('╪د┘┘à╪ذ┘╪║ ╪د┘┘à╪╖┘┘ê╪ذ', 'Total Amount'),
                  style: TextStyle(
                      color: text, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  '${_booths[_selectedBoothIndex]['price']} JOD',
                  style: TextStyle(
                      color: accent, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentStep(Map<String, dynamic>? booth) {
    if (booth == null) {
      return Center(
        child: Text(t('┘╪د ╪ز┘ê╪ش╪» ╪ث┘â╪┤╪د┘â ┘à╪ز╪د╪ص╪ر', 'No booths available')),
      );
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t('╪ح╪ز┘à╪د┘à ╪د┘╪»┘╪╣', 'Checkout'),
            style: GoogleFonts.cairo(
              color: text,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            t('╪ث╪»╪«┘ ╪ذ┘è╪د┘╪د╪ز ╪ذ╪╖╪د┘é╪ز┘â ┘╪ح╪ز┘à╪د┘à ╪د┘╪»┘╪╣',
                'Enter your card details to complete payment'),
            style: TextStyle(color: dim, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _buildTextField(
            _cardHolderController,
            t('╪د╪│┘à ╪ص╪د┘à┘ ╪د┘╪ذ╪╖╪د┘é╪ر', 'Cardholder Name'),
            hint: t('┘à╪س╪د┘: ╪ث╪ص┘à╪» ┘à╪ص┘à╪»', 'e.g. Ahmad Mohammad'),
          ),
          const SizedBox(height: 16),
          _buildTextField(
            _cardNumberController,
            t('╪▒┘é┘à ╪د┘╪ذ╪╖╪د┘é╪ر', 'Card Number'),
            hint: '1234 5678 9012 3456',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  _expiryController,
                  t('╪ز╪د╪▒┘è╪« ╪د┘╪د┘╪ز┘ç╪د╪ة', 'Expiry Date'),
                  hint: 'MM/YY',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  _cvvController,
                  'CVV',
                  hint: '123',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  t('╪د┘┘à╪ذ┘╪║', 'Amount'),
                  style: TextStyle(color: text, fontSize: 16),
                ),
                Text(
                  '${booth['price']} JOD',
                  style: TextStyle(
                      color: accent, fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t('╪│┘è╪ز┘à ╪«╪╡┘à ╪د┘┘à╪ذ┘╪║ ┘┘ê╪▒╪د┘ï', 'Amount will be charged immediately'),
            style: TextStyle(
                color: dim, fontSize: 12, fontStyle: FontStyle.italic),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmationStep(Map<String, dynamic>? booth) {
    final boothId = booth != null ? booth['id'] : 'N/A';
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 80),
            const SizedBox(height: 24),
            Text(
              t('╪ز┘à ╪د┘╪ز╪│╪ش┘è┘ ╪ذ┘╪ش╪د╪ص!', 'Registration Successful!'),
              style: GoogleFonts.cairo(
                color: text,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t('╪ز┘à ╪ز╪ث┘â┘è╪» ╪ص╪ش╪▓ ┘â╪┤┘â $boothId. ┘è┘à┘â┘┘â ╪د┘╪د╪╖┘╪د╪╣ ╪╣┘┘ë ╪د┘╪ز┘╪د╪╡┘è┘ ┘à┘ ╪╡┘╪ص╪ر ┘à╪╣╪د╪▒╪╢┘è.',
                  'Booth $boothId confirmed. Check your exhibitions for details.'),
              textAlign: TextAlign.center,
              style: TextStyle(color: dim, fontSize: 14),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
              child: Text(
                t('╪د┘╪╣┘ê╪»╪ر ╪ح┘┘ë ╪د┘┘à╪╣╪د╪▒╪╢', 'Back to Exhibitions'),
                style:
                    TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style:
              TextStyle(color: dim, fontSize: 13, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          style: TextStyle(color: text),
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: dim),
            filled: true,
            fillColor: surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: accent, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ],
    );
  }

  void _processPayment() async {
    final appState = context.read<AppState>();
    final userId = appState.userId;
    if (userId == null || userId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('┘è╪▒╪ش┘ë ╪ز╪│╪ش┘è┘ ╪د┘╪»╪«┘ê┘ ╪ث┘ê┘╪د┘ï', 'Please login first')),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final selectedBooth = _booths[_selectedBoothIndex];
    final result = await ExhibitionsService.registerForExhibition(
      exhibitionId: widget.exhibition['id']?.toString() ?? '',
      craftsmanId: userId,
      craftCategory: _craftCategory,
      boothId: selectedBooth['id'],
      boothPrice: selectedBooth['price'],
      hasPaid: true,
      paymentReference: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result != null) {
      setState(() => _currentStep = 2);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(t('┘╪┤┘ ╪د┘╪»┘╪╣╪î ╪ص╪د┘ê┘ ┘à╪ش╪»╪»╪د┘ï', 'Payment failed, try again')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
