import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/report.dart';
import '../services/database_service.dart';
import '../theme.dart';

class AddReportScreen extends StatefulWidget {
  const AddReportScreen({super.key});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameCtrl = TextEditingController();
  final _surnameCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _vehicleMakeCtrl = TextEditingController();
  final _vehicleModelCtrl = TextEditingController();
  final _vehicleColourCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _reporterCtrl = TextEditingController();

  ReportCategory _category = ReportCategory.sexualAssault;
  String _platform = 'Uber';
  bool _submitting = false;

  final _platforms = const ['Uber', 'Bolt', 'InDrive', 'Other'];

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _surnameCtrl.dispose();
    _plateCtrl.dispose();
    _vehicleMakeCtrl.dispose();
    _vehicleModelCtrl.dispose();
    _vehicleColourCtrl.dispose();
    _descriptionCtrl.dispose();
    _reporterCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);

    final report = Report(
      id: const Uuid().v4(),
      driverFirstName: _firstNameCtrl.text.trim(),
      driverSurname: _surnameCtrl.text.trim(),
      plateNumber: _plateCtrl.text.trim(),
      vehicleMake: _vehicleMakeCtrl.text.trim(),
      vehicleModel: _vehicleModelCtrl.text.trim(),
      vehicleColour: _vehicleColourCtrl.text.trim(),
      platformService: _platform,
      category: _category,
      description: _descriptionCtrl.text.trim(),
      reporterContact: _reporterCtrl.text.trim().isEmpty
          ? null
          : _reporterCtrl.text.trim(),
      dateReported: DateTime.now(),
    );

    await DatabaseService.instance.insertReport(report);

    if (!mounted) return;
    setState(() => _submitting = false);

    _formKey.currentState!.reset();
    _firstNameCtrl.clear();
    _surnameCtrl.clear();
    _plateCtrl.clear();
    _vehicleMakeCtrl.clear();
    _vehicleModelCtrl.clear();
    _vehicleColourCtrl.clear();
    _descriptionCtrl.clear();
    _reporterCtrl.clear();
    setState(() {
      _category = ReportCategory.sexualAssault;
      _platform = 'Uber';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report submitted. Thank you for helping keep riders safe.'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Submit a report', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              'Provide accurate, factual details. False reports may have legal '
              'consequences and harm real people.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            _label('Driver first name *'),
            TextFormField(
              controller: _firstNameCtrl,
              decoration: const InputDecoration(hintText: 'e.g. Thabo'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            _label('Driver surname *'),
            TextFormField(
              controller: _surnameCtrl,
              decoration: const InputDecoration(hintText: 'e.g. Nkosi'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            _label('Number plate *'),
            TextFormField(
              controller: _plateCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(hintText: 'e.g. CA123456'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            _label('Vehicle details *'),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _vehicleColourCtrl,
                    decoration: const InputDecoration(hintText: 'Colour'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                    controller: _vehicleMakeCtrl,
                    decoration: const InputDecoration(hintText: 'Make'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _vehicleModelCtrl,
              decoration: const InputDecoration(hintText: 'Model, e.g. Corolla'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Required' : null,
            ),
            const SizedBox(height: 14),
            _label('Platform *'),
            DropdownButtonFormField<String>(
              initialValue: _platform,
              items: _platforms
                  .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                  .toList(),
              onChanged: (v) => setState(() => _platform = v ?? _platform),
            ),
            const SizedBox(height: 14),
            _label('Report category *'),
            DropdownButtonFormField<ReportCategory>(
              initialValue: _category,
              items: ReportCategory.values
                  .map((c) =>
                      DropdownMenuItem(value: c, child: Text(c.label)))
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 14),
            _label('Description *'),
            TextFormField(
              controller: _descriptionCtrl,
              maxLines: 5,
              decoration: const InputDecoration(
                hintText: 'Describe what happened, factually and specifically...',
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Required';
                if (v.trim().length < 15) {
                  return 'Please provide a bit more detail (15+ characters)';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            _label('Your contact (optional)'),
            TextFormField(
              controller: _reporterCtrl,
              decoration: const InputDecoration(
                hintText: 'Email or phone, for follow-up if needed',
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: const Icon(Icons.send_outlined),
                label: Text(_submitting ? 'Submitting…' : 'Submit report'),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.textInk, fontSize: 13)),
      );
}
