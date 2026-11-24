// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../../controllers/main_layout_controller.dart';
//
// class MainLayout extends StatelessWidget {
//   MainLayout({super.key});
//
//   final MainLayoutController controller = Get.put(MainLayoutController());
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Obx(
//         () => IndexedStack(
//           index: controller.currentIndex.value,
//           children: controller.screens,
//         ),
//       ),
//
//       bottomNavigationBar: Container(
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           boxShadow: [
//             BoxShadow(
//               color: Color(0x0F805253),
//               blurRadius: 16,
//               offset: Offset(0, -4),
//             ),
//           ],
//         ),
//
//         child: Obx(
//           () => BottomNavigationBar(
//             currentIndex: controller.currentIndex.value,
//
//             onTap: controller.changeTab,
//
//             backgroundColor: Colors.white,
//
//             type: BottomNavigationBarType.fixed,
//
//             selectedItemColor: const Color(0xFF805253),
//
//             unselectedItemColor: const Color(0xFF9295AB),
//
//             selectedLabelStyle: GoogleFonts.plusJakartaSans(
//               fontWeight: FontWeight.w600,
//               fontSize: 12,
//             ),
//
//             unselectedLabelStyle: GoogleFonts.plusJakartaSans(
//               fontWeight: FontWeight.w500,
//               fontSize: 12,
//             ),
//
//             elevation: 0,
//
//             items: const [
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.home_rounded),
//                 label: 'Home',
//               ),
//
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.calendar_today_rounded),
//                 label: 'Calendar',
//               ),
//
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.chat_bubble_outline_rounded),
//                 label: 'AI Chatbot',
//               ),
//
//               BottomNavigationBarItem(
//                 icon: Icon(Icons.person_outline_rounded),
//                 label: 'Profile',
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../controllers/main_layout_controller.dart';

class MainLayout extends StatelessWidget {
  MainLayout({super.key});

  final MainLayoutController controller = Get.put(MainLayoutController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(
            () => IndexedStack(
          index: controller.currentIndex.value,
          children: controller.screens,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x0F805253),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Obx(
              () => BottomNavigationBar(
            currentIndex: controller.currentIndex.value,
            onTap: controller.changeTab,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: const Color(0xFF805253),
            unselectedItemColor: const Color(0xFF9295AB),
            selectedLabelStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            unselectedLabelStyle: GoogleFonts.plusJakartaSans(
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_rounded),
                label: 'Calendar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                label: 'Tara',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
