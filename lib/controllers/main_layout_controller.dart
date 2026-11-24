import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../presentation/screens/calendar_screen.dart';
import '../presentation/screens/chatbot_screen.dart';
import '../presentation/screens/home_screen.dart';
import '../presentation/screens/profile_screen.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MainLayoutController extends GetxController
{
  final RxInt currentIndex = 0.obs;
  final List<Widget> screens = const
  [
    HomeScreen(),
    CalendarScreen(),
    ChatbotScreen(),
    ProfileScreen(),
  ];
  void changeTab(int index)
  {
    currentIndex.value = index;
  }
}