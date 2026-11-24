import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../main.dart';
import '../../services/notification_service.dart';
import 'home_screen.dart';
import 'calendar_screen.dart';
import 'chatbot_screen.dart';
import 'login_screen.dart'; 

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final int _currentTab = 3; 

  bool _pushNotifications = true;
  String _selectedCondition = 'Select';
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreference();
  }

  Future<void> _loadNotificationPreference() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _pushNotifications = prefs.getBool('isNotificationsEnabled') ?? true;
      });
    }
  }
  
  int _selectedAvatarIndex = 0;
  final List<IconData> _availableAvatars = [
    Icons.person_rounded,
    Icons.face_rounded,
    Icons.face_retouching_natural_rounded,
    Icons.spa_rounded,
    Icons.favorite_rounded,
  ];

  final List<String> _conditions = [
    'Select',
    'PCOS (Polycystic Ovary Syndrome)',
    'PCOD (Polycystic Ovarian Disease)',
    'Thyroid Disorder (Hypothyroidism / Hyperthyroidism)',
    'Endometriosis / Adenomyosis',
    'Pregnancy / Postpartum Recovery',
    'Perimenopause / Menopause',
    'PMDD (Premenstrual Dysphoric Disorder)',
    'None / None of the above'
  ];

  String _calculateAge(String? dobStr) {
    if (dobStr == null || dobStr.isEmpty || dobStr == 'dd-mm-yyyy') return '25';
    try {
      final List<String> parts = dobStr.split('-');
      if (parts.length != 3) return '25';
      final int day = int.parse(parts[0]);
      final int month = int.parse(parts[1]);
      final int year = int.parse(parts[2]);
      
      final DateTime birthDate = DateTime(year, month, day);
      final DateTime today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month || (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age.toString();
    } catch (e) {
      return '25';
    }
  }

  Future<void> _updateHealthConditionInFirebase(String condition, String docId) async {
    if (docId.isEmpty) return;
    setState(() => _isSyncing = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(docId).set({
        'profile': {
          'specialHealthCondition': condition,
        }
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Profile update failure: $e");
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _updateNameInFirebase(String newName, String docId) async {
    final String trimmedName = newName.trim();
    if (docId.isEmpty || trimmedName.isEmpty) return;
    setState(() => _isSyncing = true);
    try {
      // 1. Save to FirebaseAuth currentUser profile
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.updateDisplayName(trimmedName);
      }

      // 2. Save to Firestore under both auth.name and profile.name
      await FirebaseFirestore.instance.collection('users').doc(docId).set({
        'auth': {
          'name': trimmedName,
        },
        'profile': {
          'name': trimmedName,
        }
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Name update error: $e");
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _updateAvatarInFirebase(int index, String docId) async {
    if (docId.isEmpty) return;
    setState(() => _isSyncing = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(docId).set({
        'profile': {
          'avatarIndex': index,
        }
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Avatar selection sync error: $e");
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  Future<void> _updateHealthMetricInFirebase(String fieldKey, dynamic newValue, String docId) async {
    if (docId.isEmpty) return;
    setState(() => _isSyncing = true);
    try {
      await FirebaseFirestore.instance.collection('users').doc(docId).set({
        'profile': {
          fieldKey: newValue,
        }
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Health metric sync error for $fieldKey: $e");
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  void _showEditHealthMetricDialog({
    required String title,
    required String currentVal,
    required String fieldKey,
    required String docId,
    required bool isAge,
  }) {
    final TextEditingController editController = TextEditingController(text: currentVal);
    final bool isDark = appThemeNotifier.value == ThemeMode.dark;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: isDark ? const Color(0xFF1F1F23) : Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text(
            'Edit $title',
            style: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : const Color(0xFF1A1B20),
            ),
          ),
          content: TextField(
            controller: editController,
            keyboardType: TextInputType.number,
            style: GoogleFonts.plusJakartaSans(color: isDark ? Colors.white : const Color(0xFF1A1B20)),
            decoration: InputDecoration(
              labelText: isAge ? 'Age (years)' : title,
              labelStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF9295AB)),
              enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E2E8))),
              focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF805253))),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF6C5A58), fontWeight: FontWeight.w600)),
            ),
            ElevatedButton(
              onPressed: () {
                final text = editController.text.trim();
                if (text.isNotEmpty) {
                  if (isAge) {
                    int ageVal = int.tryParse(text) ?? 25;
                    int calculatedBirthYear = DateTime.now().year - ageVal;
                    String formattedDob = "01-01-$calculatedBirthYear";
                    _updateHealthMetricInFirebase('dob', formattedDob, docId);
                  } else if (fieldKey == 'periodLength') {
                    int val = int.tryParse(text) ?? 5;
                    _updateHealthMetricInFirebase('periodLength', val, docId);
                  } else {
                    _updateHealthMetricInFirebase(fieldKey, text, docId);
                  }
                }
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF805253),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
              ),
              child: Text('Save', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  void _showEditProfileDialog(String currentName, String docId) {
    final TextEditingController nameEditController = TextEditingController(text: currentName);
    final bool isDark = appThemeNotifier.value == ThemeMode.dark;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF1F1F23) : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              title: Text(
                'Edit Profile Info',
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : const Color(0xFF1A1B20),
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Select Profile Avatar',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF805253)),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(_availableAvatars.length, (index) {
                      final bool isSelected = _selectedAvatarIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setDialogState(() {
                            _selectedAvatarIndex = index;
                          });
                          _updateAvatarInFirebase(index, docId);
                        },
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? const Color(0xFF805253) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 18,
                            backgroundColor: const Color(0xFFF6DDDA),
                            child: Icon(_availableAvatars[index], color: const Color(0xFF805253), size: 20),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameEditController,
                    style: GoogleFonts.plusJakartaSans(color: isDark ? Colors.white : const Color(0xFF1A1B20)),
                    decoration: InputDecoration(
                      labelText: 'Full Name',
                      labelStyle: GoogleFonts.plusJakartaSans(color: const Color(0xFF9295AB)),
                      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFE2E2E8))),
                      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF805253))),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('Cancel', style: GoogleFonts.plusJakartaSans(color: const Color(0xFF6C5A58), fontWeight: FontWeight.w600)),
                ),
                ElevatedButton(
                  onPressed: () {
                    _updateNameInFirebase(nameEditController.text, docId);
                    Navigator.of(context).pop();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF805253),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                  ),
                  child: Text('Save', style: GoogleFonts.plusJakartaSans(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = appThemeNotifier.value == ThemeMode.dark;
    final Color surfaceBg = isDark ? const Color(0xFF121214) : const Color(0xFFFAF9FF);
    final Color containerBg = isDark ? const Color(0xFF1F1F23) : Colors.white;
    final Color primaryText = isDark ? Colors.white : const Color(0xFF1A1B20);
    final Color borderLine = isDark ? const Color(0xFF2F3035) : const Color(0xFFEEEDF3);

    final User? currentUser = FirebaseAuth.instance.currentUser;
    final String uid = currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot>(
      // Streams strictly current user's profile document
      stream: uid.isNotEmpty 
          ? FirebaseFirestore.instance.collection('users').doc(uid).snapshots()
          : null,
      builder: (context, snapshot) {
        String activeDocId = uid;

        // Smart name resolution: checks FirebaseAuth, auth document, and profile document
        String displayName = currentUser?.displayName ?? '';
        String displayPhone = currentUser?.phoneNumber ?? '';
        String displayAge = '25';
        String displayPeriodLength = '5';
        String displayWeight = '58';
        String displayHeight = '164';

        if (snapshot.hasData && snapshot.data != null && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data != null) {
            if (data['auth'] != null) {
              final authMap = data['auth'] as Map<String, dynamic>;
              displayName = authMap['name'] ?? authMap['displayName'] ?? displayName;
              displayPhone = authMap['phone'] ?? authMap['phoneNumber'] ?? displayPhone;
            }

            if (data['profile'] != null) {
              final profileMap = data['profile'] as Map<String, dynamic>;
              if (displayName.isEmpty || displayName == 'User') {
                displayName = profileMap['name'] ?? displayName;
              }
              displayAge = _calculateAge(profileMap['dob']);
              displayPeriodLength = (profileMap['periodLength'] ?? displayPeriodLength).toString();
              displayWeight = (profileMap['weight'] ?? displayWeight).toString();
              displayHeight = (profileMap['height'] ?? displayHeight).toString();
              
              _selectedAvatarIndex = profileMap['avatarIndex'] ?? 0;

              final String savedCondition = profileMap['specialHealthCondition'] ?? 'Select';
              if (_conditions.contains(savedCondition) && _selectedCondition == 'Select') {
                _selectedCondition = savedCondition;
              }
            }
          }
        }

        if (displayName.trim().isEmpty) {
          displayName = 'User';
        }

        return Scaffold(
          backgroundColor: surfaceBg, 
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: const Color(0xFFF6DDDA),
                        child: Icon(_availableAvatars[_selectedAvatarIndex], color: const Color(0xFF805253), size: 22),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'EaseFlow',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _isSyncing ? 'SAVING...' : 'PROFILE',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF805253),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24.0),
                          decoration: BoxDecoration(
                            color: containerBg,
                            borderRadius: BorderRadius.circular(24.0),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.04),
                                blurRadius: 24.0,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              GestureDetector(
                                onTap: () => _showEditProfileDialog(displayName, activeDocId),
                                child: CircleAvatar(
                                  radius: 42,
                                  backgroundColor: const Color(0xFFF6DDDA),
                                  child: Icon(_availableAvatars[_selectedAvatarIndex], color: const Color(0xFF805253), size: 46),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                displayName,
                                style: GoogleFonts.literata(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                ),
                              ),
                              if (displayPhone.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  displayPhone,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: const Color(0xFF6C5A58),
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),
                              GestureDetector(
                                onTap: () => _showEditProfileDialog(displayName, activeDocId),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF252529) : const Color(0xFFFAF9FF),
                                    borderRadius: BorderRadius.circular(9999),
                                    border: Border.all(color: isDark ? const Color(0xFF3A3A42) : const Color(0xFFE2E2E8)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.edit_rounded, color: Color(0xFF805253), size: 14),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Edit Profile',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF805253),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),

                        Text(
                          'My Health Data',
                          style: GoogleFonts.literata(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: _buildHealthField(
                                label: 'Age', 
                                value: displayAge, 
                                unit: 'years', 
                                icon: Icons.cake_rounded, 
                                containerBg: containerBg, 
                                borderLine: borderLine,
                                onTap: () => _showEditHealthMetricDialog(
                                  title: 'Age', 
                                  currentVal: displayAge, 
                                  fieldKey: 'dob', 
                                  docId: activeDocId, 
                                  isAge: true,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildHealthField(
                                label: 'Period Length', 
                                value: displayPeriodLength, 
                                unit: 'days', 
                                icon: Icons.water_drop_rounded, 
                                containerBg: containerBg, 
                                borderLine: borderLine,
                                onTap: () => _showEditHealthMetricDialog(
                                  title: 'Period Length', 
                                  currentVal: displayPeriodLength, 
                                  fieldKey: 'periodLength', 
                                  docId: activeDocId, 
                                  isAge: false,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildHealthField(
                                label: 'Weight', 
                                value: displayWeight, 
                                unit: 'kg', 
                                icon: Icons.monitor_weight_rounded, 
                                containerBg: containerBg, 
                                borderLine: borderLine,
                                onTap: () => _showEditHealthMetricDialog(
                                  title: 'Weight', 
                                  currentVal: displayWeight, 
                                  fieldKey: 'weight', 
                                  docId: activeDocId, 
                                  isAge: false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildHealthField(
                                label: 'Height', 
                                value: displayHeight, 
                                unit: 'cm', 
                                icon: Icons.straighten_rounded, 
                                containerBg: containerBg, 
                                borderLine: borderLine,
                                onTap: () => _showEditHealthMetricDialog(
                                  title: 'Height', 
                                  currentVal: displayHeight, 
                                  fieldKey: 'height', 
                                  docId: activeDocId, 
                                  isAge: false,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        
                        _buildDropdownField(
                          label: 'Special Health Condition',
                          value: _selectedCondition,
                          items: _conditions,
                          icon: Icons.healing_rounded,
                          containerBg: containerBg,
                          borderLine: borderLine,
                          primaryText: primaryText,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedCondition = val);
                              _updateHealthConditionInFirebase(val, activeDocId);
                            }
                          },
                        ),
                        const SizedBox(height: 28),

                        Text(
                          'Settings',
                          style: GoogleFonts.literata(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
                          decoration: BoxDecoration(
                            color: containerBg,
                            borderRadius: BorderRadius.circular(24.0),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF805253).withOpacity(isDark ? 0.01 : 0.04),
                                blurRadius: 24.0,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _buildToggleRow(
                                title: 'Push Notifications',
                                icon: Icons.notifications_active_rounded,
                                value: _pushNotifications,
                                primaryText: primaryText,
                                onChanged: (val) async {
                                  setState(() => _pushNotifications = val);
                                  
                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.setBool('isNotificationsEnabled', val);

                                  if (val) {
                                    await NotificationService.showInstantWelcomeNotification();
                                  } else {
                                    await NotificationService.cancelAllNotifications();
                                  }

                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          val 
                                            ? 'Notifications Enabled 🌸' 
                                            : 'Notifications Disabled.',
                                          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600),
                                        ),
                                        backgroundColor: const Color(0xFF805253),
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  }
                                },
                              ),
                              const Divider(color: Color(0xFFEEEDF3), height: 1),
                              _buildToggleRow(
                                title: 'Dark Mode',
                                icon: Icons.dark_mode_rounded,
                                value: isDark,
                                primaryText: primaryText,
                                onChanged: (val) async {
                                  appThemeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;

                                  final prefs = await SharedPreferences.getInstance();
                                  await prefs.setBool('isDarkMode', val);

                                  if (mounted) {
                                    setState(() {});
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              debugPrint('Log Out pressed');
                              await FirebaseAuth.instance.signOut();
                              if (context.mounted) {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                                  (route) => false,
                                );
                              }
                            },
                            icon: const Icon(Icons.logout_rounded, size: 18),
                            label: Text(
                              'Log Out',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: const Color(0xFFBA1A1A), 
                              side: const BorderSide(color: Color(0xFFFFDAD6), width: 1.5),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),

                // Container(
                //   decoration: BoxDecoration(
                //     color: containerBg,
                //     boxShadow: const [
                //       BoxShadow(color: Color(0x0F805253), blurRadius: 16, offset: Offset(0, -4)),
                //     ],
                //   ),
                //   child: BottomNavigationBar(
                //     currentIndex: _currentTab,
                //     onTap: (index) {
                //       if (index == 0) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const HomeScreen()),
                //         );
                //       } else if (index == 1) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const CalendarScreen()),
                //         );
                //       } else if (index == 2) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const ChatbotScreen()),
                //         );
                //       }
                //     },
                //     backgroundColor: containerBg,
                //     type: BottomNavigationBarType.fixed,
                //     selectedItemColor: const Color(0xFF805253),
                //     unselectedItemColor: const Color(0xFF9295AB),
                //     selectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w600, fontSize: 12),
                //     unselectedLabelStyle: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, fontSize: 12),
                //     elevation: 0,
                //     items: const [
                //       BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
                //       BottomNavigationBarItem(icon: Icon(Icons.calendar_today_rounded), label: 'Calendar'),
                //       BottomNavigationBarItem(icon: Icon(Icons.chat_bubble_outline_rounded), label: 'AI Chatbot'),
                //       BottomNavigationBarItem(icon: Icon(Icons.person_outline_rounded), label: 'Profile'),
                //     ],
                //   ),
                // ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHealthField({
    required String label, 
    required String value, 
    required String unit, 
    required IconData icon, 
    required Color containerBg, 
    required Color borderLine,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: containerBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderLine, width: 1.5),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFAF9FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF805253), size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        label,
                        style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF9295AB)),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Icon(Icons.edit_rounded, size: 12, color: Color(0xFF805253)),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Row(
                    textBaseline: TextBaseline.alphabetic,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    children: [
                      Text(
                        value,
                        style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700, color: appThemeNotifier.value == ThemeMode.dark ? Colors.white : const Color(0xFF1A1B20)),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          unit,
                          style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w500, color: const Color(0xFF6C5A58)),
                          maxLines: 1,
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
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> items,
    required IconData icon,
    required Color containerBg,
    required Color borderLine,
    required Color primaryText,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderLine, width: 1.5),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF805253), size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: value,
              dropdownColor: containerBg,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF805253), size: 22),
              style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w600, color: primaryText),
              decoration: InputDecoration(
                labelText: label,
                labelStyle: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w600, color: const Color(0xFF9295AB)),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 2),
              ),
              items: items.map((val) {
                return DropdownMenuItem<String>(
                  value: val,
                  child: Text(
                    val,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600, color: primaryText),
                  ),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleRow({required String title, required IconData icon, required bool value, required Color primaryText, required ValueChanged<bool> onChanged}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF805253), size: 22),
          const SizedBox(width: 14),
          Text(
            title,
            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w600, color: primaryText),
          ),
          const Spacer(),
          Switch.adaptive(
            value: value,
            activeColor: const Color(0xFF805253),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}