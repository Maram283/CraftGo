import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../widgets/location_picker_screen.dart';
import '../../app_state.dart';

class ExhibitionAddScreen extends StatefulWidget {
  final Map<String, dynamic>? existingExhibition; // if provided → edit mode

  const ExhibitionAddScreen({super.key, this.existingExhibition});

  @override
  State<ExhibitionAddScreen> createState() => _ExhibitionAddScreenState();
}

class _ExhibitionAddScreenState extends State<ExhibitionAddScreen> {
  // ── Controllers ──────────────────────────────────────────────────────
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _capacityController = TextEditingController();

  // ── Step 1: Basic Info ──────────────────────────────────────────────
  String? _eventType;
  String? _eventTheme;
  String? _targetAudience;
  String? _priceRange;
  bool _isPublic = true; // NEW: public/private toggle

  final List<String> _eventTypes = [
    'Art Exhibition',
    'Craft Fair',
    'Heritage Festival',
    'Workshop',
    'Pop-up Market',
    'Private Showing',
    'Other',
  ];

  final List<String> _eventThemes = [
    'Traditional',
    'Modern',
    'Eco/Sustainable',
    'Cultural Heritage',
    'Luxury/High-End',
    'Family-Friendly',
  ];

  final List<String> _targetAudiences = [
    'General Public',
    'Collectors',
    'Art Enthusiasts',
    'Families',
    'Professionals',
  ];

  final List<String> _priceRanges = [
    'Free',
    'Under 10 JD',
    '10-25 JD',
    '25-50 JD',
    '50-100 JD',
    '100+ JD',
  ];

  // ── Step 6: Venue Verification (added missing list) ──────────────
  final List<String> _venueTypes = [
    'Public Venue',
    'Private Gallery',
    'Community Center',
    'Private Property',
    'Other',
  ];

  // ── Step 2: Location ──────────────────────────────────────────────────
  LatLng? _selectedLocation;
  String? _selectedAddress;

  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _buildingController = TextEditingController();
  final TextEditingController _extraDetailsController = TextEditingController();

  bool _useManualLocation = false;

  String get _manualAddress {
    final parts = [
      _streetController.text.trim(),
      _buildingController.text.trim(),
      _cityController.text.trim(),
      _countryController.text.trim(),
    ].where((s) => s.isNotEmpty);
    return parts.join(', ');
  }

  // ── Step 3: Dates & Times ────────────────────────────────────────────
  List<Map<String, dynamic>> _selectedDates = [];
  DateTime _calendarMonth = DateTime.now();
  final Set<DateTime> _selectedDateSet = {};

  // ── Step 4: Craft Categories ──────────────────────────────────────────
  final List<String> _allCrafts = [
    'Woodworking',
    'Pottery',
    'Jewelry',
    'Textiles',
    'Painting',
    'Calligraphy',
    'Ceramics',
    'Leatherwork',
    'Glass',
    'Metalwork',
    'Digital Art',
    'Other',
  ];
  final Set<String> _selectedCrafts = {};

  // ── Step 5: Booth Setup ──────────────────────────────────────────────
  int _boothRows = 2;
  int _boothColumns = 3;
  double _boothPrice = 0;

  // ── Step 6: Venue Verification ──────────────────────────────────────
  String? _venueType;
  bool _hasPermit = false;
  bool _hasBusinessLicense = false;

  final TextEditingController _permitNumberController = TextEditingController();
  final TextEditingController _issuerNameController = TextEditingController();
  final TextEditingController _issuerPhoneController = TextEditingController();
  DateTime? _issueDate;
  DateTime? _expiryDate;

  // ── UI State ──────────────────────────────────────────────────────────
  int _currentStep = 0;
  final int _totalSteps = 6;
  bool _isSubmitting = false;

  // ── Theme helpers ──────────────────────────────────────────────────
  Color get bg =>
      context.watch<AppState>().isDarkMode
          ? const Color(0xFF0D1420)
          : const Color(0xFFF5F6F8);
  Color get surface =>
      context.watch<AppState>().isDarkMode
          ? const Color(0xFF1C2431)
          : Colors.white;
  Color get text =>
      context.watch<AppState>().isDarkMode ? Colors.white : Colors.black87;
  Color get dim =>
      context.watch<AppState>().isDarkMode ? Colors.white60 : Colors.black54;
  Color get border =>
      context.watch<AppState>().isDarkMode
          ? Colors.white.withValues(alpha: 0.1)
          : Colors.black.withValues(alpha: 0.1);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) =>
      context.watch<AppState>().isArabic ? ar : en;

  // ── Pre‑fill if editing ─────────────────────────────────────────────
  @override
  void initState() {
    super.initState();
    if (widget.existingExhibition != null) {
      final ex = widget.existingExhibition!;
      _titleController.text = ex['name'] ?? '';
      _descriptionController.text = ex['description'] ?? '';
      _eventType = ex['eventType'];
      _eventTheme = ex['theme'];
      _targetAudience = ex['targetAudience'];
      _priceRange = ex['priceRange'];
      _isPublic = (ex['type'] == 'Public');
      _selectedLocation = ex['latitude'] != null
          ? LatLng(ex['latitude'], ex['longitude'])
          : null;
      _selectedAddress = ex['location'] ?? '';
      _useManualLocation = ex['manualLocation'] ?? false;
      _countryController.text = ex['country'] ?? '';
      _cityController.text = ex['city'] ?? '';
      _streetController.text = ex['street'] ?? '';
      _buildingController.text = ex['building'] ?? '';
      _extraDetailsController.text = ex['extraDetails'] ?? '';
      _capacityController.text = (ex['maxCapacity'] ?? '').toString();
      // Dates
      if (ex['dates'] != null) {
        _selectedDates = List<Map<String, dynamic>>.from(ex['dates']);
        for (var d in _selectedDates) {
          _selectedDateSet.add(d['date'] as DateTime);
        }
      }
      // Crafts
      if (ex['crafts'] != null) {
        _selectedCrafts.addAll(List<String>.from(ex['crafts']));
      }
      _boothRows = ex['boothRows'] ?? 2;
      _boothColumns = ex['boothColumns'] ?? 3;
      _boothPrice = (ex['boothPrice'] ?? 0).toDouble();
      _venueType = ex['venueType'];
      _hasPermit = ex['hasPermit'] ?? false;
      _hasBusinessLicense = ex['hasBusinessLicense'] ?? false;
      _permitNumberController.text = ex['permitNumber'] ?? '';
      _issuerNameController.text = ex['issuerName'] ?? '';
      _issuerPhoneController.text = ex['issuerPhone'] ?? '';
      _issueDate = ex['issueDate'] != null
          ? DateTime.parse(ex['issueDate'])
          : null;
      _expiryDate = ex['expiryDate'] != null
          ? DateTime.parse(ex['expiryDate'])
          : null;
    }
  }

  // ── Navigation ──────────────────────────────────────────────────────
  void _nextStep() {
    if (_currentStep < _totalSteps - 1) {
      setState(() => _currentStep++);
    } else {
      _submitExhibition();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) setState(() => _currentStep--);
  }

  bool get _canProceed {
    switch (_currentStep) {
      case 0:
        return _titleController.text.trim().isNotEmpty &&
            _eventType != null &&
            _eventTheme != null;
      case 1:
        if (_useManualLocation) {
          return _cityController.text.trim().isNotEmpty &&
              _countryController.text.trim().isNotEmpty;
        } else {
          return _selectedAddress != null && _selectedAddress!.isNotEmpty;
        }
      case 2:
        return _selectedDates.isNotEmpty;
      case 3:
        return _selectedCrafts.isNotEmpty;
      case 4:
        return true;
      case 5:
        return _venueType != null;
      default:
        return true;
    }
  }

  void _submitExhibition() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;

    // Build the exhibition map
    final exhibition = {
      'id': widget.existingExhibition?['id'] ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      'name': _titleController.text.trim(),
      'nameEn': _titleController.text.trim(), // for now, same as Arabic
      'description': _descriptionController.text.trim(),
      'eventType': _eventType,
      'theme': _eventTheme,
      'targetAudience': _targetAudience,
      'priceRange': _priceRange,
      'type': _isPublic ? 'Public' : 'Private',
      'status': widget.existingExhibition?['status'] ?? 'Active',
      'location': _useManualLocation ? _manualAddress : _selectedAddress,
      'locationEn': _useManualLocation ? _manualAddress : _selectedAddress,
      'latitude': _useManualLocation ? null : _selectedLocation?.latitude,
      'longitude': _useManualLocation ? null : _selectedLocation?.longitude,
      'manualLocation': _useManualLocation,
      'dates': _selectedDates,
      'crafts': _selectedCrafts.toList(),
      'boothRows': _boothRows,
      'boothColumns': _boothColumns,
      'boothPrice': _boothPrice,
      'venueType': _venueType,
      'hasPermit': _hasPermit,
      'hasBusinessLicense': _hasBusinessLicense,
      'maxCapacity': int.tryParse(_capacityController.text.trim()) ?? 50,
      'country': _countryController.text.trim(),
      'city': _cityController.text.trim(),
      'street': _streetController.text.trim(),
      'building': _buildingController.text.trim(),
      'extraDetails': _extraDetailsController.text.trim(),
      'permitNumber': _permitNumberController.text.trim(),
      'issuerName': _issuerNameController.text.trim(),
      'issuerPhone': _issuerPhoneController.text.trim(),
      'issueDate': _issueDate?.toIso8601String(),
      'expiryDate': _expiryDate?.toIso8601String(),
      'interested': widget.existingExhibition?['interested'] ?? 0,
      'gradient': widget.existingExhibition?['gradient'] ??
          _getRandomGradient(),
      'startDate': _getStartDate(),
      'endDate': _getEndDate(),
    };

    setState(() => _isSubmitting = false);

    // Return the exhibition to the previous screen
    Navigator.pop(context, exhibition);
  }

  // ── Helpers for dates and gradient ────────────────────────────────
  String _getStartDate() {
    if (_selectedDates.isEmpty) return '';
    final sorted = _selectedDates.map((d) => d['date'] as DateTime).toList()
      ..sort();
    return DateFormat('yyyy-MM-dd').format(sorted.first);
  }

  String _getEndDate() {
    if (_selectedDates.isEmpty) return '';
    final sorted = _selectedDates.map((d) => d['date'] as DateTime).toList()
      ..sort();
    return DateFormat('yyyy-MM-dd').format(sorted.last);
  }

  List<Color> _getRandomGradient() {
    final gradients = [
      [const Color(0xFF1976D2), const Color(0xFF009688)],
      [const Color(0xFFE64A19), const Color(0xFFD32F2F)],
      [const Color(0xFF7B1FA2), const Color(0xFF3F51B5)],
      [const Color(0xFF388E3C), const Color(0xFF00796B)],
      [const Color(0xFF455A64), const Color(0xFF1976D2)],
      [const Color(0xFFFBC02D), const Color(0xFFF57C00)],
    ];
    return gradients[DateTime.now().millisecondsSinceEpoch % gradients.length]
        .cast<Color>();
  }

  // ── Build ────────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;

    return Directionality(
      textDirection: isArabic ? ui.TextDirection.rtl : ui.TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(
              isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
              color: text,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            widget.existingExhibition == null
                ? t('إضافة معرض جديد', 'Add New Exhibition')
                : t('تعديل المعرض', 'Edit Exhibition'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: (_currentStep + 1) / _totalSteps,
              backgroundColor: border,
              valueColor: AlwaysStoppedAnimation<Color>(accent),
              minHeight: 4,
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    '${t('الخطوة', 'Step')} ${_currentStep + 1}/$_totalSteps',
                    style: TextStyle(
                      color: accent,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _getStepTitle(),
                    style: TextStyle(
                      color: text,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: _buildStepContent(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  if (_currentStep > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousStep,
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: Text(
                          t('السابق', 'Back'),
                          style: TextStyle(color: dim),
                        ),
                      ),
                    ),
                  if (_currentStep > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _canProceed ? _nextStep : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canProceed ? accent : Colors.grey,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        _currentStep == _totalSteps - 1
                            ? t('إنشاء المعرض', 'Create Exhibition')
                            : t('متابعة', 'Continue'),
                        style: TextStyle(
                          color: _canProceed ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _getStepTitle() {
    final titles = [
      t('المعلومات الأساسية', 'Basic Info'),
      t('الموقع', 'Location'),
      t('التواريخ والأوقات', 'Dates & Times'),
      t('التصنيفات الحرفية', 'Craft Categories'),
      t('الأكشاك', 'Booths'),
      t('التحقق من المكان', 'Venue Verification'),
    ];
    return titles[_currentStep];
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildBasicInfoStep();
      case 1:
        return _buildLocationStep();
      case 2:
        return _buildDatesStep();
      case 3:
        return _buildCraftsStep();
      case 4:
        return _buildBoothStep();
      case 5:
        return _buildVenueVerificationStep();
      default:
        return const SizedBox.shrink();
    }
  }

  // ── Step 1: Basic Info (with Public/Private switch) ──────────────
  Widget _buildBasicInfoStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTextField(
          _titleController,
          t('عنوان المعرض', 'Exhibition Title'),
          hint: t('مثال: معرض الحرف اليدوية السنوي', 'e.g. Annual Handicraft Fair'),
        ),
        const SizedBox(height: 16),
        _buildTextField(
          _descriptionController,
          t('الوصف', 'Description'),
          maxLines: 4,
          hint: t('صف معرضك...', 'Describe your exhibition...'),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: t('نوع المعرض', 'Event Type'),
          value: _eventType,
          items: _eventTypes,
          onChanged: (v) => setState(() => _eventType = v),
          hint: t('اختر النوع', 'Select type'),
        ),
        const SizedBox(height: 16),
        _buildDropdown(
          label: t('موضوع المعرض', 'Event Theme'),
          value: _eventTheme,
          items: _eventThemes,
          onChanged: (v) => setState(() => _eventTheme = v),
          hint: t('اختر الموضوع', 'Select theme'),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                label: t('الجمهور المستهدف', 'Target Audience'),
                value: _targetAudience,
                items: _targetAudiences,
                onChanged: (v) => setState(() => _targetAudience = v),
                hint: t('اختر', 'Select'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildDropdown(
                label: t('نطاق السعر', 'Price Range'),
                value: _priceRange,
                items: _priceRanges,
                onChanged: (v) => setState(() => _priceRange = v),
                hint: t('اختر', 'Select'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildTextField(
          _capacityController,
          t('العدد الأقصى للحرفيين', 'Max Artisans Capacity'),
          keyboardType: TextInputType.number,
          hint: t('مثال: 20', 'e.g. 20'),
        ),
        const SizedBox(height: 16),
        // ── NEW: Public/Private Toggle ──────────────────────────────────
        Row(
          children: [
            Expanded(
              child: Row(
                children: [
                  Text(
                    t('عام', 'Public'),
                    style: TextStyle(color: text),
                  ),
                  Switch(
                    value: _isPublic,
                    onChanged: (v) => setState(() => _isPublic = v),
                    activeThumbColor: accent,
                  ),
                  Text(
                    t('خاص', 'Private'),
                    style: TextStyle(color: text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
  // ── Step 2: Location (map + manual toggle) ──────────────────────────
  Widget _buildLocationStep() {
    final appState = context.read<AppState>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Toggle
        Row(
          children: [
            _buildToggleChip(
              label: t('اختر من الخريطة', 'Pick from Map'),
              selected: !_useManualLocation,
              onTap: () => setState(() => _useManualLocation = false),
            ),
            const SizedBox(width: 8),
            _buildToggleChip(
              label: t('إدخال يدوي', 'Enter Manually'),
              selected: _useManualLocation,
              onTap: () => setState(() => _useManualLocation = true),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (_useManualLocation)
          _buildManualLocationFields()
        else
          _buildMapPicker(appState),
      ],
    );
  }

  Widget _buildToggleChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? accent : surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? accent : border,
            width: selected ? 2 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.black : text,
            fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildManualLocationFields() {
    return Column(
      children: [
        _buildTextField(_countryController, t('الدولة', 'Country'), hint: t('مثال: الأردن', 'e.g. Jordan')),
        const SizedBox(height: 12),
        _buildTextField(_cityController, t('المدينة', 'City'), hint: t('مثال: عمّان', 'e.g. Amman')),
        const SizedBox(height: 12),
        _buildTextField(_streetController, t('الشارع', 'Street'), hint: t('مثال: شارع الرينبو', 'e.g. Rainbow Street')),
        const SizedBox(height: 12),
        _buildTextField(_buildingController, t('رقم المبنى / الوحدة', 'Building / Unit'), hint: t('اختياري', 'Optional')),
        const SizedBox(height: 12),
        _buildTextField(_extraDetailsController, t('تفاصيل إضافية', 'Additional Details'), maxLines: 2, hint: t('مثال: الطابق الثاني، مقابل البنك', 'e.g. 2nd floor, opposite the bank')),
      ],
    );
  }

  Widget _buildMapPicker(AppState appState) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('اختر موقع المعرض على الخريطة', 'Pick the exhibition location on map'),
          style: TextStyle(color: dim, fontSize: 13),
        ),
        const SizedBox(height: 16),
        GestureDetector(
          onTap: () async {
            final result = await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => LocationPickerScreen(
                  isArabic: appState.isArabic,
                  isDarkMode: appState.isDarkMode,
                ),
              ),
            );
            if (result != null && mounted) {
              setState(() {
                _selectedLocation = LatLng(
                  result['latitude'],
                  result['longitude'],
                );
                _selectedAddress = result['address'];
              });
            }
          },
          child: Container(
            height: 150,
            width: double.infinity,
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: _selectedAddress == null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.map_outlined, size: 40, color: dim),
                  const SizedBox(height: 8),
                  Text(
                    t('اضغط لتحديد الموقع', 'Tap to pick location'),
                    style: TextStyle(color: dim),
                  ),
                ],
              ),
            )
                : Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Icon(Icons.location_on, size: 40, color: accent),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  left: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _selectedAddress!,
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white, size: 16),
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          t('يمكنك تغيير الموقع بالضغط على الخريطة', 'Tap on the map to change location'),
          style: TextStyle(color: dim, fontSize: 12, fontStyle: FontStyle.italic),
        ),
      ],
    );
  }

  // ── Step 3: Dates & Times (proper calendar) ─────────────────────────
  Widget _buildDatesStep() {
    final isArabic = context.watch<AppState>().isArabic;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('اختر أيام المعرض', 'Select exhibition days'),
          style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        _buildMonthCalendar(isArabic),
        const SizedBox(height: 20),
        if (_selectedDates.isNotEmpty) ...[
          Text(
            t('الأيام المحددة مع الأوقات', 'Selected days with times'),
            style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ..._selectedDates.asMap().entries.map((entry) {
            final idx = entry.key;
            final item = entry.value;
            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      DateFormat('EEEE, d MMM yyyy').format(item['date']),
                      style: TextStyle(color: text),
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        _formatTime(item['start']),
                        style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                      ),
                      const Text(' - '),
                      Text(
                        _formatTime(item['end']),
                        style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, color: dim, size: 16),
                    onPressed: () => _editTime(idx),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: Colors.redAccent, size: 16),
                    onPressed: () {
                      setState(() {
                        _selectedDates.removeAt(idx);
                        _selectedDateSet.remove(item['date']);
                      });
                    },
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }

  // ── Calendar Widget ──────────────────────────────────────────────────
  Widget _buildMonthCalendar(bool isArabic) {
    final firstDayOfMonth = DateTime(_calendarMonth.year, _calendarMonth.month, 1);
    final daysInMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1, 0).day;
    final startWeekday = firstDayOfMonth.weekday; // 1=Monday, 7=Sunday
    final offset = startWeekday - 1;

    final monthName = DateFormat('MMMM yyyy').format(_calendarMonth);
    final weekDays = isArabic
        ? ['ح', 'ن', 'ث', 'ر', 'خ', 'ج', 'س']
        : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    List<Widget> dayWidgets = [];
    for (int i = 0; i < offset; i++) {
      dayWidgets.add(Container());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(_calendarMonth.year, _calendarMonth.month, day);
      final isSelected = _selectedDateSet.contains(date);
      final isToday = DateTime.now().year == date.year &&
          DateTime.now().month == date.month &&
          DateTime.now().day == date.day;

      dayWidgets.add(
        GestureDetector(
          onTap: () => _toggleDate(date),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? accent
                  : (isToday ? accent.withValues(alpha: 0.15) : Colors.transparent),
              border: isToday ? Border.all(color: accent, width: 1.5) : null,
            ),
            child: Center(
              child: Text(
                '$day',
                style: TextStyle(
                  color: isSelected ? Colors.black : text,
                  fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed: () {
                setState(() {
                  _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month - 1);
                });
              },
            ),
            Text(
              monthName,
              style: TextStyle(
                color: text,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed: () {
                setState(() {
                  _calendarMonth = DateTime(_calendarMonth.year, _calendarMonth.month + 1);
                });
              },
            ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.2,
          children: weekDays.map((e) => Center(
            child: Text(
              e,
              style: TextStyle(
                color: dim,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          )).toList(),
        ),
        const SizedBox(height: 4),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 7,
          childAspectRatio: 1.2,
          children: dayWidgets,
        ),
      ],
    );
  }

  void _toggleDate(DateTime date) {
    final existing = _selectedDates.indexWhere((d) =>
    d['date'].year == date.year &&
        d['date'].month == date.month &&
        d['date'].day == date.day);

    if (existing != -1) {
      setState(() {
        _selectedDates.removeAt(existing);
        _selectedDateSet.remove(date);
      });
    } else {
      setState(() {
        _selectedDates.add({
          'date': date,
          'start': const TimeOfDay(hour: 10, minute: 0),
          'end': const TimeOfDay(hour: 18, minute: 0),
        });
        _selectedDateSet.add(date);
      });
    }
  }

  void _editTime(int index) {
    final item = _selectedDates[index];
    final isArabic = context.read<AppState>().isArabic;

    // Show start time picker with label
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              isArabic ? 'اختر وقت البدء' : 'Pick Start Time',
              style: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(color: text, fontSize: 20),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(
                    2000, 1, 1,
                    item['start'].hour,
                    item['start'].minute,
                  ),
                  onDateTimeChanged: (dateTime) {
                    setState(() {
                      _selectedDates[index]['start'] = TimeOfDay(
                        hour: dateTime.hour,
                        minute: dateTime.minute,
                      );
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              isArabic ? 'اختر وقت الانتهاء' : 'Pick End Time',
              style: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 150,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(color: text, fontSize: 20),
                  ),
                ),
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: DateTime(
                    2000, 1, 1,
                    item['end'].hour,
                    item['end'].minute,
                  ),
                  onDateTimeChanged: (dateTime) {
                    setState(() {
                      _selectedDates[index]['end'] = TimeOfDay(
                        hour: dateTime.hour,
                        minute: dateTime.minute,
                      );
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  t('تأكيد', 'Confirm'),
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'ص' : 'م';
    return '$hour:$minute $period';
  }

  // ── Step 4: Craft Categories ─────────────────────────────────────────
  Widget _buildCraftsStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('اختر الحرف التي ستعرض في المعرض', 'Select crafts featured in the exhibition'),
          style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Text(
          t('اختر كل ما يناسب (اختياري متعدد)', 'Select all that apply (multi-select)'),
          style: TextStyle(color: dim, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _allCrafts.map((craft) {
            final isSelected = _selectedCrafts.contains(craft);
            final label = t(craft, craft);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (isSelected) {
                    _selectedCrafts.remove(craft);
                  } else {
                    _selectedCrafts.add(craft);
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? accent : surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? accent : border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isSelected)
                      const Icon(Icons.check, color: Colors.black, size: 16),
                    if (isSelected) const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        color: isSelected ? Colors.black : text,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        if (_selectedCrafts.isEmpty)
          Text(
            t('لم تختر أي حرفة بعد', 'No crafts selected yet'),
            style: TextStyle(color: dim, fontSize: 13, fontStyle: FontStyle.italic),
          ),
      ],
    );
  }

  // ── Step 5: Booths ───────────────────────────────────────────────────
  Widget _buildBoothStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('إعداد الأكشاك', 'Booth Setup'),
          style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          t('حدد عدد الأكشاك في معرضك', 'Define the number of booths in your exhibition'),
          style: TextStyle(color: dim, fontSize: 13),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('الصفوف', 'Rows'), style: TextStyle(color: dim)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          if (_boothRows > 1) setState(() => _boothRows--);
                        },
                      ),
                      Text(
                        '$_boothRows',
                        style: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _boothRows++),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t('الأعمدة', 'Columns'), style: TextStyle(color: dim)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () {
                          if (_boothColumns > 1) setState(() => _boothColumns--);
                        },
                      ),
                      Text(
                        '$_boothColumns',
                        style: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => _boothColumns++),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          t('سعر الكشك (اختياري)', 'Booth Price (Optional)'),
          style: TextStyle(color: dim),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                keyboardType: TextInputType.number,
                style: TextStyle(color: text),
                onChanged: (v) {
                  _boothPrice = double.tryParse(v) ?? 0;
                },
                decoration: InputDecoration(
                  hintText: t('مثال: 25', 'e.g. 25'),
                  hintStyle: TextStyle(color: dim),
                  prefixIcon: const Icon(Icons.attach_money),
                  filled: true,
                  fillColor: surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: border),
              ),
              child: Text(
                'JOD',
                style: TextStyle(color: dim, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('معاينة الأكشاك', 'Booth Preview'),
                style: TextStyle(color: text, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildBoothPreview(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBoothPreview() {
    final total = _boothRows * _boothColumns;
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: List.generate(total, (i) {
        final row = (i ~/ _boothColumns);
        final col = (i % _boothColumns);
        final id = '${letters[row]}${col + 1}';
        return Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: accent.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: Text(
              id,
              style: TextStyle(
                color: accent,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ── Step 6: Venue Verification ──────────────────────────────────────
  Widget _buildVenueVerificationStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t('نوع المكان', 'Venue Type'),
          style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _venueTypes.map((type) {
            final selected = _venueType == type;
            final label = t(type, type);
            return GestureDetector(
              onTap: () => setState(() => _venueType = type),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? accent : surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? accent : border,
                    width: selected ? 2 : 1,
                  ),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.black : text,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        if (_venueType != null) ...[
          Text(
            t('التحقق من المكان', 'Venue Verification'),
            style: TextStyle(color: text, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            t('لضمان مصداقية المعرض، يرجى توفير المعلومات التالية', 'To ensure exhibition credibility, please provide the following information'),
            style: TextStyle(color: dim, fontSize: 13),
          ),
          const SizedBox(height: 16),

          // ── Document Upload ──────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.upload_file, color: Color(0xFFD4A017), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      t('رفع وثيقة التصريح', 'Upload Permit Document'),
                      style: TextStyle(color: text, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  t('ادعم الوثائق بصيغة PDF أو JPG أو PNG', 'Supported formats: PDF, JPG, PNG'),
                  style: TextStyle(color: dim, fontSize: 12),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // TODO: Implement file picker
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(t('سيتم فتح مستكشف الملفات لاختيار الوثيقة', 'File picker will open to select document')),
                          backgroundColor: accent,
                        ),
                      );
                    },
                    icon: Icon(Icons.attach_file, color: accent, size: 18),
                    label: Text(
                      t('اختر ملف', 'Choose File'),
                      style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accent),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // ── Permit/License Number ──────────────────────────────────
          _buildTextField(
            _permitNumberController,
            t('رقم التصريح / الرخصة', 'Permit / License Number'),
            hint: t('مثال: JO-P-2024-12345', 'e.g. JO-P-2024-12345'),
          ),
          const SizedBox(height: 12),

          // ── Issuer Name ─────────────────────────────────────────────
          _buildTextField(
            _issuerNameController,
            t('اسم الجهة المصدرة', 'Issuing Authority'),
            hint: t('مثال: أمانة عمّان', 'e.g. Amman Municipality'),
          ),
          const SizedBox(height: 12),

          // ── Issuer Phone ─────────────────────────────────────────────
          _buildTextField(
            _issuerPhoneController,
            t('رقم هاتف الجهة المصدرة', 'Issuer Phone Number'),
            keyboardType: TextInputType.phone,
            hint: t('مثال: 06 555 1234', 'e.g. 06 555 1234'),
          ),
          const SizedBox(height: 12),

          // ── Issue Date & Expiry Date ─────────────────────────────────
          Row(
            children: [
              Expanded(
                child: _buildDatePickerField(
                  label: t('تاريخ الإصدار', 'Issue Date'),
                  date: _issueDate,
                  onTap: () => _selectDate(context, (d) => _issueDate = d),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDatePickerField(
                  label: t('تاريخ الانتهاء', 'Expiry Date'),
                  date: _expiryDate,
                  onTap: () => _selectDate(context, (d) => _expiryDate = d),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // ── Verification toggles (per venue type) ──────────────────
          if (_venueType == 'Public Venue') ...[
            _buildVerificationToggle(
              label: t('لدي تصريح من البلدية', 'I have a municipal permit'),
              value: _hasPermit,
              onChanged: (v) => setState(() => _hasPermit = v),
            ),
          ],
          if (_venueType == 'Private Gallery' || _venueType == 'Community Center') ...[
            _buildVerificationToggle(
              label: t('لدي رخصة تجارية', 'I have a business license'),
              value: _hasBusinessLicense,
              onChanged: (v) => setState(() => _hasBusinessLicense = v),
            ),
          ],
          if (_venueType == 'Private Property') ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t('سيتم التحقق من الملكية عبر نظام تحديد المواقع (GPS) وصور المكان.', 'Ownership will be verified via GPS and location photos.'),
                      style: TextStyle(color: Colors.amber.shade800, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _buildVerificationToggle(
              label: t('أوافق على مشاركة موقعي للتحقق', 'I agree to share my location for verification'),
              value: _hasPermit,
              onChanged: (v) => setState(() => _hasPermit = v),
            ),
          ],
        ],
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: accent.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              const Icon(Icons.shield_outlined, color: Color(0xFFD4A017)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  t('سيتم مراجعة معرضك من قبل فريق CraftGo خلال 24 ساعة.', 'Your exhibition will be reviewed by CraftGo team within 24 hours.'),
                  style: TextStyle(color: dim, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ── UI Helpers ──────────────────────────────────────────────────────

  // Added missing _buildVerificationToggle method
  Widget _buildVerificationToggle({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      children: [
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: accent,
          activeTrackColor: accent.withValues(alpha: 0.3),
        ),
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: text),
          ),
        ),
      ],
    );
  }

  void _selectDate(BuildContext context, Function(DateTime) onSelected) {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: ColorScheme.dark(
            primary: accent,
            onPrimary: Colors.black,
          ),
        ),
        child: child!,
      ),
    ).then((date) {
      if (date != null && mounted) {
        setState(() => onSelected(date));
      }
    });
  }

  Widget _buildTextField(
      TextEditingController controller,
      String label, {
        int maxLines = 1,
        TextInputType keyboardType = TextInputType.text,
        String? hint,
      }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: dim, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: TextStyle(color: text),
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
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    required String hint,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: dim, fontSize: 13, fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              dropdownColor: surface,
              hint: Text(hint, style: TextStyle(color: dim)),
              icon: const Icon(Icons.keyboard_arrow_down),
              items: items.map((item) {
                final label = t(item, item);
                return DropdownMenuItem(
                  value: item,
                  child: Text(label, style: TextStyle(color: text)),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  // Moved _buildDatePickerField inside the class so it can use the theme getters
  Widget _buildDatePickerField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            Icon(Icons.calendar_today, color: accent, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                date != null
                    ? DateFormat('yyyy-MM-dd').format(date)
                    : label,
                style: TextStyle(
                  color: date != null ? text : dim,
                  fontSize: 13,
                ),
              ),
            ),
            Icon(Icons.arrow_drop_down, color: dim),
          ],
        ),
      ),
    );
  }
}
