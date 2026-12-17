import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/user_model.dart';
import '../controllers/admin_controller.dart';

class EmployeeFormDialog extends StatefulWidget {
  final UserModel? existing;

  const EmployeeFormDialog({super.key, this.existing});

  @override
  State<EmployeeFormDialog> createState() => _EmployeeFormDialogState();
}

class _EmployeeFormDialogState extends State<EmployeeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _codeCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _deptCtrl;
  late final TextEditingController _desigCtrl;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _codeCtrl = TextEditingController(text: e?.employeeCode ?? 'EMP-');
    _emailCtrl = TextEditingController(text: e?.email ?? '');
    _deptCtrl = TextEditingController(text: e?.department ?? 'Engineering');
    _desigCtrl = TextEditingController(text: e?.designation ?? 'Associate');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _emailCtrl.dispose();
    _deptCtrl.dispose();
    _desigCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = Get.find<AdminController>();
    final user = UserModel(
      id: widget.existing?.id ??
          'u_emp_${DateTime.now().millisecondsSinceEpoch}',
      employeeCode: _codeCtrl.text.trim(),
      name: _nameCtrl.text.trim(),
      email: _emailCtrl.text.trim(),
      department: _deptCtrl.text.trim(),
      designation: _desigCtrl.text.trim(),
      role: UserRole.employee,
      isActive: widget.existing?.isActive ?? true,
      dietaryPreference:
          widget.existing?.dietaryPreference ?? 'No Restrictions',
      phone: widget.existing?.phone ?? '',
    );
    await controller.saveEmployee(user);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Employee' : 'Edit Employee'),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _codeCtrl,
                  decoration: const InputDecoration(labelText: 'Employee Code'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Corporate Email'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _deptCtrl,
                  decoration: const InputDecoration(labelText: 'Department'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _desigCtrl,
                  decoration: const InputDecoration(labelText: 'Designation'),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}
