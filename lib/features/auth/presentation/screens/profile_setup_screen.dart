import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/firebase/firestore_service.dart';
import '../notifiers/auth_notifier.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  int _currentStep = 0;
  final _formKey1 = GlobalKey<FormState>();
  final _formKey2 = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _cgpaController;

  String? _selectedBranch;
  int _selectedYear = DateTime.now().year;
  final List<String> _selectedSkills = [];

  final List<String> branches = ['IT', 'CE', 'EC', 'ME', 'Civil', 'Chemical'];
  final List<String> commonSkills = [
    'Flutter',
    'Python',
    'Java',
    'C++',
    'SQL',
    'React',
    'Node.js',
    'AWS',
    'Firebase'
  ];

  @override
  void initState() {
    super.initState();
    final user = ref.read(authNotifierProvider).value;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController();
    _cgpaController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      // Typically upload to storage and get URL -> update photoUrl. Placeholder.
    }
  }

  Future<void> _finishSetup() async {
    if (_selectedSkills.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select at least 3 skills')));
      return;
    }

    final currentUser = ref.read(authNotifierProvider).value;
    if (currentUser == null) return;

    final updatedUser = currentUser.copyWith(
      name: _nameController.text,
      branch: _selectedBranch ?? 'Unknown',
      cgpa: double.tryParse(_cgpaController.text) ?? 0.0,
      skills: _selectedSkills,
      isProfileComplete: true,
    );

    try {
      await ref.read(firestoreServiceProvider).upsertUser(updatedUser);
      // Invalidate to update Auth state, causing router to redirect properly
      ref.invalidate(authNotifierProvider);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to save profile: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete Your Profile')),
      body: Stepper(
        type: StepperType.horizontal,
        currentStep: _currentStep,
        onStepContinue: () {
          if (_currentStep == 0) {
            if (_formKey1.currentState!.validate()) {
              setState(() => _currentStep += 1);
            }
          } else if (_currentStep == 1) {
            if (_formKey2.currentState!.validate() && _selectedBranch != null) {
              setState(() => _currentStep += 1);
            } else if (_selectedBranch == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please select a branch')));
            }
          } else {
            _finishSetup();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 24.0),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: details.onStepContinue,
                    child: Text(_currentStep == 2 ? 'Finish' : 'Next'),
                  ),
                ),
                if (_currentStep > 0) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: details.onStepCancel,
                      child: const Text('Back'),
                    ),
                  ),
                ],
              ],
            ),
          );
        },
        steps: [
          Step(
            title: const Text('Personal'),
            isActive: _currentStep >= 0,
            content: Form(
              key: _formKey1,
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: const CircleAvatar(
                      radius: 50,
                      child: Icon(Icons.camera_alt, size: 30),
                    ),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full Name'),
                    validator: (v) => v!.isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _phoneController,
                    decoration: const InputDecoration(
                        labelText: 'Phone Number (Optional)'),
                    keyboardType: TextInputType.phone,
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Academic'),
            isActive: _currentStep >= 1,
            content: Form(
              key: _formKey2,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    value: _selectedBranch,
                    items: branches
                        .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedBranch = v),
                    decoration: const InputDecoration(labelText: 'Branch'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _cgpaController,
                    decoration:
                        const InputDecoration(labelText: 'Current CGPA'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Required';
                      final val = double.tryParse(v);
                      if (val == null || val < 0.0 || val > 10.0)
                        return 'Enter valid CGPA (0-10)';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<int>(
                    value: _selectedYear,
                    items: List.generate(5, (index) {
                      final year = DateTime.now().year - 2 + index;
                      return DropdownMenuItem(
                          value: year, child: Text(year.toString()));
                    }),
                    onChanged: (v) => setState(() => _selectedYear = v!),
                    decoration:
                        const InputDecoration(labelText: 'Graduation Year'),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text('Skills'),
            isActive: _currentStep >= 2,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Select at least 3 skills:',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: commonSkills.map((skill) {
                    final isSelected = _selectedSkills.contains(skill);
                    return FilterChip(
                      label: Text(skill),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected)
                            _selectedSkills.add(skill);
                          else
                            _selectedSkills.remove(skill);
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
