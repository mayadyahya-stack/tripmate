import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/note.dart';
import '../../../models/trip.dart';
import '../../../viewmodels/note_viewmodel.dart';

/// BottomSheet لإضافة أو تعديل ملاحظة
class AddNoteBottomSheet extends StatefulWidget {
  final Trip trip;
  final Note? note;
  final VoidCallback onSaved;

  const AddNoteBottomSheet({
    super.key,
    required this.trip,
    this.note,
    required this.onSaved,
  });

  @override
  State<AddNoteBottomSheet> createState() => _AddNoteBottomSheetState();
}

class _AddNoteBottomSheetState extends State<AddNoteBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _contentController = TextEditingController();
  NoteCategory _selectedCategory = NoteCategory.general;
  bool _isLoading = false;

  bool get isEditing => widget.note != null;

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _contentController.text = widget.note!.content;
      _selectedCategory = widget.note!.category;
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final viewModel = context.read<NoteViewModel>();
    final now = DateTime.now();

    try {
      if (isEditing) {
        final note = Note(
          id: widget.note!.id,
          tripId: widget.trip.id!,
          content: _contentController.text.trim(),
          category: _selectedCategory,
          createdAt: widget.note!.createdAt,
          updatedAt: now,
        );
        await viewModel.updateNote(note);
      } else {
        final note = Note(
          tripId: widget.trip.id!,
          content: _contentController.text.trim(),
          category: _selectedCategory,
          createdAt: now,
          updatedAt: now,
        );
        await viewModel.addNote(note);
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(isEditing ? 'تم تحديث الملاحظة' : 'تم إضافة الملاحظة')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isEditing ? 'تعديل الملاحظة' : 'إضافة ملاحظة',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _contentController,
                  decoration: const InputDecoration(
                    labelText: 'المحتوى',
                    hintText: 'اكتب ملاحظتك هنا...',
                    prefixIcon: Icon(Icons.note),
                    alignLabelWithHint: true,
                  ),
                  maxLines: 4,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'يرجى إدخال المحتوى';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<NoteCategory>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'التصنيف',
                    prefixIcon: Icon(Icons.category),
                  ),
                  items: NoteCategory.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.arabicName),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'تحديث' : 'حفظ'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
