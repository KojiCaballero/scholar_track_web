import 'package:flutter/material.dart';
import '../constants/colors.dart';
import '../constants/app_data.dart';
import '../widgets/app_shell.dart';

class ApplicationDetailScreen extends StatefulWidget {
  final String appId;
  final String userEmail;
  const ApplicationDetailScreen({super.key, required this.appId, required this.userEmail});

  @override
  State<ApplicationDetailScreen> createState() => _ApplicationDetailScreenState();
}

class _ApplicationDetailScreenState extends State<ApplicationDetailScreen> {
  ScholarshipApplication get _app => appData.firstWhere((a) => a.id == widget.appId);

  Color _statusColor(String s) {
    switch (s) {
      case 'Approved':     return const Color(0xFF16A34A);
      case 'Pending':      return const Color(0xFFC9972B);
      case 'Under Review': return const Color(0xFF2563EB);
      case 'Rejected':     return const Color(0xFFDC2626);
      default:             return kMuted;
    }
  }

  void _updateStatus(String newStatus) {
    final idx = appData.indexWhere((a) => a.id == widget.appId);
    if (idx != -1) {
      setState(() {
        appData[idx] = appData[idx].copyWith(status: newStatus);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to $newStatus'),
          backgroundColor: kNavy,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  void _showEditDialog() {
    final app = _app;
    final nameCtrl        = TextEditingController(text: app.studentName);
    final emailCtrl       = TextEditingController(text: app.studentEmail);
    final idCtrl          = TextEditingController(text: app.studentId);
    final courseCtrl      = TextEditingController(text: app.course);
    final yearCtrl        = TextEditingController(text: app.yearLevel);
    final scholarshipCtrl = TextEditingController(text: app.scholarshipName);
    final amountCtrl      = TextEditingController(text: app.amount);
    final notesCtrl       = TextEditingController(text: app.notes);
    String selectedType   = app.scholarshipType;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Edit Application',
              style: TextStyle(fontSize: 18, color: kNavy, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _DialogField('Student Name', nameCtrl),
                  _DialogField('Student Email', emailCtrl),
                  _DialogField('Student ID', idCtrl),
                  _DialogField('Course', courseCtrl),
                  _DialogField('Year Level', yearCtrl),
                  _DialogField('Scholarship Name', scholarshipCtrl),
                  _DialogField('Amount', amountCtrl),
                  const SizedBox(height: 8),
                  const Text('Scholarship Type',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText)),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: selectedType,
                    decoration: InputDecoration(
                      filled: true, fillColor: kCream,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: kBorder)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                    items: ['Merit-Based', 'Need-Based', 'Service-Based']
                        .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                        .toList(),
                    onChanged: (v) => setS(() => selectedType = v!),
                  ),
                  const SizedBox(height: 12),
                  _DialogField('Notes', notesCtrl, maxLines: 3),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel', style: TextStyle(color: kMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                final idx = appData.indexWhere((a) => a.id == widget.appId);
                if (idx != -1) {
                  setState(() {
                    appData[idx] = appData[idx].copyWith(
                      studentName:     nameCtrl.text.trim(),
                      studentEmail:    emailCtrl.text.trim(),
                      studentId:       idCtrl.text.trim(),
                      course:          courseCtrl.text.trim(),
                      yearLevel:       yearCtrl.text.trim(),
                      scholarshipName: scholarshipCtrl.text.trim(),
                      scholarshipType: selectedType,
                      amount:          amountCtrl.text.trim(),
                      notes:           notesCtrl.text.trim(),
                    );
                  });
                }
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text('Application updated successfully!'),
                    backgroundColor: const Color(0xFF16A34A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kNavy, foregroundColor: kWhite,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = _app;
    final sc  = _statusColor(app.status);

    return AppShell(
      userEmail: widget.userEmail,
      currentIndex: 0,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Back + title + edit button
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
              const Text('Application Details',
                  style: TextStyle(fontSize: 24, color: kNavy, fontWeight: FontWeight.w700)),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: _showEditDialog,
                style: OutlinedButton.styleFrom(
                  foregroundColor: kNavy,
                  side: const BorderSide(color: kBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text('Edit Application',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
              ),
            ]),
            const SizedBox(height: 24),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left column
                Expanded(
                  flex: 3,
                  child: Column(children: [
                    _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        CircleAvatar(
                          radius: 30, backgroundColor: kNavy,
                          child: Text(app.studentName[0],
                              style: const TextStyle(fontSize: 22, color: kWhite, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 16),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(app.studentName,
                              style: const TextStyle(fontSize: 18, color: kNavy, fontWeight: FontWeight.w600)),
                          Text(app.studentEmail,
                              style: const TextStyle(fontSize: 13, color: kMuted)),
                        ]),
                      ]),
                      const Divider(height: 28, color: kBorder),
                      _InfoRow('Student ID', app.studentId),
                      _InfoRow('Course', app.course),
                      _InfoRow('Year Level', app.yearLevel),
                    ])),
                    const SizedBox(height: 16),
                    _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Scholarship Details',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                      const SizedBox(height: 16),
                      _InfoRow('Scholarship', app.scholarshipName),
                      _InfoRow('Type', app.scholarshipType),
                      _InfoRow('Amount', app.amount),
                      _InfoRow('Date Submitted', app.submittedDate),
                      _InfoRow('Application ID', app.id),
                    ])),
                    const SizedBox(height: 16),
                    _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Admin Notes',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                      const SizedBox(height: 12),
                      Text(app.notes,
                          style: const TextStyle(fontSize: 14, color: kText, height: 1.6)),
                    ])),
                  ]),
                ),
                const SizedBox(width: 20),

                // Right column
                Expanded(
                  flex: 2,
                  child: Column(children: [
                    _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Application Status',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sc.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(app.status,
                              style: TextStyle(fontSize: 15, color: sc, fontWeight: FontWeight.w700)),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Update Status',
                          style: TextStyle(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 10),
                      ...['Pending', 'Under Review', 'Approved', 'Rejected'].map((s) =>
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => _updateStatus(s),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: app.status == s ? kNavy : kWhite,
                                foregroundColor: app.status == s ? kWhite : kNavy,
                                side: BorderSide(color: app.status == s ? kNavy : kBorder),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(vertical: 10),
                              ),
                              child: Text(s, style: const TextStyle(fontSize: 13)),
                            ),
                          ),
                        ),
                      ),
                    ])),
                    const SizedBox(height: 16),
                    _Card(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Requirements',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: kNavy)),
                      const SizedBox(height: 12),
                      ...app.requirements.map((r) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(children: [
                          const Icon(Icons.check_circle, color: Color(0xFF16A34A), size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text(r, style: const TextStyle(fontSize: 13, color: kText))),
                        ]),
                      )),
                    ])),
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

class _DialogField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLines;
  const _DialogField(this.label, this.controller, {this.maxLines = 1});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: kText)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13, color: kText),
          decoration: InputDecoration(
            filled: true, fillColor: kCream,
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

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: kWhite,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: kNavy.withOpacity(0.07), blurRadius: 16, offset: const Offset(0, 4))],
    ),
    child: child,
  );
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 120,
          child: Text(label, style: const TextStyle(fontSize: 13, color: kMuted, fontWeight: FontWeight.w500))),
      Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: kText, fontWeight: FontWeight.w500))),
    ]),
  );
}