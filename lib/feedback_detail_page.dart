import 'package:flutter/material.dart';
import 'model/feedback_item.dart';

class FeedbackDetailPage extends StatelessWidget {
  final FeedbackItem item;
  const FeedbackDetailPage({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Feedback')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${item.name}', style: const TextStyle(fontSize: 18)),
            Text('NIM: ${item.nim}'),
            Text('Fakultas: ${item.fakultas}'),
            Text('Fasilitas: ${item.fasilitas.join(', ')}'),
            Text('Nilai: ${item.nilai}'),
            Text('Jenis: ${item.jenis}'),
            Text('Pesan: ${item.pesan}'),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Kembali'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Hapus'),
                  ),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
