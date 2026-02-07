import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../models/activity.dart';
import '../../../models/trip.dart';
import '../../../viewmodels/activity_viewmodel.dart';

/// BottomSheet لإضافة أو تعديل نشاط
class AddActivityBottomSheet extends StatefulWidget {
  final Trip trip;
  final int dayNumber;
  final Activity? activity;
  final VoidCallback onSaved;

  const AddActivityBottomSheet({
    super.key,
    required this.trip,
    required this.dayNumber,
    this.activity,
    required this.onSaved,
  });

  @override
  State<AddActivityBottomSheet> createState() => _AddActivityBottomSheetState();
}

class _AddActivityBottomSheetState extends State<AddActivityBottomSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _descriptionController = TextEditingController();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;

  bool get isEditing => widget.activity != null;

  @override
  void initState() {
    super.initState();
    if (widget.activity != null) {
      _titleController.text = widget.activity!.title;
      _locationController.text = widget.activity!.location ?? '';
      _descriptionController.text = widget.activity!.description ?? '';
      final parts = widget.activity!.time.split(':');
      if (parts.length >= 2) {
        _selectedTime = TimeOfDay(
          hour: int.tryParse(parts[0]) ?? 9,
          minute: int.tryParse(parts[1]) ?? 0,
        );
      }
    } else {
      _selectedTime = const TimeOfDay(hour: 9, minute: 0);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  DateTime _getActivityDate() {
    final start = widget.trip.startDate;
    return start.add(Duration(days: widget.dayNumber - 1));
  }

  String _formatTime(TimeOfDay time) {
    final h = time.hour.toString().padLeft(2, '0');
    final m = time.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final viewModel = context.read<ActivityViewModel>();
    final now = DateTime.now();
    final activityDate = _getActivityDate();

    try {
      if (isEditing) {
        final activity = Activity(
          id: widget.activity!.id,
          tripId: widget.trip.id!,
          dayNumber: widget.dayNumber,
          activityDate: activityDate,
          time: _formatTime(_selectedTime),
          title: _titleController.text.trim(),
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          isCompleted: widget.activity!.isCompleted,
          createdAt: widget.activity!.createdAt,
        );
        await viewModel.updateActivity(activity);
      } else {
        final activity = Activity(
          tripId: widget.trip.id!,
          dayNumber: widget.dayNumber,
          activityDate: activityDate,
          time: _formatTime(_selectedTime),
          title: _titleController.text.trim(),
          location: _locationController.text.trim().isEmpty
              ? null
              : _locationController.text.trim(),
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          isCompleted: false,
          createdAt: now,
        );
        await viewModel.addActivity(activity);
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(isEditing ? 'تم تحديث النشاط' : 'تم إضافة النشاط')),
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
                  isEditing ? 'تعديل النشاط' : 'إضافة نشاط - اليوم ${widget.dayNumber}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'العنوان',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'يرجى إدخال العنوان';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                ListTile(
                  title: const Text('الوقت'),
                  subtitle: Text(_formatTime(_selectedTime)),
                  leading: const Icon(Icons.access_time),
                  onTap: _selectTime,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'الموقع (اختياري)',
                    prefixIcon: Icon(Icons.location_on),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'الوصف (اختياري)',
                    prefixIcon: Icon(Icons.description),
                  ),
                  maxLines: 3,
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
