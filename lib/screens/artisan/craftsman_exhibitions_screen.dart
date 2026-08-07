// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../services/exhibitions_service.dart';
// import '../../services/ai_service.dart';
// import '../../services/api_service.dart';
// import 'craftsman_exhibition_detail_screen.dart';

// class CraftsmanExhibitionsScreen extends StatefulWidget {
//   final bool isArabic;
//   final bool isDarkMode;

//   const CraftsmanExhibitionsScreen({
//     super.key,
//     required this.isArabic,
//     required this.isDarkMode,
//   });

//   @override
//   State<CraftsmanExhibitionsScreen> createState() =>
//       _CraftsmanExhibitionsScreenState();
// }

// class _CraftsmanExhibitionsScreenState
//     extends State<CraftsmanExhibitionsScreen> {
//   Color get bg =>
//       widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
//   Color get surface =>
//       widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
//   Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
//   Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
//   Color get border => widget.isDarkMode
//       ? Colors.white.withValues(alpha: 0.1)
//       : Colors.black.withValues(alpha: 0.1);
//   Color get accent => const Color(0xFFD4A017);

//   String t(String ar, String en) => widget.isArabic ? ar : en;

//   late Future<List<dynamic>> _myExhibitionsFuture;
//   String? _currentUserId;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserAndExhibitions();
//   }

//   Future<void> _loadUserAndExhibitions() async {
//     final token = await ApiService.getToken();
//     setState(() {
//       _currentUserId = token ?? 'demo-craftsman';
//       _myExhibitionsFuture = ExhibitionsService.getAllExhibitions();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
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
//             t('┘à╪╣╪د╪▒╪╢┘è', 'My Exhibitions'),
//             style: GoogleFonts.cairo(
//               color: text,
//               fontWeight: FontWeight.bold,
//               fontSize: 18,
//             ),
//           ),
//           centerTitle: true,
//         ),
//         body: FutureBuilder<List<dynamic>>(
//           future: _myExhibitionsFuture,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return Center(child: CircularProgressIndicator(color: accent));
//             }
//             if (snapshot.hasError ||
//                 !snapshot.hasData ||
//                 snapshot.data!.isEmpty) {
//               return Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(Icons.event_busy, color: dim, size: 64),
//                     const SizedBox(height: 16),
//                     Text(
//                       t('┘╪د ╪ز┘ê╪ش╪» ┘à╪╣╪د╪▒╪╢ ┘à╪│╪ش┘╪ر', 'No registered exhibitions'),
//                       style: GoogleFonts.cairo(
//                           color: dim,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold),
//                     ),
//                   ],
//                 ),
//               );
//             }

//             final myExhibitions = snapshot.data!;
//             return ListView.builder(
//               padding: const EdgeInsets.all(16),
//               itemCount: myExhibitions.length,
//               itemBuilder: (context, index) {
//                 final ex = myExhibitions[index] as Map<String, dynamic>;
//                 // Mocking status for demo purposes:
//                 final isConfirmed = index % 2 == 0;
//                 final standbyRank = index + 1;

//                 return GestureDetector(
//                   onTap: () {
//                     // Navigate to detail screen
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (_) => CraftsmanExhibitionDetailScreen(
//                           exhibition: ex,
//                           craftsmanId: _currentUserId ?? 'demo-craftsman',
//                           isArabic: widget.isArabic,
//                           isDarkMode: widget.isDarkMode,
//                         ),
//                       ),
//                     );
//                   },
//                   child: Container(
//                     margin: const EdgeInsets.only(bottom: 16),
//                     decoration: BoxDecoration(
//                       color: surface,
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: border),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.black.withValues(alpha: 0.05),
//                           blurRadius: 10,
//                           offset: const Offset(0, 4),
//                         ),
//                       ],
//                     ),
//                     child: Column(
//                       children: [
//                         // Header
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: isConfirmed
//                                 ? Colors.green.withValues(alpha: 0.1)
//                                 : Colors.amber.withValues(alpha: 0.1),
//                             borderRadius: const BorderRadius.vertical(
//                                 top: Radius.circular(20)),
//                           ),
//                           child: Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(10),
//                                 decoration: BoxDecoration(
//                                   color:
//                                       isConfirmed ? Colors.green : Colors.amber,
//                                   shape: BoxShape.circle,
//                                 ),
//                                 child: Icon(
//                                   isConfirmed
//                                       ? Icons.check_circle
//                                       : Icons.hourglass_empty,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                               ),
//                               const SizedBox(width: 12),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       isConfirmed
//                                           ? t('┘à╪ج┘â╪»', 'Confirmed')
//                                           : t('┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖',
//                                               'On Standby'),
//                                       style: GoogleFonts.cairo(
//                                         color: isConfirmed
//                                             ? Colors.green
//                                             : Colors.amber.shade700,
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 14,
//                                       ),
//                                     ),
//                                     if (!isConfirmed)
//                                       Text(
//                                         t('╪ز╪▒╪ز┘è╪ذ┘â ╪د┘╪ص╪د┘┘è: #$standbyRank',
//                                             'Current rank: #$standbyRank'),
//                                         style: GoogleFonts.cairo(
//                                           color: dim,
//                                           fontSize: 12,
//                                         ),
//                                       ),
//                                   ],
//                                 ),
//                               ),
//                               // Small arrow indicator to suggest tappable
//                               Icon(Icons.arrow_forward_ios,
//                                   color: dim, size: 14),
//                             ],
//                           ),
//                         ),

//                         // Content
//                         Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Icon(Icons.event, color: accent, size: 24),
//                                   const SizedBox(width: 12),
//                                   Expanded(
//                                     child: Text(
//                                       ex['name']?.toString() ??
//                                           ex['nameAr']?.toString() ??
//                                           '┘à╪╣╪▒╪╢',
//                                       style: GoogleFonts.cairo(
//                                         color: text,
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 16,
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),
//                               Row(
//                                 children: [
//                                   Icon(Icons.calendar_today,
//                                       color: dim, size: 16),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     ex['startDate'] != null
//                                         ? ex['startDate']
//                                             .toString()
//                                             .substring(0, 10)
//                                         : t('┘┘à ┘è╪ص╪»╪» ╪ذ╪╣╪»', 'TBD'),
//                                     style: GoogleFonts.cairo(
//                                         color: dim, fontSize: 13),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 8),
//                               Row(
//                                 children: [
//                                   Icon(Icons.location_on, color: dim, size: 16),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     ex['location']?.toString() ?? '',
//                                     style: GoogleFonts.cairo(
//                                         color: dim, fontSize: 13),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 20),

//                               // Quick actions (optional ظô they also exist in detail)
//                               if (isConfirmed)
//                                 Row(
//                                   children: [
//                                     Expanded(
//                                       child: OutlinedButton.icon(
//                                         onPressed: () => _showAbsenceDialog(ex),
//                                         icon: const Icon(Icons.event_busy,
//                                             size: 18),
//                                         label: Text(
//                                           t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒',
//                                               'Report Absence'),
//                                           style: GoogleFonts.cairo(
//                                               fontWeight: FontWeight.bold),
//                                         ),
//                                         style: OutlinedButton.styleFrom(
//                                           foregroundColor: Colors.redAccent,
//                                           side: const BorderSide(
//                                               color: Colors.redAccent),
//                                           padding: const EdgeInsets.symmetric(
//                                               vertical: 12),
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius:
//                                                 BorderRadius.circular(12),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                     const SizedBox(width: 12),
//                                     Expanded(
//                                       child: ElevatedButton.icon(
//                                         onPressed: () {
//                                           // Show ticket (could navigate to detail or show dialog)
//                                           _showTicketDialog(ex);
//                                         },
//                                         icon:
//                                             const Icon(Icons.qr_code, size: 18),
//                                         label: Text(
//                                           t('╪ز╪░┘â╪▒╪ر ╪د┘╪»╪«┘ê┘', 'Entry Ticket'),
//                                           style: GoogleFonts.cairo(
//                                               fontWeight: FontWeight.bold),
//                                         ),
//                                         style: ElevatedButton.styleFrom(
//                                           backgroundColor: accent,
//                                           foregroundColor: Colors.black,
//                                           elevation: 0,
//                                           padding: const EdgeInsets.symmetric(
//                                               vertical: 12),
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius:
//                                                 BorderRadius.circular(12),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 );
//               },
//             );
//           },
//         ),
//       ),
//     );
//   }

//   // ظ¤ظ¤ Absence Dialog (unchanged) ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   void _showAbsenceDialog(Map<String, dynamic> exhibition) {
//     String selectedReason = 'sick';
//     bool isGeneratingMessage = false;
//     String generatedMessage = '';

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return Directionality(
//               textDirection:
//                   widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
//               child: AlertDialog(
//                 backgroundColor: surface,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(24)),
//                 title: Row(
//                   children: [
//                     const Icon(Icons.warning_rounded, color: Colors.redAccent),
//                     const SizedBox(width: 8),
//                     Text(
//                       t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒', 'Report Absence'),
//                       style: GoogleFonts.cairo(
//                         color: text,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 18,
//                       ),
//                     ),
//                   ],
//                 ),
//                 content: SizedBox(
//                   width: double.maxFinite,
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         t(
//                           '╪ز┘╪ذ┘è┘ç: ╪د┘╪ح╪ذ┘╪د╪║ ╪╣┘ ╪د┘╪║┘è╪د╪ذ ┘┘è ┘ê┘é╪ز ┘à╪ز╪ث╪«╪▒ ┘é╪» ┘è╪ج╪س╪▒ ╪│┘╪ذ╪د┘ï ╪╣┘┘ë ╪ز┘é┘è┘è┘à ╪د┘╪د┘╪ز╪▓╪د┘à ╪د┘╪«╪د╪╡ ╪ذ┘â. ╪│┘è╪ز┘à ╪ح╪▒╪│╪د┘ ╪ح╪┤╪╣╪د╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ┘╪ح┘è╪ش╪د╪» ╪ذ╪»┘è┘ ┘à┘ ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪د╪│╪ز╪«╪»╪د┘à ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è.',
//                           'Warning: Reporting absence late may negatively impact your commitment score. A notification will be sent to exhibition management to find a standby replacement using AI.',
//                         ),
//                         style: GoogleFonts.cairo(
//                             color: dim, fontSize: 13, height: 1.5),
//                       ),
//                       const SizedBox(height: 24),
//                       Text(
//                         t('╪│╪ذ╪ذ ╪د┘╪║┘è╪د╪ذ', 'Reason for Absence'),
//                         style: GoogleFonts.cairo(
//                           color: text,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16,
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       // Reasons Dropdown
//                       Container(
//                         padding: const EdgeInsets.symmetric(horizontal: 16),
//                         decoration: BoxDecoration(
//                           color: bg,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(color: border),
//                         ),
//                         child: DropdownButtonHideUnderline(
//                           child: DropdownButton<String>(
//                             value: selectedReason,
//                             isExpanded: true,
//                             dropdownColor: surface,
//                             icon: Icon(Icons.keyboard_arrow_down, color: text),
//                             items: [
//                               DropdownMenuItem(
//                                   value: 'sick',
//                                   child: Text(
//                                       t('╪╣╪د╪▒╪╢ ╪╡╪ص┘è ┘à┘╪د╪ش╪خ', 'Sudden illness'),
//                                       style: TextStyle(color: text))),
//                               DropdownMenuItem(
//                                   value: 'emergency',
//                                   child: Text(
//                                       t('╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر',
//                                           'Family emergency'),
//                                       style: TextStyle(color: text))),
//                               DropdownMenuItem(
//                                   value: 'transport',
//                                   child: Text(
//                                       t('┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز/╪د┘╪│┘è╪د╪▒╪ر',
//                                           'Transportation issue'),
//                                       style: TextStyle(color: text))),
//                               DropdownMenuItem(
//                                   value: 'other',
//                                   child: Text(t('╪ث╪│╪ذ╪د╪ذ ╪ث╪«╪▒┘ë', 'Other reasons'),
//                                       style: TextStyle(color: text))),
//                             ],
//                             onChanged: (val) {
//                               if (val != null) {
//                                 setState(() => selectedReason = val);
//                               }
//                             },
//                           ),
//                         ),
//                       ),

//                       const SizedBox(height: 24),

//                       // AI Message Generation Section
//                       if (generatedMessage.isEmpty && !isGeneratingMessage)
//                         Center(
//                           child: ElevatedButton.icon(
//                             onPressed: () async {
//                               setState(() => isGeneratingMessage = true);

//                               final reasonMap = {
//                                 'sick': widget.isArabic
//                                     ? '╪╕╪▒┘ ╪╡╪ص┘è ╪╖╪د╪▒╪خ'
//                                     : 'sudden illness',
//                                 'emergency': widget.isArabic
//                                     ? '╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر'
//                                     : 'family emergency',
//                                 'transport': widget.isArabic
//                                     ? '┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز'
//                                     : 'transportation issue',
//                                 'other': widget.isArabic
//                                     ? '╪╕╪▒┘ê┘ ┘é╪د┘ç╪▒╪ر'
//                                     : 'unforeseen circumstances',
//                               };
//                               final reasonText =
//                                   reasonMap[selectedReason] ?? selectedReason;
//                               final exName = exhibition['name']?.toString() ??
//                                   exhibition['nameAr']?.toString() ??
//                                   '╪د┘┘à╪╣╪▒╪╢';

//                               final aiMessage = await AiService.generateApology(
//                                 craftsmanName:
//                                     widget.isArabic ? '╪د┘╪ص╪▒┘┘è' : 'Craftsman',
//                                 exhibitionName: exName,
//                                 reason: reasonText,
//                               );

//                               setState(() {
//                                 generatedMessage = aiMessage ??
//                                     (widget.isArabic
//                                         ? '╪د┘╪│╪د╪»╪ر ╪ح╪»╪د╪▒╪ر ┘à╪╣╪▒╪╢ $exName\n\n╪ث╪ز┘é╪»┘à ┘┘â┘à ╪ذ╪«╪د┘╪╡ ╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪╣╪»┘à ╪ز┘à┘â┘┘è ┘à┘ ╪د┘╪ص╪╢┘ê╪▒ ╪ذ╪│╪ذ╪ذ $reasonText. ╪ث╪▒╪ش┘ê ┘é╪ذ┘ê┘ ╪د╪╣╪ز╪░╪د╪▒┘è.\n\n┘à╪╣ ╪د┘╪ز╪ص┘è╪د╪ز.'
//                                         : 'Dear $exName Management,\n\nPlease accept my sincere apologies for being unable to attend due to $reasonText.\n\nBest regards.');
//                                 isGeneratingMessage = false;
//                               });
//                             },
//                             icon: const Icon(Icons.auto_awesome,
//                                 color: Colors.white, size: 18),
//                             label: Text(
//                               t('╪ز┘ê┘┘è╪» ╪▒╪│╪د┘╪ر ╪ذ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è',
//                                   'Generate AI Apology'),
//                               style: GoogleFonts.cairo(
//                                   fontWeight: FontWeight.bold),
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: Colors.purpleAccent,
//                               padding: const EdgeInsets.symmetric(
//                                   vertical: 12, horizontal: 20),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                             ),
//                           ),
//                         )
//                       else if (isGeneratingMessage)
//                         Center(
//                           child: Column(
//                             children: [
//                               const CircularProgressIndicator(
//                                   color: Colors.purpleAccent),
//                               const SizedBox(height: 12),
//                               Text(
//                                 t('╪ش╪د╪▒┘è ╪╡┘è╪د╪║╪ر ╪▒╪│╪د┘╪ر ╪د╪ص╪ز╪▒╪د┘┘è╪ر...',
//                                     'Drafting professional message...'),
//                                 style: GoogleFonts.cairo(
//                                     color: Colors.purpleAccent, fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         )
//                       else
//                         Container(
//                           padding: const EdgeInsets.all(16),
//                           decoration: BoxDecoration(
//                             color: Colors.purpleAccent.withValues(alpha: 0.1),
//                             borderRadius: BorderRadius.circular(16),
//                             border: Border.all(
//                                 color:
//                                     Colors.purpleAccent.withValues(alpha: 0.3)),
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   const Icon(Icons.auto_awesome,
//                                       color: Colors.purpleAccent, size: 16),
//                                   const SizedBox(width: 8),
//                                   Text(
//                                     t('╪▒╪│╪د┘╪ر ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è ╪د┘┘à┘┘é╪ز╪▒╪ص╪ر',
//                                         'AI Suggested Message'),
//                                     style: GoogleFonts.cairo(
//                                       color: Colors.purpleAccent,
//                                       fontWeight: FontWeight.bold,
//                                       fontSize: 13,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),
//                               Text(
//                                 generatedMessage,
//                                 style: GoogleFonts.cairo(
//                                     color: text, height: 1.5, fontSize: 13),
//                               ),
//                             ],
//                           ),
//                         ),
//                     ],
//                   ),
//                 ),
//                 actions: [
//                   TextButton(
//                     onPressed: () => Navigator.pop(context),
//                     child: Text(t('╪ح┘╪║╪د╪ة', 'Cancel'),
//                         style: GoogleFonts.cairo(color: dim)),
//                   ),
//                   ElevatedButton(
//                     onPressed: generatedMessage.isEmpty
//                         ? null
//                         : () {
//                             Navigator.pop(context);
//                             ScaffoldMessenger.of(context).showSnackBar(
//                               SnackBar(
//                                 backgroundColor: Colors.green.shade700,
//                                 behavior: SnackBarBehavior.floating,
//                                 shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(14)),
//                                 content: Text(
//                                   t('╪ز┘à ╪ح╪▒╪│╪د┘ ╪د┘╪ز┘é╪▒┘è╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ╪ذ┘╪ش╪د╪ص',
//                                       'Report sent to exhibition management successfully'),
//                                   style: GoogleFonts.cairo(color: Colors.white),
//                                 ),
//                               ),
//                             );
//                           },
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: Colors.redAccent,
//                       disabledBackgroundColor:
//                           Colors.redAccent.withValues(alpha: 0.3),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     child: Text(
//                       t('╪ز╪ث┘â┘è╪» ╪د┘╪║┘è╪د╪ذ', 'Confirm Absence'),
//                       style: GoogleFonts.cairo(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   // ظ¤ظ¤ Ticket Dialog (quick preview) ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   void _showTicketDialog(Map<String, dynamic> ex) {
//     showDialog(
//       context: context,
//       builder: (ctx) => AlertDialog(
//         backgroundColor: surface,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//         title: Text(
//           t('╪ز╪░┘â╪▒╪ر ╪د┘╪»╪«┘ê┘', 'Entry Ticket'),
//           style: TextStyle(color: text, fontWeight: FontWeight.bold),
//         ),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(20),
//               decoration: BoxDecoration(
//                 color: accent.withValues(alpha: 0.05),
//                 borderRadius: BorderRadius.circular(16),
//                 border: Border.all(color: accent.withValues(alpha: 0.3)),
//               ),
//               child: Column(
//                 children: [
//                   const Icon(Icons.qr_code,
//                       size: 120, color: Color(0xFFD4A017)),
//                   const SizedBox(height: 16),
//                   Text(
//                     ex['name']?.toString() ?? 'Craft Exhibition',
//                     style: TextStyle(
//                         color: text, fontWeight: FontWeight.bold, fontSize: 16),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     '${ex['startDate']} - ${ex['endDate']}',
//                     style: TextStyle(color: dim, fontSize: 13),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     t('┘â╪┤┘â: B2', 'Booth: B2'), // placeholder
//                     style:
//                         TextStyle(color: accent, fontWeight: FontWeight.bold),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(ctx),
//             child: Text(t('╪ح╪║┘╪د┘é', 'Close'), style: TextStyle(color: dim)),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/exhibitions_service.dart';
import '../../services/ai_service.dart';
import 'craftsman_exhibition_detail_screen.dart';

class CraftsmanExhibitionsScreen extends StatefulWidget {
  final bool isArabic;
  final bool isDarkMode;
  final String craftsmanId;

  const CraftsmanExhibitionsScreen({
    super.key,
    required this.isArabic,
    required this.isDarkMode,
    required this.craftsmanId,
  });

  @override
  State<CraftsmanExhibitionsScreen> createState() =>
      _CraftsmanExhibitionsScreenState();
}

class _CraftsmanExhibitionsScreenState
    extends State<CraftsmanExhibitionsScreen> {
  Color get bg =>
      widget.isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface =>
      widget.isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => widget.isDarkMode ? Colors.white : Colors.black87;
  Color get dim => widget.isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => widget.isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.1);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => widget.isArabic ? ar : en;

  List<Map<String, dynamic>> _registrations = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRegistrations();
  }

  Future<void> _loadRegistrations() async {
    setState(() => _isLoading = true);
    final regs =
        await ExhibitionsService.getCraftsmanRegistrations(widget.craftsmanId);
    setState(() {
      _registrations = regs.map((e) => Map<String, dynamic>.from(e as Map)).toList();
      _isLoading = false;
    });
  }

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
            icon: Icon(Icons.arrow_back_ios_new, color: text, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            t('┘à╪╣╪د╪▒╪╢┘è', 'My Exhibitions'),
            style: GoogleFonts.cairo(
              color: text,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          centerTitle: true,
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator(color: accent))
            : _registrations.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy, color: dim, size: 64),
                        const SizedBox(height: 16),
                        Text(
                          t('┘╪د ╪ز┘ê╪ش╪» ┘à╪╣╪د╪▒╪╢ ┘à╪│╪ش┘╪ر', 'No registered exhibitions'),
                          style: GoogleFonts.cairo(
                              color: dim,
                              fontSize: 16,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _registrations.length,
                    itemBuilder: (context, index) {
                      final reg = _registrations[index];
                      final ex = reg['Exhibition'] as Map<String, dynamic>;
                      final status = reg['status'];
                      final isConfirmed = status == 'confirmed';
                      final standbyRank = reg['standbyRank'];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CraftsmanExhibitionDetailScreen(
                                exhibition: ex,
                                craftsmanId: widget.craftsmanId,
                                isArabic: widget.isArabic,
                                isDarkMode: widget.isDarkMode,
                                registration: reg,
                              ),
                            ),
                          ).then((_) => _loadRegistrations());
                        },
                        child: Container(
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
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isConfirmed
                                      ? Colors.green.withValues(alpha: 0.1)
                                      : status == 'standby'
                                          ? Colors.amber.withValues(alpha: 0.1)
                                          : Colors.blue.withValues(alpha: 0.1),
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(20)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isConfirmed
                                            ? Colors.green
                                            : status == 'standby'
                                                ? Colors.amber
                                                : Colors.blue,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isConfirmed
                                            ? Icons.check_circle
                                            : status == 'standby'
                                                ? Icons.hourglass_empty
                                                : Icons.pending,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            isConfirmed
                                                ? t('┘à╪ج┘â╪»', 'Confirmed')
                                                : status == 'standby'
                                                    ? t('┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖',
                                                        'On Standby')
                                                    : t('┘é┘è╪» ╪د┘┘à╪▒╪د╪ش╪╣╪ر',
                                                        'Pending'),
                                            style: GoogleFonts.cairo(
                                              color: isConfirmed
                                                  ? Colors.green
                                                  : status == 'standby'
                                                      ? Colors.amber.shade700
                                                      : Colors.blue,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                          if (status == 'standby' &&
                                              standbyRank != null)
                                            Text(
                                              t('╪ز╪▒╪ز┘è╪ذ┘â ╪د┘╪ص╪د┘┘è: #$standbyRank',
                                                  'Current rank: #$standbyRank'),
                                              style: GoogleFonts.cairo(
                                                color: dim,
                                                fontSize: 12,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    Icon(Icons.arrow_forward_ios,
                                        color: dim, size: 14),
                                  ],
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.event,
                                            color: accent, size: 24),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Text(
                                            ex['name']?.toString() ?? '',
                                            style: GoogleFonts.cairo(
                                              color: text,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Icon(Icons.calendar_today,
                                            color: dim, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${ex['startDate']} - ${ex['endDate']}',
                                          style: GoogleFonts.cairo(
                                              color: dim, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Icon(Icons.location_on,
                                            color: dim, size: 16),
                                        const SizedBox(width: 8),
                                        Text(
                                          widget.isArabic
                                              ? ex['location']
                                              : ex['locationEn'],
                                          style: GoogleFonts.cairo(
                                              color: dim, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
