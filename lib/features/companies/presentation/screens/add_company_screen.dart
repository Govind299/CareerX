import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../shared/models/company_model.dart';
import '../../../../core/firebase/firestore_service.dart';

class AddCompanyScreen extends ConsumerStatefulWidget {
  const AddCompanyScreen({super.key});
  @override
  ConsumerState<AddCompanyScreen> createState() => _AddCompanyScreenState();
}

class _AddCompanyScreenState extends ConsumerState<AddCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  String name = '';
  String role = '';
  String package = '';
  String location = '';
  double requiredCgpa = 7.0;
  bool _isLoading = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    setState(() => _isLoading = true);

    final newCompany = CompanyModel(
      companyId: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      role: role,
      ctc: package,
      description: location,
      minCgpa: requiredCgpa,
      requiredSkills: const ['Communication', 'Development'],
      driveDate: DateTime.now().add(const Duration(days: 7)),
      registrationDeadline: DateTime.now().add(const Duration(days: 3)),
      rounds: const ['Aptitude', 'Technical Interview', 'HR'],
      isActive: true,
      createdAt: DateTime.now(),
    );

    try {
      await ref.read(firestoreServiceProvider).createCompany(newCompany);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Company Added!')));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Company')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
                decoration: const InputDecoration(labelText: 'Company Name'),
                onSaved: (v) => name = v!,
                validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(
                decoration: const InputDecoration(labelText: 'Role'),
                onSaved: (v) => role = v!,
                validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Package (e.g. 10 LPA)'),
                onSaved: (v) => package = v!,
                validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(
                decoration: const InputDecoration(labelText: 'Location'),
                onSaved: (v) => location = v!,
                validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 16),
            TextFormField(
                decoration: const InputDecoration(
                    labelText: 'Required CGPA (e.g. 7.5)'),
                keyboardType: TextInputType.number,
                onSaved: (v) => requiredCgpa = double.tryParse(v!) ?? 0.0,
                validator: (v) => v!.isEmpty ? 'Required' : null),
            const SizedBox(height: 32),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _submit, child: const Text('Publish Drive')),
          ],
        ),
      ),
    );
  }
}
