// // lib/screens/artisan/craftsman_exhibition_detail_screen.dart
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import '../../services/ai_service.dart';
// import '../exhibitions/exhibition_registration_screen.dart';

// class CraftsmanExhibitionDetailScreen extends StatefulWidget {
//   final Map<String, dynamic> exhibition;
//   final String craftsmanId;
//   final bool isArabic;
//   final bool isDarkMode;

//   const CraftsmanExhibitionDetailScreen({
//     super.key,
//     required this.exhibition,
//     required this.craftsmanId,
//     required this.isArabic,
//     required this.isDarkMode,
//   });

//   @override
//   State<CraftsmanExhibitionDetailScreen> createState() =>
//       _CraftsmanExhibitionDetailScreenState();
// }

// class _CraftsmanExhibitionDetailScreenState
//     extends State<CraftsmanExhibitionDetailScreen>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _progressController;
//   late Animation<double> _progressAnimation;

//   // ظ¤ظ¤ Language & Theme getters ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   bool get isArabic => widget.isArabic;
//   bool get isDarkMode => widget.isDarkMode;

//   // ظ¤ظ¤ Theme ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   Color get bg =>
//       isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
//   Color get surface => isDarkMode ? const Color(0xFF1C2431) : Colors.white;
//   Color get text => isDarkMode ? Colors.white : Colors.black87;
//   Color get dim => isDarkMode ? Colors.white70 : Colors.black54;
//   Color get border => isDarkMode
//       ? Colors.white.withValues(alpha: 0.1)
//       : Colors.black.withValues(alpha: 0.08);
//   Color get accent => const Color(0xFFD4A017);

//   String t(String ar, String en) => isArabic ? ar : en;

//   // ظ¤ظ¤ State ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   bool _isRegistered = false;
//   bool _isStandby = false;
//   bool _isInvited = false;
//   bool _isConfirmed = false;
//   int? _standbyRank;
//   String? _assignedBoothId;
//   double _boothPrice = 0;
//   bool _hasPaid = false;
//   bool _reportedAbsence = false;
//   String? _registrationStatus;

//   List<Map<String, dynamic>> _participants = [];

//   @override
//   void initState() {
//     super.initState();
//     _progressController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 2),
//     );
//     _progressAnimation = Tween<double>(begin: 0, end: 0.85).animate(
//       CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
//     );

//     _loadRegistrationData();

//     Future.delayed(const Duration(milliseconds: 500), () {
//       if (mounted) _progressController.forward();
//     });
//   }

//   void _loadRegistrationData() {
//     final ex = widget.exhibition;
//     _isRegistered = ex['registered'] ?? false;
//     _isInvited = ex['invited'] ?? false;
//     _isStandby = ex['standby'] ?? false;
//     _isConfirmed = ex['confirmed'] ?? false;
//     _standbyRank = ex['standbyRank'] ?? 3;
//     _assignedBoothId = ex['boothId'] ?? 'B2';
//     _boothPrice = ex['boothPrice'] ?? 35.0;
//     _hasPaid = ex['hasPaid'] ?? false;
//     _reportedAbsence = ex['reportedAbsence'] ?? false;

//     if (_isRegistered) {
//       _registrationStatus = _isConfirmed ? 'confirmed' : 'pending';
//     } else if (_isStandby) {
//       _registrationStatus = 'standby';
//     } else if (_isInvited) {
//       _registrationStatus = 'invited';
//     } else {
//       _registrationStatus = 'none';
//     }

//     _participants = [
//       {'name': '╪ث╪ص┘à╪» ╪د┘╪ص╪»╪د╪»', 'craft': '┘╪ش╪د╪▒╪ر', 'status': 'confirmed'},
//       {'name': '╪│╪د╪▒╪ر ╪د┘╪▓┘ç╪▒╪د┘┘è', 'craft': '┘à╪ش┘ê┘ç╪▒╪د╪ز', 'status': 'confirmed'},
//       {'name': '┘à╪ص┘à╪» ╪د┘╪╣┘à╪▒┘è', 'craft': '┘╪«╪د╪▒', 'status': 'confirmed'},
//       {'name': '╪▒┘è┘à ╪د┘╪«╪د┘╪»┘è', 'craft': '┘╪│┘è╪ش', 'status': 'standby'},
//       {'name': '┘┘ê╪▒ ╪د┘╪»┘è┘ ╪د┘╪│╪╣┘è╪»', 'craft': '╪▒╪│┘à', 'status': 'confirmed'},
//     ];
//   }

//   // ظ¤ظ¤ Helpers (unchanged) ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
//   String getStatusLabel(String status) {
//     switch (status) {
//       case 'confirmed':
//         return t('┘à╪ج┘â╪»', 'Confirmed');
//       case 'standby':
//         return t('╪د╪ص╪ز┘è╪د╪╖', 'Standby');
//       case 'invited':
//         return t('┘à╪»╪╣┘ê', 'Invited');
//       case 'pending':
//         return t('┘é┘è╪» ╪د┘┘à╪▒╪د╪ش╪╣╪ر', 'Pending');
//       default:
//         return t('╪║┘è╪▒ ┘à╪│╪ش┘', 'Not Registered');
//     }
//   }

//   Color getStatusColor(String status) {
//     switch (status) {
//       case 'confirmed':
//         return Colors.green;
//       case 'standby':
//         return Colors.amber;
//       case 'invited':
//         return Colors.blue;
//       case 'pending':
//         return Colors.orange;
//       default:
//         return Colors.grey;
//     }
//   }

//   IconData getStatusIcon(String status) {
//     switch (status) {
//       case 'confirmed':
//         return Icons.check_circle;
//       case 'standby':
//         return Icons.hourglass_empty;
//       case 'invited':
//         return Icons.mail_outline;
//       case 'pending':
//         return Icons.pending;
//       default:
//         return Icons.cancel_outlined;
//     }
//   }

//   void _showAbsenceDialog() {
//     String selectedReason = 'sick';
//     bool isGeneratingMessage = false;
//     String generatedMessage = '';
//     final exName =
//         isArabic ? widget.exhibition['name'] : widget.exhibition['nameEn'];

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setState) {
//             return AlertDialog(
//               backgroundColor: surface,
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(24)),
//               title: Row(
//                 children: [
//                   const Icon(Icons.warning_rounded, color: Colors.redAccent),
//                   const SizedBox(width: 8),
//                   Text(
//                     t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒', 'Report Absence'),
//                     style: GoogleFonts.cairo(
//                       color: text,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 18,
//                     ),
//                   ),
//                 ],
//               ),
//               content: SizedBox(
//                 width: double.maxFinite,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       t(
//                         '╪ز┘╪ذ┘è┘ç: ╪د┘╪ح╪ذ┘╪د╪║ ╪╣┘ ╪د┘╪║┘è╪د╪ذ ┘┘è ┘ê┘é╪ز ┘à╪ز╪ث╪«╪▒ ┘é╪» ┘è╪ج╪س╪▒ ╪│┘╪ذ╪د┘ï ╪╣┘┘ë ╪ز┘é┘è┘è┘à ╪د┘╪د┘╪ز╪▓╪د┘à ╪د┘╪«╪د╪╡ ╪ذ┘â. ╪│┘è╪ز┘à ╪ح╪▒╪│╪د┘ ╪ح╪┤╪╣╪د╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ┘╪ح┘è╪ش╪د╪» ╪ذ╪»┘è┘ ┘à┘ ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪د╪│╪ز╪«╪»╪د┘à ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è.',
//                         'Warning: Reporting absence late may negatively impact your commitment score. A notification will be sent to exhibition management to find a standby replacement using AI.',
//                       ),
//                       style: TextStyle(color: dim, fontSize: 13, height: 1.5),
//                     ),
//                     const SizedBox(height: 24),
//                     Text(
//                       t('╪│╪ذ╪ذ ╪د┘╪║┘è╪د╪ذ', 'Reason for Absence'),
//                       style: TextStyle(
//                           color: text,
//                           fontWeight: FontWeight.bold,
//                           fontSize: 16),
//                     ),
//                     const SizedBox(height: 12),
//                     Container(
//                       padding: const EdgeInsets.symmetric(horizontal: 16),
//                       decoration: BoxDecoration(
//                         color: bg,
//                         borderRadius: BorderRadius.circular(12),
//                         border: Border.all(color: border),
//                       ),
//                       child: DropdownButtonHideUnderline(
//                         child: DropdownButton<String>(
//                           value: selectedReason,
//                           isExpanded: true,
//                           dropdownColor: surface,
//                           icon: Icon(Icons.keyboard_arrow_down, color: text),
//                           items: [
//                             DropdownMenuItem(
//                               value: 'sick',
//                               child: Text(t('╪╣╪د╪▒╪╢ ╪╡╪ص┘è ┘à┘╪د╪ش╪خ', 'Sudden illness'),
//                                   style: TextStyle(color: text)),
//                             ),
//                             DropdownMenuItem(
//                               value: 'emergency',
//                               child: Text(
//                                   t('╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر', 'Family emergency'),
//                                   style: TextStyle(color: text)),
//                             ),
//                             DropdownMenuItem(
//                               value: 'transport',
//                               child: Text(
//                                   t('┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز',
//                                       'Transportation issue'),
//                                   style: TextStyle(color: text)),
//                             ),
//                             DropdownMenuItem(
//                               value: 'other',
//                               child: Text(t('╪ث╪│╪ذ╪د╪ذ ╪ث╪«╪▒┘ë', 'Other reasons'),
//                                   style: TextStyle(color: text)),
//                             ),
//                           ],
//                           onChanged: (val) {
//                             if (val != null) {
//                               setState(() => selectedReason = val);
//                             }
//                           },
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     if (generatedMessage.isEmpty && !isGeneratingMessage)
//                       Center(
//                         child: ElevatedButton.icon(
//                           onPressed: () async {
//                             setState(() => isGeneratingMessage = true);
//                             final reasonMap = {
//                               'sick':
//                                   isArabic ? '╪╕╪▒┘ ╪╡╪ص┘è ╪╖╪د╪▒╪خ' : 'sudden illness',
//                               'emergency': isArabic
//                                   ? '╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر'
//                                   : 'family emergency',
//                               'transport': isArabic
//                                   ? '┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز'
//                                   : 'transportation issue',
//                               'other': isArabic
//                                   ? '╪╕╪▒┘ê┘ ┘é╪د┘ç╪▒╪ر'
//                                   : 'unforeseen circumstances',
//                             };
//                             final reasonText =
//                                 reasonMap[selectedReason] ?? selectedReason;
//                             final aiMessage = await AiService.generateApology(
//                               craftsmanName: isArabic ? '╪د┘╪ص╪▒┘┘è' : 'Craftsman',
//                               exhibitionName: exName,
//                               reason: reasonText,
//                             );
//                             setState(() {
//                               generatedMessage = aiMessage ??
//                                   (isArabic
//                                       ? '╪د┘╪│╪د╪»╪ر ╪ح╪»╪د╪▒╪ر ┘à╪╣╪▒╪╢ $exName\n\n╪ث╪ز┘é╪»┘à ┘┘â┘à ╪ذ╪«╪د┘╪╡ ╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪╣╪»┘à ╪ز┘à┘â┘┘è ┘à┘ ╪د┘╪ص╪╢┘ê╪▒ ╪ذ╪│╪ذ╪ذ $reasonText. ╪ث╪▒╪ش┘ê ┘é╪ذ┘ê┘ ╪د╪╣╪ز╪░╪د╪▒┘è.\n\n┘à╪╣ ╪د┘╪ز╪ص┘è╪د╪ز.'
//                                       : 'Dear $exName Management,\n\nPlease accept my sincere apologies for being unable to attend due to $reasonText.\n\nBest regards.');
//                               isGeneratingMessage = false;
//                             });
//                           },
//                           icon: const Icon(Icons.auto_awesome,
//                               color: Colors.white, size: 18),
//                           label: Text(
//                             t('╪ز┘ê┘┘è╪» ╪▒╪│╪د┘╪ر ╪ذ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è',
//                                 'Generate AI Apology'),
//                             style:
//                                 GoogleFonts.cairo(fontWeight: FontWeight.bold),
//                           ),
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: Colors.purpleAccent,
//                             padding: const EdgeInsets.symmetric(
//                                 vertical: 12, horizontal: 20),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                           ),
//                         ),
//                       )
//                     else if (isGeneratingMessage)
//                       Center(
//                         child: Column(
//                           children: [
//                             const CircularProgressIndicator(
//                                 color: Colors.purpleAccent),
//                             const SizedBox(height: 12),
//                             Text(
//                               t('╪ش╪د╪▒┘è ╪╡┘è╪د╪║╪ر ╪▒╪│╪د┘╪ر ╪د╪ص╪ز╪▒╪د┘┘è╪ر...',
//                                   'Drafting professional message...'),
//                               style: TextStyle(
//                                   color: Colors.purpleAccent, fontSize: 12),
//                             ),
//                           ],
//                         ),
//                       )
//                     else
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: Colors.purpleAccent.withValues(alpha: 0.1),
//                           borderRadius: BorderRadius.circular(16),
//                           border: Border.all(
//                               color:
//                                   Colors.purpleAccent.withValues(alpha: 0.3)),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 const Icon(Icons.auto_awesome,
//                                     color: Colors.purpleAccent, size: 16),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   t('╪▒╪│╪د┘╪ر ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è ╪د┘┘à┘é╪ز╪▒╪ص╪ر',
//                                       'AI Suggested Message'),
//                                   style: TextStyle(
//                                     color: Colors.purpleAccent,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 13,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Text(
//                               generatedMessage,
//                               style: TextStyle(
//                                   color: text, height: 1.5, fontSize: 13),
//                             ),
//                           ],
//                         ),
//                       ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child:
//                       Text(t('╪ح┘╪║╪د╪ة', 'Cancel'), style: TextStyle(color: dim)),
//                 ),
//                 ElevatedButton(
//                   onPressed: generatedMessage.isEmpty
//                       ? null
//                       : () {
//                           setState(() {
//                             _reportedAbsence = true;
//                             _registrationStatus = 'none';
//                           });
//                           Navigator.pop(context);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               backgroundColor: Colors.green.shade700,
//                               behavior: SnackBarBehavior.floating,
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(14),
//                               ),
//                               content: Text(
//                                 t('╪ز┘à ╪ح╪▒╪│╪د┘ ╪د┘╪ز┘é╪▒┘è╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ╪ذ┘╪ش╪د╪ص',
//                                     'Report sent to exhibition management successfully'),
//                                 style: GoogleFonts.cairo(color: Colors.white),
//                               ),
//                             ),
//                           );
//                         },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.redAccent,
//                     disabledBackgroundColor:
//                         Colors.redAccent.withValues(alpha: 0.3),
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   child: Text(
//                     t('╪ز╪ث┘â┘è╪» ╪د┘╪║┘è╪د╪ذ', 'Confirm Absence'),
//                     style: TextStyle(
//                         color: Colors.white, fontWeight: FontWeight.bold),
//                   ),
//                 ),
//               ],
//             );
//           },
//         );
//       },
//     );
//   }

//   void _handleInviteResponse(bool accept) {
//     if (accept) {
//       setState(() {
//         _isInvited = false;
//         _isRegistered = true;
//         _registrationStatus = 'pending';
//         _isConfirmed = false;
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(t('╪ز┘à ┘é╪ذ┘ê┘ ╪د┘╪»╪╣┘ê╪ر', 'Invite accepted')),
//           backgroundColor: Colors.green,
//         ),
//       );
//     } else {
//       setState(() {
//         _isInvited = false;
//         _registrationStatus = 'none';
//       });
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(t('╪ز┘à ╪▒┘╪╢ ╪د┘╪»╪╣┘ê╪ر', 'Invite declined')),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void _contactOwner() {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text(t('╪│┘è╪ز┘à ┘╪ز╪ص ┘à╪ص╪د╪»╪س╪ر ┘à╪╣ ┘à┘╪╕┘à ╪د┘┘à╪╣╪▒╪╢',
//             'Opening chat with exhibition organizer')),
//         backgroundColor: accent,
//       ),
//     );
//   }

//   void _showTicketDialog() {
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
//                     widget.exhibition['name'] ?? 'Craft Exhibition',
//                     style: TextStyle(
//                         color: text, fontWeight: FontWeight.bold, fontSize: 16),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     '${widget.exhibition['startDate']} - ${widget.exhibition['endDate']}',
//                     style: TextStyle(color: dim, fontSize: 13),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     t('┘â╪┤┘â: $_assignedBoothId', 'Booth: $_assignedBoothId'),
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

//   @override
//   Widget build(BuildContext context) {
//     final ex = widget.exhibition;
//     final name = isArabic ? ex['name'] : ex['nameEn'];
//     final location = isArabic ? ex['location'] : ex['locationEn'];
//     final startDate = ex['startDate'] ?? '';
//     final endDate = ex['endDate'] ?? '';
//     final gradient =
//         ex['gradient'] as List<Color>? ?? [Colors.blue, Colors.green];
//     final description = ex['description'] ??
//         t(
//           '┘à╪╣╪▒╪╢ ╪ص╪▒┘┘è ┘è╪ش┘à╪╣ ┘╪«╪ذ╪ر ┘à┘ ╪د┘╪ص╪▒┘┘è┘è┘ ╪د┘┘à╪ذ╪»╪╣┘è┘.',
//           'A craft exhibition gathering the finest creative artisans.',
//         );

//     return Directionality(
//       textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
//       child: Scaffold(
//         backgroundColor: bg,
//         body: CustomScrollView(
//           slivers: [
//             SliverAppBar(
//               expandedHeight: 220,
//               pinned: true,
//               backgroundColor: surface,
//               leading: IconButton(
//                 icon: Icon(
//                   isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
//                   color: Colors.white,
//                 ),
//                 onPressed: () => Navigator.pop(context),
//               ),
//               flexibleSpace: FlexibleSpaceBar(
//                 title: Text(
//                   name,
//                   style: GoogleFonts.cairo(
//                     color: Colors.white,
//                     fontWeight: FontWeight.bold,
//                     shadows: [
//                       const Shadow(blurRadius: 4, color: Colors.black54)
//                     ],
//                   ),
//                 ),
//                 background: Container(
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: gradient,
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                   ),
//                 ),
//               ),
//               bottom: PreferredSize(
//                 preferredSize: const Size.fromHeight(40),
//                 child: Container(
//                   padding:
//                       const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   decoration: BoxDecoration(
//                     color: surface,
//                     borderRadius:
//                         const BorderRadius.vertical(top: Radius.circular(20)),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(Icons.event_available, size: 16, color: accent),
//                       const SizedBox(width: 6),
//                       Text(
//                         _registrationStatus != null
//                             ? getStatusLabel(_registrationStatus!)
//                             : t('╪║┘è╪▒ ┘à╪│╪ش┘', 'Not Registered'),
//                         style: TextStyle(
//                           color: getStatusColor(_registrationStatus ?? 'none'),
//                           fontWeight: FontWeight.bold,
//                           fontSize: 13,
//                         ),
//                       ),
//                       const Spacer(),
//                       Icon(Icons.people, size: 16, color: dim),
//                       const SizedBox(width: 4),
//                       Text(
//                         '${_participants.length}',
//                         style: TextStyle(color: dim, fontSize: 12),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//             SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildStatusCard(),
//                     const SizedBox(height: 20),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: surface,
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(color: border),
//                       ),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Row(
//                             children: [
//                               Icon(Icons.location_on, color: accent, size: 20),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   location,
//                                   style: GoogleFonts.cairo(
//                                     color: text,
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Row(
//                             children: [
//                               Icon(Icons.calendar_today, color: dim, size: 18),
//                               const SizedBox(width: 8),
//                               Text(
//                                 '$startDate - $endDate',
//                                 style: GoogleFonts.cairo(color: text),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             description,
//                             style: GoogleFonts.cairo(
//                               color: dim,
//                               height: 1.5,
//                               fontSize: 13,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     if (_assignedBoothId != null)
//                       Container(
//                         padding: const EdgeInsets.all(16),
//                         decoration: BoxDecoration(
//                           color: surface,
//                           borderRadius: BorderRadius.circular(16),
//                           border: Border.all(color: border),
//                           gradient: LinearGradient(
//                             colors: [accent.withValues(alpha: 0.05), surface],
//                             begin: Alignment.topLeft,
//                             end: Alignment.bottomRight,
//                           ),
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Icon(Icons.storefront_outlined, color: accent),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   t('┘â╪┤┘â┘è', 'My Booth'),
//                                   style: GoogleFonts.cairo(
//                                     color: text,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       t('╪▒┘é┘à ╪د┘┘â╪┤┘â', 'Booth Number'),
//                                       style:
//                                           TextStyle(color: dim, fontSize: 12),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       _assignedBoothId!,
//                                       style: GoogleFonts.cairo(
//                                         color: accent,
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 20,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                                 Column(
//                                   crossAxisAlignment: CrossAxisAlignment.end,
//                                   children: [
//                                     Text(
//                                       t('╪د┘╪│╪╣╪▒', 'Price'),
//                                       style:
//                                           TextStyle(color: dim, fontSize: 12),
//                                     ),
//                                     const SizedBox(height: 4),
//                                     Text(
//                                       '${_boothPrice.toStringAsFixed(0)} JOD',
//                                       style: GoogleFonts.cairo(
//                                         color: accent,
//                                         fontWeight: FontWeight.bold,
//                                         fontSize: 18,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Icon(
//                                   _hasPaid
//                                       ? Icons.payment
//                                       : Icons.payment_outlined,
//                                   color:
//                                       _hasPaid ? Colors.green : Colors.orange,
//                                   size: 18,
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   _hasPaid
//                                       ? t('╪ز┘à ╪د┘╪»┘╪╣', 'Paid')
//                                       : t('┘┘à ┘è╪ز┘à ╪د┘╪»┘╪╣ ╪ذ╪╣╪»', 'Not yet paid'),
//                                   style: TextStyle(
//                                     color:
//                                         _hasPaid ? Colors.green : Colors.orange,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                     const SizedBox(height: 20),
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           t('╪د┘╪ص╪▒┘┘è┘ê┘ ╪د┘┘à╪┤╪د╪▒┘â┘ê┘', 'Participating Artisans'),
//                           style: GoogleFonts.cairo(
//                             color: text,
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                         Text(
//                           '${_participants.length}',
//                           style: TextStyle(
//                               color: accent, fontWeight: FontWeight.bold),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     SizedBox(
//                       height: 80,
//                       child: ListView.separated(
//                         scrollDirection: Axis.horizontal,
//                         itemCount: _participants.length,
//                         separatorBuilder: (_, __) => const SizedBox(width: 12),
//                         itemBuilder: (context, index) {
//                           final p = _participants[index];
//                           return Column(
//                             children: [
//                               CircleAvatar(
//                                 radius: 24,
//                                 backgroundColor: accent.withValues(alpha: 0.2),
//                                 child: Text(
//                                   p['name'][0],
//                                   style: TextStyle(
//                                     color: accent,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                               const SizedBox(height: 4),
//                               Text(
//                                 p['name'],
//                                 style: TextStyle(color: dim, fontSize: 10),
//                                 overflow: TextOverflow.ellipsis,
//                               ),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             const Color(0xFF6A1B9A).withValues(alpha: 0.1),
//                             accent.withValues(alpha: 0.05),
//                           ],
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         border: Border.all(
//                           color: const Color(0xFF6A1B9A).withValues(alpha: 0.3),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Stack(
//                             alignment: Alignment.center,
//                             children: [
//                               SizedBox(
//                                 width: 70,
//                                 height: 70,
//                                 child: AnimatedBuilder(
//                                   animation: _progressAnimation,
//                                   builder: (context, child) =>
//                                       CircularProgressIndicator(
//                                     value: _progressAnimation.value,
//                                     strokeWidth: 8,
//                                     backgroundColor: surface,
//                                     color: Colors.greenAccent,
//                                   ),
//                                 ),
//                               ),
//                               AnimatedBuilder(
//                                 animation: _progressAnimation,
//                                 builder: (context, child) => Text(
//                                   '${(_progressAnimation.value * 100).toInt()}%',
//                                   style: GoogleFonts.cairo(
//                                     color: text,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 16,
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(width: 20),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   t('╪س┘é╪ر ╪د┘┘à╪╣╪▒╪╢ (AI)',
//                                       'Exhibition Trust Score'),
//                                   style: TextStyle(
//                                     color: text,
//                                     fontWeight: FontWeight.bold,
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 8),
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.check_circle,
//                                         color: Colors.greenAccent, size: 16),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       t('╪د┘┘à┘ê┘é╪╣ ┘à╪ص┘é┘é', 'Location Verified'),
//                                       style:
//                                           TextStyle(color: dim, fontSize: 12),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.check_circle,
//                                         color: Colors.greenAccent, size: 16),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       t('╪ز┘ê╪د╪▒┘è╪« ┘à┘╪╖┘é┘è╪ر', 'Dates Valid'),
//                                       style:
//                                           TextStyle(color: dim, fontSize: 12),
//                                     ),
//                                   ],
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Row(
//                                   children: [
//                                     const Icon(Icons.warning_amber_rounded,
//                                         color: Colors.amber, size: 16),
//                                     const SizedBox(width: 6),
//                                     Text(
//                                       t('┘à┘╪╕┘à ╪ش╪»┘è╪»', 'New Organizer'),
//                                       style:
//                                           TextStyle(color: dim, fontSize: 12),
//                                     ),
//                                   ],
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     if (_registrationStatus == 'invited') _buildInviteActions(),
//                     if (_registrationStatus == 'confirmed' && !_reportedAbsence)
//                       _buildConfirmedActions(),
//                     if (_registrationStatus == 'standby') _buildStandbyInfo(),
//                     if (_registrationStatus == 'none' && !_isInvited)
//                       _buildNotRegisteredActions(),
//                     const SizedBox(height: 20),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ظ¤ظ¤ Sub-widgets ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤

//   Widget _buildStatusCard() {
//     String status = _registrationStatus ?? 'none';
//     Color color = getStatusColor(status);
//     IconData icon = getStatusIcon(status);
//     String label = getStatusLabel(status);

//     String subtitle = '';
//     if (status == 'confirmed') {
//       subtitle = t(
//         '╪ز┘à ╪ز╪ث┘â┘è╪» ┘à╪┤╪د╪▒┘â╪ز┘â ┘┘è ╪د┘┘à╪╣╪▒╪╢. ┘â╪┤┘â┘â ┘à╪ص╪ش┘ê╪▓.',
//         'Your participation is confirmed. Your booth is reserved.',
//       );
//     } else if (status == 'standby') {
//       subtitle = t(
//         '╪ث┘╪ز ┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪▒┘é┘à #$_standbyRank',
//         'You are on standby list at rank #$_standbyRank',
//       );
//     } else if (status == 'invited') {
//       subtitle = t(
//         '╪ز┘┘é┘è╪ز ╪»╪╣┘ê╪ر ┘┘┘à╪┤╪د╪▒┘â╪ر. ┘è╪▒╪ش┘ë ┘é╪ذ┘ê┘ ╪ث┘ê ╪▒┘╪╢ ╪د┘╪»╪╣┘ê╪ر.',
//         'You have received an invitation. Please accept or decline.',
//       );
//     } else if (status == 'pending') {
//       subtitle = t(
//         '╪ز┘à ╪د╪│╪ز┘╪د┘à ╪╖┘╪ذ┘â╪î ╪ذ╪د┘╪ز╪╕╪د╪▒ ┘à┘ê╪د┘┘é╪ر ╪د┘┘à┘╪╕┘à.',
//         'Your request is pending organizer approval.',
//       );
//     } else {
//       subtitle = t(
//         '┘┘à ╪ز╪│╪ش┘ ┘┘è ┘ç╪░╪د ╪د┘┘à╪╣╪▒╪╢ ╪ذ╪╣╪».',
//         'You are not registered for this exhibition.',
//       );
//     }

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: surface,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(10),
//             decoration: BoxDecoration(
//               color: color.withValues(alpha: 0.15),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(icon, color: color, size: 24),
//           ),
//           const SizedBox(width: 14),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: TextStyle(
//                     color: color,
//                     fontWeight: FontWeight.bold,
//                     fontSize: 16,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   subtitle,
//                   style: TextStyle(color: dim, fontSize: 13),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildInviteActions() {
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton.icon(
//                 onPressed: () => _handleInviteResponse(false),
//                 icon: Icon(Icons.close, color: Colors.red),
//                 label: Text(
//                   t('╪▒┘╪╢', 'Decline'),
//                   style:
//                       TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//                 ),
//                 style: OutlinedButton.styleFrom(
//                   side: BorderSide(color: Colors.red),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               flex: 2,
//               child: ElevatedButton.icon(
//                 onPressed: () => _handleInviteResponse(true),
//                 icon: const Icon(Icons.check, color: Colors.black),
//                 label: Text(
//                   t('┘é╪ذ┘ê┘ ╪د┘╪»╪╣┘ê╪ر', 'Accept Invite'),
//                   style: TextStyle(
//                       color: Colors.black, fontWeight: FontWeight.bold),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: accent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         OutlinedButton.icon(
//           onPressed: _contactOwner,
//           icon: Icon(Icons.chat_outlined, color: accent),
//           label: Text(
//             t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
//             style: TextStyle(color: accent),
//           ),
//           style: OutlinedButton.styleFrom(
//             side: BorderSide(color: accent),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(14),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildConfirmedActions() {
//     return Column(
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: OutlinedButton.icon(
//                 onPressed: _showAbsenceDialog,
//                 icon: Icon(Icons.event_busy, color: Colors.redAccent),
//                 label: Text(
//                   t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒', 'Report Absence'),
//                   style: TextStyle(
//                       color: Colors.redAccent, fontWeight: FontWeight.bold),
//                 ),
//                 style: OutlinedButton.styleFrom(
//                   side: BorderSide(color: Colors.redAccent),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: ElevatedButton.icon(
//                 onPressed: _showTicketDialog,
//                 icon: Icon(Icons.qr_code, color: Colors.black),
//                 label: Text(
//                   t('╪ز╪░┘â╪▒╪ر ╪د┘╪»╪«┘ê┘', 'Entry Ticket'),
//                   style: TextStyle(
//                       color: Colors.black, fontWeight: FontWeight.bold),
//                 ),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: accent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                 ),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         OutlinedButton.icon(
//           onPressed: _contactOwner,
//           icon: Icon(Icons.chat_outlined, color: accent),
//           label: Text(
//             t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
//             style: TextStyle(color: accent),
//           ),
//           style: OutlinedButton.styleFrom(
//             side: BorderSide(color: accent),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(14),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildStandbyInfo() {
//     return Column(
//       children: [
//         Container(
//           padding: const EdgeInsets.all(16),
//           decoration: BoxDecoration(
//             color: Colors.amber.withValues(alpha: 0.08),
//             borderRadius: BorderRadius.circular(16),
//             border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
//           ),
//           child: Row(
//             children: [
//               const Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Text(
//                   t(
//                     '╪ث┘╪ز ┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪▒┘é┘à $_standbyRank. ╪ح╪░╪د ╪ث╪«┘ ╪ث╪ص╪» ╪د┘╪ص╪▒┘┘è┘è┘ ╪د┘┘à╪ج┘â╪»┘è┘ ╪ذ╪د┘╪ز╪▓╪د┘à┘ç╪î ╪│┘è╪ز┘à ╪ز╪▒┘é┘è╪ز┘â ╪ز┘┘é╪د╪خ┘è╪د┘ï ┘ê┘┘é╪د┘ï ┘╪ز╪╡┘┘è┘ ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è.',
//                     'You are on the standby list at rank $_standbyRank. If a confirmed artisan cancels, you will be promoted automatically based on AI ranking.',
//                   ),
//                   style: TextStyle(color: dim, fontSize: 13),
//                 ),
//               ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 12),
//         OutlinedButton.icon(
//           onPressed: _contactOwner,
//           icon: Icon(Icons.chat_outlined, color: accent),
//           label: Text(
//             t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
//             style: TextStyle(color: accent),
//           ),
//           style: OutlinedButton.styleFrom(
//             side: BorderSide(color: accent),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(14),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildNotRegisteredActions() {
//     return Column(
//       children: [
//         SizedBox(
//           width: double.infinity,
//           height: 48,
//           child: ElevatedButton.icon(
//             onPressed: () {
//               Navigator.push(
//                 context,
//                 MaterialPageRoute(
//                   builder: (_) => ExhibitionRegistrationScreen(
//                     isArabic: isArabic,
//                     isDarkMode: isDarkMode,
//                     exhibition: widget.exhibition,
//                   ),
//                 ),
//               ).then((result) {
//                 if (result == true) {
//                   setState(() {
//                     _registrationStatus = 'pending';
//                     _isRegistered = true;
//                   });
//                 }
//               });
//             },
//             icon: Icon(Icons.event_available, color: Colors.black),
//             label: Text(
//               t('╪ز╪│╪ش┘è┘ ╪د┘╪ت┘', 'Register Now'),
//               style:
//                   TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
//             ),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: accent,
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(14),
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(height: 12),
//         OutlinedButton.icon(
//           onPressed: _contactOwner,
//           icon: Icon(Icons.chat_outlined, color: accent),
//           label: Text(
//             t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
//             style: TextStyle(color: accent),
//           ),
//           style: OutlinedButton.styleFrom(
//             side: BorderSide(color: accent),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(14),
//             ),
//             padding: const EdgeInsets.symmetric(vertical: 14),
//           ),
//         ),
//       ],
//     );
//   }
// }
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart'; // Add this dependency: flutter pub add qr_flutter
import '../../services/ai_service.dart';
import '../../services/exhibitions_service.dart';
import '../exhibitions/exhibition_registration_screen.dart';

class CraftsmanExhibitionDetailScreen extends StatefulWidget {
  final Map<String, dynamic> exhibition;
  final String craftsmanId;
  final bool isArabic;
  final bool isDarkMode;
  final Map<String, dynamic>? registration;

  const CraftsmanExhibitionDetailScreen({
    super.key,
    required this.exhibition,
    required this.craftsmanId,
    required this.isArabic,
    required this.isDarkMode,
    this.registration,
  });

  @override
  State<CraftsmanExhibitionDetailScreen> createState() =>
      _CraftsmanExhibitionDetailScreenState();
}

class _CraftsmanExhibitionDetailScreenState
    extends State<CraftsmanExhibitionDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _progressController;
  late Animation<double> _progressAnimation;

  // ظ¤ظ¤ State from registration ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  String?
      _registrationStatus; // 'confirmed', 'standby', 'pending', 'invited', 'none'
  String? _assignedBoothId;
  double? _boothPrice;
  bool _hasPaid = false;
  bool _reportedAbsence = false;
  int? _standbyRank;

  List<Map<String, dynamic>> _participants = [];

  // ظ¤ظ¤ Theme ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  bool get isArabic => widget.isArabic;
  bool get isDarkMode => widget.isDarkMode;

  Color get bg =>
      isDarkMode ? const Color(0xFF0D1420) : const Color(0xFFF5F6F8);
  Color get surface => isDarkMode ? const Color(0xFF1C2431) : Colors.white;
  Color get text => isDarkMode ? Colors.white : Colors.black87;
  Color get dim => isDarkMode ? Colors.white70 : Colors.black54;
  Color get border => isDarkMode
      ? Colors.white.withValues(alpha: 0.1)
      : Colors.black.withValues(alpha: 0.08);
  Color get accent => const Color(0xFFD4A017);

  String t(String ar, String en) => isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _progressAnimation = Tween<double>(begin: 0, end: 0.85).animate(
      CurvedAnimation(parent: _progressController, curve: Curves.easeOutCubic),
    );

    _loadRegistrationData();

    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _progressController.forward();
    });
  }

  void _loadRegistrationData() {
    final reg = widget.registration;
    final ex = widget.exhibition;

    if (reg != null) {
      _registrationStatus = reg['status'] ?? 'none';
      _assignedBoothId = reg['boothId'];
      _boothPrice = reg['boothPrice'];
      _hasPaid = reg['hasPaid'] ?? false;
      _reportedAbsence = reg['reportedAbsence'] ?? false;
      _standbyRank = reg['standbyRank'];
    } else {
      // No registration ظô check if invited from exhibition data
      _registrationStatus = ex['invited'] == true ? 'invited' : 'none';
    }

    // Mock participants (can be static or from exhibition)
    _participants = [
      {'name': '╪ث╪ص┘à╪» ╪د┘╪ص╪»╪د╪»', 'craft': '┘╪ش╪د╪▒╪ر', 'status': 'confirmed'},
      {'name': '╪│╪د╪▒╪ر ╪د┘╪▓┘ç╪▒╪د┘┘è', 'craft': '┘à╪ش┘ê┘ç╪▒╪د╪ز', 'status': 'confirmed'},
      {'name': '┘à╪ص┘à╪» ╪د┘╪╣┘à╪▒┘è', 'craft': '┘╪«╪د╪▒', 'status': 'confirmed'},
      {'name': '╪▒┘è┘à ╪د┘╪«╪د┘╪»┘è', 'craft': '┘╪│┘è╪ش', 'status': 'standby'},
      {'name': '┘┘ê╪▒ ╪د┘╪»┘è┘ ╪د┘╪│╪╣┘è╪»', 'craft': '╪▒╪│┘à', 'status': 'confirmed'},
    ];
  }

  // ظ¤ظ¤ Helpers ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  String getStatusLabel(String status) {
    switch (status) {
      case 'confirmed':
        return t('┘à╪ج┘â╪»', 'Confirmed');
      case 'standby':
        return t('╪د╪ص╪ز┘è╪د╪╖', 'Standby');
      case 'invited':
        return t('┘à╪»╪╣┘ê', 'Invited');
      case 'pending':
        return t('┘é┘è╪» ╪د┘┘à╪▒╪د╪ش╪╣╪ر', 'Pending');
      default:
        return t('╪║┘è╪▒ ┘à╪│╪ش┘', 'Not Registered');
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'standby':
        return Colors.amber;
      case 'invited':
        return Colors.blue;
      case 'pending':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'confirmed':
        return Icons.check_circle;
      case 'standby':
        return Icons.hourglass_empty;
      case 'invited':
        return Icons.mail_outline;
      case 'pending':
        return Icons.pending;
      default:
        return Icons.cancel_outlined;
    }
  }

  // ظ¤ظ¤ Absence Report ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  void _showAbsenceDialog() {
    String selectedReason = 'sick';
    bool isGeneratingMessage = false;
    String generatedMessage = '';
    final exName =
        isArabic ? widget.exhibition['name'] : widget.exhibition['nameEn'];

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: surface,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
              title: Row(
                children: [
                  const Icon(Icons.warning_rounded, color: Colors.redAccent),
                  const SizedBox(width: 8),
                  Text(
                    t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒', 'Report Absence'),
                    style: GoogleFonts.cairo(
                      color: text,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t(
                        '╪ز┘╪ذ┘è┘ç: ╪د┘╪ح╪ذ┘╪د╪║ ╪╣┘ ╪د┘╪║┘è╪د╪ذ ┘┘è ┘ê┘é╪ز ┘à╪ز╪ث╪«╪▒ ┘é╪» ┘è╪ج╪س╪▒ ╪│┘╪ذ╪د┘ï ╪╣┘┘ë ╪ز┘é┘è┘è┘à ╪د┘╪د┘╪ز╪▓╪د┘à ╪د┘╪«╪د╪╡ ╪ذ┘â. ╪│┘è╪ز┘à ╪ح╪▒╪│╪د┘ ╪ح╪┤╪╣╪د╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ┘╪ح┘è╪ش╪د╪» ╪ذ╪»┘è┘ ┘à┘ ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪د╪│╪ز╪«╪»╪د┘à ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è.',
                        'Warning: Reporting absence late may negatively impact your commitment score. A notification will be sent to exhibition management to find a standby replacement using AI.',
                      ),
                      style: TextStyle(color: dim, fontSize: 13, height: 1.5),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      t('╪│╪ذ╪ذ ╪د┘╪║┘è╪د╪ذ', 'Reason for Absence'),
                      style: TextStyle(
                          color: text,
                          fontWeight: FontWeight.bold,
                          fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: bg,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: selectedReason,
                          isExpanded: true,
                          dropdownColor: surface,
                          icon: Icon(Icons.keyboard_arrow_down, color: text),
                          items: [
                            DropdownMenuItem(
                              value: 'sick',
                              child: Text(t('╪╣╪د╪▒╪╢ ╪╡╪ص┘è ┘à┘╪د╪ش╪خ', 'Sudden illness'),
                                  style: TextStyle(color: text)),
                            ),
                            DropdownMenuItem(
                              value: 'emergency',
                              child: Text(
                                  t('╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر', 'Family emergency'),
                                  style: TextStyle(color: text)),
                            ),
                            DropdownMenuItem(
                              value: 'transport',
                              child: Text(
                                  t('┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز',
                                      'Transportation issue'),
                                  style: TextStyle(color: text)),
                            ),
                            DropdownMenuItem(
                              value: 'other',
                              child: Text(t('╪ث╪│╪ذ╪د╪ذ ╪ث╪«╪▒┘ë', 'Other reasons'),
                                  style: TextStyle(color: text)),
                            ),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => selectedReason = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (generatedMessage.isEmpty && !isGeneratingMessage)
                      Center(
                        child: ElevatedButton.icon(
                          onPressed: () async {
                            setState(() => isGeneratingMessage = true);
                            final reasonMap = {
                              'sick':
                                  isArabic ? '╪╕╪▒┘ ╪╡╪ص┘è ╪╖╪د╪▒╪خ' : 'sudden illness',
                              'emergency': isArabic
                                  ? '╪ص╪د┘╪ر ╪╖╪د╪▒╪خ╪ر ╪╣╪د╪خ┘┘è╪ر'
                                  : 'family emergency',
                              'transport': isArabic
                                  ? '┘à╪┤┘â┘╪ر ┘┘è ╪د┘┘à┘ê╪د╪╡┘╪د╪ز'
                                  : 'transportation issue',
                              'other': isArabic
                                  ? '╪╕╪▒┘ê┘ ┘é╪د┘ç╪▒╪ر'
                                  : 'unforeseen circumstances',
                            };
                            final reasonText =
                                reasonMap[selectedReason] ?? selectedReason;
                            final aiMessage = await AiService.generateApology(
                              craftsmanName: isArabic ? '╪د┘╪ص╪▒┘┘è' : 'Craftsman',
                              exhibitionName: exName,
                              reason: reasonText,
                            );
                            setState(() {
                              generatedMessage = aiMessage ??
                                  (isArabic
                                      ? '╪د┘╪│╪د╪»╪ر ╪ح╪»╪د╪▒╪ر ┘à╪╣╪▒╪╢ $exName\n\n╪ث╪ز┘é╪»┘à ┘┘â┘à ╪ذ╪«╪د┘╪╡ ╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪╣╪»┘à ╪ز┘à┘â┘┘è ┘à┘ ╪د┘╪ص╪╢┘ê╪▒ ╪ذ╪│╪ذ╪ذ $reasonText. ╪ث╪▒╪ش┘ê ┘é╪ذ┘ê┘ ╪د╪╣╪ز╪░╪د╪▒┘è.\n\n┘à╪╣ ╪د┘╪ز╪ص┘è╪د╪ز.'
                                      : 'Dear $exName Management,\n\nPlease accept my sincere apologies for being unable to attend due to $reasonText.\n\nBest regards.');
                              isGeneratingMessage = false;
                            });
                          },
                          icon: const Icon(Icons.auto_awesome,
                              color: Colors.white, size: 18),
                          label: Text(
                            t('╪ز┘ê┘┘è╪» ╪▒╪│╪د┘╪ر ╪ذ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è',
                                'Generate AI Apology'),
                            style:
                                GoogleFonts.cairo(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.purpleAccent,
                            padding: const EdgeInsets.symmetric(
                                vertical: 12, horizontal: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      )
                    else if (isGeneratingMessage)
                      Center(
                        child: Column(
                          children: [
                            const CircularProgressIndicator(
                                color: Colors.purpleAccent),
                            const SizedBox(height: 12),
                            Text(
                              t('╪ش╪د╪▒┘è ╪╡┘è╪د╪║╪ر ╪▒╪│╪د┘╪ر ╪د╪ص╪ز╪▒╪د┘┘è╪ر...',
                                  'Drafting professional message...'),
                              style: TextStyle(
                                  color: Colors.purpleAccent, fontSize: 12),
                            ),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.purpleAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                              color:
                                  Colors.purpleAccent.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.auto_awesome,
                                    color: Colors.purpleAccent, size: 16),
                                const SizedBox(width: 8),
                                Text(
                                  t('╪▒╪│╪د┘╪ر ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è ╪د┘┘à┘é╪ز╪▒╪ص╪ر',
                                      'AI Suggested Message'),
                                  style: TextStyle(
                                    color: Colors.purpleAccent,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              generatedMessage,
                              style: TextStyle(
                                  color: text, height: 1.5, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child:
                      Text(t('╪ح┘╪║╪د╪ة', 'Cancel'), style: TextStyle(color: dim)),
                ),
                ElevatedButton(
                  onPressed: generatedMessage.isEmpty
                      ? null
                      : () async {
                          // Call reportAbsence service
                          final success =
                              await ExhibitionsService.reportAbsence(
                            exhibitionId: widget.exhibition['id'],
                            registrationId: widget.registration?['id'] ?? '',
                            reason: selectedReason,
                            apologyText: generatedMessage,
                          );
                          Navigator.pop(context);
                          if (success) {
                            setState(() {
                              _reportedAbsence = true;
                              _registrationStatus = 'none';
                            });
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.green.shade700,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                content: Text(
                                  t('╪ز┘à ╪ح╪▒╪│╪د┘ ╪د┘╪ز┘é╪▒┘è╪▒ ┘╪ح╪»╪د╪▒╪ر ╪د┘┘à╪╣╪▒╪╢ ╪ذ┘╪ش╪د╪ص',
                                      'Report sent to exhibition management successfully'),
                                  style: GoogleFonts.cairo(color: Colors.white),
                                ),
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(t('┘╪┤┘ ╪ح╪▒╪│╪د┘ ╪د┘╪ز┘é╪▒┘è╪▒',
                                    'Failed to send report')),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    disabledBackgroundColor:
                        Colors.redAccent.withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    t('╪ز╪ث┘â┘è╪» ╪د┘╪║┘è╪د╪ذ', 'Confirm Absence'),
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ظ¤ظ¤ Invite Response ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  void _handleInviteResponse(bool accept) {
    if (accept) {
      setState(() {
        _registrationStatus = 'pending';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('╪ز┘à ┘é╪ذ┘ê┘ ╪د┘╪»╪╣┘ê╪ر', 'Invite accepted')),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      setState(() {
        _registrationStatus = 'none';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('╪ز┘à ╪▒┘╪╢ ╪د┘╪»╪╣┘ê╪ر', 'Invite declined')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ظ¤ظ¤ Contact Organizer ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  void _contactOwner() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('╪│┘è╪ز┘à ┘╪ز╪ص ┘à╪ص╪د╪»╪س╪ر ┘à╪╣ ┘à┘╪╕┘à ╪د┘┘à╪╣╪▒╪╢',
            'Opening chat with exhibition organizer')),
        backgroundColor: accent,
      ),
    );
  }

  // ظ¤ظ¤ Ticket with QR Code ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  void _showTicketDialog() {
    // Build QR data from registration and exhibition
    final reg = widget.registration;
    final ex = widget.exhibition;
    final ticketData = {
      'registrationId': reg?['id'] ?? 'N/A',
      'exhibition': ex['name'],
      'craftsman': widget.craftsmanId,
      'booth': _assignedBoothId ?? 'N/A',
      'date': DateTime.now().toIso8601String(),
    };
    final jsonString = jsonEncode(ticketData);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          t('╪ز╪░┘â╪▒╪ر ╪د┘╪»╪«┘ê┘', 'Entry Ticket'),
          style: TextStyle(color: text, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: jsonString,
                    version: QrVersions.auto,
                    size: 120.0,
                    backgroundColor: Colors.white,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: Color(0xFFD4A017),
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: Color(0xFFD4A017),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    ex['name'] ?? 'Craft Exhibition',
                    style: TextStyle(
                        color: text, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${ex['startDate']} - ${ex['endDate']}',
                    style: TextStyle(color: dim, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    t('┘â╪┤┘â: $_assignedBoothId', 'Booth: $_assignedBoothId'),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.bold),
                  ),
                  if (reg != null)
                    Text(
                      'Reg: ${reg['id']}',
                      style: TextStyle(color: dim, fontSize: 10),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(t('╪ح╪║┘╪د┘é', 'Close'), style: TextStyle(color: dim)),
          ),
        ],
      ),
    );
  }

  // ظ¤ظ¤ Build ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
  @override
  Widget build(BuildContext context) {
    final ex = widget.exhibition;
    final name = isArabic ? ex['name'] : ex['nameEn'];
    final location = isArabic ? ex['location'] : ex['locationEn'];
    final startDate = ex['startDate'] ?? '';
    final endDate = ex['endDate'] ?? '';
    final gradient =
        ex['gradient'] as List<Color>? ?? [Colors.blue, Colors.green];
    final description = ex['description'] ??
        t(
          '┘à╪╣╪▒╪╢ ╪ص╪▒┘┘è ┘è╪ش┘à╪╣ ┘╪«╪ذ╪ر ┘à┘ ╪د┘╪ص╪▒┘┘è┘è┘ ╪د┘┘à╪ذ╪»╪╣┘è┘.',
          'A craft exhibition gathering the finest creative artisans.',
        );

    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: bg,
        body: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              backgroundColor: surface,
              leading: IconButton(
                icon: Icon(
                  isArabic ? Icons.arrow_forward_ios : Icons.arrow_back_ios,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  name,
                  style: GoogleFonts.cairo(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    shadows: [
                      const Shadow(blurRadius: 4, color: Colors.black54)
                    ],
                  ),
                ),
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradient,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(40),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.event_available, size: 16, color: accent),
                      const SizedBox(width: 6),
                      Text(
                        _registrationStatus != null
                            ? getStatusLabel(_registrationStatus!)
                            : t('╪║┘è╪▒ ┘à╪│╪ش┘', 'Not Registered'),
                        style: TextStyle(
                          color: getStatusColor(_registrationStatus ?? 'none'),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      Icon(Icons.people, size: 16, color: dim),
                      const SizedBox(width: 4),
                      Text(
                        '${_participants.length}',
                        style: TextStyle(color: dim, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatusCard(),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.location_on, color: accent, size: 20),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  location,
                                  style: GoogleFonts.cairo(
                                    color: text,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.calendar_today, color: dim, size: 18),
                              const SizedBox(width: 8),
                              Text(
                                '$startDate - $endDate',
                                style: GoogleFonts.cairo(color: text),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            description,
                            style: GoogleFonts.cairo(
                              color: dim,
                              height: 1.5,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ظ¤ظ¤ Booth Information ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
                    if (_assignedBoothId != null)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: surface,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: border),
                          gradient: LinearGradient(
                            colors: [accent.withValues(alpha: 0.05), surface],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.storefront_outlined, color: accent),
                                const SizedBox(width: 8),
                                Text(
                                  t('┘â╪┤┘â┘è', 'My Booth'),
                                  style: GoogleFonts.cairo(
                                    color: text,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      t('╪▒┘é┘à ╪د┘┘â╪┤┘â', 'Booth Number'),
                                      style:
                                          TextStyle(color: dim, fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _assignedBoothId!,
                                      style: GoogleFonts.cairo(
                                        color: accent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      t('╪د┘╪│╪╣╪▒', 'Price'),
                                      style:
                                          TextStyle(color: dim, fontSize: 12),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_boothPrice?.toStringAsFixed(0) ?? '0'} JOD',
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
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  _hasPaid
                                      ? Icons.payment
                                      : Icons.payment_outlined,
                                  color:
                                      _hasPaid ? Colors.green : Colors.orange,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _hasPaid
                                      ? t('╪ز┘à ╪د┘╪»┘╪╣', 'Paid')
                                      : t('┘┘à ┘è╪ز┘à ╪د┘╪»┘╪╣ ╪ذ╪╣╪»', 'Not yet paid'),
                                  style: TextStyle(
                                    color:
                                        _hasPaid ? Colors.green : Colors.orange,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 20),

                    // ظ¤ظ¤ Participants ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          t('╪د┘╪ص╪▒┘┘è┘ê┘ ╪د┘┘à╪┤╪د╪▒┘â┘ê┘', 'Participating Artisans'),
                          style: GoogleFonts.cairo(
                            color: text,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_participants.length}',
                          style: TextStyle(
                              color: accent, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: _participants.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final p = _participants[index];
                          return Column(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: accent.withValues(alpha: 0.2),
                                child: Text(
                                  p['name'][0],
                                  style: TextStyle(
                                      color: accent,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                p['name'],
                                style: TextStyle(color: dim, fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ظ¤ظ¤ AI Trust Score ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFF6A1B9A).withValues(alpha: 0.1),
                            accent.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF6A1B9A).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 70,
                                height: 70,
                                child: AnimatedBuilder(
                                  animation: _progressAnimation,
                                  builder: (context, child) =>
                                      CircularProgressIndicator(
                                    value: _progressAnimation.value,
                                    strokeWidth: 8,
                                    backgroundColor: surface,
                                    color: Colors.greenAccent,
                                  ),
                                ),
                              ),
                              AnimatedBuilder(
                                animation: _progressAnimation,
                                builder: (context, child) => Text(
                                  '${(_progressAnimation.value * 100).toInt()}%',
                                  style: GoogleFonts.cairo(
                                    color: text,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  t('╪س┘é╪ر ╪د┘┘à╪╣╪▒╪╢ (AI)',
                                      'Exhibition Trust Score'),
                                  style: TextStyle(
                                    color: text,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle,
                                        color: Colors.greenAccent, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      t('╪د┘┘à┘ê┘é╪╣ ┘à╪ص┘é┘é', 'Location Verified'),
                                      style:
                                          TextStyle(color: dim, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.check_circle,
                                        color: Colors.greenAccent, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      t('╪ز┘ê╪د╪▒┘è╪« ┘à┘╪╖┘é┘è╪ر', 'Dates Valid'),
                                      style:
                                          TextStyle(color: dim, fontSize: 12),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.warning_amber_rounded,
                                        color: Colors.amber, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      t('┘à┘╪╕┘à ╪ش╪»┘è╪»', 'New Organizer'),
                                      style:
                                          TextStyle(color: dim, fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ظ¤ظ¤ Actions ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤
                    if (_registrationStatus == 'invited') _buildInviteActions(),
                    if (_registrationStatus == 'confirmed' && !_reportedAbsence)
                      _buildConfirmedActions(),
                    if (_registrationStatus == 'standby') _buildStandbyInfo(),
                    if (_registrationStatus == 'none' &&
                        _registrationStatus != 'invited')
                      _buildNotRegisteredActions(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ظ¤ظ¤ Sub-widgets ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤ظ¤

  Widget _buildStatusCard() {
    String status = _registrationStatus ?? 'none';
    Color color = getStatusColor(status);
    IconData icon = getStatusIcon(status);
    String label = getStatusLabel(status);

    String subtitle = '';
    if (status == 'confirmed') {
      subtitle = t(
        '╪ز┘à ╪ز╪ث┘â┘è╪» ┘à╪┤╪د╪▒┘â╪ز┘â ┘┘è ╪د┘┘à╪╣╪▒╪╢. ┘â╪┤┘â┘â ┘à╪ص╪ش┘ê╪▓.',
        'Your participation is confirmed. Your booth is reserved.',
      );
    } else if (status == 'standby') {
      subtitle = t(
        '╪ث┘╪ز ┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪▒┘é┘à #$_standbyRank',
        'You are on standby list at rank #$_standbyRank',
      );
    } else if (status == 'invited') {
      subtitle = t(
        '╪ز┘┘é┘è╪ز ╪»╪╣┘ê╪ر ┘┘┘à╪┤╪د╪▒┘â╪ر. ┘è╪▒╪ش┘ë ┘é╪ذ┘ê┘ ╪ث┘ê ╪▒┘╪╢ ╪د┘╪»╪╣┘ê╪ر.',
        'You have received an invitation. Please accept or decline.',
      );
    } else if (status == 'pending') {
      subtitle = t(
        '╪ز┘à ╪د╪│╪ز┘╪د┘à ╪╖┘╪ذ┘â╪î ╪ذ╪د┘╪ز╪╕╪د╪▒ ┘à┘ê╪د┘┘é╪ر ╪د┘┘à┘╪╕┘à.',
        'Your request is pending organizer approval.',
      );
    } else {
      subtitle = t(
        '┘┘à ╪ز╪│╪ش┘ ┘┘è ┘ç╪░╪د ╪د┘┘à╪╣╪▒╪╢ ╪ذ╪╣╪».',
        'You are not registered for this exhibition.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: dim, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteActions() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _handleInviteResponse(false),
                icon: Icon(Icons.close, color: Colors.red),
                label: Text(
                  t('╪▒┘╪╢', 'Decline'),
                  style:
                      TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => _handleInviteResponse(true),
                icon: const Icon(Icons.check, color: Colors.black),
                label: Text(
                  t('┘é╪ذ┘ê┘ ╪د┘╪»╪╣┘ê╪ر', 'Accept Invite'),
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _contactOwner,
          icon: Icon(Icons.chat_outlined, color: accent),
          label: Text(
            t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
            style: TextStyle(color: accent),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmedActions() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _showAbsenceDialog,
                icon: Icon(Icons.event_busy, color: Colors.redAccent),
                label: Text(
                  t('╪د┘╪د╪╣╪ز╪░╪د╪▒ ╪╣┘ ╪د┘╪ص╪╢┘ê╪▒', 'Report Absence'),
                  style: TextStyle(
                      color: Colors.redAccent, fontWeight: FontWeight.bold),
                ),
                style: OutlinedButton.styleFrom(
                  side: BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _showTicketDialog,
                icon: Icon(Icons.qr_code, color: Colors.black),
                label: Text(
                  t('╪ز╪░┘â╪▒╪ر ╪د┘╪»╪«┘ê┘', 'Entry Ticket'),
                  style: TextStyle(
                      color: Colors.black, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: accent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _contactOwner,
          icon: Icon(Icons.chat_outlined, color: accent),
          label: Text(
            t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
            style: TextStyle(color: accent),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildStandbyInfo() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.amber.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.amber, size: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  t(
                    '╪ث┘╪ز ┘┘è ┘é╪د╪خ┘à╪ر ╪د┘╪د╪ص╪ز┘è╪د╪╖ ╪ذ╪▒┘é┘à $_standbyRank. ╪ح╪░╪د ╪ث╪«┘ ╪ث╪ص╪» ╪د┘╪ص╪▒┘┘è┘è┘ ╪د┘┘à╪ج┘â╪»┘è┘ ╪ذ╪د┘╪ز╪▓╪د┘à┘ç╪î ╪│┘è╪ز┘à ╪ز╪▒┘é┘è╪ز┘â ╪ز┘┘é╪د╪خ┘è╪د┘ï ┘ê┘┘é╪د┘ï ┘╪ز╪╡┘┘è┘ ╪د┘╪░┘â╪د╪ة ╪د┘╪د╪╡╪╖┘╪د╪╣┘è.',
                    'You are on the standby list at rank $_standbyRank. If a confirmed artisan cancels, you will be promoted automatically based on AI ranking.',
                  ),
                  style: TextStyle(color: dim, fontSize: 13),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _contactOwner,
          icon: Icon(Icons.chat_outlined, color: accent),
          label: Text(
            t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
            style: TextStyle(color: accent),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildNotRegisteredActions() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: ElevatedButton.icon(
            onPressed: () {
              // Navigate to registration screen
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ExhibitionRegistrationScreen(
                    isArabic: isArabic,
                    isDarkMode: isDarkMode,
                    exhibition: widget.exhibition,
                  ),
                ),
              ).then((result) {
                if (result == true) {
                  setState(() {
                    _registrationStatus = 'pending';
                  });
                }
              });
            },
            icon: Icon(Icons.event_available, color: Colors.black),
            label: Text(
              t('╪ز╪│╪ش┘è┘ ╪د┘╪ت┘', 'Register Now'),
              style:
                  TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: accent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _contactOwner,
          icon: Icon(Icons.chat_outlined, color: accent),
          label: Text(
            t('╪ز┘ê╪د╪╡┘ ┘à╪╣ ╪د┘┘à┘╪╕┘à', 'Contact Organizer'),
            style: TextStyle(color: accent),
          ),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accent),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
