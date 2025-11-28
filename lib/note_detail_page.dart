import 'package:flutter/material.dart';
import 'db_helper.dart';
import 'note_model.dart';

class NoteDetailPage extends StatefulWidget {
  final Note? note;

  const NoteDetailPage({super.key, this.note});

  @override
  State<NoteDetailPage> createState() => _NoteDetailPageState();
}

class _NoteDetailPageState extends State<NoteDetailPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
    }
  }

  Future<void> _saveNote() async {
    // Validasi sederhana: Judul tidak boleh kosong
    if (_titleController.text.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Judul catatan tidak boleh kosong')),
      );
      return;
    }

    final title = _titleController.text;
    final content = _contentController.text;

    if (widget.note == null) {
      await _dbHelper.insertNote(Note(title: title, content: content));
    } else {
      await _dbHelper.updateNote(
        Note(id: widget.note!.id, title: title, content: content),
      );
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // AppBar bersih dengan tombol Simpan di kanan atas
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black54),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Tombol Simpan berupa ikon Centang
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: IconButton(
              onPressed: _saveNote,
              icon: const Icon(Icons.check_circle, size: 32, color: Colors.deepPurple),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            children: [
              // 1. Input Judul yang Besar dan Tebal
              TextField(
                controller: _titleController,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
                decoration: const InputDecoration(
                  hintText: 'Judul...',
                  border: InputBorder.none, // Menghilangkan garis bawah
                  hintStyle: TextStyle(color: Colors.grey),
                ),
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 8),
              // 2. Input Isi Catatan yang Luas
              Expanded(
                child: TextField(
                  controller: _contentController,
                  style: const TextStyle(fontSize: 18, height: 1.6, color: Colors.black87),
                  maxLines: null, // Memungkinkan input berbaris-baris tanpa batas
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    hintText: 'Mulai menulis di sini...',
                    border: InputBorder.none, // Menghilangkan garis batas
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}