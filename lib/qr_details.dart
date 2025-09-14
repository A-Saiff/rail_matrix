import 'package:flutter/material.dart';
import 'package:rail_matrix/raise_issue.dart';

class QrDetails extends StatelessWidget {
  final itemData;

  QrDetails({super.key, this.itemData});

  @override
  Widget build(BuildContext context) {
    // Filter out unwanted keys
    final itemDetails = itemData.entries.where((e) {
      if (e.key == "defects" && e.value.length == 0) {
        return false;
      } else {
        return true;
      }
    }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("Details"),
        centerTitle: true,
        backgroundColor: Colors.grey[100],
        surfaceTintColor: Colors.transparent,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: ListView.separated(
          itemCount: itemDetails.length + 1, // +1 for the button
          separatorBuilder: (context, index) =>
              const SizedBox(height: 5), // spacing
          itemBuilder: (context, index) {
            if (index < itemDetails.length) {
              final entry = itemDetails[index];
              if (entry.key == "defects") {
                return ListTile(
                  title: Text(
                    entry.key,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: entry.value
                        .map<Widget>(
                          (el) => Text(el, style: TextStyle(fontSize: 16)),
                        ) 
                        .toList(),
                  ),
                  tileColor: Colors.yellow[500],
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                );
              }
              return ListTile(
                title: Text(
                  entry.key,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  entry.value.toString(),
                  style: const TextStyle(fontSize: 16),
                ),
                tileColor: Colors.grey[200],
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              );
            } else {
              return ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RaiseIssue(uid: itemData["uid"]),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text("Raise an issue"),
              );
            }
          },
        ),
      ),
    );
  }
}
