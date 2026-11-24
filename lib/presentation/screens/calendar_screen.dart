// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'dart:math' as math;
// import 'package:intl/intl.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
//
// import '../../main.dart';
// import '../../services/cycle_service.dart';
// import 'home_screen.dart';
// import 'chatbot_screen.dart';
// import 'profile_screen.dart';
//
// class CalendarScreen extends StatefulWidget {
//   final ValueChanged<int>? onTabChanged;
//   const CalendarScreen({super.key, this.onTabChanged});
//
//   @override
//   State<CalendarScreen> createState() => _CalendarScreenState();
// }
//
// class _CalendarScreenState extends State<CalendarScreen> {
//   final int _currentTab = 1;
//   DateTime _focusedMonth = DateTime.now();
//   DateTime _selectedDate = DateTime.now();
//   bool _isLogging = false;
//
//   final List<String> _weekLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
//
//   Future<void> _handleLogPeriod() async {
//     final DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2020),
//       lastDate: DateTime.now().add(const Duration(days: 365)),
//       builder: (context, child) {
//         final bool isDark = appThemeNotifier.value == ThemeMode.dark;
//         return Theme(
//           data: isDark
//               ? ThemeData.dark().copyWith(
//                   colorScheme: const ColorScheme.dark(
//                     primary: Color(0xFF805253),
//                     surface: Color(0xFF1F1F23),
//                   ),
//                 )
//               : ThemeData.light().copyWith(
//                   colorScheme: const ColorScheme.light(
//                     primary: Color(0xFF805253),
//                   ),
//                 ),
//           child: child!,
//         );
//       },
//     );
//
//     if (pickedDate != null) {
//       setState(() => _isLogging = true);
//       try {
//         await CycleService.logPeriodStart(pickedDate);
//         if (mounted) {
//           setState(() {
//             _selectedDate = pickedDate;
//           });
//
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text(
//                 'Period logged for ${DateFormat('MMM d, yyyy').format(pickedDate)}',
//                 style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
//               ),
//               backgroundColor: const Color(0xFF805253),
//               behavior: SnackBarBehavior.floating,
//             ),
//           );
//         }
//       } catch (e) {
//         debugPrint("Error logging period date: $e");
//       } finally {
//         if (mounted) {
//           setState(() => _isLogging = false);
//         }
//       }
//     }
//   }
//
//   int _getDaysInMonth(DateTime date) {
//     return DateTime(date.year, date.month + 1, 0).day;
//   }
//
//   int _getFirstDayOffset(DateTime date) {
//     int weekday = DateTime(date.year, date.month, 1).weekday;
//     return weekday - 1;
//   }
//
//   void _changeMonth(int step) {
//     setState(() {
//       _focusedMonth = DateTime(_focusedMonth.year, _focusedMonth.month + step);
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ValueListenableBuilder<ThemeMode>(
//       valueListenable: appThemeNotifier,
//       builder: (context, themeMode, child) {
//         final bool isDark = themeMode == ThemeMode.dark;
//         final Color surfaceBg = isDark ? const Color(0xFF121214) : const Color(0xFFFAF9FF);
//         final Color containerBg = isDark ? const Color(0xFF1F1F23) : Colors.white;
//         final Color primaryText = isDark ? Colors.white : const Color(0xFF1A1B20);
//         final Color secondaryText = isDark ? const Color(0xFF9295AB) : const Color(0xFF6C5A58);
//         final Color borderClr = isDark ? const Color(0xFF2B2B30) : const Color(0xFFEEEDF3);
//
//         return StreamBuilder<User?>(
//           stream: FirebaseAuth.instance.authStateChanges(),
//           builder: (context, authSnapshot) {
//             final User? currentUser = authSnapshot.data;
//             final String uid = currentUser?.uid ?? '';
//
//             if (uid.isEmpty) {
//               return Scaffold(
//                 backgroundColor: surfaceBg,
//                 body: const Center(child: CircularProgressIndicator(color: Color(0xFF805253))),
//               );
//             }
//
//             return Scaffold(
//               backgroundColor: surfaceBg,
//               body: SafeArea(
//                 child: StreamBuilder<DocumentSnapshot>(
//                   key: ValueKey(uid), // Forces stream refresh per active user UID
//                   stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
//                   builder: (context, snapshot) {
//                     DateTime? lastPeriodStart;
//
//                     if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
//                       final data = snapshot.data!.data() as Map<String, dynamic>?;
//                       if (data != null) {
//                         if (data['cycle'] != null && data['cycle']['lastPeriodDate'] != null) {
//                           final dynamic rawDate = data['cycle']['lastPeriodDate'];
//                           if (rawDate is Timestamp) {
//                             lastPeriodStart = rawDate.toDate();
//                           }
//                         }
//                       }
//                     }
//
//                     final int daysInMonth = _getDaysInMonth(_focusedMonth);
//                     final int prefixOffset = _getFirstDayOffset(_focusedMonth);
//                     final int totalCells = daysInMonth + prefixOffset;
//
//                     final bool hasLoggedPeriod = lastPeriodStart != null;
//
//                     final int currentCycleDay = hasLoggedPeriod
//                         ? CycleService.getCurrentCycleDay(lastPeriodStart!)
//                         : 0;
//                     final String currentPhase = hasLoggedPeriod
//                         ? CycleService.getPhaseForDay(currentCycleDay)
//                         : 'Log Dates\nFirst';
//                     final Color todayPhaseColor = hasLoggedPeriod
//                         ? CycleService.getPhaseColor(currentCycleDay)
//                         : const Color(0xFF805253);
//                     final String energyMetric = hasLoggedPeriod
//                         ? CycleService.getEnergyStatus(currentCycleDay)
//                         : 'Pending Data';
//                     final int daysUntilNext = hasLoggedPeriod
//                         ? CycleService.getDaysUntilNextPeriod(lastPeriodStart!)
//                         : 0;
//
//                     final List<Map<String, dynamic>> metricCards = [
//                       {'icon': Icons.calendar_today_rounded, 'title': 'Next Period', 'value': hasLoggedPeriod ? '$daysUntilNext Days' : '--'},
//                       {'icon': Icons.wb_sunny_outlined, 'title': 'Fertility', 'value': hasLoggedPeriod ? ((currentCycleDay >= 12 && currentCycleDay <= 16) ? 'High' : 'Low') : '--'},
//                       {'icon': Icons.bolt_rounded, 'title': 'Energy', 'value': hasLoggedPeriod ? energyMetric : '--'},
//                       {'icon': Icons.face_rounded, 'title': 'Mood', 'value': hasLoggedPeriod ? (currentCycleDay <= 5 ? 'Sensitive' : 'Calm') : '--'},
//                     ];
//
//                     final DateTime todayDate = DateTime.now();
//
//                     return Column(
//                       children: [
//                         // 1. Header Area
//                         Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
//                           child: Align(
//                             alignment: Alignment.centerLeft,
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   'Today is ${DateFormat('MMMM d').format(DateTime.now())}',
//                                   style: GoogleFonts.plusJakartaSans(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w500,
//                                     color: secondaryText,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   'Your Cycle Today',
//                                   style: GoogleFonts.literata(
//                                     fontSize: 32,
//                                     fontWeight: FontWeight.w600,
//                                     color: primaryText,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // 2. Main Scrollable Panel Canvas
//                         Expanded(
//                           child: SingleChildScrollView(
//                             padding: const EdgeInsets.symmetric(horizontal: 20.0),
//                             child: Column(
//                               children: [
//                                 // Unlogged Alert Banner
//                                 if (!hasLoggedPeriod) ...[
//                                   Container(
//                                     width: double.infinity,
//                                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                                     margin: const EdgeInsets.only(bottom: 16),
//                                     decoration: BoxDecoration(
//                                       color: const Color(0xFF805253).withOpacity(0.12),
//                                       borderRadius: BorderRadius.circular(16),
//                                       border: Border.all(color: const Color(0xFF805253).withOpacity(0.3)),
//                                     ),
//                                     child: Row(
//                                       children: [
//                                         const Icon(Icons.info_outline_rounded, color: Color(0xFF805253), size: 20),
//                                         const SizedBox(width: 10),
//                                         Expanded(
//                                           child: Text(
//                                             'Please log your last period start date below to track your cycle & predictions.',
//                                             style: GoogleFonts.plusJakartaSans(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.w600,
//                                               color: isDark ? Colors.white : const Color(0xFF544242),
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ],
//
//                                 // 3. Circular Dynamic Cycle Progress Ring
//                                 Container(
//                                   width: double.infinity,
//                                   padding: const EdgeInsets.all(32.0),
//                                   decoration: BoxDecoration(
//                                     color: containerBg,
//                                     borderRadius: BorderRadius.circular(32.0),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.04),
//                                         blurRadius: 24.0,
//                                         offset: const Offset(0, 8),
//                                       ),
//                                     ],
//                                   ),
//                                   child: Center(
//                                     child: SizedBox(
//                                       width: 210,
//                                       height: 210,
//                                       child: Stack(
//                                         alignment: Alignment.center,
//                                         children: [
//                                           CustomPaint(
//                                             size: const Size(210, 210),
//                                             painter: _MultiPhaseHaloPainter(
//                                               isDark: isDark,
//                                               cycleDay: currentCycleDay,
//                                               hasLogged: hasLoggedPeriod,
//                                             ),
//                                           ),
//                                           Column(
//                                             mainAxisAlignment: MainAxisAlignment.center,
//                                             children: [
//                                               Text(
//                                                 hasLoggedPeriod ? 'DAY $currentCycleDay' : 'WELCOME',
//                                                 style: GoogleFonts.plusJakartaSans(
//                                                   fontSize: 14,
//                                                   fontWeight: FontWeight.w700,
//                                                   letterSpacing: 0.05,
//                                                   color: const Color(0xFF9295AB),
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 2),
//                                               Text(
//                                                 currentPhase,
//                                                 textAlign: TextAlign.center,
//                                                 style: GoogleFonts.literata(
//                                                   fontSize: 24,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: primaryText,
//                                                   height: 1.2,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 10),
//                                               Container(
//                                                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                                                 decoration: BoxDecoration(
//                                                   color: surfaceBg,
//                                                   borderRadius: BorderRadius.circular(9999),
//                                                   border: Border.all(color: borderClr, width: 1),
//                                                 ),
//                                                 child: Text(
//                                                   energyMetric,
//                                                   style: GoogleFonts.plusJakartaSans(
//                                                     fontSize: 12,
//                                                     fontWeight: FontWeight.w600,
//                                                     color: const Color(0xFF805253),
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 20),
//
//                                 // 4. Dynamic Metric Cards Grid
//                                 GridView.builder(
//                                   shrinkWrap: true,
//                                   physics: const NeverScrollableScrollPhysics(),
//                                   itemCount: metricCards.length,
//                                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                     crossAxisCount: 2,
//                                     crossAxisSpacing: 16,
//                                     mainAxisSpacing: 16,
//                                     childAspectRatio: 1.4,
//                                   ),
//                                   itemBuilder: (context, index) {
//                                     final card = metricCards[index];
//                                     return Container(
//                                       padding: const EdgeInsets.all(16.0),
//                                       decoration: BoxDecoration(
//                                         color: containerBg,
//                                         borderRadius: BorderRadius.circular(24.0),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.04),
//                                             blurRadius: 16.0,
//                                             offset: const Offset(0, 6),
//                                           ),
//                                         ],
//                                       ),
//                                       child: Column(
//                                         crossAxisAlignment: CrossAxisAlignment.start,
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           Icon(card['icon'], color: const Color(0xFF805253), size: 24),
//                                           Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 card['title'],
//                                                 style: GoogleFonts.plusJakartaSans(
//                                                   fontSize: 12,
//                                                   fontWeight: FontWeight.w500,
//                                                   color: const Color(0xFF9295AB),
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 2),
//                                               Text(
//                                                 card['value'],
//                                                 style: GoogleFonts.plusJakartaSans(
//                                                   fontSize: 16,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: primaryText,
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ],
//                                       ),
//                                     );
//                                   },
//                                 ),
//                                 const SizedBox(height: 20),
//
//                                 // 5. Interactive Calendar View Card
//                                 Container(
//                                   width: double.infinity,
//                                   padding: const EdgeInsets.all(24.0),
//                                   decoration: BoxDecoration(
//                                     color: containerBg,
//                                     borderRadius: BorderRadius.circular(28.0),
//                                     boxShadow: [
//                                       BoxShadow(
//                                         color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.04),
//                                         blurRadius: 24.0,
//                                         offset: const Offset(0, 8),
//                                       ),
//                                     ],
//                                   ),
//                                   child: Column(
//                                     children: [
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                         children: [
//                                           IconButton(
//                                             icon: Icon(Icons.chevron_left_rounded, color: primaryText),
//                                             onPressed: () => _changeMonth(-1),
//                                           ),
//                                           Text(
//                                             DateFormat('MMMM yyyy').format(_focusedMonth),
//                                             style: GoogleFonts.literata(
//                                               fontSize: 18,
//                                               fontWeight: FontWeight.w600,
//                                               color: primaryText,
//                                             ),
//                                           ),
//                                           IconButton(
//                                             icon: Icon(Icons.chevron_right_rounded, color: primaryText),
//                                             onPressed: () => _changeMonth(1),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 16),
//
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.spaceAround,
//                                         children: _weekLabels.map((label) {
//                                           return SizedBox(
//                                             width: 32,
//                                             child: Text(
//                                               label,
//                                               textAlign: TextAlign.center,
//                                               style: GoogleFonts.plusJakartaSans(
//                                                 fontSize: 13,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: const Color(0xFF9295AB),
//                                               ),
//                                             ),
//                                           );
//                                         }).toList(),
//                                       ),
//                                       const SizedBox(height: 10),
//
//                                       GridView.builder(
//                                         shrinkWrap: true,
//                                         physics: const NeverScrollableScrollPhysics(),
//                                         itemCount: totalCells,
//                                         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                                           crossAxisCount: 7,
//                                           mainAxisSpacing: 8,
//                                           crossAxisSpacing: 8,
//                                         ),
//                                         itemBuilder: (context, cellIndex) {
//                                           if (cellIndex < prefixOffset) {
//                                             return const SizedBox.shrink();
//                                           }
//                                           final int dayNumber = cellIndex - prefixOffset + 1;
//                                           final DateTime currentCellDate = DateTime(_focusedMonth.year, _focusedMonth.month, dayNumber);
//
//                                           final bool isToday = todayDate.day == dayNumber &&
//                                               todayDate.month == _focusedMonth.month &&
//                                               todayDate.year == _focusedMonth.year;
//
//                                           final bool isCellSelected = _selectedDate.day == dayNumber &&
//                                               _selectedDate.month == _focusedMonth.month &&
//                                               _selectedDate.year == _focusedMonth.year;
//
//                                           final bool isPeriod = hasLoggedPeriod &&
//                                               CycleService.isPeriodDay(currentCellDate, lastPeriodStart!);
//
//                                           return GestureDetector(
//                                             onTap: () {
//                                               setState(() {
//                                                 _selectedDate = currentCellDate;
//                                               });
//                                             },
//                                             child: Container(
//                                               alignment: Alignment.center,
//                                               decoration: BoxDecoration(
//                                                 color: isCellSelected
//                                                     ? const Color(0xFF805253)
//                                                     : (isToday && hasLoggedPeriod ? todayPhaseColor.withOpacity(0.18) : Colors.transparent),
//                                                 shape: BoxShape.circle,
//                                                 border: isToday && hasLoggedPeriod
//                                                     ? Border.all(color: todayPhaseColor, width: 2.5)
//                                                     : null,
//                                               ),
//                                               child: Stack(
//                                                 alignment: Alignment.center,
//                                                 children: [
//                                                   Text(
//                                                     '$dayNumber',
//                                                     style: GoogleFonts.plusJakartaSans(
//                                                       fontSize: 14,
//                                                       fontWeight: (isCellSelected || isToday) ? FontWeight.bold : FontWeight.w500,
//                                                       color: isCellSelected
//                                                           ? Colors.white
//                                                           : (isToday && hasLoggedPeriod ? todayPhaseColor : primaryText),
//                                                     ),
//                                                   ),
//                                                   if (isPeriod && !isCellSelected)
//                                                     const Positioned(
//                                                       bottom: 2,
//                                                       child: Icon(
//                                                         Icons.water_drop_rounded,
//                                                         size: 14,
//                                                         color: Color(0xFF800020),
//                                                       ),
//                                                     ),
//                                                 ],
//                                               ),
//                                             ),
//                                           );
//                                         },
//                                       ),
//                                       const SizedBox(height: 20),
//                                       Divider(color: borderClr, height: 1),
//                                       const SizedBox(height: 16),
//
//                                       Row(
//                                         mainAxisAlignment: MainAxisAlignment.center,
//                                         children: [
//                                           Container(
//                                             width: 28,
//                                             height: 28,
//                                             decoration: const BoxDecoration(
//                                               color: Color(0xFFF6DDDA),
//                                               shape: BoxShape.circle,
//                                             ),
//                                             child: const Icon(Icons.water_drop_rounded, color: Color(0xFF800020), size: 14),
//                                           ),
//                                           const SizedBox(width: 10),
//                                           Text(
//                                             'Menstruation',
//                                             style: GoogleFonts.plusJakartaSans(
//                                               fontSize: 13,
//                                               fontWeight: FontWeight.w600,
//                                               color: primaryText,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 const SizedBox(height: 24),
//
//                                 // 6. Interactive Log Period Button
//                                 SizedBox(
//                                   width: double.infinity,
//                                   height: 54,
//                                   child: ElevatedButton(
//                                     onPressed: _isLogging ? null : _handleLogPeriod,
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: const Color(0xFF805253),
//                                       foregroundColor: Colors.white,
//                                       elevation: 0,
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
//                                     ),
//                                     child: _isLogging
//                                       ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
//                                       : Text(
//                                           '+ Log Period',
//                                           style: GoogleFonts.plusJakartaSans(
//                                             fontSize: 16,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                         ),
//                                   ),
//                                 ),
//                                 const SizedBox(height: 10),
//                                 Text(
//                                   hasLoggedPeriod
//                                       ? 'Next period predicted in $daysUntilNext days'
//                                       : 'Log your dates to calculate cycle predictions',
//                                   style: GoogleFonts.plusJakartaSans(
//                                     fontSize: 13,
//                                     fontWeight: FontWeight.w500,
//                                     color: secondaryText,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 32),
//                               ],
//                             ),
//                           ),
//                         ),
//
//                         // 7. Bottom Navigation Bar
//                         // Container(
//                         //   decoration: BoxDecoration(
//                         //     color: containerBg,
//                         //     boxShadow: const [
//                         //       BoxShadow(color: Color(0x0F805253), blurRadius: 16, offset: Offset(0, -4)),
//                         //     ],
//                         //   ),
//                         //   child: BottomNavigationBar(
//                         //     currentIndex: _currentTab,
//                         //     onTap: (index) {
//                         //       if (index == 0) {
//                         //         Navigator.of(context).pushReplacement(
//                         //           MaterialPageRoute(builder: (context) => const HomeScreen()),
//                         //         );
//                         //       } else if (index == 2) {
//                         //         Navigator.of(context).pushReplacement(
//                         //           MaterialPageRoute(builder: (context) => const ChatbotScreen()),
//                         //         );
//                         //       } else if (index == 3) {
//                         //         Navigator.of(context).pushReplacement(
//                         //           MaterialPageRoute(builder: (context) => const ProfileScreen()),
//                         //         );
//                         //       }
//                         //     },
//                         //     backgroundColor: containerBg,
//                         //     type: BottomNavigationBarType.fixed,
//                         //     selectedItemColor: const Color(0xFF805253),
//                         //     unselectedItemColor: const Color(0xFF9295AB),
//                         //     selectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 12),
//                         //     unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, fontSize: 12),
//                         //     elevation: 0,
//                         //     items: const [
//                         //       BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
//                         //       BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Calendar'),
//                         //       BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'AI Chatbot'),
//                         //       BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
//                         //     ],
//                         //   ),
//                         // ),
//                       ],
//                     );
//                   },
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
//
// class _MultiPhaseHaloPainter extends CustomPainter {
//   final bool isDark;
//   final int cycleDay;
//   final bool hasLogged;
//
//   _MultiPhaseHaloPainter({this.isDark = false, required this.cycleDay, required this.hasLogged});
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final center = Offset(size.width / 2, size.height / 2);
//     final radius = (size.width - 20) / 2;
//     const strokeWidth = 14.0;
//
//     const double flowAngle = 2 * math.pi * (5 / 28);
//     const double follicularAngle = 2 * math.pi * (7 / 28);
//     const double ovulationAngle = 2 * math.pi * (4 / 28);
//     const double lutealAngle = 2 * math.pi * (12 / 28);
//
//     final Rect boundingArea = Rect.fromCircle(center: center, radius: radius);
//
//     canvas.drawArc(boundingArea, -math.pi / 2, flowAngle, false, Paint()
//       ..color = const Color(0xFFFFB3B3)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth);
//
//     canvas.drawArc(boundingArea, -math.pi / 2 + flowAngle, follicularAngle, false, Paint()
//       ..color = const Color(0xFFC8E6C9)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth);
//
//     canvas.drawArc(boundingArea, -math.pi / 2 + flowAngle + follicularAngle, ovulationAngle, false, Paint()
//       ..color = const Color(0xFFB3E5FC)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth);
//
//     canvas.drawArc(boundingArea, -math.pi / 2 + flowAngle + follicularAngle + ovulationAngle, lutealAngle, false, Paint()
//       ..color = const Color(0xFFFFF9C4)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = strokeWidth);
//
//     if (hasLogged) {
//       final double safeDay = cycleDay.clamp(1, 28).toDouble();
//       final double targetProgressAngle = -math.pi / 2 + (2 * math.pi * (safeDay / 28));
//
//       final double dotX = center.dx + radius * math.cos(targetProgressAngle);
//       final double dotY = center.dy + radius * math.sin(targetProgressAngle);
//
//       canvas.drawCircle(Offset(dotX, dotY), 7.0, Paint()..color = isDark ? const Color(0xFF1F1F23) : Colors.white);
//       canvas.drawCircle(Offset(dotX, dotY), 5.0, Paint()..color = const Color(0xFF805253));
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
// }

import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../../main.dart';
import '../../services/period_calculator.dart';

class CalendarScreen extends StatefulWidget {
  final ValueChanged<int>? onTabChanged;

  const CalendarScreen({
    super.key,
    this.onTabChanged,
  });

  @override
  State<CalendarScreen> createState() =>
      _CalendarScreenState();
}

class _CalendarScreenState
    extends State<CalendarScreen> {
  // ============================================================
  // STATE
  // ============================================================

  DateTime _focusedMonth =
  DateTime.now();

  DateTime _selectedDate =
  DateTime.now();

  bool _isLogging = false;

  final List<String> _weekLabels = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  // ============================================================
  // COLORS
  // ============================================================

  static const Color primaryColor =
  Color(0xFF805253);

  static const Color backgroundColor =
  Color(0xFFFAF9FF);

  static const Color darkBackgroundColor =
  Color(0xFF121214);

  static const Color darkContainerColor =
  Color(0xFF1F1F23);

  static const Color secondaryTextColor =
  Color(0xFF9295AB);

  // ============================================================
  // DATE HELPERS
  // ============================================================

  DateTime _dateOnly(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
    );
  }

  // ============================================================
  // PHASE COLOR
  // ============================================================

  Color _getPhaseColor(String phase) {
    switch (phase) {
      case 'Menstruation':
        return const Color(0xFFFFB3B3);

      case 'Follicular':
        return const Color(0xFFC8E6C9);

      case 'Ovulation':
        return const Color(0xFFB3E5FC);

      case 'Luteal':
        return const Color(0xFFFFF9C4);

      default:
        return primaryColor;
    }
  }

  // ============================================================
  // LOAD PERIOD HISTORY
  // ============================================================

  Future<List<DateTime>>
  _loadPeriodHistory(
      DocumentReference<
          Map<String, dynamic>>
      userRef,
      ) async {
    try {
      final QuerySnapshot<
          Map<String, dynamic>>
      snapshot =
      await userRef
          .collection(
        'period_history',
      )
          .orderBy(
        'startDate',
        descending: false,
      )
          .get();

      final List<DateTime> dates = [];

      for (final doc
      in snapshot.docs) {
        final Map<String, dynamic>
        data =
        doc.data();

        final dynamic rawDate =
        data['startDate'];

        if (rawDate is Timestamp) {
          dates.add(
            _dateOnly(
              rawDate.toDate(),
            ),
          );
        }
      }

      return dates;
    } catch (e) {
      debugPrint(
        'History load error: $e',
      );

      return [];
    }
  }

  // ============================================================
  // LOG PERIOD
  // ============================================================

  Future<void> _handleLogPeriod() async {
    final DateTime? pickedDate =
    await showDatePicker(
      context: context,
      initialDate:
      _selectedDate,
      firstDate:
      DateTime(2020),
      lastDate:
      DateTime.now(),
      builder: (
          context,
          child,
          ) {
        final bool isDark =
            appThemeNotifier.value ==
                ThemeMode.dark;

        return Theme(
          data: isDark
              ? ThemeData.dark().copyWith(
            colorScheme:
            const ColorScheme.dark(
              primary:
              primaryColor,
              surface:
              darkContainerColor,
            ),
          )
              : ThemeData.light().copyWith(
            colorScheme:
            const ColorScheme.light(
              primary:
              primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null) {
      return;
    }

    final User? user =
        FirebaseAuth
            .instance
            .currentUser;

    if (user == null) {
      if (!mounted) return;

      _showMessage(
        'Your session has expired. Please login again.',
        error: true,
      );

      return;
    }

    setState(() {
      _isLogging = true;
    });

    try {
      final DocumentReference<
          Map<String, dynamic>>
      userRef =
      FirebaseFirestore
          .instance
          .collection('users')
          .doc(user.uid);

      // ----------------------------------------------------------
      // READ USER PROFILE
      // ----------------------------------------------------------

      final DocumentSnapshot<
          Map<String, dynamic>>
      userSnapshot =
      await userRef.get();

      final Map<String, dynamic>
      userData =
          userSnapshot.data() ?? {};

      final Map<String, dynamic>
      profile =
      userData['profile']
      is Map
          ? Map<String, dynamic>.from(
        userData[
        'profile'],
      )
          : {};

      final int savedCycleLength =
          (profile['cycleLength']
          as num?)
              ?.toInt() ??
              28;

      final int savedPeriodLength =
          (profile['periodLength']
          as num?)
              ?.toInt() ??
              5;

      // ----------------------------------------------------------
      // READ PERIOD HISTORY
      // ----------------------------------------------------------

      final List<DateTime>
      history =
      await _loadPeriodHistory(
        userRef,
      );

      final DateTime selectedDate =
      _dateOnly(
        pickedDate,
      );

      if (!history.any(
            (date) =>
        _dateOnly(date) ==
            selectedDate,
      )) {
        history.add(
          selectedDate,
        );
      }

      // ----------------------------------------------------------
      // CALCULATE PERSONALIZED CYCLE LENGTH
      // ----------------------------------------------------------

      final int calculatedCycleLength =
      PeriodCalculator
          .predictCycleLength(
        periodHistory:
        history,
        fallbackCycleLength:
        savedCycleLength,
      );

      // ----------------------------------------------------------
      // FULL PERIOD CALCULATION
      // ----------------------------------------------------------

      final PeriodCalculationResult
      result =
      PeriodCalculator.calculate(
        lastPeriodDate:
        selectedDate,
        cycleLength:
        calculatedCycleLength,
        periodLength:
        savedPeriodLength,
      );

      // ----------------------------------------------------------
      // SAVE CURRENT CYCLE
      // ----------------------------------------------------------

      await userRef.set(
        {
          'cycle': {
            'lastPeriodDate':
            Timestamp.fromDate(
              result.lastPeriodDate,
            ),

            'nextPeriodDate':
            Timestamp.fromDate(
              result.nextPeriodDate,
            ),

            'ovulationDate':
            Timestamp.fromDate(
              result.ovulationDate,
            ),

            'fertileWindowStart':
            Timestamp.fromDate(
              result.fertileWindowStart,
            ),

            'fertileWindowEnd':
            Timestamp.fromDate(
              result.fertileWindowEnd,
            ),

            'currentCycleDay':
            result.cycleDay,

            'cycleLength':
            result.cycleLength,

            'periodLength':
            result.periodLength,

            'phase':
            result.phase,

            'fertility':
            result.fertility,

            'energy':
            result.energy,

            'mood':
            result.mood,

            'updatedAt':
            FieldValue
                .serverTimestamp(),
          },

          'updatedAt':
          FieldValue
              .serverTimestamp(),
        },
        SetOptions(
          merge: true,
        ),
      );

      // ----------------------------------------------------------
      // SAVE PERIOD HISTORY
      // ----------------------------------------------------------

      final String historyId =
      DateFormat(
        'yyyy-MM-dd',
      ).format(
        selectedDate,
      );

      await userRef
          .collection(
        'period_history',
      )
          .doc(historyId)
          .set(
        {
          'startDate':
          Timestamp.fromDate(
            selectedDate,
          ),

          'cycleLength':
          result.cycleLength,

          'periodLength':
          result.periodLength,

          'predictedNextPeriod':
          Timestamp.fromDate(
            result.nextPeriodDate,
          ),

          'predictedOvulation':
          Timestamp.fromDate(
            result.ovulationDate,
          ),

          'fertileWindowStart':
          Timestamp.fromDate(
            result.fertileWindowStart,
          ),

          'fertileWindowEnd':
          Timestamp.fromDate(
            result.fertileWindowEnd,
          ),

          'loggedAt':
          FieldValue
              .serverTimestamp(),
        },
        SetOptions(
          merge: true,
        ),
      );

      if (!mounted) return;

      setState(() {
        _selectedDate =
            selectedDate;

        _focusedMonth =
            DateTime(
              selectedDate.year,
              selectedDate.month,
            );
      });

      _showMessage(
        'Period logged for ${DateFormat('MMM d, yyyy').format(selectedDate)}',
      );
    } on FirebaseException catch (e) {
      debugPrint(
        'Firestore error: ${e.code} - ${e.message}',
      );

      if (!mounted) return;

      _showMessage(
        e.message ??
            'Unable to save period data.',
        error: true,
      );
    } catch (e) {
      debugPrint(
        'Period logging error: $e',
      );

      if (!mounted) return;

      _showMessage(
        'Unable to save period data.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLogging = false;
        });
      }
    }
  }

  // ============================================================
  // MONTH
  // ============================================================

  int _getDaysInMonth(
      DateTime date,
      ) {
    return DateTime(
      date.year,
      date.month + 1,
      0,
    ).day;
  }

  int _getFirstDayOffset(
      DateTime date,
      ) {
    return DateTime(
      date.year,
      date.month,
      1,
    ).weekday -
        1;
  }

  void _changeMonth(
      int step,
      ) {
    setState(() {
      _focusedMonth =
          DateTime(
            _focusedMonth.year,
            _focusedMonth.month +
                step,
          );
    });
  }

  // ============================================================
  // MESSAGE
  // ============================================================

  void _showMessage(
      String message, {
        bool error = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style:
            GoogleFonts.plusJakartaSans(
              fontWeight:
              FontWeight.w500,
            ),
          ),
          backgroundColor:
          error
              ? const Color(
            0xFFBA1A1A,
          )
              : primaryColor,
          behavior:
          SnackBarBehavior.floating,
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
      BuildContext context,
      ) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable:
      appThemeNotifier,
      builder: (
          context,
          themeMode,
          child,
          ) {
        final bool isDark =
            themeMode ==
                ThemeMode.dark;

        final Color surfaceBg =
        isDark
            ? darkBackgroundColor
            : backgroundColor;

        final Color containerBg =
        isDark
            ? darkContainerColor
            : Colors.white;

        final Color primaryText =
        isDark
            ? Colors.white
            : const Color(
          0xFF1A1B20,
        );

        final Color secondaryText =
        isDark
            ? secondaryTextColor
            : const Color(
          0xFF6C5A58,
        );

        final Color borderClr =
        isDark
            ? const Color(
          0xFF2B2B30,
        )
            : const Color(
          0xFFEEEDF3,
        );

        return StreamBuilder<User?>(
          stream:
          FirebaseAuth
              .instance
              .authStateChanges(),
          builder: (
              context,
              authSnapshot,
              ) {
            final User? currentUser =
                authSnapshot.data;

            final String uid =
                currentUser?.uid ?? '';

            if (uid.isEmpty) {
              return Scaffold(
                backgroundColor:
                surfaceBg,
                body: const Center(
                  child:
                  CircularProgressIndicator(
                    color:
                    primaryColor,
                  ),
                ),
              );
            }

            return StreamBuilder<
                DocumentSnapshot<
                    Map<String, dynamic>>>(
              stream:
              FirebaseFirestore
                  .instance
                  .collection(
                'users',
              )
                  .doc(uid)
                  .snapshots(),

              builder: (
                  context,
                  snapshot,
                  ) {
                // ==================================================
                // READ FIRESTORE
                // ==================================================

                final Map<String,
                    dynamic>
                data =
                snapshot.hasData &&
                    snapshot.data!
                        .exists
                    ? snapshot.data!
                    .data() ??
                    {}
                    : {};

                final Map<String,
                    dynamic>
                profile =
                data['profile']
                is Map
                    ? Map<String,
                    dynamic>.from(
                  data['profile'],
                )
                    : {};

                final Map<String,
                    dynamic>
                cycle =
                data['cycle']
                is Map
                    ? Map<String,
                    dynamic>.from(
                  data['cycle'],
                )
                    : {};

                // ==================================================
                // PROFILE VALUES
                // ==================================================

                final int cycleLength =
                    (cycle[
                    'cycleLength']
                    as num?)
                        ?.toInt() ??
                        (profile[
                        'cycleLength']
                        as num?)
                            ?.toInt() ??
                        28;

                final int periodLength =
                    (cycle[
                    'periodLength']
                    as num?)
                        ?.toInt() ??
                        (profile[
                        'periodLength']
                        as num?)
                            ?.toInt() ??
                        5;

                // ==================================================
                // LAST PERIOD
                // ==================================================

                DateTime? lastPeriodStart;

                final dynamic rawDate =
                cycle[
                'lastPeriodDate'];

                if (rawDate is Timestamp) {
                  lastPeriodStart =
                      _dateOnly(
                        rawDate.toDate(),
                      );
                }

                final bool hasLoggedPeriod =
                    lastPeriodStart !=
                        null;

                // ==================================================
                // CALCULATE ALL CURRENT VALUES
                // ==================================================

                PeriodCalculationResult?
                result;

                if (hasLoggedPeriod) {
                  result =
                      PeriodCalculator
                          .calculate(
                        lastPeriodDate:
                        lastPeriodStart!,
                        cycleLength:
                        cycleLength,
                        periodLength:
                        periodLength,
                      );
                }

                final int
                currentCycleDay =
                    result?.cycleDay ??
                        0;

                final String currentPhase =
                    result?.phase ??
                        'Log Dates\nFirst';

                final Color phaseColor =
                result != null
                    ? _getPhaseColor(
                  result.phase,
                )
                    : primaryColor;

                final String energyMetric =
                    result?.energy ??
                        'Pending Data';

                final String fertility =
                    result?.fertility ??
                        '--';

                final String mood =
                    result?.mood ??
                        '--';

                final int daysUntilNext =
                    result
                        ?.daysUntilNextPeriod ??
                        0;

                final DateTime?
                nextPeriodDate =
                    result
                        ?.nextPeriodDate;

                final DateTime?
                ovulationDate =
                    result
                        ?.ovulationDate;

                final DateTime?
                fertileWindowStart =
                    result
                        ?.fertileWindowStart;

                final DateTime?
                fertileWindowEnd =
                    result
                        ?.fertileWindowEnd;

                // ==================================================
                // CALENDAR
                // ==================================================

                final int daysInMonth =
                _getDaysInMonth(
                  _focusedMonth,
                );

                final int prefixOffset =
                _getFirstDayOffset(
                  _focusedMonth,
                );

                final int totalCells =
                    daysInMonth +
                        prefixOffset;

                final DateTime todayDate =
                _dateOnly(
                  DateTime.now(),
                );

                // ==================================================
                // METRIC CARDS
                // ==================================================

                final List<Map<String,
                    dynamic>>
                metricCards = [
                  {
                    'icon': Icons
                        .calendar_today_rounded,
                    'title':
                    'Next Period',
                    'value':
                    hasLoggedPeriod
                        ? '$daysUntilNext Days'
                        : '--',
                  },
                  {
                    'icon': Icons
                        .wb_sunny_outlined,
                    'title':
                    'Fertility',
                    'value':
                    hasLoggedPeriod
                        ? fertility
                        : '--',
                  },
                  {
                    'icon':
                    Icons.bolt_rounded,
                    'title':
                    'Energy',
                    'value':
                    hasLoggedPeriod
                        ? energyMetric
                        : '--',
                  },
                  {
                    'icon':
                    Icons.face_rounded,
                    'title':
                    'Mood',
                    'value':
                    hasLoggedPeriod
                        ? mood
                        : '--',
                  },
                ];

                return Scaffold(
                  backgroundColor:
                  surfaceBg,
                  body:
                  SafeArea(
                    child: Column(
                      children: [
                        // ==================================================
                        // HEADER
                        // ==================================================

                        Padding(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal:
                            20.0,
                            vertical:
                            16.0,
                          ),
                          child: Align(
                            alignment:
                            Alignment
                                .centerLeft,
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,
                              children: [
                                Text(
                                  'Today is ${DateFormat('MMMM d').format(DateTime.now())}',
                                  style:
                                  GoogleFonts
                                      .plusJakartaSans(
                                    fontSize:
                                    14,
                                    fontWeight:
                                    FontWeight
                                        .w500,
                                    color:
                                    secondaryText,
                                  ),
                                ),
                                const SizedBox(
                                  height:
                                  4,
                                ),
                                Text(
                                  'Your Cycle Today',
                                  style:
                                  GoogleFonts
                                      .literata(
                                    fontSize:
                                    32,
                                    fontWeight:
                                    FontWeight
                                        .w600,
                                    color:
                                    primaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // ==================================================
                        // MAIN SCROLLABLE PANEL
                        // ==================================================

                        Expanded(
                          child:
                          SingleChildScrollView(
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal:
                              20.0,
                            ),
                            child: Column(
                              children: [
                                // ==================================================
                                // UNLOGGED ALERT
                                // ==================================================

                                if (!hasLoggedPeriod)
                                  Container(
                                    width:
                                    double.infinity,
                                    padding:
                                    const EdgeInsets
                                        .symmetric(
                                      horizontal:
                                      16,
                                      vertical:
                                      12,
                                    ),
                                    margin:
                                    const EdgeInsets
                                        .only(
                                      bottom:
                                      16,
                                    ),
                                    decoration:
                                    BoxDecoration(
                                      color:
                                      primaryColor
                                          .withOpacity(
                                        0.12,
                                      ),
                                      borderRadius:
                                      BorderRadius
                                          .circular(
                                        16,
                                      ),
                                      border:
                                      Border.all(
                                        color:
                                        primaryColor
                                            .withOpacity(
                                          0.3,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons
                                              .info_outline_rounded,
                                          color:
                                          primaryColor,
                                          size:
                                          20,
                                        ),
                                        const SizedBox(
                                          width:
                                          10,
                                        ),
                                        Expanded(
                                          child:
                                          Text(
                                            'Please log your last period start date below to track your cycle & predictions.',
                                            style:
                                            GoogleFonts
                                                .plusJakartaSans(
                                              fontSize:
                                              13,
                                              fontWeight:
                                              FontWeight.w600,
                                              color:
                                              isDark
                                                  ? Colors.white
                                                  : const Color(0xFF544242),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // ==================================================
                                // CYCLE RING
                                // ==================================================

                                Container(
                                  width:
                                  double.infinity,
                                  padding:
                                  const EdgeInsets
                                      .all(
                                    32.0,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    containerBg,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      32.0,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                        primaryColor
                                            .withOpacity(
                                          isDark
                                              ? 0.01
                                              : 0.04,
                                        ),
                                        blurRadius:
                                        24.0,
                                        offset:
                                        const Offset(
                                          0,
                                          8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child:
                                    SizedBox(
                                      width: 210,
                                      height: 210,
                                      child:
                                      Stack(
                                        alignment:
                                        Alignment
                                            .center,
                                        children: [
                                          CustomPaint(
                                            size:
                                            const Size(
                                              210,
                                              210,
                                            ),
                                            painter:
                                            _MultiPhaseHaloPainter(
                                              isDark:
                                              isDark,
                                              cycleDay:
                                              currentCycleDay,
                                              cycleLength:
                                              cycleLength,
                                              periodLength:
                                              periodLength,
                                              hasLogged:
                                              hasLoggedPeriod,
                                            ),
                                          ),
                                          Column(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .center,
                                            children: [
                                              Text(
                                                hasLoggedPeriod
                                                    ? 'DAY $currentCycleDay'
                                                    : 'WELCOME',
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  14,
                                                  fontWeight:
                                                  FontWeight.w700,
                                                  letterSpacing:
                                                  0.05,
                                                  color:
                                                  secondaryTextColor,
                                                ),
                                              ),
                                              const SizedBox(
                                                height:
                                                2,
                                              ),
                                              Text(
                                                currentPhase,
                                                textAlign:
                                                TextAlign
                                                    .center,
                                                style:
                                                GoogleFonts
                                                    .literata(
                                                  fontSize:
                                                  24,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color:
                                                  primaryText,
                                                  height:
                                                  1.2,
                                                ),
                                              ),
                                              const SizedBox(
                                                height:
                                                10,
                                              ),
                                              Container(
                                                padding:
                                                const EdgeInsets
                                                    .symmetric(
                                                  horizontal:
                                                  12,
                                                  vertical:
                                                  6,
                                                ),
                                                decoration:
                                                BoxDecoration(
                                                  color:
                                                  surfaceBg,
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                    9999,
                                                  ),
                                                  border:
                                                  Border.all(
                                                    color:
                                                    borderClr,
                                                    width:
                                                    1,
                                                  ),
                                                ),
                                                child:
                                                Text(
                                                  energyMetric,
                                                  style:
                                                  GoogleFonts
                                                      .plusJakartaSans(
                                                    fontSize:
                                                    12,
                                                    fontWeight:
                                                    FontWeight.w600,
                                                    color:
                                                    primaryColor,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 20,
                                ),

                                // ==================================================
                                // METRIC CARDS
                                // ==================================================

                                GridView.builder(
                                  shrinkWrap:
                                  true,
                                  physics:
                                  const NeverScrollableScrollPhysics(),
                                  itemCount:
                                  metricCards
                                      .length,
                                  gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount:
                                    2,
                                    crossAxisSpacing:
                                    16,
                                    mainAxisSpacing:
                                    16,
                                    childAspectRatio:
                                    1.4,
                                  ),
                                  itemBuilder:
                                      (
                                      context,
                                      index,
                                      ) {
                                    final Map<String,
                                        dynamic>
                                    card =
                                    metricCards[
                                    index];

                                    return Container(
                                      padding:
                                      const EdgeInsets
                                          .all(
                                        16.0,
                                      ),
                                      decoration:
                                      BoxDecoration(
                                        color:
                                        containerBg,
                                        borderRadius:
                                        BorderRadius
                                            .circular(
                                          24.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color:
                                            primaryColor
                                                .withOpacity(
                                              isDark
                                                  ? 0.01
                                                  : 0.04,
                                            ),
                                            blurRadius:
                                            16.0,
                                            offset:
                                            const Offset(
                                              0,
                                              6,
                                            ),
                                          ),
                                        ],
                                      ),
                                      child:
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment
                                            .start,
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          Icon(
                                            card[
                                            'icon'],
                                            color:
                                            primaryColor,
                                            size:
                                            24,
                                          ),
                                          Column(
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .start,
                                            children: [
                                              Text(
                                                card[
                                                'title'],
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  12,
                                                  fontWeight:
                                                  FontWeight.w500,
                                                  color:
                                                  secondaryTextColor,
                                                ),
                                              ),
                                              const SizedBox(
                                                height:
                                                2,
                                              ),
                                              Text(
                                                card[
                                                'value'],
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  16,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color:
                                                  primaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),

                                const SizedBox(
                                  height: 20,
                                ),

                                // ==================================================
                                // CALENDAR CARD
                                // ==================================================

                                Container(
                                  width:
                                  double.infinity,
                                  padding:
                                  const EdgeInsets
                                      .all(
                                    24.0,
                                  ),
                                  decoration:
                                  BoxDecoration(
                                    color:
                                    containerBg,
                                    borderRadius:
                                    BorderRadius
                                        .circular(
                                      28.0,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                        primaryColor
                                            .withOpacity(
                                          isDark
                                              ? 0.01
                                              : 0.04,
                                        ),
                                        blurRadius:
                                        24.0,
                                        offset:
                                        const Offset(
                                          0,
                                          8,
                                        ),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    children: [
                                      // ------------------------------------------------
                                      // MONTH HEADER
                                      // ------------------------------------------------

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceBetween,
                                        children: [
                                          IconButton(
                                            icon:
                                            Icon(
                                              Icons
                                                  .chevron_left_rounded,
                                              color:
                                              primaryText,
                                            ),
                                            onPressed:
                                                () =>
                                                _changeMonth(
                                                  -1,
                                                ),
                                          ),

                                          Text(
                                            DateFormat(
                                              'MMMM yyyy',
                                            ).format(
                                              _focusedMonth,
                                            ),
                                            style:
                                            GoogleFonts
                                                .literata(
                                              fontSize:
                                              18,
                                              fontWeight:
                                              FontWeight
                                                  .w600,
                                              color:
                                              primaryText,
                                            ),
                                          ),

                                          IconButton(
                                            icon:
                                            Icon(
                                              Icons
                                                  .chevron_right_rounded,
                                              color:
                                              primaryText,
                                            ),
                                            onPressed:
                                                () =>
                                                _changeMonth(
                                                  1,
                                                ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(
                                        height: 16,
                                      ),

                                      // ------------------------------------------------
                                      // WEEK
                                      // ------------------------------------------------

                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment
                                            .spaceAround,
                                        children:
                                        _weekLabels
                                            .map(
                                              (label) {
                                            return SizedBox(
                                              width:
                                              32,
                                              child:
                                              Text(
                                                label,
                                                textAlign:
                                                TextAlign
                                                    .center,
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  13,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color:
                                                  secondaryTextColor,
                                                ),
                                              ),
                                            );
                                          },
                                        ).toList(),
                                      ),

                                      const SizedBox(
                                        height: 10,
                                      ),

                                      // ------------------------------------------------
                                      // DAYS
                                      // ------------------------------------------------

                                      GridView.builder(
                                        shrinkWrap:
                                        true,
                                        physics:
                                        const NeverScrollableScrollPhysics(),
                                        itemCount:
                                        totalCells,
                                        gridDelegate:
                                        const SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount:
                                          7,
                                          mainAxisSpacing:
                                          8,
                                          crossAxisSpacing:
                                          8,
                                        ),
                                        itemBuilder:
                                            (
                                            context,
                                            cellIndex,
                                            ) {
                                          if (cellIndex <
                                              prefixOffset) {
                                            return const SizedBox
                                                .shrink();
                                          }

                                          final int
                                          dayNumber =
                                              cellIndex -
                                                  prefixOffset +
                                                  1;

                                          final DateTime
                                          cellDate =
                                          DateTime(
                                            _focusedMonth
                                                .year,
                                            _focusedMonth
                                                .month,
                                            dayNumber,
                                          );

                                          final bool
                                          isToday =
                                              _dateOnly(
                                                cellDate,
                                              ) ==
                                                  todayDate;

                                          final bool
                                          isSelected =
                                              _dateOnly(
                                                cellDate,
                                              ) ==
                                                  _dateOnly(
                                                    _selectedDate,
                                                  );

                                          final bool
                                          isPeriod =
                                              hasLoggedPeriod &&
                                                  PeriodCalculator
                                                      .isPeriodDay(
                                                    date:
                                                    cellDate,
                                                    periodStart:
                                                    lastPeriodStart!,
                                                    periodLength:
                                                    periodLength,
                                                  );

                                          final bool
                                          isFertile =
                                              fertileWindowStart !=
                                                  null &&
                                                  fertileWindowEnd !=
                                                      null &&
                                                  PeriodCalculator
                                                      .isFertileDay(
                                                    date:
                                                    cellDate,
                                                    fertileStart:
                                                    fertileWindowStart!,
                                                    fertileEnd:
                                                    fertileWindowEnd!,
                                                  );

                                          final bool
                                          isPredictedPeriod =
                                              hasLoggedPeriod &&
                                                  nextPeriodDate !=
                                                      null &&
                                                  PeriodCalculator
                                                      .isPeriodDay(
                                                    date:
                                                    cellDate,
                                                    periodStart:
                                                    nextPeriodDate!,
                                                    periodLength:
                                                    periodLength,
                                                  );

                                          return GestureDetector(
                                            onTap:
                                                () {
                                              setState(
                                                    () {
                                                  _selectedDate =
                                                      cellDate;
                                                },
                                              );
                                            },
                                            child:
                                            Container(
                                              alignment:
                                              Alignment
                                                  .center,
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                isSelected
                                                    ? primaryColor
                                                    : isToday && hasLoggedPeriod
                                                    ? phaseColor.withOpacity(0.18)
                                                    : isFertile
                                                    ? const Color(0xFFB3E5FC).withOpacity(0.10)
                                                    : Colors.transparent,
                                                shape:
                                                BoxShape.circle,
                                                border:
                                                isToday && hasLoggedPeriod
                                                    ? Border.all(
                                                  color:
                                                  phaseColor,
                                                  width:
                                                  2.5,
                                                )
                                                    : null,
                                              ),
                                              child:
                                              Stack(
                                                alignment:
                                                Alignment
                                                    .center,
                                                children: [
                                                  Text(
                                                    '$dayNumber',
                                                    style:
                                                    GoogleFonts
                                                        .plusJakartaSans(
                                                      fontSize:
                                                      14,
                                                      fontWeight:
                                                      (isSelected || isToday)
                                                          ? FontWeight.bold
                                                          : FontWeight.w500,
                                                      color:
                                                      isSelected
                                                          ? Colors.white
                                                          : (isToday && hasLoggedPeriod
                                                          ? phaseColor
                                                          : primaryText),
                                                    ),
                                                  ),

                                                  if (isPeriod &&
                                                      !isSelected)
                                                    const Positioned(
                                                      bottom:
                                                      2,
                                                      child:
                                                      Icon(
                                                        Icons
                                                            .water_drop_rounded,
                                                        size:
                                                        14,
                                                        color:
                                                        Color(
                                                          0xFF800020,
                                                        ),
                                                      ),
                                                    ),

                                                  if (isPredictedPeriod &&
                                                      !isPeriod &&
                                                      !isSelected)
                                                    const Positioned(
                                                      bottom:
                                                      2,
                                                      child:
                                                      Icon(
                                                        Icons
                                                            .circle_outlined,
                                                        size:
                                                        10,
                                                        color:
                                                        primaryColor,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      ),

                                      const SizedBox(
                                        height:
                                        20,
                                      ),

                                      Divider(
                                        color:
                                        borderClr,
                                        height:
                                        1,
                                      ),

                                      const SizedBox(
                                        height:
                                        16,
                                      ),

                                      // ------------------------------------------------
                                      // LEGEND
                                      // ------------------------------------------------

                                      Wrap(
                                        alignment:
                                        WrapAlignment
                                            .center,
                                        spacing:
                                        20,
                                        runSpacing:
                                        10,
                                        children: [
                                          Row(
                                            mainAxisSize:
                                            MainAxisSize
                                                .min,
                                            children: [
                                              Container(
                                                width:
                                                28,
                                                height:
                                                28,
                                                decoration:
                                                const BoxDecoration(
                                                  color:
                                                  Color(
                                                    0xFFF6DDDA,
                                                  ),
                                                  shape:
                                                  BoxShape
                                                      .circle,
                                                ),
                                                child:
                                                const Icon(
                                                  Icons
                                                      .water_drop_rounded,
                                                  color:
                                                  Color(
                                                    0xFF800020,
                                                  ),
                                                  size:
                                                  14,
                                                ),
                                              ),
                                              const SizedBox(
                                                width:
                                                10,
                                              ),
                                              Text(
                                                'Menstruation',
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  13,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color:
                                                  primaryText,
                                                ),
                                              ),
                                            ],
                                          ),

                                          Row(
                                            mainAxisSize:
                                            MainAxisSize
                                                .min,
                                            children: [
                                              const Icon(
                                                Icons
                                                    .circle_outlined,
                                                color:
                                                primaryColor,
                                                size:
                                                14,
                                              ),
                                              const SizedBox(
                                                width:
                                                8,
                                              ),
                                              Text(
                                                'Predicted',
                                                style:
                                                GoogleFonts
                                                    .plusJakartaSans(
                                                  fontSize:
                                                  13,
                                                  fontWeight:
                                                  FontWeight.w600,
                                                  color:
                                                  primaryText,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  24,
                                ),

                                // ==================================================
                                // LOG PERIOD BUTTON
                                // ==================================================

                                SizedBox(
                                  width:
                                  double.infinity,
                                  height:
                                  54,
                                  child:
                                  ElevatedButton(
                                    onPressed:
                                    _isLogging
                                        ? null
                                        : _handleLogPeriod,
                                    style:
                                    ElevatedButton.styleFrom(
                                      backgroundColor:
                                      primaryColor,
                                      foregroundColor:
                                      Colors.white,
                                      elevation:
                                      0,
                                      disabledBackgroundColor:
                                      primaryColor
                                          .withOpacity(
                                        0.60,
                                      ),
                                      shape:
                                      RoundedRectangleBorder(
                                        borderRadius:
                                        BorderRadius
                                            .circular(
                                          9999,
                                        ),
                                      ),
                                    ),
                                    child:
                                    _isLogging
                                        ? const SizedBox(
                                      width:
                                      22,
                                      height:
                                      22,
                                      child:
                                      CircularProgressIndicator(
                                        color:
                                        Colors.white,
                                        strokeWidth:
                                        2,
                                      ),
                                    )
                                        : Text(
                                      '+ Log Period',
                                      style:
                                      GoogleFonts
                                          .plusJakartaSans(
                                        fontSize:
                                        16,
                                        fontWeight:
                                        FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  height: 10,
                                ),

                                Text(
                                  hasLoggedPeriod
                                      ? 'Next period predicted in $daysUntilNext days'
                                      : 'Log your dates to calculate cycle predictions',
                                  style:
                                  GoogleFonts
                                      .plusJakartaSans(
                                    fontSize:
                                    13,
                                    fontWeight:
                                    FontWeight
                                        .w500,
                                    color:
                                    secondaryText,
                                  ),
                                ),

                                const SizedBox(
                                  height:
                                  32,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}

// ============================================================
// CYCLE RING PAINTER
// ============================================================

class _MultiPhaseHaloPainter
    extends CustomPainter {
  final bool isDark;
  final int cycleDay;
  final int cycleLength;
  final int periodLength;
  final bool hasLogged;

  _MultiPhaseHaloPainter({
    required this.isDark,
    required this.cycleDay,
    required this.cycleLength,
    required this.periodLength,
    required this.hasLogged,
  });

  @override
  void paint(
      Canvas canvas,
      Size size,
      ) {
    final Offset center =
    Offset(
      size.width / 2,
      size.height / 2,
    );

    final double radius =
        (size.width - 20) / 2;

    const double strokeWidth =
    14.0;

    // ----------------------------------------------------------
    // SAFE VALUES
    // ----------------------------------------------------------

    final int safeCycleLength =
    cycleLength
        .clamp(
      18,
      60,
    )
        .toInt();

    final int safePeriodLength =
    periodLength
        .clamp(
      1,
      safeCycleLength,
    )
        .toInt();

    // ----------------------------------------------------------
    // PHASES
    // ----------------------------------------------------------

    final int ovulationDay =
    math.max(
      1,
      safeCycleLength - 14,
    ).toInt();

    final double menstruationDays =
    math.min(
      safePeriodLength,
      safeCycleLength,
    ).toDouble();

    final double follicularDays =
    math.max(
      0,
      ovulationDay -
          safePeriodLength -
          2,
    ).toDouble();

    final double ovulationDays =
    3.0
        .clamp(
      0,
      safeCycleLength,
    )
        .toDouble();

    final double lutealDays =
    math.max(
      0,
      safeCycleLength -
          menstruationDays -
          follicularDays -
          ovulationDays,
    ).toDouble();

    // ----------------------------------------------------------
    // ANGLES
    // ----------------------------------------------------------

    final double flowAngle =
        2 *
            math.pi *
            (
                menstruationDays /
                    safeCycleLength
            );

    final double follicularAngle =
        2 *
            math.pi *
            (
                follicularDays /
                    safeCycleLength
            );

    final double ovulationAngle =
        2 *
            math.pi *
            (
                ovulationDays /
                    safeCycleLength
            );

    final double lutealAngle =
        2 *
            math.pi *
            (
                lutealDays /
                    safeCycleLength
            );

    final Rect boundingArea =
    Rect.fromCircle(
      center: center,
      radius: radius,
    );

    // ----------------------------------------------------------
    // MENSTRUATION
    // ----------------------------------------------------------

    canvas.drawArc(
      boundingArea,
      -math.pi / 2,
      flowAngle,
      false,
      Paint()
        ..color =
        const Color(
          0xFFFFB3B3,
        )
        ..style =
            PaintingStyle.stroke
        ..strokeWidth =
            strokeWidth,
    );

    // ----------------------------------------------------------
    // FOLLICULAR
    // ----------------------------------------------------------

    canvas.drawArc(
      boundingArea,
      -math.pi / 2 +
          flowAngle,
      follicularAngle,
      false,
      Paint()
        ..color =
        const Color(
          0xFFC8E6C9,
        )
        ..style =
            PaintingStyle.stroke
        ..strokeWidth =
            strokeWidth,
    );

    // ----------------------------------------------------------
    // OVULATION
    // ----------------------------------------------------------

    canvas.drawArc(
      boundingArea,
      -math.pi / 2 +
          flowAngle +
          follicularAngle,
      ovulationAngle,
      false,
      Paint()
        ..color =
        const Color(
          0xFFB3E5FC,
        )
        ..style =
            PaintingStyle.stroke
        ..strokeWidth =
            strokeWidth,
    );

    // ----------------------------------------------------------
    // LUTEAL
    // ----------------------------------------------------------

    canvas.drawArc(
      boundingArea,
      -math.pi / 2 +
          flowAngle +
          follicularAngle +
          ovulationAngle,
      lutealAngle,
      false,
      Paint()
        ..color =
        const Color(
          0xFFFFF9C4,
        )
        ..style =
            PaintingStyle.stroke
        ..strokeWidth =
            strokeWidth,
    );

    // ----------------------------------------------------------
    // CURRENT DAY
    // ----------------------------------------------------------

    if (hasLogged) {
      final double safeDay =
      cycleDay
          .clamp(
        1,
        safeCycleLength,
      )
          .toDouble();

      final double targetProgressAngle =
          -math.pi / 2 +
              (
                  2 *
                      math.pi *
                      (
                          safeDay /
                              safeCycleLength
                      )
              );

      final double dotX =
          center.dx +
              radius *
                  math.cos(
                    targetProgressAngle,
                  );

      final double dotY =
          center.dy +
              radius *
                  math.sin(
                    targetProgressAngle,
                  );

      canvas.drawCircle(
        Offset(
          dotX,
          dotY,
        ),
        7.0,
        Paint()
          ..color = isDark
              ? const Color(
            0xFF1F1F23,
          )
              : Colors.white,
      );

      canvas.drawCircle(
        Offset(
          dotX,
          dotY,
        ),
        5.0,
        Paint()
          ..color =
          const Color(
            0xFF805253,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(
      covariant _MultiPhaseHaloPainter
      oldDelegate,
      ) {
    return oldDelegate.isDark !=
        isDark ||
        oldDelegate.cycleDay !=
            cycleDay ||
        oldDelegate.cycleLength !=
            cycleLength ||
        oldDelegate.periodLength !=
            periodLength ||
        oldDelegate.hasLogged !=
            hasLogged;
  }
}