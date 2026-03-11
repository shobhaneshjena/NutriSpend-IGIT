import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../database/sqlite_helper.dart';
import '../../models/food_item.dart';
import '../../services/gemini_food_service.dart';
import '../../services/image_service.dart';

class CaptureFoodPage extends StatefulWidget {
  final String source;

  const CaptureFoodPage({super.key, required this.source});

  @override
  State<CaptureFoodPage> createState() => _CaptureFoodPageState();
}

class _CaptureFoodPageState extends State<CaptureFoodPage> {
  File? image;
  Map<String, dynamic>? result;

  final foodsController = TextEditingController();
  final caloriesController = TextEditingController();

  bool isVeg = true;
  bool isHealthy = true;

  bool loading = false;

  @override
  void initState() {
    super.initState();
    loadImage();
  }

  Future<void> loadImage() async {
    File? img;

    if (widget.source == "camera") {
      img = await ImageService.captureImage();
    } else {
      img = await ImageService.pickFromGallery();
    }

    if (img == null) return;

    setState(() {
      image = img;
      loading = true;
    });

    final res = await GeminiFoodService.analyzeFoodImage(img);

    foodsController.text = res["foods"].join(", ");
    caloriesController.text = res["totalCalories"].toString();
    isVeg = res["isVeg"];
    isHealthy = res["isHealthy"];

    setState(() {
      result = res;
      loading = false;
    });
  }

  Future<void> saveFood() async {
    final food = FoodItem(
      name: foodsController.text,
      calories: int.parse(caloriesController.text),
      date: DateTime.now(),
      isVeg: isVeg,
      isHealthy: isHealthy,
      source: "ai",
      imagePath: image!.path,
    );

    await SQLiteHelper.instance.insertFood(food);
    Navigator.pop(context, true);
  }

  InputDecoration input(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: GoogleFonts.poppins(),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget editSection() {
    if (result == null) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 18),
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
      child: Column(
        children: [
          Text(
            "Edit Result",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),

          const SizedBox(height: 12),

          TextField(controller: foodsController, decoration: input("Foods")),

          const SizedBox(height: 12),

          TextField(
            controller: caloriesController,
            keyboardType: TextInputType.number,
            decoration: input("Calories"),
          ),

          const SizedBox(height: 12),

          SwitchListTile(
            title: Text("Vegetarian", style: GoogleFonts.poppins()),
            value: isVeg,
            activeColor: const Color(0xff22c55e),
            onChanged: (v) => setState(() => isVeg = v),
          ),

          SwitchListTile(
            title: Text("Healthy", style: GoogleFonts.poppins()),
            value: isHealthy,
            activeColor: const Color(0xff22c55e),
            onChanged: (v) => setState(() => isHealthy = v),
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: saveFood,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xff22c55e),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Text(
                "Add to Diet",
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget loadingUI() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(strokeWidth: 4, color: Colors.black),

          const SizedBox(height: 24),

          Text(
            "🤖 AI is analyzing your food",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Analyzing nutrition, calories and balance...",
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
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
          "Scan Food",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),

      body: loading
          ? Center(child: loadingUI())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  if (image != null)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Image.file(
                        image!,
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),

                  editSection(),
                ],
              ),
            ),
    );
  }
}
