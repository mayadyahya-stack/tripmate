import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/trip.dart';
import '../../viewmodels/trip_viewmodel.dart';

/// شاشة إضافة أو تعديل رحلة
class AddEditTripScreen extends StatefulWidget {
  final Trip? trip;

  const AddEditTripScreen({super.key, this.trip});

  @override
  State<AddEditTripScreen> createState() => _AddEditTripScreenState();
}

class _AddEditTripScreenState extends State<AddEditTripScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _destinationController = TextEditingController();
  late DateTime _startDate;
  late DateTime _endDate;
  final _budgetController = TextEditingController();
  bool _isLoading = false;

  bool get isEditing => widget.trip != null;

  @override
  void initState() {
    super.initState();
    if (widget.trip != null) {
      _nameController.text = widget.trip!.name;
      _destinationController.text = widget.trip!.destination;
      _startDate = widget.trip!.startDate;
      _endDate = widget.trip!.endDate;
      _budgetController.text = widget.trip!.budget.toStringAsFixed(0);
    } else {
      final now = DateTime.now();
      _startDate = now;
      _endDate = now.add(const Duration(days: 1));
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _destinationController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final initial = isStartDate ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate.isBefore(_startDate)) {
            _endDate = _startDate.add(const Duration(days: 1));
          }
        } else {
          _endDate = picked;
          if (_startDate.isAfter(_endDate)) {
            _startDate = _endDate.subtract(const Duration(days: 1));
          }
        }
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final now = DateTime.now();
    final viewModel = context.read<TripViewModel>();

    try {
      if (isEditing) {
        final trip = Trip(
          id: widget.trip!.id,
          name: _nameController.text.trim(),
          destination: _destinationController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          budget: double.tryParse(_budgetController.text) ?? 0,
          createdAt: widget.trip!.createdAt,
          updatedAt: now,
        );
        await viewModel.updateTrip(trip);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم تحديث الرحلة بنجاح')),
          );
          Navigator.pop(context, true);
        }
      } else {
        final trip = Trip(
          name: _nameController.text.trim(),
          destination: _destinationController.text.trim(),
          startDate: _startDate,
          endDate: _endDate,
          budget: double.tryParse(_budgetController.text) ?? 0,
          createdAt: now,
          updatedAt: now,
        );
        await viewModel.addTrip(trip);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تم إضافة الرحلة بنجاح')),
          );
          Navigator.pop(context, true);
        }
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
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'تعديل الرحلة' : 'رحلة جديدة'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الرحلة',
                hintText: 'مثال: رحلة الصيف',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'يرجى إدخال اسم الرحلة';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _destinationController,
              decoration: const InputDecoration(
                labelText: 'الوجهة',
                hintText: 'مثال: جدة',
                prefixIcon: Icon(Icons.location_on),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'يرجى إدخال الوجهة';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            ListTile(
              title: const Text('تاريخ البداية'),
              subtitle: Text(
                '${_startDate.year}/${_startDate.month}/${_startDate.day}',
              ),
              leading: const Icon(Icons.calendar_today),
              onTap: () => _selectDate(context, true),
            ),
            ListTile(
              title: const Text('تاريخ النهاية'),
              subtitle: Text(
                '${_endDate.year}/${_endDate.month}/${_endDate.day}',
              ),
              leading: const Icon(Icons.event),
              onTap: () => _selectDate(context, false),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _budgetController,
              decoration: const InputDecoration(
                labelText: 'الميزانية (ر.س)',
                hintText: '0',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              validator: (v) {
                if (v == null || v.trim().isEmpty) {
                  return 'يرجى إدخال الميزانية';
                }
                if (double.tryParse(v) == null || double.parse(v) < 0) {
                  return 'يرجى إدخال رقم صحيح';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: _isLoading ? null : _save,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
              ),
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
    );
  }
}
