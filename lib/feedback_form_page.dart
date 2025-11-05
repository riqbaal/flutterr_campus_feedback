import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'model/feedback_item.dart';
import 'feedback_list_page.dart';

class FeedbackFormPage extends StatefulWidget {
  const FeedbackFormPage({super.key});

  @override
  State<FeedbackFormPage> createState() => _FeedbackFormPageState();
}

class _FeedbackFormPageState extends State<FeedbackFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _nimController = TextEditingController();
  final _pesanController = TextEditingController();

  String _selectedFakultas = 'Fakultas Sains';
  final List<String> _fakultasList = [
    'Fakultas Sains',
    'Fakultas Teknik',
    'Fakultas Ekonomi',
    'Fakultas Ushuluddin',
  ];

  final Map<String, bool> _fasilitas = {
    'Perpustakaan': false,
    'Laboratorium': false,
    'Wi-Fi Kampus': false,
    'Ruang Kelas': false,
  };

  double _nilai = 3;
  String _jenis = 'Saran';
  bool _setuju = false;

  Future<void> _saveToLocal(FeedbackItem item) async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getStringList('feedback_list') ?? [];
    existing.add(jsonEncode(item.toJson()));
    await prefs.setStringList('feedback_list', existing);
  }

  void _trySave() async {
    if (!_setuju) {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('Perhatian'),
          content:
          const Text('Anda harus menyetujui syarat & ketentuan sebelum menyimpan.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    if (_formKey.currentState!.validate()) {
      final fasilitasDipilih = _fasilitas.entries
          .where((e) => e.value)
          .map((e) => e.key)
          .toList();

      final item = FeedbackItem(
        name: _nameController.text.trim(),
        nim: _nimController.text.trim(),
        fakultas: _selectedFakultas,
        fasilitas: fasilitasDipilih,
        nilai: _nilai,
        jenis: _jenis,
        pesan: _pesanController.text.trim(),
        setuju: _setuju,
      );

      await _saveToLocal(item);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Feedback berhasil disimpan!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      setState(() {
        _nameController.clear();
        _nimController.clear();
        _pesanController.clear();
        _selectedFakultas = 'Fakultas Sains';
        _fasilitas.updateAll((key, value) => false);
        _nilai = 3;
        _jenis = 'Saran';
        _setuju = false;
      });

      Future.delayed(const Duration(milliseconds: 800), () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const FeedbackListPage()),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Form Feedback Mahasiswa'),
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18.0),
        child: Card(
          elevation: 6,
          shadowColor: colorScheme.primary.withOpacity(0.3),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Mahasiswa',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Nama harus diisi'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nimController,
                    decoration: const InputDecoration(
                      labelText: 'NIM',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'NIM harus diisi';
                      }
                      if (!RegExp(r'^\d+$').hasMatch(v.trim())) {
                        return 'NIM harus berupa angka';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _selectedFakultas,
                    items: _fakultasList
                        .map((f) =>
                        DropdownMenuItem(value: f, child: Text(f)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedFakultas = v!),
                    decoration: const InputDecoration(
                      labelText: 'Fakultas',
                      prefixIcon: Icon(Icons.school_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Fasilitas yang Dinilai',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  ..._fasilitas.keys.map(
                        (k) => CheckboxListTile(
                      title: Text(k),
                      value: _fasilitas[k],
                      activeColor: colorScheme.primary,
                      onChanged: (val) =>
                          setState(() => _fasilitas[k] = val ?? false),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text('Nilai Kepuasan',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: _nilai,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: colorScheme.primary,
                    label: _nilai.toStringAsFixed(0),
                    onChanged: (v) => setState(() => _nilai = v),
                  ),
                  const SizedBox(height: 12),
                  const Text('Jenis Feedback',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.lightbulb_outline_rounded,
                                  color: Colors.amber),
                              SizedBox(width: 4),
                              Text('Saran'),
                            ],
                          ),
                          selected: _jenis == 'Saran',
                          selectedColor: Colors.amber.withOpacity(0.3),
                          onSelected: (_) => setState(() => _jenis = 'Saran'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.warning_amber_rounded,
                                  color: Colors.redAccent),
                              SizedBox(width: 4),
                              Text('Keluhan'),
                            ],
                          ),
                          selected: _jenis == 'Keluhan',
                          selectedColor: Colors.redAccent.withOpacity(0.3),
                          onSelected: (_) => setState(() => _jenis = 'Keluhan'),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: ChoiceChip(
                          label: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.thumb_up_alt_rounded,
                                  color: Colors.green),
                              SizedBox(width: 4),
                              Text('Apresiasi'),
                            ],
                          ),
                          selected: _jenis == 'Apresiasi',
                          selectedColor: Colors.green.withOpacity(0.3),
                          onSelected: (_) => setState(() => _jenis = 'Apresiasi'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text('Setuju Syarat & Ketentuan'),
                    value: _setuju,
                    onChanged: (v) => setState(() => _setuju = v),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pesanController,
                    decoration: const InputDecoration(
                      labelText: 'Pesan tambahan (opsional)',
                      prefixIcon: Icon(Icons.message_outlined),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton.icon(
                    onPressed: _trySave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.save_rounded, color: Colors.white),
                    label: const Text(
                      'Simpan Feedback',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
