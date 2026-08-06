import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../app_state.dart';
import 'exhibition_registration_screen.dart';

class ExploreExhibitionsScreen extends StatefulWidget {
  const ExploreExhibitionsScreen({super.key});

  @override
  State<ExploreExhibitionsScreen> createState() =>
      _ExploreExhibitionsScreenState();
}

class _ExploreExhibitionsScreenState extends State<ExploreExhibitionsScreen> {
  final List<Map<String, dynamic>> _mockExhibitions = [
    {
      'id': '1',
      'name': '����� ����� ������� ������',
      'nameEn': 'Amman Handmade Week',
      'location': '�����',
      'locationEn': 'Amman',
      'startDate': '2026-07-01',
      'endDate': '2026-07-15',
      'artisans': 15,
      'maxCapacity': 30,
      'isFull': false,
      'gradient': [const Color(0xFF1976D2), const Color(0xFF009688)],
    },
    {
      'id': '2',
      'name': '���� ����� ������',
      'nameEn': 'Summer Craft Fair',
      'location': '�������',
      'locationEn': 'Zarqa',
      'startDate': '2026-08-10',
      'endDate': '2026-08-20',
      'artisans': 8,
      'maxCapacity': 20,
      'isFull': true,
      'gradient': [const Color(0xFFE64A19), const Color(0xFFD32F2F)],
    },
    {
      'id': '3',
      'name': '���� ������ �������',
      'nameEn': 'Folk Arts Fair',
      'location': '�������',
      'locationEn': 'Zarqa',
      'startDate': '2026-09-10',
      'endDate': '2026-09-20',
      'artisans': 4,
      'maxCapacity': 15,
      'isFull': false,
      'gradient': [const Color(0xFF7B1FA2), const Color(0xFF3F51B5)],
    },
  ];

  String t(String ar, String en, AppState state) => state.isArabic ? ar : en;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isArabic = appState.isArabic;
    final isDarkMode = appState.isDarkMode;
    final bg = isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
    final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
    final text = isDarkMode ? Colors.white : Colors.black87;
    final dim = isDarkMode ? Colors.white70 : Colors.black54;
    final border = isDarkMode
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.1);
    final accent = const Color(0xFFD4A017);

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        appBar: AppBar(
          backgroundColor: surface,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back_ios_new, color: text, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('������� �������', 'Explore Exhibitions', appState),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: _mockExhibitions.length,
          itemBuilder: (context, index) {
            final ex = _mockExhibitions[index];
            final isFull = ex['isFull'] ?? false;

            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: border),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Header with status
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isFull
                          ? Colors.amber.withValues(alpha: 0.05)
                          : Colors.green.withValues(alpha: 0.05),
                      borderRadius:
                          const BorderRadius.vertical(top: Radius.circular(20)),
                      border: Border(bottom: BorderSide(color: border)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isFull
                                  ? Icons.hourglass_empty
                                  : Icons.check_circle_outline,
                              color:
                                  isFull ? Colors.amber.shade700 : Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              isFull
                                  ? t('����� - ���� ��������',
                                      'Full - Standby Available', appState)
                                  : t('���� ������� �������',
                                      'Available for Registration', appState),
                              style: GoogleFonts.cairo(
                                color: isFull
                                    ? Colors.amber.shade700
                                    : Colors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: isFull
                                ? Colors.amber.withValues(alpha: 0.2)
                                : Colors.green.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            isFull
                                ? t('������ ����', 'Standby Open', appState)
                                : t('����� �����', 'Seats Available', appState),
                            style: GoogleFonts.cairo(
                              color: isFull
                                  ? Colors.amber.shade700
                                  : Colors.green.shade700,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Content
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: accent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(Icons.event, color: accent, size: 30),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? ex['name'] : ex['nameEn'],
                                style: GoogleFonts.cairo(
                                  color: text,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Icon(Icons.calendar_month,
                                      color: dim, size: 12),
                                  const SizedBox(width: 4),
                                  Text(
                                    ex['startDate'] != null
                                        ? ex['startDate']
                                            .toString()
                                            .substring(0, 10)
                                        : t('�� ���� ���', 'TBD', appState),
                                    style: GoogleFonts.cairo(
                                        color: dim, fontSize: 11),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: dim, size: 12),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      isArabic
                                          ? ex['location']
                                          : ex['locationEn'],
                                      style: GoogleFonts.cairo(
                                          color: dim, fontSize: 11),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Button
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ExhibitionRegistrationScreen(
                                isArabic: isArabic,
                                isDarkMode: isDarkMode,
                                exhibition: ex,
                              ),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFull
                              ? Colors.amber.withValues(alpha: 0.1)
                              : accent,
                          foregroundColor:
                              isFull ? Colors.amber.shade700 : Colors.black,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: isFull
                                ? BorderSide(color: Colors.amber.shade700)
                                : BorderSide.none,
                          ),
                        ),
                        child: Text(
                          isFull
                              ? t('����� �� ����� ��������',
                                  'Join Standby List', appState)
                              : t('����� ����� �����',
                                  'Register as Main Craftsman', appState),
                          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
                        ),
                      ),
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
}
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:provider/provider.dart';
// import 'package:craftgo/services/exhibitions_service.dart';
// import '../../services/api_service.dart';
// import '../../app_state.dart';

// class ExploreExhibitionsScreen extends StatefulWidget {
//   const ExploreExhibitionsScreen({super.key});

//   @override
//   State<ExploreExhibitionsScreen> createState() =>
//       _ExploreExhibitionsScreenState();
// }

// class _ExploreExhibitionsScreenState extends State<ExploreExhibitionsScreen> {
//   late Future<List<dynamic>> _exhibitionsFuture;

//   String t(String ar, String en, AppState state) => state.isArabic ? ar : en;

//   @override
//   void initState() {
//     super.initState();
//     _exhibitionsFuture = ExhibitionsService.getAllExhibitions();
//   }

//   void _refresh() {
//     setState(() {
//       _exhibitionsFuture = ExhibitionsService.getAllExhibitions();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final appState = context.watch<AppState>();
//     final isArabic = appState.isArabic;
//     final isDarkMode = appState.isDarkMode;
//     final bg = isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
//     final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
//     final text = isDarkMode ? Colors.white : Colors.black87;
//     final dim = isDarkMode ? Colors.white70 : Colors.black54;
//     final border = isDarkMode
//         ? Colors.white.withValues(alpha: 0.1)
//         : Colors.black.withValues(alpha: 0.1);
//     final accent = const Color(0xFFD4A017);

//     return Directionality(
//       textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
//       child: Scaffold(
//         backgroundColor: bg,
//         appBar: AppBar(
//           backgroundColor: surface,
//           elevation: 0,
//           leading: IconButton(
//             icon: Icon(Icons.arrow_back_ios_new, color: text, size: 20),
//             onPressed: () => Navigator.pop(context),
//           ),
//           title: Text(
//             t('������� �������', 'Explore Exhibitions', appState),
//             style: GoogleFonts.cairo(
//               color: text,
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//             ),
//           ),
//           centerTitle: true,
//           actions: [
//             IconButton(
//               icon: Icon(Icons.refresh, color: text),
//               onPressed: _refresh,
//             ),
//           ],
//         ),
//         body: Column(
//           children: [
//             // Search Bar
//             Padding(
//               padding: const EdgeInsets.all(16),
//               child: TextField(
//                 style: TextStyle(color: text),
//                 decoration: InputDecoration(
//                   hintText: t('���� �� ����� �����...',
//                       'Search nearby exhibitions...', appState),
//                   hintStyle: TextStyle(color: dim),
//                   prefixIcon: Icon(Icons.search, color: dim),
//                   filled: true,
//                   fillColor: surface,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(16),
//                     borderSide: BorderSide.none,
//                   ),
//                 ),
//               ),
//             ),

//             Expanded(
//               child: FutureBuilder<List<dynamic>>(
//                 future: _exhibitionsFuture,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return Center(
//                         child: CircularProgressIndicator(color: accent));
//                   }

//                   if (snapshot.hasError ||
//                       !snapshot.hasData ||
//                       snapshot.data!.isEmpty) {
//                     return Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.wifi_off, color: dim, size: 48),
//                           const SizedBox(height: 12),
//                           Text(
//                             t(
//                                 '�� ���� ����� ����� ������\n���� �� ����� �������',
//                                 'No exhibitions found.\nMake sure the server is running.',
//                                 appState),
//                             textAlign: TextAlign.center,
//                             style: GoogleFonts.cairo(
//                                 color: dim, fontSize: 14, height: 1.6),
//                           ),
//                           const SizedBox(height: 16),
//                           ElevatedButton.icon(
//                             onPressed: _refresh,
//                             icon: const Icon(Icons.refresh),
//                             label: Text(t('����� ��������', 'Retry', appState),
//                                 style: GoogleFonts.cairo()),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: accent,
//                               foregroundColor: Colors.black,
//                             ),
//                           ),
//                         ],
//                       ),
//                     );
//                   }

//                   final exhibitions = snapshot.data!;

//                   return ListView.builder(
//                     padding: const EdgeInsets.symmetric(horizontal: 16),
//                     itemCount: exhibitions.length,
//                     itemBuilder: (context, index) {
//                       final ex = exhibitions[index] as Map<String, dynamic>;
//                       final isFull = ex['isFull'] == true;

//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 16),
//                         decoration: BoxDecoration(
//                           color: surface,
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(color: border),
//                           boxShadow: [
//                             BoxShadow(
//                               color: Colors.black.withValues(alpha: 0.05),
//                               blurRadius: 10,
//                               offset: const Offset(0, 4),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           children: [
//                             // Card Header with Status Badge
//                             Container(
//                               padding: const EdgeInsets.all(12),
//                               decoration: BoxDecoration(
//                                 color: isFull
//                                     ? Colors.amber.withValues(alpha: 0.05)
//                                     : Colors.green.withValues(alpha: 0.05),
//                                 borderRadius: const BorderRadius.vertical(
//                                     top: Radius.circular(20)),
//                                 border:
//                                     Border(bottom: BorderSide(color: border)),
//                               ),
//                               child: Row(
//                                 mainAxisAlignment:
//                                     MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Row(
//                                     children: [
//                                       Icon(
//                                         isFull
//                                             ? Icons.hourglass_empty
//                                             : Icons.check_circle_outline,
//                                         color: isFull
//                                             ? Colors.amber.shade700
//                                             : Colors.green,
//                                         size: 16,
//                                       ),
//                                       const SizedBox(width: 6),
//                                       Text(
//                                         isFull
//                                             ? t(
//                                                 '����� - ���� ��������',
//                                                 'Full - Standby Available',
//                                                 appState)
//                                             : t(
//                                                 '���� ������� �������',
//                                                 'Available for Registration',
//                                                 appState),
//                                         style: GoogleFonts.cairo(
//                                           color: isFull
//                                               ? Colors.amber.shade700
//                                               : Colors.green,
//                                           fontWeight: FontWeight.bold,
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(
//                                         horizontal: 8, vertical: 2),
//                                     decoration: BoxDecoration(
//                                       color: isFull
//                                           ? Colors.amber.withValues(alpha: 0.2)
//                                           : Colors.green.withValues(alpha: 0.2),
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Text(
//                                       isFull
//                                           ? t('������ ����', 'Standby Open',
//                                               appState)
//                                           : t('����� �����', 'Seats Available',
//                                               appState),
//                                       style: GoogleFonts.cairo(
//                                         color: isFull
//                                             ? Colors.amber.shade700
//                                             : Colors.green.shade700,
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),

//                             // Content
//                             Padding(
//                               padding: const EdgeInsets.all(16),
//                               child: Row(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Container(
//                                     width: 60,
//                                     height: 60,
//                                     decoration: BoxDecoration(
//                                       color: accent.withValues(alpha: 0.1),
//                                       borderRadius: BorderRadius.circular(16),
//                                     ),
//                                     child: Icon(Icons.event,
//                                         color: accent, size: 30),
//                                   ),
//                                   const SizedBox(width: 16),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           ex['name']?.toString() ??
//                                               t('����', 'Exhibition', appState),
//                                           style: GoogleFonts.cairo(
//                                             color: text,
//                                             fontWeight: FontWeight.bold,
//                                             fontSize: 15,
//                                           ),
//                                         ),
//                                         const SizedBox(height: 6),
//                                         Row(
//                                           children: [
//                                             Icon(Icons.calendar_month,
//                                                 color: dim, size: 12),
//                                             const SizedBox(width: 4),
//                                             Text(
//                                               ex['startDate'] != null
//                                                   ? ex['startDate']
//                                                       .toString()
//                                                       .substring(0, 10)
//                                                   : t('�� ���� ���', 'TBD',
//                                                       appState),
//                                               style: GoogleFonts.cairo(
//                                                   color: dim, fontSize: 11),
//                                             ),
//                                           ],
//                                         ),
//                                         const SizedBox(height: 4),
//                                         Row(
//                                           children: [
//                                             Icon(Icons.location_on,
//                                                 color: dim, size: 12),
//                                             const SizedBox(width: 4),
//                                             Expanded(
//                                               child: Text(
//                                                 ex['location']?.toString() ??
//                                                     '',
//                                                 style: GoogleFonts.cairo(
//                                                     color: dim, fontSize: 11),
//                                                 overflow: TextOverflow.ellipsis,
//                                               ),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),

//                             // Action Button
//                             Padding(
//                               padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
//                               child: SizedBox(
//                                 width: double.infinity,
//                                 child: ElevatedButton(
//                                   onPressed: () => _showRegistrationDialog(
//                                       ex, isFull, appState),
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: isFull
//                                         ? Colors.amber.withValues(alpha: 0.1)
//                                         : accent,
//                                     foregroundColor: isFull
//                                         ? Colors.amber.shade700
//                                         : Colors.black,
//                                     elevation: 0,
//                                     padding: const EdgeInsets.symmetric(
//                                         vertical: 12),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(12),
//                                       side: isFull
//                                           ? BorderSide(
//                                               color: Colors.amber.shade700)
//                                           : BorderSide.none,
//                                     ),
//                                   ),
//                                   child: Text(
//                                     isFull
//                                         ? t('����� �� ����� ��������',
//                                             'Join Standby List', appState)
//                                         : t(
//                                             '����� ����� �����',
//                                             'Register as Main Craftsman',
//                                             appState),
//                                     style: GoogleFonts.cairo(
//                                         fontWeight: FontWeight.bold),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   );
//                 },
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _showRegistrationDialog(
//       Map<String, dynamic> ex, bool isFull, AppState appState) {
//     final isArabic = appState.isArabic;
//     final isDarkMode = appState.isDarkMode;
//     final text = isDarkMode ? Colors.white : Colors.black87;
//     final dim = isDarkMode ? Colors.white70 : Colors.black54;
//     final surface = isDarkMode ? const Color(0xFF1C2431) : Colors.white;
//     final accent = const Color(0xFFD4A017);

//     String t(String ar, String en) => isArabic ? ar : en;

//     showDialog(
//       context: context,
//       builder: (ctx) => Directionality(
//         textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
//         child: AlertDialog(
//           backgroundColor: surface,
//           shape:
//               RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//           title: Row(
//             children: [
//               Icon(
//                 isFull ? Icons.hourglass_empty : Icons.check_circle,
//                 color: isFull ? Colors.amber.shade700 : Colors.green,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 isFull
//                     ? t('����� ��������', 'Confirm Standby')
//                     : t('����� �������', 'Confirm Registration'),
//                 style: GoogleFonts.cairo(
//                     color: text, fontWeight: FontWeight.bold, fontSize: 18),
//               ),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               Text(
//                 isFull
//                     ? t('���� ������ �� ����� ��������. ��� ����� ��� �������� ��������� ����� ������ ��������� �������.',
//                         'You will be added to the standby list. If a main craftsman cancels, our AI will recommend you.')
//                     : t('�� ��� ����� �� ����� �������� ����� ����� ���� ��� ����� �����.',
//                         'Are you sure you want to register as a main craftsman? Your seat will be reserved immediately.'),
//                 style: GoogleFonts.cairo(color: dim, fontSize: 13, height: 1.5),
//               ),
//               if (isFull) ...[
//                 const SizedBox(height: 16),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: Colors.amber.withValues(alpha: 0.1),
//                     borderRadius: BorderRadius.circular(12),
//                     border:
//                         Border.all(color: Colors.amber.withValues(alpha: 0.3)),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(Icons.auto_awesome,
//                           color: Colors.amber.shade700, size: 16),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           t('����� ������ ��������� ������ ����� ��� ������ ������',
//                               'AI will rank you based on your rating and specialty'),
//                           style: GoogleFonts.cairo(
//                             color: Colors.amber.shade700,
//                             fontSize: 12,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(ctx),
//               child: Text(t('�����', 'Cancel'),
//                   style: GoogleFonts.cairo(color: dim)),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 Navigator.pop(ctx);
//                 final token = await ApiService.getToken();
//                 final craftsmanId = token ?? 'demo-user';
//                 final result = await ExhibitionsService.registerForExhibition(
//                   exhibitionId: ex['id'].toString(),
//                   craftsmanId: craftsmanId,
//                   craftCategory:
//                       'general', // or fetch from user's primary category
//                   boothId:
//                       'A1', // you need to select a booth; use a default or add UI
//                   boothPrice: 25.0, // default price or fetch from API
//                   hasPaid: true, // or false if payment not processed yet
//                   paymentReference:
//                       'TXN-${DateTime.now().millisecondsSinceEpoch}',
//                 );
//                 if (!mounted) return;
//                 if (result != null) {
//                   final isStandby =
//                       result['registration']?['status'] == 'standby';
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       backgroundColor: isStandby
//                           ? Colors.amber.shade700
//                           : Colors.green.shade700,
//                       behavior: SnackBarBehavior.floating,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14)),
//                       content: Text(
//                         isStandby
//                             ? t('�� ������ �� ����� ��������!',
//                                 'Added to standby list!')
//                             : t('�� ������� ����� ����� �����!',
//                                 'Registered successfully!'),
//                         style: GoogleFonts.cairo(color: Colors.white),
//                       ),
//                     ),
//                   );
//                   _refresh();
//                 } else {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(
//                       backgroundColor: Colors.red.shade700,
//                       behavior: SnackBarBehavior.floating,
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(14)),
//                       content: Text(
//                         t('��� �������. ���� ������.',
//                             'Registration failed. Please try again.'),
//                         style: GoogleFonts.cairo(color: Colors.white),
//                       ),
//                     ),
//                   );
//                 }
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: isFull ? Colors.amber.shade700 : Colors.green,
//                 foregroundColor: isFull ? Colors.black : Colors.white,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//               child: Text(t('�����', 'Confirm'),
//                   style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
