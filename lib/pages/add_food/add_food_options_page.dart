import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'manual_food_entry_page.dart';
import 'capture_food_page.dart';

class AddFoodOptionsPage extends StatelessWidget {
  const AddFoodOptionsPage({super.key});

  Widget optionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              color: Colors.black.withOpacity(.05),
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xff22c55e).withOpacity(.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: const Color(0xff16a34a), size: 26),
            ),

            const SizedBox(width: 16),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f7fb),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "Add Food",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            optionCard(
              context: context,
              icon: Icons.camera_alt,
              title: "Capture Photo",
              subtitle: "Take a photo of your food",
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CaptureFoodPage(source: "camera"),
                  ),
                );

                if (result == true) {
                  Navigator.pop(context, true);
                }
              },
            ),

            const SizedBox(height: 14),

            optionCard(
              context: context,
              icon: Icons.photo,
              title: "Select from Gallery",
              subtitle: "Choose an existing food image",
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CaptureFoodPage(source: "gallery"),
                  ),
                );

                if (result == true) {
                  Navigator.pop(context, true);
                }
              },
            ),

            const SizedBox(height: 14),

            optionCard(
              context: context,
              icon: Icons.edit_note,
              title: "Enter Manually",
              subtitle: "Add food details yourself",
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManualFoodEntryPage(),
                  ),
                );

                if (result == true) {
                  Navigator.pop(context, true);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}
