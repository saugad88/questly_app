import 'package:flutter/material.dart';
import 'questDetailView.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'meal_photo_page.dart';
import 'journal_page.dart';
import 'location_page.dart';

class ListPage extends StatelessWidget {
  final List<String> itemNames;
  final List<bool> checkedItems;
  final Function(int, bool?) onToggle;

  const ListPage({
    super.key,
    required this.itemNames,
    required this.checkedItems,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: Image.asset(
            'images/background2.jpg',
            fit: BoxFit.cover,
          ),
        ),
        Positioned.fill(
          child: Container(color: Colors.black.withOpacity(0.4)),
        ),
        ListView.builder(
          itemCount: itemNames.length,
          itemBuilder: (context, index) {
            return ListTile(
              leading: const Icon(Icons.list, color: Colors.white),
              title: Text(
                itemNames[index],
                style: const TextStyle(color: Colors.white),
              ),
              trailing: Checkbox(
                value: checkedItems[index],
                onChanged: (value) => onToggle(index, value),
                checkColor: Colors.white,
                fillColor: MaterialStateProperty.all(Colors.purple),
              ),
              onTap: () async {
                if (itemNames[index] == 'Take a picture of your meal') {
                  final picker = ImagePicker();
                  final XFile? photo = await picker.pickImage(source: ImageSource.camera);

                  if (photo != null) {
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => MealPhotoPage(image: File(photo.path)),
                      ),
                    );

                    if (result == true) {
                      onToggle(index, true);
                    }
                  }
                } else if (itemNames[index] == 'Write a journal entry') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JournalEntryPage(),
                    ),
                  );

                  if (result != null) {
                    onToggle(index, true);
                  }
                } else if (itemNames[index] == 'Visit Washington Monument') {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LocationQuestView(
                        questName: itemNames[index],
                        isChecked: checkedItems[index], 
                      ),
                    ),
                  );

                  if (result == true) {
                    onToggle(index, true); 
                  }
                } else {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DetailsView(),
                      settings: RouteSettings(
                        arguments: {
                          'name': itemNames[index],
                          'isChecked': checkedItems[index],
                        },
                      ),
                    ),
                  );

                  if (result == true) {
                    onToggle(index, true);
                  }
                }
              },
            );
          },
        ),
      ],
    );
  }
}