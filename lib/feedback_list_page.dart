import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/feedback_item.dart';

class FeedbackListPage extends StatefulWidget {
  const FeedbackListPage({super.key});

  @override
  State<FeedbackListPage> createState() => _FeedbackListPageState();
}

class _FeedbackListPageState extends State<FeedbackListPage> {
  List<FeedbackItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadFeedback();
  }

  Future<void> _loadFeedback() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('feedback_list') ?? [];
    setState(() {
      _items = data.map((e) => FeedbackItem.fromJson(jsonDecode(e))).toList();
    });
  }

  Future<void> _deleteFeedback(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _items.removeAt(index);
    });
    final updatedData =
    _items.map((item) => jsonEncode(item.toJson())).toList();
    await prefs.setStringList('feedback_list', updatedData);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('🗑️ Feedback berhasil dihapus'),
        backgroundColor: Colors.redAccent,
        duration: Duration(seconds: 2),
      ),
    );
  }

  Color _iconColor(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'apresiasi':
        return Colors.green;
      case 'keluhan':
        return Colors.red;
      case 'saran':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _iconJenis(String jenis) {
    switch (jenis.toLowerCase()) {
      case 'apresiasi':
        return Icons.thumb_up_alt_rounded;
      case 'keluhan':
        return Icons.warning_amber_rounded;
      case 'saran':
        return Icons.lightbulb_outline_rounded;
      default:
        return Icons.feedback_outlined;
    }
  }

  void _showDetail(FeedbackItem item) {
    final color = _iconColor(item.jenis);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return AnimatedPadding(
          duration: const Duration(milliseconds: 300),
          padding: MediaQuery.of(context).viewInsets,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Icon(_iconJenis(item.jenis), color: color, size: 50),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Text(
                      item.jenis,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildInfo('Nama Mahasiswa', item.name),
                  _buildInfo('NIM', item.nim),
                  _buildInfo('Fakultas', item.fakultas),
                  _buildInfo(
                    'Fasilitas Dinilai',
                    item.fasilitas.isEmpty
                        ? '-'
                        : item.fasilitas.join(', '),
                  ),
                  _buildInfo('Nilai Kepuasan', item.nilai.toStringAsFixed(1)),
                  _buildInfo(
                    'Pesan Tambahan',
                    item.pesan.isEmpty
                        ? 'Tidak ada pesan tambahan'
                        : item.pesan,
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back),
                      label: const Text('Tutup Detail'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: color,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 30, vertical: 14),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfo(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 14, color: Colors.black87),
            children: [
              TextSpan(
                  text: "$title:\n",
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              TextSpan(text: value),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Feedback Mahasiswa'),
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        actions: [
          if (_items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              tooltip: 'Hapus semua feedback',
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Hapus Semua?'),
                    content: const Text(
                        'Apakah kamu yakin ingin menghapus semua feedback?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, false),
                          child: const Text('Batal')),
                      TextButton(
                          onPressed: () => Navigator.pop(ctx, true),
                          child: const Text(
                            'Hapus',
                            style: TextStyle(color: Colors.red),
                          )),
                    ],
                  ),
                );
                if (confirm == true) {
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.remove('feedback_list');
                  setState(() => _items.clear());
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('🧹 Semua feedback telah dihapus'),
                      backgroundColor: Colors.redAccent,
                    ),
                  );
                }
              },
            )
        ],
      ),
      body: _items.isEmpty
          ? const Center(
        child: Text(
          'Belum ada feedback yang tersimpan',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final color = _iconColor(item.jenis);

          return Dismissible(
            key: Key(item.nim + index.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              color: Colors.redAccent,
              child: const Icon(Icons.delete, color: Colors.white),
            ),
            onDismissed: (_) => _deleteFeedback(index),
            child: GestureDetector(
              onTap: () => _showDetail(item),
              child: Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                shadowColor: color.withOpacity(0.4),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: color.withOpacity(0.15),
                    child: Icon(_iconJenis(item.jenis), color: color),
                  ),
                  title: Text(
                    item.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    'NIM: ${item.nim}\n'
                        'Jenis: ${item.jenis} | Nilai: ${item.nilai.toStringAsFixed(0)}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: Colors.redAccent),
                    onPressed: () => _deleteFeedback(index),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
