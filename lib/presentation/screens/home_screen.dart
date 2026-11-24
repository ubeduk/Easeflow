import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../main.dart'; // Imports appThemeNotifier
import '../../ble_controller.dart';
import 'calendar_screen.dart';
import 'chatbot_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onTabChanged;
  const HomeScreen({super.key, this.onTabChanged});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // --- SINGLETON BLE CONTROLLER INSTANCE ---
  final BLEController _bleController = BLEController();
  
  bool _isDeviceConnected = false;
  Timer? _statusTimer;
  StreamSubscription? _batteryUiSubscription;
  StreamSubscription? _connectionSubscription;

  // --- UI/UX TOGGLES & TAB STATES ---
  String _viewToggle = 'Front'; // Active view: 'Front' or 'Back'
  final int _currentTab = 0; // Fixed highlight to Home index context

  // --- STATE VARIABLES ---
  String _selectedFrontHeat = "OFF";      
  String _selectedBackHeat = "OFF";       
  String _selectedFrontDuration = "Select"; 
  String _selectedBackDuration = "Select";  
  String _selectedVibration = "OFF";      
  String _selectedVibPattern = "Select";  
  
  String _batteryPercentage = "0"; 
  int _selectedAvatarIndex = 0; // Avatar Icon Index

  final List<IconData> _availableAvatars = [
    Icons.person_rounded,
    Icons.face_rounded,
    Icons.face_retouching_natural_rounded,
    Icons.spa_rounded,
    Icons.favorite_rounded,
  ];

  final List<String> _heatDurations = ['Select', '5 min', '10 min', '15 min', 'Continuous'];
  final List<String> _vibrationPatterns = ['Select', 'Wave', 'Pulse', 'Circular'];

  @override
  void initState() {
    super.initState();
    _fetchAvatarIndex();
    _loadSavedSettings();
    _fetchUserDataFromFirestore();

    // 1. Connection Status Listener
    _connectionSubscription = _bleController.connectionStream.listen((connected) {
      if (mounted) {
        setState(() {
          _isDeviceConnected = connected;
          if (!connected) {
            _resetTherapySelectionsToDefault();
          }
        });
      }
    });

    // 2. Real-time Battery Stream Monitor
    _batteryUiSubscription = _bleController.batteryStream.listen((liveBatteryValue) {
      if (mounted && liveBatteryValue.isNotEmpty) {
        setState(() {
          _batteryPercentage = liveBatteryValue.replaceAll('%', '');
        });
      }
    });

    // 3. Initiate Bluetooth Handshake after frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initBluetooth();
    });
  }

  @override
  void dispose() {
    _statusTimer?.cancel();
    _batteryUiSubscription?.cancel();
    _connectionSubscription?.cancel();
    super.dispose();
  }

  // --- FETCH SAVED AVATAR FROM SHARED PREFERENCES ---
  Future<void> _fetchAvatarIndex() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _selectedAvatarIndex = prefs.getInt('userAvatarIndex') ?? 0;
      });
    }
  }

  // --- RESET ALL CONTROLS WHEN DISCONNECTED ---
  void _resetTherapySelectionsToDefault() {
    _selectedFrontHeat = "OFF";
    _selectedBackHeat = "OFF";
    _selectedFrontDuration = "Select";
    _selectedBackDuration = "Select";
    _selectedVibration = "OFF";
    _selectedVibPattern = "Select";

    _saveSetting('frontHeatLevel', "OFF");
    _saveSetting('backHeatLevel', "OFF");
    _saveSetting('frontHeatDuration', "Select");
    _saveSetting('backHeatDuration', "Select");
    _saveSetting('vibLevel', "OFF");
    _saveSetting('vibPattern', "Select");
  }

  // --- DYNAMIC BATTERY ICON SELECTOR ---
  IconData _getBatteryIcon(String batteryStr) {
    int val = int.tryParse(batteryStr) ?? 0;
    if (val <= 5) {
      return Icons.battery_0_bar_rounded;
    } else if (val <= 20) {
      return Icons.battery_1_bar_rounded;
    } else if (val <= 35) {
      return Icons.battery_2_bar_rounded;
    } else if (val <= 50) {
      return Icons.battery_3_bar_rounded;
    } else if (val <= 65) {
      return Icons.battery_4_bar_rounded;
    } else if (val <= 80) {
      return Icons.battery_5_bar_rounded;
    } else if (val <= 95) {
      return Icons.battery_6_bar_rounded;
    } else {
      return Icons.battery_full_rounded;
    }
  }

  // --- BLE LOGIC ---
  Future<void> _initBluetooth() async {
    debugPrint("Initiating Easeband Scan...");
    await _bleController.connectToDevice();
    
    _statusTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      bool currentStatus = _bleController.connectedDevice != null;
      if (currentStatus != _isDeviceConnected) {
        setState(() {
          _isDeviceConnected = currentStatus;
          if (!currentStatus) {
            _resetTherapySelectionsToDefault();
          }
        });
      }
    });
  }

  void _sendBleCommand(String cmd) {
    _bleController.sendCommand(cmd);
  }

  // --- CONVERSION HELPERS ---
  int _getIntensityValue(String level) {
    switch (level.toUpperCase()) {
      case "L": return 1;
      case "M": return 2;
      case "H": return 3;
      default: return 0;
    }
  }

  int _getPatternValue(String pattern) {
    switch (pattern.toLowerCase()) {
      case "wave": return 1;
      case "pulse": return 2;
      case "circular": return 3;
      default: return 0;
    }
  }

  // --- SETTINGS PERSISTENCE STORAGE ---
  Future<void> _loadSavedSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _viewToggle = (prefs.getBool('isFront') ?? true) ? 'Front' : 'Back';
      
      if (!_isDeviceConnected) {
        _resetTherapySelectionsToDefault();
      } else {
        _selectedFrontHeat = prefs.getString('frontHeatLevel') ?? "OFF";
        _selectedBackHeat = prefs.getString('backHeatLevel') ?? "OFF";
        _selectedFrontDuration = prefs.getString('frontHeatDuration') ?? "Select";
        _selectedBackDuration = prefs.getString('backHeatDuration') ?? "Select";
        _selectedVibration = prefs.getString('vibLevel') ?? "OFF";
        _selectedVibPattern = prefs.getString('vibPattern') ?? "Select";
      }
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is String) await prefs.setString(key, value);
    if (value is bool) await prefs.setBool(key, value);
  }

  // --- USER DATA FETCH ---
  Future<void> _fetchUserDataFromFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();

        if (userDoc.exists && mounted) {
          final data = userDoc.data() as Map<String, dynamic>?;
          if (data != null && data['profile'] != null) {
            setState(() {
              _selectedAvatarIndex = data['profile']['avatarIndex'] ?? _selectedAvatarIndex;
            });
          }
        }
      } catch (e) {
        debugPrint("Error fetching profile avatar for Home: $e");
      }
    }
  }

  // --- REFRESH ACTION HANDLER ---
  void _handleDeviceRefresh() {
    debugPrint("Triggering manual re-scan with EaseBand hardware...");
    _bleController.connectToDevice();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Scanning for EaseBand device...',
          style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500, fontSize: 14),
        ),
        backgroundColor: const Color(0xFF805253),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeNotifier,
      builder: (context, themeMode, child) {
        final bool isDark = themeMode == ThemeMode.dark;
        final Color surfaceBg = isDark ? const Color(0xFF121214) : const Color(0xFFFAF9FF);
        final Color containerBg = isDark ? const Color(0xFF1F1F23) : Colors.white;
        final Color primaryText = isDark ? Colors.white : const Color(0xFF1A1B20);
        final Color switchBg = isDark ? const Color(0xFF2B2B30) : const Color(0xFFEEEDF3);

        final bool isFront = _viewToggle == 'Front';
        final String currentHeatIntensity = isFront ? _selectedFrontHeat : _selectedBackHeat;
        final String currentHeatDuration = isFront ? _selectedFrontDuration : _selectedBackDuration;

        return Scaffold(
          backgroundColor: surfaceBg,
          body: SafeArea(
            child: Column(
              children: [
                // Top Header Section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
                  child: Row(
                    children: [
                      // 1. User Profile Avatar Icon
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (context) => const ProfileScreen()),
                          );
                        },
                        child: CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFFF6DDDA),
                          child: Icon(
                            _availableAvatars[_selectedAvatarIndex < _availableAvatars.length ? _selectedAvatarIndex : 0],
                            color: const Color(0xFF805253),
                            size: 22,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // 2. Connection Status Indicator Row
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: _isDeviceConnected ? const Color(0xFF4CAF50) : const Color(0xFFBA1A1A),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isDeviceConnected ? 'Connected' : 'Disconnected',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),

                      // 3. Dynamic Battery Status Metric Indicator
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _getBatteryIcon(_batteryPercentage), 
                            color: const Color(0xFF805253), 
                            size: 22,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '$_batteryPercentage%',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: primaryText,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),

                      // 4. Working Refresh Action Button
                      GestureDetector(
                        onTap: _handleDeviceRefresh,
                        child: Icon(
                          Icons.refresh_rounded, 
                          color: primaryText, 
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Scrollable Content Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Column(
                      children: [
                        // Product Image Asset Area
                        if (isFront) ...[
                          Container(
                            width: double.infinity,
                            height: 240,
                            margin: const EdgeInsets.only(bottom: 24.0),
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
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24.0),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Image.asset(
                                  'assets/images/easeband.png',
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.broken_image_rounded, size: 48, color: Color(0xFF805253)),
                                          const SizedBox(height: 8),
                                          Text(
                                            'Loading easeband.png asset...',
                                            style: GoogleFonts.plusJakartaSans(fontSize: 12, color: Colors.grey),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ],

                        // Front / Back View Switch Segmented Controller
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: switchBg,
                            borderRadius: BorderRadius.circular(9999),
                          ),
                          child: Row(
                            children: ['Front', 'Back'].map((view) {
                              final isSelected = _viewToggle == view;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _viewToggle = view;
                                    });
                                    final bool selectedFront = (view == 'Front');
                                    _saveSetting('isFront', selectedFront);

                                    if (selectedFront) {
                                      _sendBleCommand("Hfront${_getIntensityValue(_selectedFrontHeat)}");
                                    } else {
                                      _sendBleCommand("Hback${_getIntensityValue(_selectedBackHeat)}");
                                    }
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                    decoration: BoxDecoration(
                                      color: isSelected ? (isDark ? const Color(0xFF3F3F46) : Colors.white) : Colors.transparent,
                                      borderRadius: BorderRadius.circular(9999),
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(0.05),
                                                blurRadius: 4,
                                                offset: const Offset(0, 2),
                                              )
                                            ]
                                          : null,
                                    ),
                                    child: Text(
                                      view,
                                      textAlign: TextAlign.center,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected ? primaryText : const Color(0xFF9295AB),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Heat Therapy Card
                        _buildTherapyCard(
                          title: 'Heat Therapy Settings',
                          icon: Icons.spa_rounded,
                          currentIntensity: currentHeatIntensity,
                          containerBg: containerBg,
                          primaryText: primaryText,
                          surfaceBg: surfaceBg,
                          onIntensityChanged: (val) {
                            setState(() {
                              if (isFront) {
                                _selectedFrontHeat = val;
                                _saveSetting('frontHeatLevel', val);
                                _sendBleCommand("Hfront${_getIntensityValue(val)}");
                              } else {
                                _selectedBackHeat = val;
                                _saveSetting('backHeatLevel', val);
                                _sendBleCommand("Hback${_getIntensityValue(val)}");
                              }
                            });
                          },
                          dropdownWidget: _buildDropdownLabelColumn(
                            label: 'Duration',
                            value: currentHeatDuration,
                            items: _heatDurations,
                            containerBg: containerBg,
                            primaryText: primaryText,
                            surfaceBg: surfaceBg,
                            onChanged: (val) {
                              if (val == null) return;
                              setState(() {
                                if (isFront) {
                                  _selectedFrontDuration = val;
                                  _saveSetting('frontHeatDuration', val);
                                } else {
                                  _selectedBackDuration = val;
                                  _saveSetting('backHeatDuration', val);
                                }

                                if (val != "Select") {
                                  String mins = val.replaceAll(RegExp(r'[^0-9]'), '');
                                  _sendBleCommand("D${mins.isEmpty ? '0' : mins}");
                                }
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Vibration Therapy Card
                        if (isFront) ...[
                          _buildTherapyCard(
                            title: 'Vibration Therapy Settings',
                            icon: Icons.vibration_rounded,
                            currentIntensity: _selectedVibration,
                            containerBg: containerBg,
                            primaryText: primaryText,
                            surfaceBg: surfaceBg,
                            onIntensityChanged: (val) {
                              setState(() {
                                _selectedVibration = val;
                                _saveSetting('vibLevel', val);
                                _sendBleCommand("VI${_getIntensityValue(val)}");
                              });
                            },
                            dropdownWidget: _buildDropdownLabelColumn(
                              label: 'Pattern',
                              value: _selectedVibPattern,
                              items: _vibrationPatterns,
                              containerBg: containerBg,
                              primaryText: primaryText,
                              surfaceBg: surfaceBg,
                              onChanged: (val) {
                                if (val == null) return;
                                setState(() {
                                  _selectedVibPattern = val;
                                  _saveSetting('vibPattern', val);

                                  if (val != "Select") {
                                    _sendBleCommand("VP${_getPatternValue(val)}");
                                  }
                                });
                              },
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],
                      ],
                    ),
                  ),
                ),

                // Bottom Navigation Bar
                // Container(
                //   decoration: BoxDecoration(
                //     color: containerBg,
                //     boxShadow: const [
                //       BoxShadow(
                //         color: Color(0x0F805253),
                //         blurRadius: 16,
                //         offset: Offset(0, -4),
                //       ),
                //     ],
                //   ),
                //   child: BottomNavigationBar(
                //     currentIndex: _currentTab,
                //     onTap: (index) {
                //       if (index == 1) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const CalendarScreen()),
                //         );
                //       } else if (index == 2) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const ChatbotScreen()),
                //         );
                //       } else if (index == 3) {
                //         Navigator.of(context).pushReplacement(
                //           MaterialPageRoute(builder: (context) => const ProfileScreen()),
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
                //       BottomNavigationBarItem(
                //         icon: Icon(Icons.home_rounded),
                //         label: 'Home',
                //       ),
                //       BottomNavigationBarItem(
                //         icon: Icon(Icons.calendar_today_rounded),
                //         label: 'Calendar',
                //       ),
                //       BottomNavigationBarItem(
                //         icon: Icon(Icons.chat_bubble_outline_rounded),
                //         label: 'AI Chatbot',
                //       ),
                //       BottomNavigationBarItem(
                //         icon: Icon(Icons.person_outline_rounded),
                //         label: 'Profile',
                //       ),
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

  // Card Builder Widget
  Widget _buildTherapyCard({
    required String title,
    required IconData icon,
    required String currentIntensity,
    required Color containerBg,
    required Color primaryText,
    required Color surfaceBg,
    required ValueChanged<String> onIntensityChanged,
    required Widget dropdownWidget,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24.0),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(24.0),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF805253).withOpacity(0.04),
            blurRadius: 24.0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF805253), size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: primaryText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          Text(
            'Intensity',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF6C5A58),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: ['OFF', 'L', 'M', 'H'].map((level) {
              final isSelected = currentIntensity.toUpperCase() == level;
              return Expanded(
                child: GestureDetector(
                  onTap: () => onIntensityChanged(level),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF805253) : surfaceBg,
                      borderRadius: BorderRadius.circular(9999),
                      border: Border.all(
                        color: isSelected ? Colors.transparent : const Color(0xFFE2E2E8),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      level,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? Colors.white : primaryText,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          dropdownWidget,
        ],
      ),
    );
  }

  // Dropdown Column Builder Widget
  Widget _buildDropdownLabelColumn({
    required String label,
    required String value,
    required List<String> items,
    required Color containerBg,
    required Color primaryText,
    required Color surfaceBg,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6C5A58),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: items.contains(value) ? value : items.first,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF805253)),
          dropdownColor: containerBg,
          isExpanded: true,
          style: GoogleFonts.plusJakartaSans(fontSize: 14, color: primaryText),
          decoration: InputDecoration(
            filled: true,
            fillColor: surfaceBg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E2E8)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE2E2E8)),
            ),
          ),
          items: items.map((String val) {
            return DropdownMenuItem<String>(
              value: val,
              child: Text(val, style: TextStyle(color: primaryText)),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ],
    );
  }
}