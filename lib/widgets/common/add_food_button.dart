import 'package:flutter/material.dart';
import '../../pages/add_food/add_food_options_page.dart';

class AddFoodButton extends StatelessWidget {
  final VoidCallback onFoodAdded;

  const AddFoodButton({super.key, required this.onFoodAdded});

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: Colors.greenAccent,
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: const Icon(Icons.add, size: 28, color: Colors.black),
      onPressed: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddFoodOptionsPage()),
        );

        if (result == true) {
          onFoodAdded(); 
        }
      },
    );
  }
}
