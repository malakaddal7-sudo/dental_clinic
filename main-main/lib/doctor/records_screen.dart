import 'package:flutter/material.dart';
import 'doctor_colors.dart';

class RecordsScreen extends StatelessWidget {
  const RecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final records = [
      {'name': 'Amira Benali', 'type': 'X-Ray', 'date': '12 Apr'},
      {'name': 'Youssef Khaldi', 'type': 'Blood Test', 'date': '10 Apr'},
      {'name': 'Sara Meziane', 'type': 'MRI Scan', 'date': '08 Apr'},
    ];

    return Scaffold(
      backgroundColor: DC.bg,
      appBar: AppBar(
        backgroundColor: DC.surface,
        title: const Text("Patient Records"),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: records.length,
        itemBuilder: (context, i) {
          final r = records[i];
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: DC.cardDecoration,
            child: Row(
              children: [
                const Icon(Icons.folder, color: DC.info),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r['name']!, style: const TextStyle(color: DC.text)),
                      Text(
                        r['type']!,
                        style: const TextStyle(color: DC.textSub),
                      ),
                    ],
                  ),
                ),
                Text(r['date']!, style: const TextStyle(color: DC.textSub)),
              ],
            ),
          );
        },
      ),
    );
  }
}
