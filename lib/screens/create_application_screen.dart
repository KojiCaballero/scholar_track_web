import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/app_data.dart';
import '../widgets/app_shell.dart';

class CreateApplicationScreen extends StatefulWidget {
  final String userEmail;
  const CreateApplicationScreen({super.key, required this.userEmail});

  @override
  State<CreateApplicationScreen> createState() => _CreateApplicationScreenState();
}

class _CreateApplicationScreenState extends State<CreateApplicationScreen> {
  final _nameCtrl        = TextEditingController();
  final _emailCtrl       = TextEditingController();
  final _idCtrl          = TextEditingController();
  final _courseCtrl      = TextEditingController();
  final _yearCtrl        = TextEditingController();
  final _scholarshipCtrl = TextEditingController();
  final _amountCtrl      = TextEditingController();
  final _notesCtrl       = TextEditingController();

  String _scholarshipType = 'Merit-Based';
  String _status          = 'Pending';
  String? _errorMsg;

  final List<String> _types    = ['Merit-Based', 'Need-Based', 'Service-Based'];
  final List<String> _statuses = ['Pending', 'Under Review', 'Approved', 'Rejected'];

  String _monthName(int m) {
    const months = ['','January','February','March','April','May','June',
      'July','August','September','October','November','December'];
    return months[m];
  }

  void _submit() {
    if (_nameCtrl.text.trim().isEmpty ||
        _emailCtrl.text.trim().isEmpty ||
        _idCtrl.text.trim().isEmpty ||
        _courseCtrl.text.trim().isEmpty ||
        _scholarshipCtrl.text.trim().isEmpty) {
      setState(() => _errorMsg = 'Please fill in all required fields.');
      return;
    }

    final now  = DateTime.now();
    final date = '${_monthName(now.month)} ${now.day}, ${now.year}';
    final newId = 'APP-${(appData.length + 1).toString().padLeft(3, '0')}';

    appData.add(ScholarshipApplication(
      id:              newId,
      studentName:     _nameCtrl.text.trim(),
      studentEmail:    _emailCtrl.text.trim(),
      studentId:       _idCtrl.text.trim(),
      course:          _courseCtrl.text.trim(),
      yearLevel:       _yearCtrl.text.trim(),
      scholarshipName: _scholarshipCtrl.text.trim(),
      scholarshipType: _scholarshipType,
      status:          _status,
      submittedDate:   date,
      amount:          _amountCtrl.text.trim(),
      requirements:    [],
      notes:           _notesCtrl.text.trim(),
    ));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Application created successfully!'),
        backgroundColor: const Color(0xFF16A34A),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _emailCtrl.dispose(); _idCtrl.dispose();
    _courseCtrl.dispose(); _yearCtrl.dispose(); _scholarshipCtrl.dispose();
    _amountCtrl.dispose(); _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 0,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(children: [
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back_ios, size: 18, color: kNavy),
                style: IconButton.styleFrom(
                  backgroundColor: kWhite,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              const SizedBox(width: 12),
              const Text('New Application',
                  style: TextStyle(fontSize: 24, color: kNavy, fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 24),

            // Error
            if (_errorMsg != null) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  border: Border.all(color: const Color(0xFFFECACA)),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Row(children: [
                  const Icon(Icons.info_outline, size: 15, color: Color(0xFFB91C1C)),
                  const SizedBox(width: 8),
                  Text(_errorMsg!, style: const TextStyle(fontSize: 13, color: Color(0xFFB91C1C))),
                ]),
              ),
              const SizedBox(height: 16),
            ],

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left — student info
                Expanded(
                  child: _FormCard(
                    title: 'Student Information',
                    child: Column(children: [
                      _Field('Full Name *', _nameCtrl, hint: 'e.g. Maria Santos'),
                      _Field('Email Address *', _emailCtrl, hint: 'e.g. mrsantos@addu.edu.ph', keyboard: TextInputType.emailAddress),
                      _Field('Student ID *', _idCtrl, hint: 'e.g. 2021-00123'),
                      _Field('Course *', _courseCtrl, hint: 'e.g. BS Computer Science'),
                      _Field('Year Level', _yearCtrl, hint: 'e.g. 3rd Year'),
                    ]),
                  ),
                ),
                const SizedBox(width: 20),

                // Right — scholarship info
                Expanded(
                  child: Column(children: [
                    _FormCard(
                      title: 'Scholarship Information',
                      child: Column(children: [
                        _Field('Scholarship Name *', _scholarshipCtrl, hint: 'e.g. Academic Excellence Grant'),
                        _Field('Amount', _amountCtrl, hint: 'e.g. ₱25,000 / semester'),
                        _DropdownField(
                          label: 'Scholarship Type',
                          value: _scholarshipType,
                          items: _types,
                          onChanged: (v) => setState(() => _scholarshipType = v!),
                        ),
                        const SizedBox(height: 12),
                        _DropdownField(
                          label: 'Initial Status',
                          value: _status,
                          items: _statuses,
                          onChanged: (v) => setState(() => _status = v!),
                        ),
                        const SizedBox(height: 12),
                        _Field('Admin Notes', _notesCtrl, hint: 'Any additional notes...', maxLines: 3),
                      ]),
                    ),
                    const SizedBox(height: 20),

                    // Submit button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [kNavy, Color(0xFF1A3A6E)]),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: kNavy.withOpacity(0.3), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Text('Submit Application',
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kWhite)),
                        ),
                      ),
                    ),
                  ]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _FormCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: kWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: kNavy)),
        const SizedBox(height: 20),
        child,
      ]),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboard;
  const _Field(this.label, this.controller, {this.hint = '', this.maxLines = 1, this.keyboard = TextInputType.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText, letterSpacing: 0.3)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboard,
          style: const TextStyle(fontSize: 13, color: kText),
          decoration: InputDecoration(
            filled: true, fillColor: kCream,
            hintText: hint, hintStyle: const TextStyle(color: kMuted, fontSize: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kNavy, width: 1.5)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          ),
        ),
      ]),
    );
  }
}

class _DropdownField extends StatelessWidget {
  final String label;
  final String value;
  final List<String> items;
  final ValueChanged<String?> onChanged;
  const _DropdownField({required this.label, required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText, letterSpacing: 0.3)),
      const SizedBox(height: 6),
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          filled: true, fillColor: kCream,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kNavy, width: 1.5)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        ),
        items: items.map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(fontSize: 13)))).toList(),
        onChanged: onChanged,
      ),
    ]);
  }
}