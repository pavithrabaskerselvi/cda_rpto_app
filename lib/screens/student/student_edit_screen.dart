import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../config/constants.dart';
import '../../config/theme_colors.dart';
import '../../models/student_model.dart';

class StudentEditScreen extends StatefulWidget {
  final StudentModel student;
  const StudentEditScreen({super.key, required this.student});

  @override
  State<StudentEditScreen> createState() => _StudentEditScreenState();
}

class _StudentEditScreenState extends State<StudentEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _rollNoCtrl;
  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _aadhaarCtrl;
  late TextEditingController _egcaCtrl;
  late TextEditingController _rpcCtrl;
  late TextEditingController _modelCtrl;

  late String _status;
  String? _batchId;
  String? _batchName;
  String? _instructorName;
  String? _companyId;
  String? _companyName;
  DateTime? _enrollmentDate;
  DateTime? _dateOfBirth;
  bool _saving = false;

  final List<String> _statuses = ['Active', 'Completed', 'Dropped'];

  // When status is Dropped, only Roll No and Full Name are mandatory;
  // every other detail becomes optional.
  bool get _dropped => _status == 'Dropped';
  String _lbl(String base) => _dropped ? '$base (optional)' : '$base *';

  @override
  void initState() {
    super.initState();
    final s = widget.student;
    _rollNoCtrl = TextEditingController(text: s.rollNo);
    _nameCtrl = TextEditingController(text: s.name);
    _emailCtrl = TextEditingController(text: s.email);
    _phoneCtrl = TextEditingController(text: s.phone);
    _aadhaarCtrl = TextEditingController(text: s.aadhaar);
    _egcaCtrl = TextEditingController(text: s.egcaNumber);
    _rpcCtrl = TextEditingController(text: s.rpcNumber);
    _modelCtrl = TextEditingController(text: s.model);
    _status = s.status;
    _batchId = s.batchId;
    _batchName = s.batchName;
    _instructorName = s.instructorName.isNotEmpty ? s.instructorName : null;
    _companyId = s.companyId;
    _companyName = s.companyName;
    _enrollmentDate = s.enrollmentDate;
    _dateOfBirth = s.dateOfBirth;
  }

  @override
  void dispose() {
    _rollNoCtrl.dispose();
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _aadhaarCtrl.dispose();
    _egcaCtrl.dispose();
    _rpcCtrl.dispose();
    _modelCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final isDark = ThemeColors.isDark(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: _enrollmentDate ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: isDark
            ? ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: kTeal, surface: kSurface))
            : ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: kTeal)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _enrollmentDate = picked);
  }

  Future<void> _pickDob() async {
    final isDark = ThemeColors.isDark(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: isDark
            ? ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(primary: kTeal, surface: kSurface))
            : ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(primary: kTeal)),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dateOfBirth = picked);
  }

  Future<void> _updateStudent() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_dropped && _batchId == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select a batch')));
      return;
    }
    if (!_dropped && _dateOfBirth == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select date of birth')));
      return;
    }
    if (!_dropped && _instructorName == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Select an instructor')));
      return;
    }
    setState(() => _saving = true);

    try {
      final updated = widget.student.copyWith(
        rollNo: _rollNoCtrl.text.trim(),
        name: _nameCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        aadhaar: _aadhaarCtrl.text.trim(),
        egcaNumber: _egcaCtrl.text.trim(),
        rpcNumber: _rpcCtrl.text.trim(),
        model: _modelCtrl.text.trim(),
        dateOfBirth: _dateOfBirth,
        batchId: _batchId,
        batchName: _batchName,
        instructorName: _instructorName,
        companyId: _companyId,
        companyName: _companyName,
        status: _status,
        enrollmentDate: _enrollmentDate,
        updatedAt: DateTime.now(),
      );
      await FirebaseFirestore.instance
          .collection('students')
          .doc(widget.student.id)
          .update(updated.toMap());
      if (mounted) {
        Navigator.pop(context);
        Navigator.pop(context); // back to list past the detail screen
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error updating student: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(color: ThemeColors.textSecondary(context)),
      filled: true,
      fillColor: ThemeColors.surface(context),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeColors.bg(context),
      appBar: AppBar(
        backgroundColor: ThemeColors.bg(context),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: ThemeColors.textPrimary(context)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('Edit Student',
            style: TextStyle(
                color: ThemeColors.textPrimary(context),
                fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _rollNoCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'Roll No *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nameCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'Full Name *'),
                validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                keyboardType: TextInputType.emailAddress,
                decoration: _decoration(context, 'Email'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                keyboardType: TextInputType.phone,
                decoration: _decoration(context, _lbl('Phone')),
                validator: (v) =>
                !_dropped && (v == null || v.trim().isEmpty) ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _aadhaarCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                keyboardType: TextInputType.number,
                maxLength: 12,
                decoration: _decoration(context, _lbl('Aadhaar Number'))
                    .copyWith(counterText: ''),
                validator: (v) {
                  final val = v?.trim() ?? '';
                  if (val.isEmpty) return _dropped ? null : 'Required';
                  if (!RegExp(r'^\d{12}$').hasMatch(val)) {
                    return 'Enter a valid 12-digit Aadhaar number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _egcaCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'EGCA Number'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _rpcCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'RPC Number'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _modelCtrl,
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'Model'),
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDob,
                child: InputDecorator(
                  decoration: _decoration(context, _lbl('Date of Birth')),
                  child: Text(
                    _dateOfBirth != null
                        ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                        : 'Select date',
                    style: TextStyle(color: ThemeColors.textPrimary(context)),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _status,
                dropdownColor: ThemeColors.surface(context),
                style: TextStyle(color: ThemeColors.textPrimary(context)),
                decoration: _decoration(context, 'Status'),
                items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _status = v!),
              ),
              const SizedBox(height: 14),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('batches').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator(color: kTeal);
                  final batches = snapshot.data!.docs;
                  final validIds = batches.map((b) => b.id).toSet();
                  final currentValue = validIds.contains(_batchId) ? _batchId : null;
                  return DropdownButtonFormField<String>(
                    initialValue: currentValue,
                    dropdownColor: ThemeColors.surface(context),
                    style: TextStyle(color: ThemeColors.textPrimary(context)),
                    decoration: _decoration(context, _lbl('Batch')),
                    items: batches.map((b) {
                      final data = b.data() as Map<String, dynamic>;
                      final name = data['batchName'] ?? data['name'] ?? b.id;
                      return DropdownMenuItem(value: b.id, child: Text(name));
                    }).toList(),
                    onChanged: (v) {
                      final match = batches.firstWhere((b) => b.id == v);
                      final data = match.data() as Map<String, dynamic>;
                      setState(() {
                        _batchId = v;
                        _batchName = data['batchName'] ?? data['name'] ?? '';
                      });
                    },
                    validator: (v) => v == null && !_dropped ? 'Select a batch' : null,
                  );
                },
              ),
              const SizedBox(height: 14),
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('instructors')
                    .orderBy('name')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const LinearProgressIndicator(color: kTeal);
                  final names = snapshot.data!.docs
                      .map((d) => (d.data() as Map<String, dynamic>)['name'])
                      .where((n) => n != null)
                      .map((n) => n.toString())
                      .toList();
                  if (_instructorName != null && !names.contains(_instructorName)) {
                    names.add(_instructorName!);
                  }
                  return DropdownButtonFormField<String>(
                    initialValue: names.contains(_instructorName) ? _instructorName : null,
                    dropdownColor: ThemeColors.surface(context),
                    style: TextStyle(color: ThemeColors.textPrimary(context)),
                    decoration: _decoration(context, _lbl('Instructor')),
                    items: names.map((n) => DropdownMenuItem(value: n, child: Text(n))).toList(),
                    onChanged: (v) => setState(() => _instructorName = v),
                    validator: (v) => v == null && !_dropped ? 'Select an instructor' : null,
                  );
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: _decoration(context, 'Enrollment Date'),
                  child: Text(
                    _enrollmentDate != null
                        ? '${_enrollmentDate!.day}/${_enrollmentDate!.month}/${_enrollmentDate!.year}'
                        : 'Select date',
                    style: TextStyle(color: ThemeColors.textPrimary(context)),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saving ? null : _updateStudent,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kTeal,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                )
                    : const Text('Update Student',
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}