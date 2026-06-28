import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class EditTaskScreen extends StatefulWidget {
  final String taskId;
  final String currentTitle;
  final String currentDesc;
  final bool initialIsUrgent;
  final bool initialIsDone;
  final String? initialColorHex;

  const EditTaskScreen({
    super.key,
    required this.taskId,
    required this.currentTitle,
    required this.currentDesc,
    this.initialIsUrgent = false,
    this.initialIsDone = false,
    this.initialColorHex,
  });

  @override
  State<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends State<EditTaskScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descController;
  late bool _isUrgent;
  late bool _isDone;
  late String _selectedColor;
  bool _isLoading = false;

  // Palet warna yang konsisten dengan Add Task Screen
  final List<String> _colorOptions = [
    '0xFFF0FDF4', // Hijau lembut
    '0xFFEFF6FF', // Biru lembut
    '0xFFFEFCE8', // Kuning lembut
    '0xFFFFF1F2', // Merah jambu lembut
    '0xFFF8F5FF', // Ungu lembut
  ];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.currentTitle);
    _descController = TextEditingController(text: widget.currentDesc);
    _isUrgent = widget.initialIsUrgent;
    _isDone = widget.initialIsDone;
    _selectedColor = widget.initialColorHex ?? '0xFFEFF6FF';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _updateTask() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // Mengemas kini data ke Firebase Firestore
      await _firebaseService.updateTask(
        widget.taskId,
        {
          'title': _titleController.text.trim(),
          'description': _descController.text.trim(),
          'isUrgent': _isUrgent,
          'isDone': _isDone,
          'color': _selectedColor,
        },
      );

      if (mounted) {
        Navigator.pop(context); // Kembali ke Task List Screen selepas berjaya
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Tugasan berjaya dikemas kini!'),
            backgroundColor: Color(0xFF1E3A8A),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ralat: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC), // Latar belakang kelabu lembut premium
      appBar: AppBar(
        title: const Text(
          'Kemaskini Tugasan',
          style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF1E3A8A)))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Maklumat Tugasan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // --- TAJUK TUGASAN ---
                      TextFormField(
                        controller: _titleController,
                        decoration: InputDecoration(
                          labelText: 'Tajuk Tugasan *',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                        validator: (val) =>
                            val == null || val.trim().isEmpty ? 'Sila masukkan tajuk tugasan' : null,
                      ),
                      const SizedBox(height: 16),

                      // --- DESKRIPSI ---
                      TextFormField(
                        controller: _descController,
                        maxLines: 3,
                        decoration: InputDecoration(
                          labelText: 'Deskripsi / Nota Tambahan',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                          filled: true,
                          fillColor: const Color(0xFFF8FAFC),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 12),

                      // --- STATUS SELESAI (DONE / TICK) ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tugasan Selesai?',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tandakan jika tugasan ini telah siap',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          Switch(
                            value: _isDone,
                            activeColor: const Color(0xFF1E3A8A),
                            onChanged: (val) {
                              setState(() {
                                _isDone = val;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(),
                      const SizedBox(height: 12),

                      // --- SANGAT URGENT? ---
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Tugasan ini Sangat Urgent?',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Tanda merah akan diletakkan pada tugasan',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          Switch(
                            value: _isUrgent,
                            activeColor: Colors.red,
                            onChanged: (val) {
                              setState(() {
                                _isUrgent = val;
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),

                      // --- PILIH WARNA LATAR ---
                      const Text(
                        'Pilih Warna Latar Tugasan:',
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: _colorOptions.map((hexColor) {
                          bool isColorSelected = _selectedColor == hexColor;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedColor = hexColor;
                              });
                            },
                            child: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Color(int.parse(hexColor)),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isColorSelected ? const Color(0xFF1E3A8A) : Colors.grey.shade300,
                                  width: isColorSelected ? 2.5 : 1,
                                ),
                              ),
                              child: isColorSelected
                                  ? const Icon(Icons.check, color: Color(0xFF1E3A8A), size: 20)
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),

                      // --- BUTANG KEMASKINI TUGASAN ---
                      SizedBox(
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1E3A8A),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                            elevation: 2,
                          ),
                          onPressed: _updateTask,
                          child: const Text(
                            'Simpan Kemaskini',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}