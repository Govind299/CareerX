import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:typed_data';

import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../../registrations/presentation/notifiers/registrations_notifier.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/models/registration_model.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isEditing = false;
  bool _notificationsEnabled = true;
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _cgpaController;
  String? _selectedBranch;
  List<String> _skills = [];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _cgpaController = TextEditingController();
    _checkNotifications();
  }

  void _checkNotifications() async {
    // optionally read from hive
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cgpaController.dispose();
    super.dispose();
  }

  void _enterEditMode(dynamic user) {
    if (user == null) return;
    _nameController.text = user.name;
    _cgpaController.text = user.cgpa.toString();
    _selectedBranch = user.branch;
    _skills = List<String>.from(user.skills ?? []);
    setState(() {
      _isEditing = true;
    });
  }

  void _cancelEdit() {
    setState(() {
      _isEditing = false;
    });
  }

  Future<void> _saveChanges(String uid) async {
    if (!_formKey.currentState!.validate()) return;

    try {
      final double cgpa = double.tryParse(_cgpaController.text) ?? 0.0;
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'name': _nameController.text.trim(),
        'cgpa': cgpa,
        'branch': _selectedBranch,
        'skills': _skills,
      });

      setState(() {
        _isEditing = false;
      });
      ref.invalidate(authNotifierProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update: \$e')),
        );
      }
    }
  }

  Future<void> _updatePhoto(String uid) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
          source: ImageSource.gallery, maxWidth: 800, maxHeight: 800);
      if (image == null) return;

      final Uint8List bytes = await image.readAsBytes();

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Uploading photo...')));
      }

      final storageRef =
          FirebaseStorage.instance.ref().child('profiles/$uid.jpg');
      final uploadTask = storageRef.putData(
          bytes, SettableMetadata(contentType: 'image/jpeg'));
      final snapshot = await uploadTask.timeout(const Duration(seconds: 15));
      final url = await snapshot.ref.getDownloadURL();

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'photoUrl': url,
      });
      ref.invalidate(authNotifierProvider);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Photo updated!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to update photo: \$e')));
      }
    }
  }

  // --- Build Methods ---

  @override
  Widget build(BuildContext context) {
    final userState = ref.watch(authNotifierProvider);
    final user = userState.value;
    final regsAsync = ref.watch(userRegistrationsStreamProvider);

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    int applied = 0;
    int offers = 0;

    regsAsync.whenData((combined) {
      applied = combined.length;
      offers = combined
          .where((item) =>
              item.registration.finalStatus == RegistrationStatus.selected)
          .length;
    });

    return Scaffold(
      body: Form(
        key: _formKey,
        child: CustomScrollView(
          slivers: [
            _buildAppBar(user),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatsRow(user, applied, offers),
                    const SizedBox(height: 24),
                    _buildAccountDetails(user),
                    const SizedBox(height: 24),
                    _buildSkillsSection(user),
                    const SizedBox(height: 24),
                    _buildResumeSection(user),
                    const SizedBox(height: 24),
                    if (!_isEditing) _buildSettingsSection(user),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(dynamic user) {
    return SliverAppBar(
      expandedHeight: 220,
      pinned: true,
      actions: [
        if (!_isEditing)
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _enterEditMode(user),
          )
        else ...[
          TextButton(
            onPressed: _cancelEdit,
            child: const Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: () => _saveChanges(user.uid),
          ),
        ]
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.primary, AppColors.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 40),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.white24,
                    backgroundImage: user.photoUrl != null
                        ? CachedNetworkImageProvider(user.photoUrl!)
                        : null,
                    child: user.photoUrl == null
                        ? Text(user.name[0].toUpperCase(),
                            style: const TextStyle(
                                fontSize: 40, color: Colors.white))
                        : null,
                  ),
                  if (_isEditing)
                    GestureDetector(
                      onTap: () => _updatePhoto(user.uid),
                      child: const CircleAvatar(
                        radius: 16,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.camera_alt,
                            size: 16, color: Colors.black87),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                user.name,
                style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              Text(
                user.email,
                style: const TextStyle(fontSize: 14, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(dynamic user, int applied, int offers) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _StatCard(
            icon: Icons.school,
            value: user.cgpa.toStringAsFixed(2),
            label: 'CGPA'),
        _StatCard(icon: Icons.code, value: user.branch, label: 'Branch'),
        _StatCard(
            icon: Icons.campaign, value: applied.toString(), label: 'Applied'),
        _StatCard(
            icon: Icons.workspace_premium,
            value: offers.toString(),
            label: 'Offers'),
      ],
    );
  }

  Widget _buildAccountDetails(dynamic user) {
    if (_isEditing) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Account Details',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                    labelText: 'Full Name', border: OutlineInputBorder()),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedBranch ?? user.branch,
                decoration: const InputDecoration(
                    labelText: 'Branch', border: OutlineInputBorder()),
                items: ['CE', 'IT', 'EC', 'ME', 'CL']
                    .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                    .toList(),
                onChanged: (val) => setState(() => _selectedBranch = val),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cgpaController,
                decoration: const InputDecoration(
                    labelText: 'CGPA', border: OutlineInputBorder()),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                validator: (val) {
                  if (val == null || val.isEmpty) return 'Required';
                  final num = double.tryParse(val);
                  if (num == null || num < 0 || num > 10) return 'Invalid CGPA';
                  return null;
                },
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          const ListTile(
              title: Text('Account Details',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Full Name'),
            subtitle: Text(user.name),
          ),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Email'),
            subtitle: Text(user.email),
          ),
          ListTile(
            leading: const Icon(Icons.account_tree_outlined),
            title: const Text('Branch'),
            subtitle: Text(user.branch),
          ),
          ListTile(
            leading: const Icon(Icons.score_outlined),
            title: const Text('CGPA'),
            subtitle: Text(user.cgpa.toStringAsFixed(2)),
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection(dynamic user) {
    List<String> displaySkills =
        _isEditing ? _skills : List<String>.from(user.skills ?? []);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Skills',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ...displaySkills.map((s) => Chip(
                      label: Text(s),
                      onDeleted: _isEditing
                          ? () => setState(() => _skills.remove(s))
                          : null,
                    )),
                if (_isEditing)
                  ActionChip(
                    label: const Text('Add +'),
                    onPressed: () async {
                      final newSkill = await _showAddSkillDialog();
                      if (newSkill != null &&
                          newSkill.isNotEmpty &&
                          !_skills.contains(newSkill)) {
                        setState(() => _skills.add(newSkill.trim()));
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _showAddSkillDialog() {
    final tc = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Skill'),
        content: TextField(
            controller: tc,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'e.g. Flutter')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, tc.text),
              child: const Text('Add')),
        ],
      ),
    );
  }

  Widget _buildResumeSection(dynamic user) {
    final hasResume =
        user.resumeUrl != null && user.resumeUrl.toString().isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('My Resume',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 16),
            if (hasResume)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.picture_as_pdf,
                    color: Colors.redAccent, size: 40),
                title: const Text('resume.pdf'),
                subtitle: const Text('Recruiter ready via Check-Score'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  context.push('/resume-checker');
                },
              )
            else
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.upload_file, size: 40),
                title: const Text('Upload Resume'),
                subtitle: const Text('Get instant feedback on your resume'),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  context.push('/resume-checker');
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsSection(dynamic user) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ListTile(
              title: Text('Settings',
                  style: TextStyle(fontWeight: FontWeight.bold))),
          SwitchListTile(
            title: const Text('New Drive Notifications'),
            subtitle: const Text('Get notified when a new company is added'),
            value: _notificationsEnabled,
            onChanged: (val) {
              setState(() {
                _notificationsEnabled = val;
              });
            },
            secondary: const Icon(Icons.notifications_active_outlined),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About CareerX'),
            onTap: () {},
          ),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Logout', style: TextStyle(color: Colors.red)),
            onTap: () => _showLogoutDialog(),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out of CareerX?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              ref.read(authNotifierProvider.notifier).signOut();
            },
            child: const Text('Logout', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;

  const _StatCard(
      {required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          backgroundColor:
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
          radius: 24,
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(height: 8),
        Text(value,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }
}
