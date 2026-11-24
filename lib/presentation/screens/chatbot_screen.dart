// // import 'package:flutter/material.dart';
// // import 'package:google_fonts/google_fonts.dart';
// // import 'package:cloud_firestore/cloud_firestore.dart';
// //
// // import '../../main.dart'; // Import global appThemeNotifier
// // import '../../services/gemini_service.dart'; // Import Gemini Service
// // import 'home_screen.dart';
// // import 'calendar_screen.dart';
// // import 'profile_screen.dart';
// //
// // class ChatbotScreen extends StatefulWidget {
// //   const ChatbotScreen({super.key});
// //
// //   @override
// //   State<ChatbotScreen> createState() => _ChatbotScreenState();
// // }
// //
// // class _ChatbotScreenState extends State<ChatbotScreen> with TickerProviderStateMixin {
// //   final int _currentTab = 2;
// //   late AnimationController _bgOrbController;
// //   late AnimationController _avatarPulseController;
// //
// //   final TextEditingController _textController = TextEditingController();
// //   final ScrollController _scrollController = ScrollController();
// //   final GeminiService _geminiService = GeminiService();
// //
// //   bool _isTyping = false;
// //
// //   final List<String> _quickSuggestions = [
// //     "I have severe cramps today 😣",
// //     "Tips to boost my mood? ✨",
// //     "What should I eat during flow? 🥗",
// //     "How to manage period fatigue? 😴",
// //   ];
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _bgOrbController = AnimationController(vsync: this, duration: const Duration(seconds: 8))..repeat(reverse: true);
// //     _avatarPulseController = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);
// //   }
// //
// //   @override
// //   void dispose() {
// //     _bgOrbController.dispose();
// //     _avatarPulseController.dispose();
// //     _textController.dispose();
// //     _scrollController.dispose();
// //     super.dispose();
// //   }
// //
// //   void _scrollToBottom() {
// //     WidgetsBinding.instance.addPostFrameCallback((_) {
// //       if (_scrollController.hasClients) {
// //         _scrollController.animateTo(
// //           _scrollController.position.maxScrollExtent,
// //           duration: const Duration(milliseconds: 300),
// //           curve: Curves.easeOut,
// //         );
// //       }
// //     });
// //   }
// //
// //   Future<void> _handleSendMessage([String? overrideText, List<Map<String, dynamic>>? history]) async {
// //     final String query = (overrideText ?? _textController.text).trim();
// //     if (query.isEmpty) return;
// //
// //     _textController.clear();
// //
// //     // 1. Instantly save user message to Firebase
// //     await GeminiService.saveMessageToFirestore(text: query, isUser: true);
// //
// //     setState(() => _isTyping = true);
// //     _scrollToBottom();
// //
// //     // 2. Query Gemini API
// //     final String responseText = await _geminiService.sendMessage(query, history ?? []);
// //
// //     // 3. Save AI response to Firebase
// //     await GeminiService.saveMessageToFirestore(text: responseText, isUser: false);
// //
// //     if (mounted) {
// //       setState(() => _isTyping = false);
// //       _scrollToBottom();
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return ValueListenableBuilder<ThemeMode>(
// //       valueListenable: appThemeNotifier,
// //       builder: (context, themeMode, child) {
// //         final bool isDark = themeMode == ThemeMode.dark;
// //         final Color surfaceBg = isDark ? const Color(0xFF121214) : const Color(0xFFFAF9FF);
// //         final Color containerBg = isDark ? const Color(0xFF1F1F23) : Colors.white;
// //         final Color primaryText = isDark ? Colors.white : const Color(0xFF1A1B20);
// //         final Color secondaryText = isDark ? const Color(0xFF9295AB) : const Color(0xFF6C5A58);
// //         final Color borderClr = isDark ? const Color(0xFF2B2B30) : const Color(0xFFEEEDF3);
// //
// //         return Scaffold(
// //           backgroundColor: surfaceBg,
// //           body: SafeArea(
// //             child: Stack(
// //               children: [
// //                 // Ambient Backdrop Orbs
// //                 AnimatedBuilder(
// //                   animation: _bgOrbController,
// //                   builder: (context, child) {
// //                     return Stack(
// //                       children: [
// //                         Positioned(
// //                           top: -100 + (_bgOrbController.value * 40),
// //                           left: -50 + (_bgOrbController.value * 20),
// //                           child: Container(
// //                             width: 300,
// //                             height: 300,
// //                             decoration: BoxDecoration(
// //                               shape: BoxShape.circle,
// //                               color: const Color(0xFFFFB3B3).withOpacity(isDark ? 0.02 : 0.04),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   },
// //                 ),
// //
// //                 Column(
// //                   children: [
// //                     // Top Header Section
// //                     Padding(
// //                       padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
// //                       child: Row(
// //                         children: [
// //                           ScaleTransition(
// //                             scale: Tween<double>(begin: 0.96, end: 1.02).animate(
// //                               CurvedAnimation(parent: _avatarPulseController, curve: Curves.easeInOut),
// //                             ),
// //                             child: Container(
// //                               padding: const EdgeInsets.all(2),
// //                               decoration: BoxDecoration(
// //                                 shape: BoxShape.circle,
// //                                 border: Border.all(color: const Color(0xFFF6DDDA), width: 1.5),
// //                               ),
// //                               child: const CircleAvatar(
// //                                 radius: 22,
// //                                 backgroundColor: Color(0xFFF6DDDA),
// //                                 child: Icon(Icons.face_retouching_natural_rounded, color: Color(0xFF805253), size: 24),
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 14),
// //                           Column(
// //                             crossAxisAlignment: CrossAxisAlignment.start,
// //                             children: [
// //                               Text('Tara', style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700, color: primaryText)),
// //                               Text('Your EaseFlow Companion', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w500, color: secondaryText)),
// //                             ],
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                     Divider(color: borderClr, height: 1),
// //
// //                     // Persistent Real-Time Chat Stream
// //                     Expanded(
// //                       child: StreamBuilder<QuerySnapshot>(
// //                         stream: GeminiService.getChatStream(),
// //                         builder: (context, snapshot) {
// //                           if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
// //                             return const Center(
// //                               child: CircularProgressIndicator(color: Color(0xFF805253)),
// //                             );
// //                           }
// //
// //                           final docs = snapshot.data?.docs ?? [];
// //
// //                           // Convert Firestore documents for context mapping
// //                           final List<Map<String, dynamic>> historyContext = docs.map((doc) {
// //                             final data = doc.data() as Map<String, dynamic>;
// //                             return {
// //                               'text': data['text'] ?? '',
// //                               'isUser': data['isUser'] ?? false,
// //                             };
// //                           }).toList();
// //
// //                           if (docs.isEmpty) {
// //                             return Center(
// //                               child: Column(
// //                                 mainAxisAlignment: MainAxisAlignment.center,
// //                                 children: [
// //                                   Text(
// //                                     'Hey there, sweetheart! 🌸',
// //                                     style: GoogleFonts.literata(fontSize: 22, fontWeight: FontWeight.w600, color: primaryText),
// //                                   ),
// //                                   const SizedBox(height: 6),
// //                                   Text(
// //                                     "How are you feeling today? Ask me anything!",
// //                                     style: GoogleFonts.plusJakartaSans(fontSize: 14, color: secondaryText),
// //                                   ),
// //                                 ],
// //                               ),
// //                             );
// //                           }
// //
// //                           _scrollToBottom();
// //
// //                           return ListView.builder(
// //                             controller: _scrollController,
// //                             padding: const EdgeInsets.all(20.0),
// //                             itemCount: docs.length + (_isTyping ? 1 : 0),
// //                             itemBuilder: (context, index) {
// //                               if (index == docs.length && _isTyping) {
// //                                 return Align(
// //                                   alignment: Alignment.centerLeft,
// //                                   child: Container(
// //                                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //                                     margin: const EdgeInsets.only(bottom: 16),
// //                                     decoration: BoxDecoration(
// //                                       color: containerBg,
// //                                       borderRadius: BorderRadius.circular(20).copyWith(topLeft: Radius.zero),
// //                                     ),
// //                                     child: Row(
// //                                       mainAxisSize: MainAxisSize.min,
// //                                       children: [
// //                                         const SizedBox(
// //                                           width: 14,
// //                                           height: 14,
// //                                           child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF805253)),
// //                                         ),
// //                                         const SizedBox(width: 10),
// //                                         Text(
// //                                           'Tara is thinking...',
// //                                           style: GoogleFonts.plusJakartaSans(fontSize: 13, color: secondaryText, fontStyle: FontStyle.italic),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                   ),
// //                                 );
// //                               }
// //
// //                               final data = docs[index].data() as Map<String, dynamic>;
// //                               final String text = data['text'] ?? '';
// //                               final bool isUser = data['isUser'] ?? false;
// //
// //                               if (isUser) {
// //                                 return Align(
// //                                   alignment: Alignment.centerRight,
// //                                   child: Container(
// //                                     constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
// //                                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //                                     margin: const EdgeInsets.only(bottom: 16),
// //                                     decoration: BoxDecoration(
// //                                       color: const Color(0xFF805253),
// //                                       borderRadius: BorderRadius.circular(20).copyWith(bottomRight: Radius.zero),
// //                                     ),
// //                                     child: Text(text, style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14)),
// //                                   ),
// //                                 );
// //                               } else {
// //                                 return Align(
// //                                   alignment: Alignment.centerLeft,
// //                                   child: Container(
// //                                     constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.82),
// //                                     padding: const EdgeInsets.all(16),
// //                                     margin: const EdgeInsets.only(bottom: 16),
// //                                     decoration: BoxDecoration(
// //                                       color: containerBg,
// //                                       borderRadius: BorderRadius.circular(20).copyWith(topLeft: Radius.zero),
// //                                       boxShadow: [
// //                                         BoxShadow(
// //                                           color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.03),
// //                                           blurRadius: 16,
// //                                           offset: const Offset(0, 6),
// //                                         )
// //                                       ],
// //                                     ),
// //                                     child: Text(
// //                                       text,
// //                                       style: GoogleFonts.plusJakartaSans(fontSize: 14, color: primaryText, height: 1.4),
// //                                     ),
// //                                   ),
// //                                 );
// //                               }
// //                             },
// //                           );
// //                         },
// //                       ),
// //                     ),
// //
// //                     // Quick Suggestion Chips Row
// //                     SizedBox(
// //                       height: 38,
// //                       child: ListView.separated(
// //                         padding: const EdgeInsets.symmetric(horizontal: 16),
// //                         scrollDirection: Axis.horizontal,
// //                         itemCount: _quickSuggestions.length,
// //                         separatorBuilder: (context, index) => const SizedBox(width: 8),
// //                         itemBuilder: (context, index) {
// //                           return GestureDetector(
// //                             onTap: () => _handleSendMessage(_quickSuggestions[index]),
// //                             child: Container(
// //                               padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
// //                               decoration: BoxDecoration(
// //                                 color: containerBg,
// //                                 borderRadius: BorderRadius.circular(9999),
// //                                 border: Border.all(color: borderClr, width: 1),
// //                               ),
// //                               child: Text(
// //                                 _quickSuggestions[index],
// //                                 style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600, color: const Color(0xFF805253)),
// //                               ),
// //                             ),
// //                           );
// //                         },
// //                       ),
// //                     ),
// //                     const SizedBox(height: 10),
// //
// //                     // Bottom Input Composer
// //                     Padding(
// //                       padding: const EdgeInsets.all(16.0),
// //                       child: Row(
// //                         children: [
// //                           Expanded(
// //                             child: Container(
// //                               padding: const EdgeInsets.symmetric(horizontal: 16),
// //                               decoration: BoxDecoration(
// //                                 color: containerBg,
// //                                 borderRadius: BorderRadius.circular(9999),
// //                                 border: Border.all(color: borderClr),
// //                               ),
// //                               child: TextField(
// //                                 controller: _textController,
// //                                 style: GoogleFonts.plusJakartaSans(color: primaryText, fontSize: 14),
// //                                 onSubmitted: (_) => _handleSendMessage(),
// //                                 decoration: InputDecoration(
// //                                   hintText: 'Message Tara...',
// //                                   hintStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF9295AB)),
// //                                   border: InputBorder.none,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //                           const SizedBox(width: 10),
// //                           GestureDetector(
// //                             onTap: () => _handleSendMessage(),
// //                             child: const CircleAvatar(
// //                               radius: 22,
// //                               backgroundColor: Color(0xFF805253),
// //                               child: Icon(Icons.arrow_upward_rounded, color: Colors.white, size: 20),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //
// //                     // Bottom Navigation Bar
// //                     // Container(
// //                     //   decoration: BoxDecoration(
// //                     //     color: containerBg,
// //                     //     boxShadow: const [
// //                     //       BoxShadow(color: Color(0x0F805253), blurRadius: 16, offset: Offset(0, -4)),
// //                     //     ],
// //                     //   ),
// //                     //   child: BottomNavigationBar(
// //                     //     currentIndex: _currentTab,
// //                     //     onTap: (index) {
// //                     //       if (index == 0) {
// //                     //         Navigator.of(context).pushReplacement(
// //                     //           MaterialPageRoute(builder: (context) => const HomeScreen()),
// //                     //         );
// //                     //       } else if (index == 1) {
// //                     //         Navigator.of(context).pushReplacement(
// //                     //           MaterialPageRoute(builder: (context) => const CalendarScreen()),
// //                     //         );
// //                     //       } else if (index == 3) {
// //                     //         Navigator.of(context).pushReplacement(
// //                     //           MaterialPageRoute(builder: (context) => const ProfileScreen()),
// //                     //         );
// //                     //       }
// //                     //     },
// //                     //     backgroundColor: containerBg,
// //                     //     type: BottomNavigationBarType.fixed,
// //                     //     selectedItemColor: const Color(0xFF805253),
// //                     //     unselectedItemColor: const Color(0xFF9295AB),
// //                     //     selectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 12),
// //                     //     unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, fontSize: 12),
// //                     //     elevation: 0,
// //                     //     items: const [
// //                     //       BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
// //                     //       BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Calendar'),
// //                     //       BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_rounded), label: 'AI Chatbot'),
// //                     //       BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
// //                     //     ],
// //                     //   ),
// //                     // ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }
// //
// // import 'package:cloud_firestore/cloud_firestore.dart';
// // import 'package:flutter/material.dart';
// // import 'package:google_fonts/google_fonts.dart';
// //
// // import '../../main.dart';
// // import '../../services/gemini_service.dart';
// //
// // class ChatbotScreen extends StatefulWidget {
// //   const ChatbotScreen({super.key});
// //
// //   @override
// //   State<ChatbotScreen> createState() =>
// //       _ChatbotScreenState();
// // }
// //
// // class _ChatbotScreenState
// //     extends State<ChatbotScreen>
// //     with TickerProviderStateMixin {
// //   // ============================================================
// //   // CONTROLLERS
// //   // ============================================================
// //
// //   final TextEditingController _textController =
// //   TextEditingController();
// //
// //   final ScrollController _scrollController =
// //   ScrollController();
// //
// //   final GeminiService _geminiService =
// //   GeminiService();
// //
// //   late AnimationController _bgOrbController;
// //   late AnimationController _avatarPulseController;
// //
// //   // ============================================================
// //   // STATE
// //   // ============================================================
// //
// //   bool _isTyping = false;
// //   bool _historyLoaded = false;
// //
// //   /// Local conversation history used only
// //   /// as context for Gemini.
// //   List<Map<String, dynamic>> _chatHistory = [];
// //
// //   // ============================================================
// //   // QUICK SUGGESTIONS
// //   // ============================================================
// //
// //   final List<String> _quickSuggestions = [
// //     'I have severe cramps today 😣',
// //     'Tips to boost my mood? ✨',
// //     'What should I eat during flow? 🥗',
// //     'How to manage period fatigue? 😴',
// //   ];
// //
// //   // ============================================================
// //   // INIT
// //   // ============================================================
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //
// //     _bgOrbController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(seconds: 8),
// //     )..repeat(reverse: true);
// //
// //     _avatarPulseController = AnimationController(
// //       vsync: this,
// //       duration: const Duration(seconds: 3),
// //     )..repeat(reverse: true);
// //
// //     _loadChatHistory();
// //   }
// //
// //   // ============================================================
// //   // LOAD EXISTING FIRESTORE CHAT HISTORY
// //   // ============================================================
// //
// //   Future<void> _loadChatHistory() async {
// //     try {
// //       final QuerySnapshot snapshot =
// //       await GeminiService.getChatStream().first;
// //
// //       if (!mounted) return;
// //
// //       final List<Map<String, dynamic>> history =
// //       snapshot.docs.map((doc) {
// //         final dynamic rawData = doc.data();
// //
// //         final Map<String, dynamic> data =
// //         rawData is Map<String, dynamic>
// //             ? rawData
// //             : Map<String, dynamic>.from(
// //           rawData as Map,
// //         );
// //
// //         return {
// //           'text': data['text'] ?? '',
// //           'isUser': data['isUser'] == true,
// //         };
// //       }).toList();
// //
// //       setState(() {
// //         _chatHistory = history;
// //         _historyLoaded = true;
// //       });
// //
// //       _scrollToBottom();
// //
// //       debugPrint(
// //         '✅ Chat history loaded: ${history.length} messages',
// //       );
// //     } catch (e) {
// //       debugPrint(
// //         '❌ Error loading chat history: $e',
// //       );
// //
// //       if (mounted) {
// //         setState(() {
// //           _historyLoaded = true;
// //         });
// //       }
// //     }
// //   }
// //
// //   // ============================================================
// //   // DISPOSE
// //   // ============================================================
// //
// //   @override
// //   void dispose() {
// //     _bgOrbController.dispose();
// //     _avatarPulseController.dispose();
// //     _textController.dispose();
// //     _scrollController.dispose();
// //
// //     super.dispose();
// //   }
// //
// //   // ============================================================
// //   // SCROLL TO BOTTOM
// //   // ============================================================
// //
// //   void _scrollToBottom() {
// //     WidgetsBinding.instance
// //         .addPostFrameCallback((_) {
// //       if (!_scrollController.hasClients) {
// //         return;
// //       }
// //
// //       _scrollController.animateTo(
// //         _scrollController.position.maxScrollExtent,
// //         duration:
// //         const Duration(milliseconds: 300),
// //         curve: Curves.easeOut,
// //       );
// //     });
// //   }
// //
// //   // ============================================================
// //   // SEND MESSAGE
// //   // ============================================================
// //
// //   Future<void> _handleSendMessage([
// //     String? overrideText,
// //   ]) async {
// //     final String query =
// //     (overrideText ?? _textController.text)
// //         .trim();
// //
// //     if (query.isEmpty || _isTyping) {
// //       return;
// //     }
// //
// //     // ----------------------------------------------------------
// //     // CLEAR INPUT
// //     // ----------------------------------------------------------
// //
// //     _textController.clear();
// //
// //     // ----------------------------------------------------------
// //     // MAKE A COPY OF HISTORY BEFORE ADDING
// //     // THE CURRENT USER MESSAGE
// //     //
// //     // GeminiService will add the current question itself.
// //     // ----------------------------------------------------------
// //
// //     final List<Map<String, dynamic>>
// //     historyForAI =
// //     _chatHistory
// //         .map(
// //           (message) => {
// //         'text': message['text'] ?? '',
// //         'isUser':
// //         message['isUser'] == true,
// //       },
// //     )
// //         .toList();
// //
// //     // ----------------------------------------------------------
// //     // SET TYPING STATE
// //     // ----------------------------------------------------------
// //
// //     if (mounted) {
// //       setState(() {
// //         _isTyping = true;
// //       });
// //     }
// //
// //     _scrollToBottom();
// //
// //     try {
// //       // ========================================================
// //       // 1. SAVE USER MESSAGE TO FIRESTORE
// //       // ========================================================
// //
// //       await GeminiService
// //           .saveMessageToFirestore(
// //         text: query,
// //         isUser: true,
// //       );
// //
// //       // Add to local AI history after saving.
// //       _chatHistory.add({
// //         'text': query,
// //         'isUser': true,
// //       });
// //
// //       debugPrint(
// //         '✅ User message saved.',
// //       );
// //
// //       // ========================================================
// //       // 2. SEND MESSAGE TO GEMINI
// //       // ========================================================
// //
// //       final String responseText =
// //       await _geminiService.sendMessage(
// //         query,
// //         historyForAI,
// //       );
// //
// //       // ========================================================
// //       // 3. ADD RESPONSE TO LOCAL HISTORY
// //       // ========================================================
// //
// //       _chatHistory.add({
// //         'text': responseText,
// //         'isUser': false,
// //       });
// //
// //       // ========================================================
// //       // 4. SAVE AI RESPONSE TO FIRESTORE
// //       // ========================================================
// //
// //       await GeminiService
// //           .saveMessageToFirestore(
// //         text: responseText,
// //         isUser: false,
// //       );
// //
// //       debugPrint(
// //         '✅ Tara message saved.',
// //       );
// //     } catch (e, stackTrace) {
// //       debugPrint(
// //         '❌ Chatbot error: $e',
// //       );
// //
// //       debugPrintStack(
// //         stackTrace: stackTrace,
// //       );
// //
// //       // --------------------------------------------------------
// //       // FALLBACK MESSAGE
// //       // --------------------------------------------------------
// //
// //       const String fallbackMessage =
// //           'I had a little trouble responding right now. '
// //           'Please try again. 🌸';
// //
// //       _chatHistory.add({
// //         'text': fallbackMessage,
// //         'isUser': false,
// //       });
// //
// //       try {
// //         await GeminiService
// //             .saveMessageToFirestore(
// //           text: fallbackMessage,
// //           isUser: false,
// //         );
// //       } catch (saveError) {
// //         debugPrint(
// //           '❌ Failed to save fallback message: '
// //               '$saveError',
// //         );
// //       }
// //     } finally {
// //       if (!mounted) return;
// //
// //       setState(() {
// //         _isTyping = false;
// //       });
// //
// //       _scrollToBottom();
// //     }
// //   }
// //
// //   // ============================================================
// //   // BUILD ASSISTANT SOURCES
// //   // ============================================================
// //
// //   Widget _buildSources(
// //       Map<String, dynamic> data,
// //       bool isDark,
// //       ) {
// //     final dynamic rawSources =
// //     data['sources'];
// //
// //     if (rawSources is! List ||
// //         rawSources.isEmpty) {
// //       return const SizedBox.shrink();
// //     }
// //
// //     final List<Map<String, dynamic>> sources =
// //     rawSources
// //         .whereType<Map>()
// //         .map(
// //           (source) =>
// //       Map<String, dynamic>.from(
// //         source,
// //       ),
// //     )
// //         .toList();
// //
// //     if (sources.isEmpty) {
// //       return const SizedBox.shrink();
// //     }
// //
// //     return Container(
// //       margin: const EdgeInsets.only(
// //         top: 12,
// //       ),
// //       padding: const EdgeInsets.all(12),
// //       decoration: BoxDecoration(
// //         color: isDark
// //             ? const Color(0xFF29292E)
// //             : const Color(0xFFF7F3F3),
// //         borderRadius:
// //         BorderRadius.circular(14),
// //       ),
// //       child: Column(
// //         crossAxisAlignment:
// //         CrossAxisAlignment.start,
// //         children: [
// //           Text(
// //             'Sources',
// //             style:
// //             GoogleFonts.plusJakartaSans(
// //               fontSize: 12,
// //               fontWeight:
// //               FontWeight.w700,
// //               color: isDark
// //                   ? Colors.white
// //                   : const Color(0xFF1A1B20),
// //             ),
// //           ),
// //
// //           const SizedBox(height: 8),
// //
// //           ...sources.map(
// //                 (source) {
// //               final String title =
// //                   source['title']
// //                       ?.toString() ??
// //                       'Web source';
// //
// //               final String url =
// //                   source['url']
// //                       ?.toString() ??
// //                       '';
// //
// //               return Padding(
// //                 padding:
// //                 const EdgeInsets.symmetric(
// //                   vertical: 4,
// //                 ),
// //                 child: Row(
// //                   crossAxisAlignment:
// //                   CrossAxisAlignment.start,
// //                   children: [
// //                     const Icon(
// //                       Icons
// //                           .language_rounded,
// //                       size: 17,
// //                       color:
// //                       Color(0xFF805253),
// //                     ),
// //
// //                     const SizedBox(
// //                       width: 8,
// //                     ),
// //
// //                     Expanded(
// //                       child: Text(
// //                         title,
// //                         maxLines: 2,
// //                         overflow:
// //                         TextOverflow
// //                             .ellipsis,
// //                         style:
// //                         GoogleFonts
// //                             .plusJakartaSans(
// //                           fontSize: 12,
// //                           fontWeight:
// //                           FontWeight
// //                               .w600,
// //                           color: isDark
// //                               ? Colors
// //                               .white
// //                               : const Color(
// //                             0xFF1A1B20,
// //                           ),
// //                         ),
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               );
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // ============================================================
// //   // BUILD
// //   // ============================================================
// //
// //   @override
// //   Widget build(
// //       BuildContext context,
// //       ) {
// //     return ValueListenableBuilder<ThemeMode>(
// //       valueListenable:
// //       appThemeNotifier,
// //       builder: (
// //           context,
// //           themeMode,
// //           child,
// //           ) {
// //         final bool isDark =
// //             themeMode ==
// //                 ThemeMode.dark;
// //
// //         final Color surfaceBg =
// //         isDark
// //             ? const Color(
// //           0xFF121214,
// //         )
// //             : const Color(
// //           0xFFFAF9FF,
// //         );
// //
// //         final Color containerBg =
// //         isDark
// //             ? const Color(
// //           0xFF1F1F23,
// //         )
// //             : Colors.white;
// //
// //         final Color primaryText =
// //         isDark
// //             ? Colors.white
// //             : const Color(
// //           0xFF1A1B20,
// //         );
// //
// //         final Color secondaryText =
// //         isDark
// //             ? const Color(
// //           0xFF9295AB,
// //         )
// //             : const Color(
// //           0xFF6C5A58,
// //         );
// //
// //         final Color borderClr =
// //         isDark
// //             ? const Color(
// //           0xFF2B2B30,
// //         )
// //             : const Color(
// //           0xFFEEEDF3,
// //         );
// //
// //         return Scaffold(
// //           backgroundColor:
// //           surfaceBg,
// //
// //           body: SafeArea(
// //             child: Stack(
// //               children: [
// //                 // ==================================================
// //                 // AMBIENT BACKDROP
// //                 // ==================================================
// //
// //                 AnimatedBuilder(
// //                   animation:
// //                   _bgOrbController,
// //                   builder:
// //                       (
// //                       context,
// //                       child,
// //                       ) {
// //                     return Stack(
// //                       children: [
// //                         Positioned(
// //                           top:
// //                           -100 +
// //                               (_bgOrbController
// //                                   .value *
// //                                   40),
// //
// //                           left:
// //                           -50 +
// //                               (_bgOrbController
// //                                   .value *
// //                                   20),
// //
// //                           child:
// //                           Container(
// //                             width: 300,
// //                             height: 300,
// //                             decoration:
// //                             BoxDecoration(
// //                               shape:
// //                               BoxShape
// //                                   .circle,
// //                               color: const Color(
// //                                 0xFFFFB3B3,
// //                               ).withOpacity(
// //                                 isDark
// //                                     ? 0.02
// //                                     : 0.04,
// //                               ),
// //                             ),
// //                           ),
// //                         ),
// //                       ],
// //                     );
// //                   },
// //                 ),
// //
// //                 // ==================================================
// //                 // MAIN CONTENT
// //                 // ==================================================
// //
// //                 Column(
// //                   children: [
// //                     // ==================================================
// //                     // TOP HEADER
// //                     // ==================================================
// //
// //                     Padding(
// //                       padding:
// //                       const EdgeInsets
// //                           .symmetric(
// //                         horizontal: 20,
// //                         vertical: 16,
// //                       ),
// //                       child: Row(
// //                         children: [
// //                           ScaleTransition(
// //                             scale: Tween<
// //                                 double>(
// //                               begin: 0.96,
// //                               end: 1.02,
// //                             ).animate(
// //                               CurvedAnimation(
// //                                 parent:
// //                                 _avatarPulseController,
// //                                 curve: Curves
// //                                     .easeInOut,
// //                               ),
// //                             ),
// //                             child:
// //                             Container(
// //                               padding:
// //                               const EdgeInsets
// //                                   .all(
// //                                 2,
// //                               ),
// //                               decoration:
// //                               BoxDecoration(
// //                                 shape:
// //                                 BoxShape
// //                                     .circle,
// //                                 border:
// //                                 Border
// //                                     .all(
// //                                   color:
// //                                   const Color(
// //                                     0xFFF6DDDA,
// //                                   ),
// //                                   width: 1.5,
// //                                 ),
// //                               ),
// //                               child:
// //                               const CircleAvatar(
// //                                 radius: 22,
// //                                 backgroundColor:
// //                                 Color(
// //                                   0xFFF6DDDA,
// //                                 ),
// //                                 child:
// //                                 Icon(
// //                                   Icons
// //                                       .face_retouching_natural_rounded,
// //                                   color:
// //                                   Color(
// //                                     0xFF805253,
// //                                   ),
// //                                   size: 24,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //
// //                           const SizedBox(
// //                             width: 14,
// //                           ),
// //
// //                           Column(
// //                             crossAxisAlignment:
// //                             CrossAxisAlignment
// //                                 .start,
// //                             children: [
// //                               Text(
// //                                 'Tara',
// //                                 style:
// //                                 GoogleFonts
// //                                     .plusJakartaSans(
// //                                   fontSize: 18,
// //                                   fontWeight:
// //                                   FontWeight
// //                                       .w700,
// //                                   color:
// //                                   primaryText,
// //                                 ),
// //                               ),
// //
// //                               Text(
// //                                 'Your EaseFlow Companion',
// //                                 style:
// //                                 GoogleFonts
// //                                     .plusJakartaSans(
// //                                   fontSize: 13,
// //                                   fontWeight:
// //                                   FontWeight
// //                                       .w500,
// //                                   color:
// //                                   secondaryText,
// //                                 ),
// //                               ),
// //                             ],
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //
// //                     Divider(
// //                       color: borderClr,
// //                       height: 1,
// //                     ),
// //
// //                     // ==================================================
// //                     // CHAT
// //                     // ==================================================
// //
// //                     Expanded(
// //                       child:
// //                       StreamBuilder<
// //                           QuerySnapshot>(
// //                         stream:
// //                         GeminiService
// //                             .getChatStream(),
// //
// //                         builder:
// //                             (
// //                             context,
// //                             snapshot,
// //                             ) {
// //                           if (snapshot.connectionState ==
// //                               ConnectionState
// //                                   .waiting &&
// //                               !snapshot.hasData) {
// //                             return const Center(
// //                               child:
// //                               CircularProgressIndicator(
// //                                 color:
// //                                 Color(
// //                                   0xFF805253,
// //                                 ),
// //                               ),
// //                             );
// //                           }
// //
// //                           final docs =
// //                               snapshot.data
// //                                   ?.docs ??
// //                                   [];
// //
// //                           // ------------------------------------------------
// //                           // NO MESSAGES
// //                           // ------------------------------------------------
// //
// //                           if (docs.isEmpty) {
// //                             return Center(
// //                               child:
// //                               Column(
// //                                 mainAxisAlignment:
// //                                 MainAxisAlignment
// //                                     .center,
// //                                 children: [
// //                                   Text(
// //                                     'Hey there, sweetheart! 🌸',
// //                                     style:
// //                                     GoogleFonts
// //                                         .literata(
// //                                       fontSize:
// //                                       22,
// //                                       fontWeight:
// //                                       FontWeight
// //                                           .w600,
// //                                       color:
// //                                       primaryText,
// //                                     ),
// //                                   ),
// //
// //                                   const SizedBox(
// //                                     height: 6,
// //                                   ),
// //
// //                                   Text(
// //                                     'How are you feeling today? Ask me anything!',
// //                                     style:
// //                                     GoogleFonts
// //                                         .plusJakartaSans(
// //                                       fontSize:
// //                                       14,
// //                                       color:
// //                                       secondaryText,
// //                                     ),
// //                                     textAlign:
// //                                     TextAlign
// //                                         .center,
// //                                   ),
// //                                 ],
// //                               ),
// //                             );
// //                           }
// //
// //                           // ------------------------------------------------
// //                           // CHAT LIST
// //                           // ------------------------------------------------
// //
// //                           _scrollToBottom();
// //
// //                           return ListView
// //                               .builder(
// //                             controller:
// //                             _scrollController,
// //
// //                             padding:
// //                             const EdgeInsets
// //                                 .all(
// //                               20,
// //                             ),
// //
// //                             itemCount:
// //                             docs.length +
// //                                 (_isTyping
// //                                     ? 1
// //                                     : 0),
// //
// //                             itemBuilder:
// //                                 (
// //                                 context,
// //                                 index,
// //                                 ) {
// //                               // ==========================================
// //                               // TYPING INDICATOR
// //                               // ==========================================
// //
// //                               if (index ==
// //                                   docs.length &&
// //                                   _isTyping) {
// //                                 return Align(
// //                                   alignment:
// //                                   Alignment
// //                                       .centerLeft,
// //
// //                                   child:
// //                                   Container(
// //                                     padding:
// //                                     const EdgeInsets
// //                                         .symmetric(
// //                                       horizontal:
// //                                       16,
// //                                       vertical:
// //                                       12,
// //                                     ),
// //
// //                                     margin:
// //                                     const EdgeInsets
// //                                         .only(
// //                                       bottom:
// //                                       16,
// //                                     ),
// //
// //                                     decoration:
// //                                     BoxDecoration(
// //                                       color:
// //                                       containerBg,
// //
// //                                       borderRadius:
// //                                       BorderRadius
// //                                           .circular(
// //                                         20,
// //                                       ).copyWith(
// //                                         topLeft:
// //                                         Radius
// //                                             .zero,
// //                                       ),
// //                                     ),
// //
// //                                     child:
// //                                     Row(
// //                                       mainAxisSize:
// //                                       MainAxisSize
// //                                           .min,
// //                                       children: [
// //                                         const SizedBox(
// //                                           width:
// //                                           14,
// //                                           height:
// //                                           14,
// //                                           child:
// //                                           CircularProgressIndicator(
// //                                             strokeWidth:
// //                                             2,
// //                                             color:
// //                                             Color(
// //                                               0xFF805253,
// //                                             ),
// //                                           ),
// //                                         ),
// //
// //                                         const SizedBox(
// //                                           width:
// //                                           10,
// //                                         ),
// //
// //                                         Text(
// //                                           'Tara is thinking...',
// //                                           style:
// //                                           GoogleFonts
// //                                               .plusJakartaSans(
// //                                             fontSize:
// //                                             13,
// //                                             color:
// //                                             secondaryText,
// //                                             fontStyle:
// //                                             FontStyle
// //                                                 .italic,
// //                                           ),
// //                                         ),
// //                                       ],
// //                                     ),
// //                                   ),
// //                                 );
// //                               }
// //
// //                               // ==========================================
// //                               // MESSAGE DATA
// //                               // ==========================================
// //
// //                               final rawData =
// //                               docs[index]
// //                                   .data();
// //
// //                               final Map<
// //                                   String,
// //                                   dynamic> data =
// //                               rawData
// //                               is Map<
// //                                   String,
// //                                   dynamic>
// //                                   ? rawData
// //                                   : Map<
// //                                   String,
// //                                   dynamic>.from(
// //                                 rawData
// //                                 as Map,
// //                               );
// //
// //                               final String text =
// //                                   data['text']
// //                                       ?.toString() ??
// //                                       '';
// //
// //                               final bool isUser =
// //                                   data['isUser'] ==
// //                                       true;
// //
// //                               // ==========================================
// //                               // USER MESSAGE
// //                               // ==========================================
// //
// //                               if (isUser) {
// //                                 return Align(
// //                                   alignment:
// //                                   Alignment
// //                                       .centerRight,
// //
// //                                   child:
// //                                   Container(
// //                                     constraints:
// //                                     BoxConstraints(
// //                                       maxWidth:
// //                                       MediaQuery.of(
// //                                         context,
// //                                       ).size.width *
// //                                           0.75,
// //                                     ),
// //
// //                                     padding:
// //                                     const EdgeInsets
// //                                         .symmetric(
// //                                       horizontal:
// //                                       16,
// //                                       vertical:
// //                                       12,
// //                                     ),
// //
// //                                     margin:
// //                                     const EdgeInsets
// //                                         .only(
// //                                       bottom:
// //                                       16,
// //                                     ),
// //
// //                                     decoration:
// //                                     BoxDecoration(
// //                                       color:
// //                                       const Color(
// //                                         0xFF805253,
// //                                       ),
// //
// //                                       borderRadius:
// //                                       BorderRadius
// //                                           .circular(
// //                                         20,
// //                                       ).copyWith(
// //                                         bottomRight:
// //                                         Radius
// //                                             .zero,
// //                                       ),
// //                                     ),
// //
// //                                     child:
// //                                     Text(
// //                                       text,
// //
// //                                       style:
// //                                       GoogleFonts
// //                                           .plusJakartaSans(
// //                                         color:
// //                                         Colors
// //                                             .white,
// //                                         fontSize:
// //                                         14,
// //                                         height:
// //                                         1.4,
// //                                       ),
// //                                     ),
// //                                   ),
// //                                 );
// //                               }
// //
// //                               // ==========================================
// //                               // AI MESSAGE
// //                               // ==========================================
// //
// //                               return Align(
// //                                 alignment:
// //                                 Alignment
// //                                     .centerLeft,
// //
// //                                 child:
// //                                 Container(
// //                                   constraints:
// //                                   BoxConstraints(
// //                                     maxWidth:
// //                                     MediaQuery.of(
// //                                       context,
// //                                     ).size.width *
// //                                         0.82,
// //                                   ),
// //
// //                                   padding:
// //                                   const EdgeInsets
// //                                       .all(
// //                                     16,
// //                                   ),
// //
// //                                   margin:
// //                                   const EdgeInsets
// //                                       .only(
// //                                     bottom:
// //                                     16,
// //                                   ),
// //
// //                                   decoration:
// //                                   BoxDecoration(
// //                                     color:
// //                                     containerBg,
// //
// //                                     borderRadius:
// //                                     BorderRadius
// //                                         .circular(
// //                                       20,
// //                                     ).copyWith(
// //                                       topLeft:
// //                                       Radius
// //                                           .zero,
// //                                     ),
// //
// //                                     boxShadow: [
// //                                       BoxShadow(
// //                                         color:
// //                                         const Color(
// //                                           0xFF805253,
// //                                         ).withOpacity(
// //                                           isDark
// //                                               ? 0.01
// //                                               : 0.03,
// //                                         ),
// //                                         blurRadius:
// //                                         16,
// //                                         offset:
// //                                         const Offset(
// //                                           0,
// //                                           6,
// //                                         ),
// //                                       ),
// //                                     ],
// //                                   ),
// //
// //                                   child:
// //                                   Column(
// //                                     crossAxisAlignment:
// //                                     CrossAxisAlignment
// //                                         .start,
// //
// //                                     children: [
// //                                       Text(
// //                                         text,
// //
// //                                         style:
// //                                         GoogleFonts
// //                                             .plusJakartaSans(
// //                                           fontSize:
// //                                           14,
// //                                           color:
// //                                           primaryText,
// //                                           height:
// //                                           1.4,
// //                                         ),
// //                                       ),
// //
// //                                       // Google Search sources
// //                                       _buildSources(
// //                                         data,
// //                                         isDark,
// //                                       ),
// //                                     ],
// //                                   ),
// //                                 ),
// //                               );
// //                             },
// //                           );
// //                         },
// //                       ),
// //                     ),
// //
// //                     // ==================================================
// //                     // QUICK SUGGESTIONS
// //                     // ==================================================
// //
// //                     SizedBox(
// //                       height: 38,
// //
// //                       child:
// //                       ListView.separated(
// //                         padding:
// //                         const EdgeInsets
// //                             .symmetric(
// //                           horizontal: 16,
// //                         ),
// //
// //                         scrollDirection:
// //                         Axis.horizontal,
// //
// //                         itemCount:
// //                         _quickSuggestions
// //                             .length,
// //
// //                         separatorBuilder:
// //                             (
// //                             context,
// //                             index,
// //                             ) {
// //                           return const SizedBox(
// //                             width: 8,
// //                           );
// //                         },
// //
// //                         itemBuilder:
// //                             (
// //                             context,
// //                             index,
// //                             ) {
// //                           return GestureDetector(
// //                             onTap: () =>
// //                                 _handleSendMessage(
// //                                   _quickSuggestions[
// //                                   index],
// //                                 ),
// //
// //                             child:
// //                             Container(
// //                               padding:
// //                               const EdgeInsets
// //                                   .symmetric(
// //                                 horizontal:
// //                                 14,
// //                                 vertical: 8,
// //                               ),
// //
// //                               decoration:
// //                               BoxDecoration(
// //                                 color:
// //                                 containerBg,
// //
// //                                 borderRadius:
// //                                 BorderRadius
// //                                     .circular(
// //                                   9999,
// //                                 ),
// //
// //                                 border:
// //                                 Border
// //                                     .all(
// //                                   color:
// //                                   borderClr,
// //                                   width: 1,
// //                                 ),
// //                               ),
// //
// //                               child:
// //                               Text(
// //                                 _quickSuggestions[
// //                                 index],
// //
// //                                 style:
// //                                 GoogleFonts
// //                                     .plusJakartaSans(
// //                                   fontSize:
// //                                   12,
// //                                   fontWeight:
// //                                   FontWeight
// //                                       .w600,
// //                                   color:
// //                                   const Color(
// //                                     0xFF805253,
// //                                   ),
// //                                 ),
// //                               ),
// //                             ),
// //                           );
// //                         },
// //                       ),
// //                     ),
// //
// //                     const SizedBox(
// //                       height: 10,
// //                     ),
// //
// //                     // ==================================================
// //                     // INPUT COMPOSER
// //                     // ==================================================
// //
// //                     Padding(
// //                       padding:
// //                       const EdgeInsets
// //                           .all(
// //                         16,
// //                       ),
// //
// //                       child: Row(
// //                         children: [
// //                           Expanded(
// //                             child:
// //                             Container(
// //                               padding:
// //                               const EdgeInsets
// //                                   .symmetric(
// //                                 horizontal:
// //                                 16,
// //                               ),
// //
// //                               decoration:
// //                               BoxDecoration(
// //                                 color:
// //                                 containerBg,
// //
// //                                 borderRadius:
// //                                 BorderRadius
// //                                     .circular(
// //                                   9999,
// //                                 ),
// //
// //                                 border:
// //                                 Border
// //                                     .all(
// //                                   color:
// //                                   borderClr,
// //                                 ),
// //                               ),
// //
// //                               child:
// //                               TextField(
// //                                 controller:
// //                                 _textController,
// //
// //                                 enabled:
// //                                 !_isTyping,
// //
// //                                 style:
// //                                 GoogleFonts
// //                                     .plusJakartaSans(
// //                                   color:
// //                                   primaryText,
// //                                   fontSize:
// //                                   14,
// //                                 ),
// //
// //                                 textInputAction:
// //                                 TextInputAction
// //                                     .send,
// //
// //                                 onSubmitted:
// //                                     (_) {
// //                                   if (!_isTyping) {
// //                                     _handleSendMessage();
// //                                   }
// //                                 },
// //
// //                                 decoration:
// //                                 InputDecoration(
// //                                   hintText:
// //                                   'Message Tara...',
// //
// //                                   hintStyle:
// //                                   GoogleFonts
// //                                       .plusJakartaSans(
// //                                     color:
// //                                     const Color(
// //                                       0xFF9295AB,
// //                                     ),
// //                                   ),
// //
// //                                   border:
// //                                   InputBorder
// //                                       .none,
// //                                 ),
// //                               ),
// //                             ),
// //                           ),
// //
// //                           const SizedBox(
// //                             width: 10,
// //                           ),
// //
// //                           GestureDetector(
// //                             onTap:
// //                             _isTyping
// //                                 ? null
// //                                 : () =>
// //                                 _handleSendMessage(),
// //
// //                             child:
// //                             CircleAvatar(
// //                               radius:
// //                               22,
// //
// //                               backgroundColor:
// //                               _isTyping
// //                                   ? const Color(
// //                                 0xFFB9A0A1,
// //                               )
// //                                   : const Color(
// //                                 0xFF805253,
// //                               ),
// //
// //                               child:
// //                               const Icon(
// //                                 Icons
// //                                     .arrow_upward_rounded,
// //                                 color:
// //                                 Colors
// //                                     .white,
// //                                 size: 20,
// //                               ),
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ],
// //                 ),
// //               ],
// //             ),
// //           ),
// //         );
// //       },
// //     );
// //   }
// // }
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:supabase_flutter/supabase_flutter.dart' hide User;
//
// import '../../main.dart';
//
// class ChatbotScreen extends StatefulWidget {
//   const ChatbotScreen({super.key});
//
//   @override
//   State<ChatbotScreen> createState() =>
//       _ChatbotScreenState();
// }
//
// class _ChatbotScreenState
//     extends State<ChatbotScreen>
//     with TickerProviderStateMixin {
//   // ============================================================
//   // CONTROLLERS
//   // ============================================================
//
//   final TextEditingController _textController =
//   TextEditingController();
//
//   final ScrollController _scrollController =
//   ScrollController();
//
//   late AnimationController _bgOrbController;
//   late AnimationController _avatarPulseController;
//
//   // ============================================================
//   // FIREBASE / SUPABASE
//   // ============================================================
//
//   final FirebaseAuth _auth =
//       FirebaseAuth.instance;
//
//   final FirebaseFirestore _firestore =
//       FirebaseFirestore.instance;
//
//   final SupabaseClient _supabase =
//       Supabase.instance.client;
//
//   // ============================================================
//   // STATE
//   // ============================================================
//
//   bool _isTyping = false;
//
//   List<Map<String, dynamic>> _chatHistory = [];
//
//   // ============================================================
//   // QUICK SUGGESTIONS
//   // ============================================================
//
//   final List<String> _quickSuggestions = [
//     'I have severe cramps today 😣',
//     'Tips to boost my mood? ✨',
//     'What should I eat during flow? 🥗',
//     'How to manage period fatigue? 😴',
//   ];
//
//   // ============================================================
//   // INIT
//   // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     _bgOrbController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 8),
//     )..repeat(reverse: true);
//
//     _avatarPulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..repeat(reverse: true);
//
//     _loadChatHistory();
//   }
//
//   // ============================================================
//   // LOAD FIRESTORE CHAT HISTORY
//   // ============================================================
//
//   Future<void> _loadChatHistory() async {
//     final User? user = _auth.currentUser;
//
//     if (user == null) {
//       debugPrint(
//         '❌ Cannot load chat history: user not logged in.',
//       );
//       return;
//     }
//
//     try {
//       final QuerySnapshot<Map<String, dynamic>>
//       snapshot =
//       await _firestore
//           .collection('users')
//           .doc(user.uid)
//           .collection('chat_messages')
//           .orderBy(
//         'timestamp',
//         descending: false,
//       )
//           .get();
//
//       if (!mounted) {
//         return;
//       }
//
//       final List<Map<String, dynamic>>
//       history = [];
//
//       for (final doc in snapshot.docs) {
//         final Map<String, dynamic> data =
//         doc.data();
//
//         history.add({
//           'text':
//           data['text']?.toString() ?? '',
//           'isUser':
//           data['isUser'] == true,
//           'sources':
//           data['sources'] is List
//               ? data['sources']
//               : <dynamic>[],
//         });
//       }
//
//       setState(() {
//         _chatHistory = history;
//       });
//
//       debugPrint(
//         '✅ Chat history loaded: '
//             '${history.length} messages',
//       );
//
//       _scrollToBottom();
//     } catch (e, stackTrace) {
//       debugPrint(
//         '❌ Chat history error: $e',
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//     }
//   }
//
//   // ============================================================
//   // SAVE MESSAGE TO FIRESTORE
//   // ============================================================
//
//   Future<void> _saveMessageToFirestore({
//     required String text,
//     required bool isUser,
//     List<dynamic>? sources,
//   }) async {
//     final User? user = _auth.currentUser;
//
//     if (user == null) {
//       debugPrint(
//         '❌ Cannot save message: user not logged in.',
//       );
//       return;
//     }
//
//     try {
//       final Map<String, dynamic> message = {
//         'text': text,
//         'isUser': isUser,
//         'timestamp':
//         FieldValue.serverTimestamp(),
//       };
//
//       if (!isUser &&
//           sources != null &&
//           sources.isNotEmpty) {
//         message['sources'] = sources;
//       }
//
//       await _firestore
//           .collection('users')
//           .doc(user.uid)
//           .collection('chat_messages')
//           .add(message);
//
//       debugPrint(
//         '✅ ${isUser ? 'User' : 'Tara'} message saved.',
//       );
//     } catch (e) {
//       debugPrint(
//         '❌ Firestore message save error: $e',
//       );
//     }
//   }
//
//   // ============================================================
//   // SCROLL
//   // ============================================================
//
//   void _scrollToBottom() {
//     WidgetsBinding.instance
//         .addPostFrameCallback((_) {
//       if (!_scrollController.hasClients) {
//         return;
//       }
//
//       _scrollController.animateTo(
//         _scrollController.position.maxScrollExtent,
//         duration:
//         const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     });
//   }
//
//   // ============================================================
//   // SEND MESSAGE TO SUPABASE
//   // ============================================================
//
//   Future<void> _handleSendMessage([
//     String? overrideText,
//   ]) async {
//     final String question =
//     (overrideText ??
//         _textController.text)
//         .trim();
//
//     if (question.isEmpty ||
//         _isTyping) {
//       return;
//     }
//
//     final User? user =
//         _auth.currentUser;
//
//     if (user == null) {
//       _showError(
//         'Please log in again to use Tara.',
//       );
//       return;
//     }
//
//     // ----------------------------------------------------------
//     // GET FIREBASE ID TOKEN
//     // ----------------------------------------------------------
//
//     final String? firebaseIdToken =
//     await user.getIdToken();
//
//     if (firebaseIdToken == null ||
//         firebaseIdToken.isEmpty) {
//       _showError(
//         'Unable to authenticate with Tara.',
//       );
//       return;
//     }
//
//     // ----------------------------------------------------------
//     // CLEAR INPUT
//     // ----------------------------------------------------------
//
//     _textController.clear();
//
//     // ----------------------------------------------------------
//     // COPY CURRENT HISTORY
//     // ----------------------------------------------------------
//
//     final List<Map<String, dynamic>>
//     historyForAI =
//     _chatHistory
//         .map(
//           (message) => {
//         'text':
//         message['text'] ?? '',
//         'isUser':
//         message['isUser'] == true,
//       },
//     )
//         .toList();
//
//     // ----------------------------------------------------------
//     // UPDATE UI
//     // ----------------------------------------------------------
//
//     if (mounted) {
//       setState(() {
//         _isTyping = true;
//
//         _chatHistory.add({
//           'text': question,
//           'isUser': true,
//           'sources': <dynamic>[],
//         });
//       });
//     }
//
//     _scrollToBottom();
//
//     try {
//       // ========================================================
//       // 1. SAVE USER MESSAGE
//       // ========================================================
//
//       await _saveMessageToFirestore(
//         text: question,
//         isUser: true,
//       );
//
//       debugPrint(
//         '✅ User message saved.',
//       );
//
//       // ========================================================
//       // 2. CALL SUPABASE EDGE FUNCTION
//       // ========================================================
//
//       debugPrint(
//         '🚀 Calling Supabase tara-chat...',
//       );
//
//       final FunctionResponse functionResponse =
//       await _supabase.functions.invoke(
//         'tara-chat',
//
//         headers: {
//           'Authorization':
//           'Bearer $firebaseIdToken',
//         },
//
//         body: {
//           'question': question,
//
//           // Send history as well.
//           //
//           // Your current test function does not
//           // use this yet, but the personalized
//           // version will.
//           'history': historyForAI,
//         },
//       );
//
//       // ========================================================
//       // 3. READ RESPONSE
//       // ========================================================
//
//       final dynamic rawData =
//           functionResponse.data;
//
//       if (rawData == null) {
//         throw Exception(
//           'Tara returned an empty response.',
//         );
//       }
//
//       if (rawData is! Map) {
//         throw Exception(
//           'Invalid Tara response format.',
//         );
//       }
//
//       final Map<String, dynamic> data =
//       Map<String, dynamic>.from(
//         rawData,
//       );
//
//       // --------------------------------------------------------
//       // SERVER ERROR
//       // --------------------------------------------------------
//
//       if (data['error'] != null) {
//         throw Exception(
//           data['error'].toString(),
//         );
//       }
//
//       // --------------------------------------------------------
//       // ANSWER
//       // --------------------------------------------------------
//
//       final String answer =
//           data['answer']?.toString().trim() ??
//               '';
//
//       if (answer.isEmpty) {
//         throw Exception(
//           'Tara returned an empty answer.',
//         );
//       }
//
//       // --------------------------------------------------------
//       // SOURCES
//       // --------------------------------------------------------
//
//       final List<dynamic> sources =
//       data['sources'] is List
//           ? List<dynamic>.from(
//         data['sources'],
//       )
//           : <dynamic>[];
//
//       debugPrint(
//         '✅ Tara response received.',
//       );
//
//       debugPrint(
//         '🌐 Sources: ${sources.length}',
//       );
//
//       // ========================================================
//       // 4. ADD AI RESPONSE TO LOCAL HISTORY
//       // ========================================================
//
//       if (mounted) {
//         setState(() {
//           _chatHistory.add({
//             'text': answer,
//             'isUser': false,
//             'sources': sources,
//           });
//         });
//       }
//
//       // ========================================================
//       // 5. SAVE AI RESPONSE
//       // ========================================================
//
//       await _saveMessageToFirestore(
//         text: answer,
//         isUser: false,
//         sources: sources,
//       );
//
//       debugPrint(
//         '✅ Tara message saved.',
//       );
//     } catch (e, stackTrace) {
//       debugPrint(
//         '❌ Tara error: $e',
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//
//       // Remove temporary user message
//       // so we don't duplicate it on failure.
//       if (mounted) {
//         setState(() {
//           if (_chatHistory.isNotEmpty &&
//               _chatHistory.last['isUser'] ==
//                   true &&
//               _chatHistory.last['text'] ==
//                   question) {
//             _chatHistory.removeLast();
//           }
//         });
//       }
//
//       _showError(
//         'Tara is temporarily unavailable. Please try again. 🌸',
//       );
//     } finally {
//       if (!mounted) {
//         return;
//       }
//
//       setState(() {
//         _isTyping = false;
//       });
//
//       _scrollToBottom();
//     }
//   }
//
//   // ============================================================
//   // ERROR MESSAGE
//   // ============================================================
//
//   void _showError(String message) {
//     if (!mounted) {
//       return;
//     }
//
//     ScaffoldMessenger.of(context)
//         .showSnackBar(
//       SnackBar(
//         content: Text(message),
//       ),
//     );
//   }
//
//   // ============================================================
//   // BUILD SOURCES
//   // ============================================================
//
//   Widget _buildSources(
//       Map<String, dynamic> data,
//       bool isDark,
//       ) {
//     final dynamic rawSources =
//     data['sources'];
//
//     if (rawSources is! List ||
//         rawSources.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     final List<Map<String, dynamic>>
//     sources =
//     rawSources
//         .whereType<Map>()
//         .map(
//           (source) =>
//       Map<String, dynamic>.from(
//         source,
//       ),
//     )
//         .toList();
//
//     if (sources.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     return Container(
//       margin:
//       const EdgeInsets.only(top: 12),
//       padding:
//       const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isDark
//             ? const Color(0xFF29292E)
//             : const Color(0xFFF7F3F3),
//         borderRadius:
//         BorderRadius.circular(14),
//       ),
//       child: Column(
//         crossAxisAlignment:
//         CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Sources',
//             style:
//             GoogleFonts.plusJakartaSans(
//               fontSize: 12,
//               fontWeight:
//               FontWeight.w700,
//               color: isDark
//                   ? Colors.white
//                   : const Color(
//                 0xFF1A1B20,
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 8),
//
//           ...sources.map(
//                 (source) {
//               final String title =
//                   source['title']
//                       ?.toString() ??
//                       'Web source';
//
//               final String url =
//                   source['url']
//                       ?.toString() ??
//                       '';
//
//               return Padding(
//                 padding:
//                 const EdgeInsets.symmetric(
//                   vertical: 4,
//                 ),
//                 child: Row(
//                   crossAxisAlignment:
//                   CrossAxisAlignment.start,
//                   children: [
//                     const Icon(
//                       Icons
//                           .language_rounded,
//                       size: 17,
//                       color:
//                       Color(0xFF805253),
//                     ),
//
//                     const SizedBox(
//                       width: 8,
//                     ),
//
//                     Expanded(
//                       child: Text(
//                         title,
//                         maxLines: 2,
//                         overflow:
//                         TextOverflow
//                             .ellipsis,
//                         style:
//                         GoogleFonts
//                             .plusJakartaSans(
//                           fontSize: 12,
//                           fontWeight:
//                           FontWeight.w600,
//                           color: isDark
//                               ? Colors.white
//                               : const Color(
//                             0xFF1A1B20,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     if (url.isNotEmpty)
//                       const Padding(
//                         padding:
//                         EdgeInsets.only(
//                           left: 6,
//                         ),
//                         child: Icon(
//                           Icons
//                               .open_in_new_rounded,
//                           size: 14,
//                           color:
//                           Color(0xFF805253),
//                         ),
//                       ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // DISPOSE
//   // ============================================================
//
//   @override
//   void dispose() {
//     _bgOrbController.dispose();
//     _avatarPulseController.dispose();
//     _textController.dispose();
//     _scrollController.dispose();
//
//     super.dispose();
//   }
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(
//       BuildContext context,
//       ) {
//     return ValueListenableBuilder<ThemeMode>(
//       valueListenable:
//       appThemeNotifier,
//       builder: (
//           context,
//           themeMode,
//           child,
//           ) {
//         final bool isDark =
//             themeMode == ThemeMode.dark;
//
//         final Color surfaceBg =
//         isDark
//             ? const Color(
//           0xFF121214,
//         )
//             : const Color(
//           0xFFFAF9FF,
//         );
//
//         final Color containerBg =
//         isDark
//             ? const Color(
//           0xFF1F1F23,
//         )
//             : Colors.white;
//
//         final Color primaryText =
//         isDark
//             ? Colors.white
//             : const Color(
//           0xFF1A1B20,
//         );
//
//         final Color secondaryText =
//         isDark
//             ? const Color(
//           0xFF9295AB,
//         )
//             : const Color(
//           0xFF6C5A58,
//         );
//
//         final Color borderClr =
//         isDark
//             ? const Color(
//           0xFF2B2B30,
//         )
//             : const Color(
//           0xFFEEEDF3,
//         );
//
//         return Scaffold(
//           backgroundColor:
//           surfaceBg,
//
//           body: SafeArea(
//             child: Stack(
//               children: [
//                 // ==================================================
//                 // AMBIENT BACKDROP
//                 // ==================================================
//
//                 AnimatedBuilder(
//                   animation:
//                   _bgOrbController,
//                   builder: (
//                       context,
//                       child,
//                       ) {
//                     return Stack(
//                       children: [
//                         Positioned(
//                           top:
//                           -100 +
//                               (_bgOrbController
//                                   .value *
//                                   40),
//                           left:
//                           -50 +
//                               (_bgOrbController
//                                   .value *
//                                   20),
//                           child: Container(
//                             width: 300,
//                             height: 300,
//                             decoration:
//                             BoxDecoration(
//                               shape:
//                               BoxShape
//                                   .circle,
//                               color:
//                               const Color(
//                                 0xFFFFB3B3,
//                               ).withOpacity(
//                                 isDark
//                                     ? 0.02
//                                     : 0.04,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//
//                 // ==================================================
//                 // MAIN CONTENT
//                 // ==================================================
//
//                 Column(
//                   children: [
//                     // ==================================================
//                     // HEADER
//                     // ==================================================
//
//                     Padding(
//                       padding:
//                       const EdgeInsets
//                           .symmetric(
//                         horizontal: 20,
//                         vertical: 16,
//                       ),
//                       child: Row(
//                         children: [
//                           ScaleTransition(
//                             scale: Tween<
//                                 double>(
//                               begin: 0.96,
//                               end: 1.02,
//                             ).animate(
//                               CurvedAnimation(
//                                 parent:
//                                 _avatarPulseController,
//                                 curve: Curves
//                                     .easeInOut,
//                               ),
//                             ),
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .all(2),
//                               decoration:
//                               BoxDecoration(
//                                 shape:
//                                 BoxShape
//                                     .circle,
//                                 border:
//                                 Border.all(
//                                   color:
//                                   const Color(
//                                     0xFFF6DDDA,
//                                   ),
//                                   width: 1.5,
//                                 ),
//                               ),
//                               child:
//                               const CircleAvatar(
//                                 radius: 22,
//                                 backgroundColor:
//                                 Color(
//                                   0xFFF6DDDA,
//                                 ),
//                                 child:
//                                 Icon(
//                                   Icons
//                                       .face_retouching_natural_rounded,
//                                   color:
//                                   Color(
//                                     0xFF805253,
//                                   ),
//                                   size: 24,
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(
//                             width: 14,
//                           ),
//
//                           Column(
//                             crossAxisAlignment:
//                             CrossAxisAlignment
//                                 .start,
//                             children: [
//                               Text(
//                                 'Tara',
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize:
//                                   18,
//                                   fontWeight:
//                                   FontWeight
//                                       .w700,
//                                   color:
//                                   primaryText,
//                                 ),
//                               ),
//                               Text(
//                                 'Your EaseFlow Companion',
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize:
//                                   13,
//                                   fontWeight:
//                                   FontWeight
//                                       .w500,
//                                   color:
//                                   secondaryText,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     Divider(
//                       color: borderClr,
//                       height: 1,
//                     ),
//
//                     // ==================================================
//                     // CHAT
//                     // ==================================================
//
//                     Expanded(
//                       child:
//                       _chatHistory
//                           .isEmpty
//                           ? Center(
//                         child:
//                         Column(
//                           mainAxisAlignment:
//                           MainAxisAlignment
//                               .center,
//                           children: [
//                             Text(
//                               'Hey there, sweetheart! 🌸',
//                               style:
//                               GoogleFonts
//                                   .literata(
//                                 fontSize:
//                                 22,
//                                 fontWeight:
//                                 FontWeight
//                                     .w600,
//                                 color:
//                                 primaryText,
//                               ),
//                             ),
//                             const SizedBox(
//                               height: 6,
//                             ),
//                             Text(
//                               'How are you feeling today? Ask me anything!',
//                               textAlign:
//                               TextAlign
//                                   .center,
//                               style:
//                               GoogleFonts
//                                   .plusJakartaSans(
//                                 fontSize:
//                                 14,
//                                 color:
//                                 secondaryText,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                           : ListView
//                           .builder(
//                         controller:
//                         _scrollController,
//                         padding:
//                         const EdgeInsets
//                             .all(20),
//                         itemCount:
//                         _chatHistory
//                             .length +
//                             (_isTyping
//                                 ? 1
//                                 : 0),
//                         itemBuilder:
//                             (
//                             context,
//                             index,
//                             ) {
//                           // =================================
//                           // TYPING
//                           // =================================
//
//                           if (index ==
//                               _chatHistory
//                                   .length &&
//                               _isTyping) {
//                             return Align(
//                               alignment:
//                               Alignment
//                                   .centerLeft,
//                               child:
//                               Container(
//                                 padding:
//                                 const EdgeInsets
//                                     .symmetric(
//                                   horizontal:
//                                   16,
//                                   vertical:
//                                   12,
//                                 ),
//                                 margin:
//                                 const EdgeInsets
//                                     .only(
//                                   bottom:
//                                   16,
//                                 ),
//                                 decoration:
//                                 BoxDecoration(
//                                   color:
//                                   containerBg,
//                                   borderRadius:
//                                   BorderRadius
//                                       .circular(
//                                     20,
//                                   ).copyWith(
//                                     topLeft:
//                                     Radius.zero,
//                                   ),
//                                 ),
//                                 child:
//                                 Row(
//                                   mainAxisSize:
//                                   MainAxisSize.min,
//                                   children: [
//                                     const SizedBox(
//                                       width:
//                                       14,
//                                       height:
//                                       14,
//                                       child:
//                                       CircularProgressIndicator(
//                                         strokeWidth:
//                                         2,
//                                         color:
//                                         Color(
//                                           0xFF805253,
//                                         ),
//                                       ),
//                                     ),
//                                     const SizedBox(
//                                       width:
//                                       10,
//                                     ),
//                                     Text(
//                                       'Tara is thinking...',
//                                       style:
//                                       GoogleFonts
//                                           .plusJakartaSans(
//                                         fontSize:
//                                         13,
//                                         color:
//                                         secondaryText,
//                                         fontStyle:
//                                         FontStyle.italic,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           }
//
//                           // =================================
//                           // MESSAGE
//                           // =================================
//
//                           final Map<
//                               String,
//                               dynamic>
//                           data =
//                           _chatHistory[
//                           index];
//
//                           final String
//                           text =
//                               data[
//                               'text']
//                                   ?.toString() ??
//                                   '';
//
//                           final bool
//                           isUser =
//                               data[
//                               'isUser'] ==
//                                   true;
//
//                           // =================================
//                           // USER MESSAGE
//                           // =================================
//
//                           if (isUser) {
//                             return Align(
//                               alignment:
//                               Alignment
//                                   .centerRight,
//                               child:
//                               Container(
//                                 constraints:
//                                 BoxConstraints(
//                                   maxWidth:
//                                   MediaQuery.of(
//                                     context,
//                                   ).size.width *
//                                       0.75,
//                                 ),
//                                 padding:
//                                 const EdgeInsets
//                                     .symmetric(
//                                   horizontal:
//                                   16,
//                                   vertical:
//                                   12,
//                                 ),
//                                 margin:
//                                 const EdgeInsets
//                                     .only(
//                                   bottom:
//                                   16,
//                                 ),
//                                 decoration:
//                                 BoxDecoration(
//                                   color:
//                                   const Color(
//                                     0xFF805253,
//                                   ),
//                                   borderRadius:
//                                   BorderRadius
//                                       .circular(
//                                     20,
//                                   ).copyWith(
//                                     bottomRight:
//                                     Radius.zero,
//                                   ),
//                                 ),
//                                 child:
//                                 Text(
//                                   text,
//                                   style:
//                                   GoogleFonts
//                                       .plusJakartaSans(
//                                     color:
//                                     Colors.white,
//                                     fontSize:
//                                     14,
//                                     height:
//                                     1.4,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }
//
//                           // =================================
//                           // TARA MESSAGE
//                           // =================================
//
//                           return Align(
//                             alignment:
//                             Alignment
//                                 .centerLeft,
//                             child:
//                             Container(
//                               constraints:
//                               BoxConstraints(
//                                 maxWidth:
//                                 MediaQuery.of(
//                                   context,
//                                 ).size.width *
//                                     0.82,
//                               ),
//                               padding:
//                               const EdgeInsets
//                                   .all(
//                                 16,
//                               ),
//                               margin:
//                               const EdgeInsets
//                                   .only(
//                                 bottom:
//                                 16,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   20,
//                                 ).copyWith(
//                                   topLeft:
//                                   Radius.zero,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color:
//                                     const Color(
//                                       0xFF805253,
//                                     ).withOpacity(
//                                       isDark
//                                           ? 0.01
//                                           : 0.03,
//                                     ),
//                                     blurRadius:
//                                     16,
//                                     offset:
//                                     const Offset(
//                                       0,
//                                       6,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               child:
//                               Column(
//                                 crossAxisAlignment:
//                                 CrossAxisAlignment
//                                     .start,
//                                 children: [
//                                   Text(
//                                     text,
//                                     style:
//                                     GoogleFonts
//                                         .plusJakartaSans(
//                                       fontSize:
//                                       14,
//                                       color:
//                                       primaryText,
//                                       height:
//                                       1.4,
//                                     ),
//                                   ),
//
//                                   _buildSources(
//                                     data,
//                                     isDark,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//
//                     // ==================================================
//                     // QUICK SUGGESTIONS
//                     // ==================================================
//
//                     SizedBox(
//                       height: 38,
//                       child:
//                       ListView.separated(
//                         padding:
//                         const EdgeInsets
//                             .symmetric(
//                           horizontal: 16,
//                         ),
//                         scrollDirection:
//                         Axis.horizontal,
//                         itemCount:
//                         _quickSuggestions
//                             .length,
//                         separatorBuilder:
//                             (
//                             context,
//                             index,
//                             ) =>
//                         const SizedBox(
//                           width: 8,
//                         ),
//                         itemBuilder:
//                             (
//                             context,
//                             index,
//                             ) {
//                           return GestureDetector(
//                             onTap:
//                             _isTyping
//                                 ? null
//                                 : () =>
//                                 _handleSendMessage(
//                                   _quickSuggestions[
//                                   index],
//                                 ),
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .symmetric(
//                                 horizontal: 14,
//                                 vertical: 8,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   9999,
//                                 ),
//                                 border:
//                                 Border
//                                     .all(
//                                   color:
//                                   borderClr,
//                                 ),
//                               ),
//                               child:
//                               Text(
//                                 _quickSuggestions[
//                                 index],
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize: 12,
//                                   fontWeight:
//                                   FontWeight
//                                       .w600,
//                                   color:
//                                   const Color(
//                                     0xFF805253,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//
//                     const SizedBox(
//                       height: 10,
//                     ),
//
//                     // ==================================================
//                     // INPUT
//                     // ==================================================
//
//                     Padding(
//                       padding:
//                       const EdgeInsets.all(
//                         16,
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .symmetric(
//                                 horizontal: 16,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   9999,
//                                 ),
//                                 border:
//                                 Border
//                                     .all(
//                                   color:
//                                   borderClr,
//                                 ),
//                               ),
//                               child:
//                               TextField(
//                                 controller:
//                                 _textController,
//                                 enabled:
//                                 !_isTyping,
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   color:
//                                   primaryText,
//                                   fontSize:
//                                   14,
//                                 ),
//                                 textInputAction:
//                                 TextInputAction
//                                     .send,
//                                 onSubmitted:
//                                     (_) {
//                                   if (!_isTyping) {
//                                     _handleSendMessage();
//                                   }
//                                 },
//                                 decoration:
//                                 InputDecoration(
//                                   hintText:
//                                   'Message Tara...',
//                                   hintStyle:
//                                   GoogleFonts
//                                       .plusJakartaSans(
//                                     color:
//                                     const Color(
//                                       0xFF9295AB,
//                                     ),
//                                   ),
//                                   border:
//                                   InputBorder
//                                       .none,
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(
//                             width: 10,
//                           ),
//
//                           GestureDetector(
//                             onTap:
//                             _isTyping
//                                 ? null
//                                 : () =>
//                                 _handleSendMessage(),
//                             child:
//                             CircleAvatar(
//                               radius: 22,
//                               backgroundColor:
//                               _isTyping
//                                   ? const Color(
//                                 0xFFB9A0A1,
//                               )
//                                   : const Color(
//                                 0xFF805253,
//                               ),
//                               child:
//                               const Icon(
//                                 Icons
//                                     .arrow_upward_rounded,
//                                 color:
//                                 Colors.white,
//                                 size: 20,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//
//
// import 'dart:async';
//
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:supabase_flutter/supabase_flutter.dart' hide User;
//
// import '../../main.dart';
//
// class ChatbotScreen extends StatefulWidget {
//   const ChatbotScreen({super.key});
//
//   @override
//   State<ChatbotScreen> createState() =>
//       _ChatbotScreenState();
// }
//
// class _ChatbotScreenState
//     extends State<ChatbotScreen>
//     with TickerProviderStateMixin {
//   // ============================================================
//   // CONTROLLERS
//   // ============================================================
//
//   final TextEditingController _textController =
//   TextEditingController();
//
//   final ScrollController _scrollController =
//   ScrollController();
//
//   late AnimationController _bgOrbController;
//   late AnimationController _avatarPulseController;
//
//   // ============================================================
//   // FIREBASE / SUPABASE
//   // ============================================================
//
//   final FirebaseAuth _auth =
//       FirebaseAuth.instance;
//
//   final FirebaseFirestore _firestore =
//       FirebaseFirestore.instance;
//
//   final SupabaseClient _supabase =
//       Supabase.instance.client;
//
//   // ============================================================
//   // STATE
//   // ============================================================
//
//   bool _isTyping = false;
//   Timer? _chatExpiryTimer;
//
//   List<Map<String, dynamic>> _chatHistory = [];
//
//   // ============================================================
//   // QUICK SUGGESTIONS
//   // ============================================================
//
//   final List<String> _quickSuggestions = [
//     'I have severe cramps today 😣',
//     'Tips to boost my mood? ✨',
//     'What should I eat during flow? 🥗',
//     'How to manage period fatigue? 😴',
//   ];
//
//   // ============================================================
//   // INIT
//   // ============================================================
//
//   @override
//   void initState() {
//     super.initState();
//
//     _bgOrbController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 8),
//     )..repeat(reverse: true);
//
//     _avatarPulseController = AnimationController(
//       vsync: this,
//       duration: const Duration(seconds: 3),
//     )..repeat(reverse: true);
//
//     _loadChatHistory();
//
//     // Keep messages from remaining visible if the chat screen stays open.
//     _chatExpiryTimer = Timer.periodic(
//       const Duration(minutes: 1),
//           (_) => _removeExpiredMessagesFromView(),
//     );
//   }
//
//   void _removeExpiredMessagesFromView() {
//     if (!mounted) return;
//
//     final DateTime now = DateTime.now();
//     final int previousLength = _chatHistory.length;
//     _chatHistory.removeWhere((message) {
//       final dynamic expiry = message['_expiresAt'];
//       return expiry is DateTime && !expiry.isAfter(now);
//     });
//
//     if (_chatHistory.length != previousLength) {
//       setState(() {});
//     }
//   }
//
//   // ============================================================
//   // LOAD FIRESTORE CHAT HISTORY
//   // ============================================================
//
//   Future<void> _loadChatHistory() async {
//     final User? user = _auth.currentUser;
//
//     if (user == null) {
//       debugPrint(
//         '❌ Cannot load chat history: user not logged in.',
//       );
//       return;
//     }
//
//     try {
//       final QuerySnapshot<Map<String, dynamic>>
//       snapshot =
//       await _firestore
//           .collection('users')
//           .doc(user.uid)
//           .collection('chat_messages')
//           .orderBy(
//         'timestamp',
//         descending: false,
//       )
//           .get();
//
//       if (!mounted) {
//         return;
//       }
//
//       final List<Map<String, dynamic>>
//       history = [];
//
//       final DateTime now = DateTime.now();
//       final DateTime cutoff =
//       now.subtract(const Duration(hours: 24));
//
//       for (final doc in snapshot.docs) {
//         final Map<String, dynamic> data = doc.data();
//         final dynamic expiresAtValue = data['expiresAt'];
//         final dynamic timestampValue = data['timestamp'];
//
//         // Support both new messages (expiresAt) and older messages
//         // that were saved before automatic expiry was added.
//         final bool expiredByExpiryField =
//             expiresAtValue is Timestamp &&
//                 !expiresAtValue.toDate().isAfter(now);
//         final bool expiredByCreationTime =
//             timestampValue is Timestamp &&
//                 timestampValue.toDate().isBefore(cutoff);
//
//         if (expiredByExpiryField || expiredByCreationTime) {
//           try {
//             await doc.reference.delete();
//           } catch (e) {
//             debugPrint('Could not delete expired chat message: $e');
//           }
//           continue;
//         }
//
//         final DateTime messageExpiry = expiresAtValue is Timestamp
//             ? expiresAtValue.toDate()
//             : (timestampValue is Timestamp
//             ? timestampValue.toDate().add(const Duration(hours: 24))
//             : now.add(const Duration(hours: 24)));
//
//         history.add({
//           'text': data['text']?.toString() ?? '',
//           'isUser': data['isUser'] == true,
//           'sources': data['sources'] is List
//               ? data['sources']
//               : <dynamic>[],
//           '_expiresAt': messageExpiry,
//         });
//       }
//
//       setState(() {
//         _chatHistory = history;
//       });
//
//       debugPrint(
//         '✅ Chat history loaded: '
//             '${history.length} messages',
//       );
//
//       _scrollToBottom();
//     } catch (e, stackTrace) {
//       debugPrint(
//         '❌ Chat history error: $e',
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//     }
//   }
//
//   // ============================================================
//   // SAVE MESSAGE TO FIRESTORE
//   // ============================================================
//
//   Future<void> _saveMessageToFirestore({
//     required String text,
//     required bool isUser,
//     List<dynamic>? sources,
//   }) async {
//     final User? user = _auth.currentUser;
//
//     if (user == null) {
//       debugPrint(
//         '❌ Cannot save message: user not logged in.',
//       );
//       return;
//     }
//
//     try {
//       final DateTime createdAt = DateTime.now();
//       final Map<String, dynamic> message = {
//         'text': text,
//         'isUser': isUser,
//         'timestamp': FieldValue.serverTimestamp(),
//         // Firestore TTL uses this field for background deletion.
//         'expiresAt': Timestamp.fromDate(
//           createdAt.add(const Duration(hours: 24)),
//         ),
//       };
//
//       if (!isUser &&
//           sources != null &&
//           sources.isNotEmpty) {
//         message['sources'] = sources;
//       }
//
//       await _firestore
//           .collection('users')
//           .doc(user.uid)
//           .collection('chat_messages')
//           .add(message);
//
//       debugPrint(
//         '✅ ${isUser ? 'User' : 'Tara'} message saved.',
//       );
//     } catch (e) {
//       debugPrint(
//         '❌ Firestore message save error: $e',
//       );
//     }
//   }
//
//   // ============================================================
//   // SCROLL
//   // ============================================================
//
//   void _scrollToBottom() {
//     WidgetsBinding.instance
//         .addPostFrameCallback((_) {
//       if (!_scrollController.hasClients) {
//         return;
//       }
//
//       _scrollController.animateTo(
//         _scrollController.position.maxScrollExtent,
//         duration:
//         const Duration(milliseconds: 300),
//         curve: Curves.easeOut,
//       );
//     });
//   }
//
//   // ============================================================
//   // SEND MESSAGE TO SUPABASE
//   // ============================================================
//
//   Future<void> _handleSendMessage([
//     String? overrideText,
//   ]) async {
//     final String question =
//     (overrideText ??
//         _textController.text)
//         .trim();
//
//     if (question.isEmpty ||
//         _isTyping) {
//       return;
//     }
//
//     final User? user =
//         _auth.currentUser;
//
//     if (user == null) {
//       _showError(
//         'Please log in again to use Tara.',
//       );
//       return;
//     }
//
//     // ----------------------------------------------------------
//     // GET FIREBASE ID TOKEN
//     // ----------------------------------------------------------
//
//     final String? firebaseIdToken =
//     await user.getIdToken();
//
//     if (firebaseIdToken == null ||
//         firebaseIdToken.isEmpty) {
//       _showError(
//         'Unable to authenticate with Tara.',
//       );
//       return;
//     }
//
//     // ----------------------------------------------------------
//     // CLEAR INPUT
//     // ----------------------------------------------------------
//
//     _textController.clear();
//
//     // ----------------------------------------------------------
//     // COPY CURRENT HISTORY
//     // ----------------------------------------------------------
//
//     final List<Map<String, dynamic>>
//     historyForAI =
//     _chatHistory
//         .map(
//           (message) => {
//         'text':
//         message['text'] ?? '',
//         'isUser':
//         message['isUser'] == true,
//       },
//     )
//         .toList();
//
//     // ----------------------------------------------------------
//     // UPDATE UI
//     // ----------------------------------------------------------
//
//     if (mounted) {
//       setState(() {
//         _isTyping = true;
//
//         _chatHistory.add({
//           'text': question,
//           'isUser': true,
//           'sources': <dynamic>[],
//           '_expiresAt': DateTime.now().add(const Duration(hours: 24)),
//         });
//       });
//     }
//
//     _scrollToBottom();
//
//     try {
//       // ========================================================
//       // 1. SAVE USER MESSAGE
//       // ========================================================
//
//       await _saveMessageToFirestore(
//         text: question,
//         isUser: true,
//       );
//
//       debugPrint(
//         '✅ User message saved.',
//       );
//
//       // ========================================================
//       // 2. CALL SUPABASE EDGE FUNCTION
//       // ========================================================
//
//       // Use the configured Supabase project URL for diagnostics.
//       // Keep this URL identical to the one used in Supabase.initialize().
//       const String supabaseUrl =
//           'https://naxrmnuvtldnaxgcbmar.supabase.co';
//
//       debugPrint('🚀 Calling Supabase tara-chat...');
//       debugPrint('🌐 Supabase URL: $supabaseUrl');
//       debugPrint(
//         '🎯 Function endpoint: '
//             '$supabaseUrl/functions/v1/tara-chat',
//       );
//       debugPrint('🎯 Function name: tara-chat');
//
//       final FunctionResponse functionResponse =
//       await _supabase.functions.invoke(
//         'tara-chat',
//
//         headers: {
//           'Authorization':
//           'Bearer $firebaseIdToken',
//         },
//
//         body: {
//           'question': question,
//
//           // Send history as well.
//           //
//           // Your current test function does not
//           // use this yet, but the personalized
//           // version will.
//           'history': historyForAI,
//         },
//       );
//
//       // ========================================================
//       // 3. READ RESPONSE
//       // ========================================================
//
//       final dynamic rawData =
//           functionResponse.data;
//
//       if (rawData == null) {
//         throw Exception(
//           'Tara returned an empty response.',
//         );
//       }
//
//       if (rawData is! Map) {
//         throw Exception(
//           'Invalid Tara response format.',
//         );
//       }
//
//       final Map<String, dynamic> data =
//       Map<String, dynamic>.from(
//         rawData,
//       );
//
//       // --------------------------------------------------------
//       // SERVER ERROR
//       // --------------------------------------------------------
//
//       if (data['error'] != null) {
//         throw Exception(
//           data['error'].toString(),
//         );
//       }
//
//       // --------------------------------------------------------
//       // ANSWER
//       // --------------------------------------------------------
//
//       final String answer =
//           data['answer']?.toString().trim() ??
//               '';
//
//       if (answer.isEmpty) {
//         throw Exception(
//           'Tara returned an empty answer.',
//         );
//       }
//
//       // --------------------------------------------------------
//       // SOURCES
//       // --------------------------------------------------------
//
//       final List<dynamic> sources =
//       data['sources'] is List
//           ? List<dynamic>.from(
//         data['sources'],
//       )
//           : <dynamic>[];
//
//       debugPrint(
//         '✅ Tara response received.',
//       );
//
//       debugPrint(
//         '🌐 Sources: ${sources.length}',
//       );
//
//       // ========================================================
//       // 4. ADD AI RESPONSE TO LOCAL HISTORY
//       // ========================================================
//
//       if (mounted) {
//         setState(() {
//           _chatHistory.add({
//             'text': answer,
//             'isUser': false,
//             'sources': sources,
//             '_expiresAt': DateTime.now().add(const Duration(hours: 24)),
//           });
//         });
//       }
//
//       // ========================================================
//       // 5. SAVE AI RESPONSE
//       // ========================================================
//
//       await _saveMessageToFirestore(
//         text: answer,
//         isUser: false,
//         sources: sources,
//       );
//
//       debugPrint(
//         '✅ Tara message saved.',
//       );
//     } catch (e, stackTrace) {
//       debugPrint(
//         '❌ Tara error: $e',
//       );
//
//       debugPrintStack(
//         stackTrace: stackTrace,
//       );
//
//       // Remove temporary user message
//       // so we don't duplicate it on failure.
//       if (mounted) {
//         setState(() {
//           if (_chatHistory.isNotEmpty &&
//               _chatHistory.last['isUser'] ==
//                   true &&
//               _chatHistory.last['text'] ==
//                   question) {
//             _chatHistory.removeLast();
//           }
//         });
//       }
//
//       _showError(
//         'Tara is temporarily unavailable. Please try again. 🌸',
//       );
//     } finally {
//       if (!mounted) {
//         return;
//       }
//
//       setState(() {
//         _isTyping = false;
//       });
//
//       _scrollToBottom();
//     }
//   }
//
//   // ============================================================
//   // ERROR MESSAGE
//   // ============================================================
//
//   void _showError(String message) {
//     if (!mounted) {
//       return;
//     }
//
//     ScaffoldMessenger.of(context)
//         .showSnackBar(
//       SnackBar(
//         content: Text(message),
//       ),
//     );
//   }
//
//   // ============================================================
//   // BUILD SOURCES
//   // ============================================================
//
//   Widget _buildSources(
//       Map<String, dynamic> data,
//       bool isDark,
//       ) {
//     final dynamic rawSources =
//     data['sources'];
//
//     if (rawSources is! List ||
//         rawSources.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     final List<Map<String, dynamic>>
//     sources =
//     rawSources
//         .whereType<Map>()
//         .map(
//           (source) =>
//       Map<String, dynamic>.from(
//         source,
//       ),
//     )
//         .toList();
//
//     if (sources.isEmpty) {
//       return const SizedBox.shrink();
//     }
//
//     return Container(
//       margin:
//       const EdgeInsets.only(top: 12),
//       padding:
//       const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isDark
//             ? const Color(0xFF29292E)
//             : const Color(0xFFF7F3F3),
//         borderRadius:
//         BorderRadius.circular(14),
//       ),
//       child: Column(
//         crossAxisAlignment:
//         CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Sources',
//             style:
//             GoogleFonts.plusJakartaSans(
//               fontSize: 12,
//               fontWeight:
//               FontWeight.w700,
//               color: isDark
//                   ? Colors.white
//                   : const Color(
//                 0xFF1A1B20,
//               ),
//             ),
//           ),
//
//           const SizedBox(height: 8),
//
//           ...sources.map(
//                 (source) {
//               final String title =
//                   source['title']
//                       ?.toString() ??
//                       'Web source';
//
//               final String url =
//                   source['url']
//                       ?.toString() ??
//                       '';
//
//               return Padding(
//                 padding:
//                 const EdgeInsets.symmetric(
//                   vertical: 4,
//                 ),
//                 child: Row(
//                   crossAxisAlignment:
//                   CrossAxisAlignment.start,
//                   children: [
//                     const Icon(
//                       Icons
//                           .language_rounded,
//                       size: 17,
//                       color:
//                       Color(0xFF805253),
//                     ),
//
//                     const SizedBox(
//                       width: 8,
//                     ),
//
//                     Expanded(
//                       child: Text(
//                         title,
//                         maxLines: 2,
//                         overflow:
//                         TextOverflow
//                             .ellipsis,
//                         style:
//                         GoogleFonts
//                             .plusJakartaSans(
//                           fontSize: 12,
//                           fontWeight:
//                           FontWeight.w600,
//                           color: isDark
//                               ? Colors.white
//                               : const Color(
//                             0xFF1A1B20,
//                           ),
//                         ),
//                       ),
//                     ),
//
//                     if (url.isNotEmpty)
//                       const Padding(
//                         padding:
//                         EdgeInsets.only(
//                           left: 6,
//                         ),
//                         child: Icon(
//                           Icons
//                               .open_in_new_rounded,
//                           size: 14,
//                           color:
//                           Color(0xFF805253),
//                         ),
//                       ),
//                   ],
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ============================================================
//   // DISPOSE
//   // ============================================================
//
//   @override
//   void dispose() {
//     _chatExpiryTimer?.cancel();
//     _bgOrbController.dispose();
//     _avatarPulseController.dispose();
//     _textController.dispose();
//     _scrollController.dispose();
//
//     super.dispose();
//   }
//
//   // ============================================================
//   // BUILD
//   // ============================================================
//
//   @override
//   Widget build(
//       BuildContext context,
//       ) {
//     return ValueListenableBuilder<ThemeMode>(
//       valueListenable:
//       appThemeNotifier,
//       builder: (
//           context,
//           themeMode,
//           child,
//           ) {
//         final bool isDark =
//             themeMode == ThemeMode.dark;
//
//         final Color surfaceBg =
//         isDark
//             ? const Color(
//           0xFF121214,
//         )
//             : const Color(
//           0xFFFAF9FF,
//         );
//
//         final Color containerBg =
//         isDark
//             ? const Color(
//           0xFF1F1F23,
//         )
//             : Colors.white;
//
//         final Color primaryText =
//         isDark
//             ? Colors.white
//             : const Color(
//           0xFF1A1B20,
//         );
//
//         final Color secondaryText =
//         isDark
//             ? const Color(
//           0xFF9295AB,
//         )
//             : const Color(
//           0xFF6C5A58,
//         );
//
//         final Color borderClr =
//         isDark
//             ? const Color(
//           0xFF2B2B30,
//         )
//             : const Color(
//           0xFFEEEDF3,
//         );
//
//         return Scaffold(
//           backgroundColor:
//           surfaceBg,
//
//           body: SafeArea(
//             child: Stack(
//               children: [
//                 // ==================================================
//                 // AMBIENT BACKDROP
//                 // ==================================================
//
//                 AnimatedBuilder(
//                   animation:
//                   _bgOrbController,
//                   builder: (
//                       context,
//                       child,
//                       ) {
//                     return Stack(
//                       children: [
//                         Positioned(
//                           top:
//                           -100 +
//                               (_bgOrbController
//                                   .value *
//                                   40),
//                           left:
//                           -50 +
//                               (_bgOrbController
//                                   .value *
//                                   20),
//                           child: Container(
//                             width: 300,
//                             height: 300,
//                             decoration:
//                             BoxDecoration(
//                               shape:
//                               BoxShape
//                                   .circle,
//                               color:
//                               const Color(
//                                 0xFFFFB3B3,
//                               ).withOpacity(
//                                 isDark
//                                     ? 0.02
//                                     : 0.04,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//
//                 // ==================================================
//                 // MAIN CONTENT
//                 // ==================================================
//
//                 Column(
//                   children: [
//                     // ==================================================
//                     // HEADER
//                     // ==================================================
//
//                     Padding(
//                       padding:
//                       const EdgeInsets
//                           .symmetric(
//                         horizontal: 20,
//                         vertical: 16,
//                       ),
//                       child: Row(
//                         children: [
//                           ScaleTransition(
//                             scale: Tween<
//                                 double>(
//                               begin: 0.96,
//                               end: 1.02,
//                             ).animate(
//                               CurvedAnimation(
//                                 parent:
//                                 _avatarPulseController,
//                                 curve: Curves
//                                     .easeInOut,
//                               ),
//                             ),
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .all(2),
//                               decoration:
//                               BoxDecoration(
//                                 shape:
//                                 BoxShape
//                                     .circle,
//                                 border:
//                                 Border.all(
//                                   color:
//                                   const Color(
//                                     0xFFF6DDDA,
//                                   ),
//                                   width: 1.5,
//                                 ),
//                               ),
//                               child:
//                               const CircleAvatar(
//                                 radius: 22,
//                                 backgroundColor:
//                                 Color(
//                                   0xFFF6DDDA,
//                                 ),
//                                 child:
//                                 Icon(
//                                   Icons
//                                       .face_retouching_natural_rounded,
//                                   color:
//                                   Color(
//                                     0xFF805253,
//                                   ),
//                                   size: 24,
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(
//                             width: 14,
//                           ),
//
//                           Column(
//                             crossAxisAlignment:
//                             CrossAxisAlignment
//                                 .start,
//                             children: [
//                               Text(
//                                 'Tara',
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize:
//                                   18,
//                                   fontWeight:
//                                   FontWeight
//                                       .w700,
//                                   color:
//                                   primaryText,
//                                 ),
//                               ),
//                               Text(
//                                 'Your EaseFlow Companion',
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize:
//                                   13,
//                                   fontWeight:
//                                   FontWeight
//                                       .w500,
//                                   color:
//                                   secondaryText,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     Divider(
//                       color: borderClr,
//                       height: 1,
//                     ),
//
//                     // ==================================================
//                     // CHAT
//                     // ==================================================
//
//                     Expanded(
//                       child:
//                       _chatHistory
//                           .isEmpty
//                           ? Center(
//                         child:
//                         Column(
//                           mainAxisAlignment:
//                           MainAxisAlignment
//                               .center,
//                           children: [
//                             Text(
//                               'Hey there, sweetheart! 🌸',
//                               style:
//                               GoogleFonts
//                                   .literata(
//                                 fontSize:
//                                 22,
//                                 fontWeight:
//                                 FontWeight
//                                     .w600,
//                                 color:
//                                 primaryText,
//                               ),
//                             ),
//                             const SizedBox(
//                               height: 6,
//                             ),
//                             Text(
//                               'How are you feeling today? Ask me anything!',
//                               textAlign:
//                               TextAlign
//                                   .center,
//                               style:
//                               GoogleFonts
//                                   .plusJakartaSans(
//                                 fontSize:
//                                 14,
//                                 color:
//                                 secondaryText,
//                               ),
//                             ),
//                           ],
//                         ),
//                       )
//                           : ListView
//                           .builder(
//                         controller:
//                         _scrollController,
//                         padding:
//                         const EdgeInsets
//                             .all(20),
//                         itemCount:
//                         _chatHistory
//                             .length +
//                             (_isTyping
//                                 ? 1
//                                 : 0),
//                         itemBuilder:
//                             (
//                             context,
//                             index,
//                             ) {
//                           // =================================
//                           // TYPING
//                           // =================================
//
//                           if (index ==
//                               _chatHistory
//                                   .length &&
//                               _isTyping) {
//                             return Align(
//                               alignment:
//                               Alignment
//                                   .centerLeft,
//                               child:
//                               Container(
//                                 padding:
//                                 const EdgeInsets
//                                     .symmetric(
//                                   horizontal:
//                                   16,
//                                   vertical:
//                                   12,
//                                 ),
//                                 margin:
//                                 const EdgeInsets
//                                     .only(
//                                   bottom:
//                                   16,
//                                 ),
//                                 decoration:
//                                 BoxDecoration(
//                                   color:
//                                   containerBg,
//                                   borderRadius:
//                                   BorderRadius
//                                       .circular(
//                                     20,
//                                   ).copyWith(
//                                     topLeft:
//                                     Radius.zero,
//                                   ),
//                                 ),
//                                 child:
//                                 Row(
//                                   mainAxisSize:
//                                   MainAxisSize.min,
//                                   children: [
//                                     const SizedBox(
//                                       width:
//                                       14,
//                                       height:
//                                       14,
//                                       child:
//                                       CircularProgressIndicator(
//                                         strokeWidth:
//                                         2,
//                                         color:
//                                         Color(
//                                           0xFF805253,
//                                         ),
//                                       ),
//                                     ),
//                                     const SizedBox(
//                                       width:
//                                       10,
//                                     ),
//                                     Text(
//                                       'Tara is thinking...',
//                                       style:
//                                       GoogleFonts
//                                           .plusJakartaSans(
//                                         fontSize:
//                                         13,
//                                         color:
//                                         secondaryText,
//                                         fontStyle:
//                                         FontStyle.italic,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             );
//                           }
//
//                           // =================================
//                           // MESSAGE
//                           // =================================
//
//                           final Map<
//                               String,
//                               dynamic>
//                           data =
//                           _chatHistory[
//                           index];
//
//                           final String
//                           text =
//                               data[
//                               'text']
//                                   ?.toString() ??
//                                   '';
//
//                           final bool
//                           isUser =
//                               data[
//                               'isUser'] ==
//                                   true;
//
//                           // =================================
//                           // USER MESSAGE
//                           // =================================
//
//                           if (isUser) {
//                             return Align(
//                               alignment:
//                               Alignment
//                                   .centerRight,
//                               child:
//                               Container(
//                                 constraints:
//                                 BoxConstraints(
//                                   maxWidth:
//                                   MediaQuery.of(
//                                     context,
//                                   ).size.width *
//                                       0.75,
//                                 ),
//                                 padding:
//                                 const EdgeInsets
//                                     .symmetric(
//                                   horizontal:
//                                   16,
//                                   vertical:
//                                   12,
//                                 ),
//                                 margin:
//                                 const EdgeInsets
//                                     .only(
//                                   bottom:
//                                   16,
//                                 ),
//                                 decoration:
//                                 BoxDecoration(
//                                   color:
//                                   const Color(
//                                     0xFF805253,
//                                   ),
//                                   borderRadius:
//                                   BorderRadius
//                                       .circular(
//                                     20,
//                                   ).copyWith(
//                                     bottomRight:
//                                     Radius.zero,
//                                   ),
//                                 ),
//                                 child:
//                                 Text(
//                                   text,
//                                   style:
//                                   GoogleFonts
//                                       .plusJakartaSans(
//                                     color:
//                                     Colors.white,
//                                     fontSize:
//                                     14,
//                                     height:
//                                     1.4,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }
//
//                           // =================================
//                           // TARA MESSAGE
//                           // =================================
//
//                           return Align(
//                             alignment:
//                             Alignment
//                                 .centerLeft,
//                             child:
//                             Container(
//                               constraints:
//                               BoxConstraints(
//                                 maxWidth:
//                                 MediaQuery.of(
//                                   context,
//                                 ).size.width *
//                                     0.82,
//                               ),
//                               padding:
//                               const EdgeInsets
//                                   .all(
//                                 16,
//                               ),
//                               margin:
//                               const EdgeInsets
//                                   .only(
//                                 bottom:
//                                 16,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   20,
//                                 ).copyWith(
//                                   topLeft:
//                                   Radius.zero,
//                                 ),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color:
//                                     const Color(
//                                       0xFF805253,
//                                     ).withOpacity(
//                                       isDark
//                                           ? 0.01
//                                           : 0.03,
//                                     ),
//                                     blurRadius:
//                                     16,
//                                     offset:
//                                     const Offset(
//                                       0,
//                                       6,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               child:
//                               Column(
//                                 crossAxisAlignment:
//                                 CrossAxisAlignment
//                                     .start,
//                                 children: [
//                                   Text(
//                                     text,
//                                     style:
//                                     GoogleFonts
//                                         .plusJakartaSans(
//                                       fontSize:
//                                       14,
//                                       color:
//                                       primaryText,
//                                       height:
//                                       1.4,
//                                     ),
//                                   ),
//
//                                   _buildSources(
//                                     data,
//                                     isDark,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//
//                     // ==================================================
//                     // QUICK SUGGESTIONS
//                     // ==================================================
//
//                     SizedBox(
//                       height: 38,
//                       child:
//                       ListView.separated(
//                         padding:
//                         const EdgeInsets
//                             .symmetric(
//                           horizontal: 16,
//                         ),
//                         scrollDirection:
//                         Axis.horizontal,
//                         itemCount:
//                         _quickSuggestions
//                             .length,
//                         separatorBuilder:
//                             (
//                             context,
//                             index,
//                             ) =>
//                         const SizedBox(
//                           width: 8,
//                         ),
//                         itemBuilder:
//                             (
//                             context,
//                             index,
//                             ) {
//                           return GestureDetector(
//                             onTap:
//                             _isTyping
//                                 ? null
//                                 : () =>
//                                 _handleSendMessage(
//                                   _quickSuggestions[
//                                   index],
//                                 ),
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .symmetric(
//                                 horizontal: 14,
//                                 vertical: 8,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   9999,
//                                 ),
//                                 border:
//                                 Border
//                                     .all(
//                                   color:
//                                   borderClr,
//                                 ),
//                               ),
//                               child:
//                               Text(
//                                 _quickSuggestions[
//                                 index],
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   fontSize: 12,
//                                   fontWeight:
//                                   FontWeight
//                                       .w600,
//                                   color:
//                                   const Color(
//                                     0xFF805253,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//
//                     const SizedBox(
//                       height: 10,
//                     ),
//
//                     // ==================================================
//                     // INPUT
//                     // ==================================================
//
//                     Padding(
//                       padding:
//                       const EdgeInsets.all(
//                         16,
//                       ),
//                       child: Row(
//                         children: [
//                           Expanded(
//                             child:
//                             Container(
//                               padding:
//                               const EdgeInsets
//                                   .symmetric(
//                                 horizontal: 16,
//                               ),
//                               decoration:
//                               BoxDecoration(
//                                 color:
//                                 containerBg,
//                                 borderRadius:
//                                 BorderRadius
//                                     .circular(
//                                   9999,
//                                 ),
//                                 border:
//                                 Border
//                                     .all(
//                                   color:
//                                   borderClr,
//                                 ),
//                               ),
//                               child:
//                               TextField(
//                                 controller:
//                                 _textController,
//                                 enabled:
//                                 !_isTyping,
//                                 style:
//                                 GoogleFonts
//                                     .plusJakartaSans(
//                                   color:
//                                   primaryText,
//                                   fontSize:
//                                   14,
//                                 ),
//                                 textInputAction:
//                                 TextInputAction
//                                     .send,
//                                 onSubmitted:
//                                     (_) {
//                                   if (!_isTyping) {
//                                     _handleSendMessage();
//                                   }
//                                 },
//                                 decoration:
//                                 InputDecoration(
//                                   hintText:
//                                   'Message Tara...',
//                                   hintStyle:
//                                   GoogleFonts
//                                       .plusJakartaSans(
//                                     color:
//                                     const Color(
//                                       0xFF9295AB,
//                                     ),
//                                   ),
//                                   border:
//                                   InputBorder
//                                       .none,
//                                 ),
//                               ),
//                             ),
//                           ),
//
//                           const SizedBox(
//                             width: 10,
//                           ),
//
//                           GestureDetector(
//                             onTap:
//                             _isTyping
//                                 ? null
//                                 : () =>
//                                 _handleSendMessage(),
//                             child:
//                             CircleAvatar(
//                               radius: 22,
//                               backgroundColor:
//                               _isTyping
//                                   ? const Color(
//                                 0xFFB9A0A1,
//                               )
//                                   : const Color(
//                                 0xFF805253,
//                               ),
//                               child:
//                               const Icon(
//                                 Icons
//                                     .arrow_upward_rounded,
//                                 color:
//                                 Colors.white,
//                                 size: 20,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;

import '../../main.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() =>
      _ChatbotScreenState();
}

class _ChatbotScreenState
    extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  static const String _taraResponseInstructions = '''
You are Tara, the concise menstrual-wellness companion inside EaseFlow.
Reply in 4–5 short lines maximum, using simple, empathetic language and practical next steps.
Consider the user's stated symptoms and relevant cycle context; never diagnose or promise a cure.
Mention EaseBand only when relevant to period pain or cramps: explain that it may support comfort/pain relief according to its instructions, and do not invent clinical claims or usage details.
For severe, unusual, worsening pain, fainting, fever, very heavy bleeding, or possible pregnancy complications, recommend prompt professional medical care.
Do not repeat the question, add long introductions, or use lengthy bullet lists.
''';

  // ============================================================
  // CONTROLLERS
  // ============================================================

  final TextEditingController _textController =
  TextEditingController();

  final ScrollController _scrollController =
  ScrollController();

  late AnimationController _bgOrbController;
  late AnimationController _avatarPulseController;

  // ============================================================
  // FIREBASE / SUPABASE
  // ============================================================

  final FirebaseAuth _auth =
      FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final SupabaseClient _supabase =
      Supabase.instance.client;

  // ============================================================
  // STATE
  // ============================================================

  bool _isTyping = false;
  Timer? _chatExpiryTimer;

  List<Map<String, dynamic>> _chatHistory = [];

  // ============================================================
  // QUICK SUGGESTIONS
  // ============================================================

  final List<String> _quickSuggestions = [
    'I have severe cramps today 😣',
    'Tips to boost my mood? ✨',
    'What should I eat during flow? 🥗',
    'How to manage period fatigue? 😴',
  ];

  // ============================================================
  // INIT
  // ============================================================

  @override
  void initState() {
    super.initState();

    _bgOrbController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat(reverse: true);

    _avatarPulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _loadChatHistory();

    // Keep messages from remaining visible if the chat screen stays open.
    _chatExpiryTimer = Timer.periodic(
      const Duration(minutes: 1),
          (_) => _removeExpiredMessagesFromView(),
    );
  }

  void _removeExpiredMessagesFromView() {
    if (!mounted) return;

    final DateTime now = DateTime.now();
    final int previousLength = _chatHistory.length;
    _chatHistory.removeWhere((message) {
      final dynamic expiry = message['_expiresAt'];
      return expiry is DateTime && !expiry.isAfter(now);
    });

    if (_chatHistory.length != previousLength) {
      setState(() {});
    }
  }

  // ============================================================
  // LOAD FIRESTORE CHAT HISTORY
  // ============================================================

  Future<void> _loadChatHistory() async {
    final User? user = _auth.currentUser;

    if (user == null) {
      debugPrint(
        '❌ Cannot load chat history: user not logged in.',
      );
      return;
    }

    try {
      final QuerySnapshot<Map<String, dynamic>>
      snapshot =
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('chat_messages')
          .orderBy(
        'timestamp',
        descending: false,
      )
          .get();

      if (!mounted) {
        return;
      }

      final List<Map<String, dynamic>>
      history = [];

      final DateTime now = DateTime.now();
      final DateTime cutoff =
      now.subtract(const Duration(hours: 24));

      for (final doc in snapshot.docs) {
        final Map<String, dynamic> data = doc.data();
        final dynamic expiresAtValue = data['expiresAt'];
        final dynamic timestampValue = data['timestamp'];

        // Support both new messages (expiresAt) and older messages
        // that were saved before automatic expiry was added.
        final bool expiredByExpiryField =
            expiresAtValue is Timestamp &&
                !expiresAtValue.toDate().isAfter(now);
        final bool expiredByCreationTime =
            timestampValue is Timestamp &&
                timestampValue.toDate().isBefore(cutoff);

        if (expiredByExpiryField || expiredByCreationTime) {
          try {
            await doc.reference.delete();
          } catch (e) {
            debugPrint('Could not delete expired chat message: $e');
          }
          continue;
        }

        final DateTime messageExpiry = expiresAtValue is Timestamp
            ? expiresAtValue.toDate()
            : (timestampValue is Timestamp
            ? timestampValue.toDate().add(const Duration(hours: 24))
            : now.add(const Duration(hours: 24)));

        history.add({
          'text': data['text']?.toString() ?? '',
          'isUser': data['isUser'] == true,
          'sources': data['sources'] is List
              ? data['sources']
              : <dynamic>[],
          '_expiresAt': messageExpiry,
        });
      }

      setState(() {
        _chatHistory = history;
      });

      debugPrint(
        '✅ Chat history loaded: '
            '${history.length} messages',
      );

      _scrollToBottom();
    } catch (e, stackTrace) {
      debugPrint(
        '❌ Chat history error: $e',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );
    }
  }

  // ============================================================
  // SAVE MESSAGE TO FIRESTORE
  // ============================================================

  Future<void> _saveMessageToFirestore({
    required String text,
    required bool isUser,
    List<dynamic>? sources,
  }) async {
    final User? user = _auth.currentUser;

    if (user == null) {
      debugPrint(
        '❌ Cannot save message: user not logged in.',
      );
      return;
    }

    try {
      final DateTime createdAt = DateTime.now();
      final Map<String, dynamic> message = {
        'text': text,
        'isUser': isUser,
        'timestamp': FieldValue.serverTimestamp(),
        // Firestore TTL uses this field for background deletion.
        'expiresAt': Timestamp.fromDate(
          createdAt.add(const Duration(hours: 24)),
        ),
      };

      if (!isUser &&
          sources != null &&
          sources.isNotEmpty) {
        message['sources'] = sources;
      }

      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('chat_messages')
          .add(message);

      debugPrint(
        '✅ ${isUser ? 'User' : 'Tara'} message saved.',
      );
    } catch (e) {
      debugPrint(
        '❌ Firestore message save error: $e',
      );
    }
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void _scrollToBottom() {
    WidgetsBinding.instance
        .addPostFrameCallback((_) {
      if (!_scrollController.hasClients) {
        return;
      }

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration:
        const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  // ============================================================
  // SEND MESSAGE TO SUPABASE
  // ============================================================

  Future<void> _handleSendMessage([
    String? overrideText,
  ]) async {
    final String question =
    (overrideText ??
        _textController.text)
        .trim();

    if (question.isEmpty ||
        _isTyping) {
      return;
    }

    final User? user =
        _auth.currentUser;

    if (user == null) {
      _showError(
        'Please log in again to use Tara.',
      );
      return;
    }

    // ----------------------------------------------------------
    // GET FIREBASE ID TOKEN
    // ----------------------------------------------------------

    final String? firebaseIdToken =
    await user.getIdToken();

    if (firebaseIdToken == null ||
        firebaseIdToken.isEmpty) {
      _showError(
        'Unable to authenticate with Tara.',
      );
      return;
    }

    // ----------------------------------------------------------
    // CLEAR INPUT
    // ----------------------------------------------------------

    _textController.clear();

    // ----------------------------------------------------------
    // COPY CURRENT HISTORY
    // ----------------------------------------------------------

    final List<Map<String, dynamic>>
    historyForAI =
    _chatHistory
        .map(
          (message) => {
        'text':
        message['text'] ?? '',
        'isUser':
        message['isUser'] == true,
      },
    )
        .toList();

    // ----------------------------------------------------------
    // UPDATE UI
    // ----------------------------------------------------------

    if (mounted) {
      setState(() {
        _isTyping = true;

        _chatHistory.add({
          'text': question,
          'isUser': true,
          'sources': <dynamic>[],
          '_expiresAt': DateTime.now().add(const Duration(hours: 24)),
        });
      });
    }

    _scrollToBottom();

    try {
      // ========================================================
      // 1. SAVE USER MESSAGE
      // ========================================================

      await _saveMessageToFirestore(
        text: question,
        isUser: true,
      );

      debugPrint(
        '✅ User message saved.',
      );

      // ========================================================
      // 2. CALL SUPABASE EDGE FUNCTION
      // ========================================================

      // Use the configured Supabase project URL for diagnostics.
      // Keep this URL identical to the one used in Supabase.initialize().
      const String supabaseUrl =
          'https://naxrmnuvtldnaxgcbmar.supabase.co';

      debugPrint('🚀 Calling Supabase tara-chat...');
      debugPrint('🌐 Supabase URL: $supabaseUrl');
      debugPrint(
        '🎯 Function endpoint: '
            '$supabaseUrl/functions/v1/tara-chat',
      );
      debugPrint('🎯 Function name: tara-chat');

      final FunctionResponse functionResponse =
      await _supabase.functions.invoke(
        'tara-chat',

        headers: {
          'Authorization':
          'Bearer $firebaseIdToken',
        },

        body: {
          'question': question,
          'history': historyForAI,
          // The tara-chat Edge Function must apply these requirements
          // in its server-side system prompt (see Tara prompt notes).
          'assistantInstructions': _taraResponseInstructions,
        },
      );

      // ========================================================
      // 3. READ RESPONSE
      // ========================================================

      final dynamic rawData =
          functionResponse.data;

      if (rawData == null) {
        throw Exception(
          'Tara returned an empty response.',
        );
      }

      if (rawData is! Map) {
        throw Exception(
          'Invalid Tara response format.',
        );
      }

      final Map<String, dynamic> data =
      Map<String, dynamic>.from(
        rawData,
      );

      // --------------------------------------------------------
      // SERVER ERROR
      // --------------------------------------------------------

      if (data['error'] != null) {
        throw Exception(
          data['error'].toString(),
        );
      }

      // --------------------------------------------------------
      // ANSWER
      // --------------------------------------------------------

      final String answer =
          data['answer']?.toString().trim() ??
              '';

      if (answer.isEmpty) {
        throw Exception(
          'Tara returned an empty answer.',
        );
      }

      // --------------------------------------------------------
      // SOURCES
      // --------------------------------------------------------

      final List<dynamic> sources =
      data['sources'] is List
          ? List<dynamic>.from(
        data['sources'],
      )
          : <dynamic>[];

      debugPrint(
        '✅ Tara response received.',
      );

      debugPrint(
        '🌐 Sources: ${sources.length}',
      );

      // ========================================================
      // 4. ADD AI RESPONSE TO LOCAL HISTORY
      // ========================================================

      if (mounted) {
        setState(() {
          _chatHistory.add({
            'text': answer,
            'isUser': false,
            'sources': sources,
            '_expiresAt': DateTime.now().add(const Duration(hours: 24)),
          });
        });
      }

      // ========================================================
      // 5. SAVE AI RESPONSE
      // ========================================================

      await _saveMessageToFirestore(
        text: answer,
        isUser: false,
        sources: sources,
      );

      debugPrint(
        '✅ Tara message saved.',
      );
    } catch (e, stackTrace) {
      debugPrint(
        '❌ Tara error: $e',
      );

      debugPrintStack(
        stackTrace: stackTrace,
      );

      // Remove temporary user message
      // so we don't duplicate it on failure.
      if (mounted) {
        setState(() {
          if (_chatHistory.isNotEmpty &&
              _chatHistory.last['isUser'] ==
                  true &&
              _chatHistory.last['text'] ==
                  question) {
            _chatHistory.removeLast();
          }
        });
      }

      _showError(
        'Tara is temporarily unavailable. Please try again. 🌸',
      );
    } finally {
      if (!mounted) {
        return;
      }

      setState(() {
        _isTyping = false;
      });

      _scrollToBottom();
    }
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context)
        .showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  // ============================================================
  // BUILD SOURCES
  // ============================================================

  Widget _buildSources(
      Map<String, dynamic> data,
      bool isDark,
      ) {
    final dynamic rawSources =
    data['sources'];

    if (rawSources is! List ||
        rawSources.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Map<String, dynamic>>
    sources =
    rawSources
        .whereType<Map>()
        .map(
          (source) =>
      Map<String, dynamic>.from(
        source,
      ),
    )
        .toList();

    if (sources.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      margin:
      const EdgeInsets.only(top: 12),
      padding:
      const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? const Color(0xFF29292E)
            : const Color(0xFFF7F3F3),
        borderRadius:
        BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            'Sources',
            style:
            GoogleFonts.plusJakartaSans(
              fontSize: 12,
              fontWeight:
              FontWeight.w700,
              color: isDark
                  ? Colors.white
                  : const Color(
                0xFF1A1B20,
              ),
            ),
          ),

          const SizedBox(height: 8),

          ...sources.map(
                (source) {
              final String title =
                  source['title']
                      ?.toString() ??
                      'Web source';

              final String url =
                  source['url']
                      ?.toString() ??
                      '';

              return Padding(
                padding:
                const EdgeInsets.symmetric(
                  vertical: 4,
                ),
                child: Row(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons
                          .language_rounded,
                      size: 17,
                      color:
                      Color(0xFF805253),
                    ),

                    const SizedBox(
                      width: 8,
                    ),

                    Expanded(
                      child: Text(
                        title,
                        maxLines: 2,
                        overflow:
                        TextOverflow
                            .ellipsis,
                        style:
                        GoogleFonts
                            .plusJakartaSans(
                          fontSize: 12,
                          fontWeight:
                          FontWeight.w600,
                          color: isDark
                              ? Colors.white
                              : const Color(
                            0xFF1A1B20,
                          ),
                        ),
                      ),
                    ),

                    if (url.isNotEmpty)
                      const Padding(
                        padding:
                        EdgeInsets.only(
                          left: 6,
                        ),
                        child: Icon(
                          Icons
                              .open_in_new_rounded,
                          size: 14,
                          color:
                          Color(0xFF805253),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _chatExpiryTimer?.cancel();
    _bgOrbController.dispose();
    _avatarPulseController.dispose();
    _textController.dispose();
    _scrollController.dispose();

    super.dispose();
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
            themeMode == ThemeMode.dark;

        final Color surfaceBg =
        isDark
            ? const Color(
          0xFF121214,
        )
            : const Color(
          0xFFFAF9FF,
        );

        final Color containerBg =
        isDark
            ? const Color(
          0xFF1F1F23,
        )
            : Colors.white;

        final Color primaryText =
        isDark
            ? Colors.white
            : const Color(
          0xFF1A1B20,
        );

        final Color secondaryText =
        isDark
            ? const Color(
          0xFF9295AB,
        )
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

        return Scaffold(
          backgroundColor:
          surfaceBg,

          body: SafeArea(
            child: Stack(
              children: [
                // ==================================================
                // AMBIENT BACKDROP
                // ==================================================

                AnimatedBuilder(
                  animation:
                  _bgOrbController,
                  builder: (
                      context,
                      child,
                      ) {
                    return Stack(
                      children: [
                        Positioned(
                          top:
                          -100 +
                              (_bgOrbController
                                  .value *
                                  40),
                          left:
                          -50 +
                              (_bgOrbController
                                  .value *
                                  20),
                          child: Container(
                            width: 300,
                            height: 300,
                            decoration:
                            BoxDecoration(
                              shape:
                              BoxShape
                                  .circle,
                              color:
                              const Color(
                                0xFFFFB3B3,
                              ).withOpacity(
                                isDark
                                    ? 0.02
                                    : 0.04,
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),

                // ==================================================
                // MAIN CONTENT
                // ==================================================

                Column(
                  children: [
                    // ==================================================
                    // HEADER
                    // ==================================================

                    Padding(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          ScaleTransition(
                            scale: Tween<
                                double>(
                              begin: 0.96,
                              end: 1.02,
                            ).animate(
                              CurvedAnimation(
                                parent:
                                _avatarPulseController,
                                curve: Curves
                                    .easeInOut,
                              ),
                            ),
                            child:
                            Container(
                              padding:
                              const EdgeInsets
                                  .all(2),
                              decoration:
                              BoxDecoration(
                                shape:
                                BoxShape
                                    .circle,
                                border:
                                Border.all(
                                  color:
                                  const Color(
                                    0xFFF6DDDA,
                                  ),
                                  width: 1.5,
                                ),
                              ),
                              child:
                              const CircleAvatar(
                                radius: 22,
                                backgroundColor:
                                Color(
                                  0xFFF6DDDA,
                                ),
                                child:
                                Icon(
                                  Icons
                                      .face_retouching_natural_rounded,
                                  color:
                                  Color(
                                    0xFF805253,
                                  ),
                                  size: 24,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 14,
                          ),

                          Column(
                            crossAxisAlignment:
                            CrossAxisAlignment
                                .start,
                            children: [
                              Text(
                                'Tara',
                                style:
                                GoogleFonts
                                    .plusJakartaSans(
                                  fontSize:
                                  18,
                                  fontWeight:
                                  FontWeight
                                      .w700,
                                  color:
                                  primaryText,
                                ),
                              ),
                              Text(
                                'Your EaseFlow Companion',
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
                            ],
                          ),
                        ],
                      ),
                    ),

                    Divider(
                      color: borderClr,
                      height: 1,
                    ),

                    // ==================================================
                    // CHAT
                    // ==================================================

                    Expanded(
                      child:
                      _chatHistory
                          .isEmpty
                          ? Center(
                        child:
                        Column(
                          mainAxisAlignment:
                          MainAxisAlignment
                              .center,
                          children: [
                            Text(
                              'Hey there, sweetheart! 🌸',
                              style:
                              GoogleFonts
                                  .literata(
                                fontSize:
                                22,
                                fontWeight:
                                FontWeight
                                    .w600,
                                color:
                                primaryText,
                              ),
                            ),
                            const SizedBox(
                              height: 6,
                            ),
                            Text(
                              'How are you feeling today? Ask me anything!',
                              textAlign:
                              TextAlign
                                  .center,
                              style:
                              GoogleFonts
                                  .plusJakartaSans(
                                fontSize:
                                14,
                                color:
                                secondaryText,
                              ),
                            ),
                          ],
                        ),
                      )
                          : ListView
                          .builder(
                        controller:
                        _scrollController,
                        padding:
                        const EdgeInsets
                            .all(20),
                        itemCount:
                        _chatHistory
                            .length +
                            (_isTyping
                                ? 1
                                : 0),
                        itemBuilder:
                            (
                            context,
                            index,
                            ) {
                          // =================================
                          // TYPING
                          // =================================

                          if (index ==
                              _chatHistory
                                  .length &&
                              _isTyping) {
                            return Align(
                              alignment:
                              Alignment
                                  .centerLeft,
                              child:
                              Container(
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
                                  containerBg,
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    20,
                                  ).copyWith(
                                    topLeft:
                                    Radius.zero,
                                  ),
                                ),
                                child:
                                Row(
                                  mainAxisSize:
                                  MainAxisSize.min,
                                  children: [
                                    const SizedBox(
                                      width:
                                      14,
                                      height:
                                      14,
                                      child:
                                      CircularProgressIndicator(
                                        strokeWidth:
                                        2,
                                        color:
                                        Color(
                                          0xFF805253,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width:
                                      10,
                                    ),
                                    Text(
                                      'Tara is thinking...',
                                      style:
                                      GoogleFonts
                                          .plusJakartaSans(
                                        fontSize:
                                        13,
                                        color:
                                        secondaryText,
                                        fontStyle:
                                        FontStyle.italic,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          // =================================
                          // MESSAGE
                          // =================================

                          final Map<
                              String,
                              dynamic>
                          data =
                          _chatHistory[
                          index];

                          final String
                          text =
                              data[
                              'text']
                                  ?.toString() ??
                                  '';

                          final bool
                          isUser =
                              data[
                              'isUser'] ==
                                  true;

                          // =================================
                          // USER MESSAGE
                          // =================================

                          if (isUser) {
                            return Align(
                              alignment:
                              Alignment
                                  .centerRight,
                              child:
                              Container(
                                constraints:
                                BoxConstraints(
                                  maxWidth:
                                  MediaQuery.of(
                                    context,
                                  ).size.width *
                                      0.75,
                                ),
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
                                  const Color(
                                    0xFF805253,
                                  ),
                                  borderRadius:
                                  BorderRadius
                                      .circular(
                                    20,
                                  ).copyWith(
                                    bottomRight:
                                    Radius.zero,
                                  ),
                                ),
                                child:
                                Text(
                                  text,
                                  style:
                                  GoogleFonts
                                      .plusJakartaSans(
                                    color:
                                    Colors.white,
                                    fontSize:
                                    14,
                                    height:
                                    1.4,
                                  ),
                                ),
                              ),
                            );
                          }

                          // =================================
                          // TARA MESSAGE
                          // =================================

                          return Align(
                            alignment:
                            Alignment
                                .centerLeft,
                            child:
                            Container(
                              constraints:
                              BoxConstraints(
                                maxWidth:
                                MediaQuery.of(
                                  context,
                                ).size.width *
                                    0.82,
                              ),
                              padding:
                              const EdgeInsets
                                  .all(
                                16,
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
                                containerBg,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  20,
                                ).copyWith(
                                  topLeft:
                                  Radius.zero,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                    const Color(
                                      0xFF805253,
                                    ).withOpacity(
                                      isDark
                                          ? 0.01
                                          : 0.03,
                                    ),
                                    blurRadius:
                                    16,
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
                                children: [
                                  Text(
                                    text,
                                    style:
                                    GoogleFonts
                                        .plusJakartaSans(
                                      fontSize:
                                      14,
                                      color:
                                      primaryText,
                                      height:
                                      1.4,
                                    ),
                                  ),

                                  _buildSources(
                                    data,
                                    isDark,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // ==================================================
                    // QUICK SUGGESTIONS
                    // ==================================================

                    SizedBox(
                      height: 38,
                      child:
                      ListView.separated(
                        padding:
                        const EdgeInsets
                            .symmetric(
                          horizontal: 16,
                        ),
                        scrollDirection:
                        Axis.horizontal,
                        itemCount:
                        _quickSuggestions
                            .length,
                        separatorBuilder:
                            (
                            context,
                            index,
                            ) =>
                        const SizedBox(
                          width: 8,
                        ),
                        itemBuilder:
                            (
                            context,
                            index,
                            ) {
                          return GestureDetector(
                            onTap:
                            _isTyping
                                ? null
                                : () =>
                                _handleSendMessage(
                                  _quickSuggestions[
                                  index],
                                ),
                            child:
                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 14,
                                vertical: 8,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                containerBg,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  9999,
                                ),
                                border:
                                Border
                                    .all(
                                  color:
                                  borderClr,
                                ),
                              ),
                              child:
                              Text(
                                _quickSuggestions[
                                index],
                                style:
                                GoogleFonts
                                    .plusJakartaSans(
                                  fontSize: 12,
                                  fontWeight:
                                  FontWeight
                                      .w600,
                                  color:
                                  const Color(
                                    0xFF805253,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(
                      height: 10,
                    ),

                    // ==================================================
                    // INPUT
                    // ==================================================

                    Padding(
                      padding:
                      const EdgeInsets.all(
                        16,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child:
                            Container(
                              padding:
                              const EdgeInsets
                                  .symmetric(
                                horizontal: 16,
                              ),
                              decoration:
                              BoxDecoration(
                                color:
                                containerBg,
                                borderRadius:
                                BorderRadius
                                    .circular(
                                  9999,
                                ),
                                border:
                                Border
                                    .all(
                                  color:
                                  borderClr,
                                ),
                              ),
                              child:
                              TextField(
                                controller:
                                _textController,
                                enabled:
                                !_isTyping,
                                style:
                                GoogleFonts
                                    .plusJakartaSans(
                                  color:
                                  primaryText,
                                  fontSize:
                                  14,
                                ),
                                textInputAction:
                                TextInputAction
                                    .send,
                                onSubmitted:
                                    (_) {
                                  if (!_isTyping) {
                                    _handleSendMessage();
                                  }
                                },
                                decoration:
                                InputDecoration(
                                  hintText:
                                  'Message Tara...',
                                  hintStyle:
                                  GoogleFonts
                                      .plusJakartaSans(
                                    color:
                                    const Color(
                                      0xFF9295AB,
                                    ),
                                  ),
                                  border:
                                  InputBorder
                                      .none,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(
                            width: 10,
                          ),

                          GestureDetector(
                            onTap:
                            _isTyping
                                ? null
                                : () =>
                                _handleSendMessage(),
                            child:
                            CircleAvatar(
                              radius: 22,
                              backgroundColor:
                              _isTyping
                                  ? const Color(
                                0xFFB9A0A1,
                              )
                                  : const Color(
                                0xFF805253,
                              ),
                              child:
                              const Icon(
                                Icons
                                    .arrow_upward_rounded,
                                color:
                                Colors.white,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
