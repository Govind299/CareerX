import 'package:cloud_firestore/cloud_firestore.dart';
import '../../shared/models/company_model.dart';
import '../../shared/models/registration_model.dart';
import 'package:uuid/uuid.dart';

Future<void> seedDummyData(String userId) async {
  final firestore = FirebaseFirestore.instance;
  final now = DateTime.now();
  final uuid = const Uuid();

  // Define 5 companies with varied requirements and details
  final companies = [
    CompanyModel(
      companyId: 'comp-${uuid.v4().substring(0, 8)}',
      name: 'Google India',
      role: 'Software Engineer',
      ctc: '25.0',
      minCgpa: 8.0,
      allowedBranches: ['CE', 'IT'],
      requiredSkills: ['C++', 'Java', 'Python', 'Algorithms'],
      rounds: [
        'Online Assessment',
        'Technical Interview 1',
        'Technical Interview 2',
        'Googlyness Round'
      ],
      driveDate: now.add(const Duration(days: 10)),
      registrationDeadline: now.add(const Duration(days: 5)),
      description: 'Join Google to build universal products that help people.',
      isActive: true,
      createdAt: now.subtract(const Duration(days: 10)),
    ),
    CompanyModel(
      companyId: 'comp-${uuid.v4().substring(0, 8)}',
      name: 'Microsoft',
      role: 'SDE 1',
      ctc: '18.0',
      minCgpa: 7.5,
      allowedBranches: ['CE', 'IT', 'EC'],
      requiredSkills: ['C#', '.NET', 'System Design'],
      rounds: ['Online Coding', 'System Design', 'HR Interview'],
      driveDate: now.add(const Duration(days: 3)),
      registrationDeadline:
          now.subtract(const Duration(days: 1)), // Passed deadline
      description:
          'Empower every person and every organization on the planet to achieve more.',
      isActive: true,
      createdAt: now.subtract(const Duration(days: 15)),
    ),
    CompanyModel(
      companyId: 'comp-${uuid.v4().substring(0, 8)}',
      name: 'Amazon',
      role: 'SDE 1',
      ctc: '15.0',
      minCgpa: 7.0,
      allowedBranches: ['CE', 'IT'],
      requiredSkills: ['Java', 'AWS', 'Data Structures'],
      rounds: ['Online Assessment', 'Technical Interview', 'Bar Raiser'],
      driveDate: now.subtract(const Duration(days: 5)),
      registrationDeadline:
          now.subtract(const Duration(days: 10)), // Past drive
      description: 'Work hard. Have fun. Make history.',
      isActive: false,
      createdAt: now.subtract(const Duration(days: 30)),
    ),
    CompanyModel(
      companyId: 'comp-${uuid.v4().substring(0, 8)}',
      name: 'TechCorp Startup',
      role: 'Frontend Developer',
      ctc: '12.0',
      minCgpa: 6.5,
      allowedBranches: ['CE', 'IT'],
      requiredSkills: ['Flutter', 'Dart', 'Firebase'],
      rounds: ['Machine Coding', 'Technical', 'HR'],
      driveDate: now.add(const Duration(days: 20)),
      registrationDeadline: now.add(const Duration(days: 15)),
      description:
          'Rapidly growing startup looking for enthusiastic frontend engineers.',
      isActive: true,
      createdAt: now.subtract(const Duration(days: 2)),
    ),
    CompanyModel(
      companyId: 'comp-${uuid.v4().substring(0, 8)}',
      name: 'FinTech Solutions',
      role: 'Backend Engineer',
      ctc: '16.0',
      minCgpa: 7.5,
      allowedBranches: ['CE', 'IT'],
      requiredSkills: ['Node.js', 'PostgreSQL', 'Microservices'],
      rounds: ['Aptitude', 'Technical Interview', 'Managerial Round'],
      driveDate: now.add(const Duration(days: 12)),
      registrationDeadline: now.add(const Duration(days: 4)),
      description: 'Building the next generation of financial infrastructure.',
      isActive: true,
      createdAt: now.subtract(const Duration(days: 5)),
    ),
  ];

  final batch = firestore.batch();

  for (final comp in companies) {
    batch.set(
        firestore.collection('companies').doc(comp.companyId), comp.toJson());
  }

  // Create mock registrations for the current user to these newly created companies

  // Registration 1: Microsoft - "In Progress" (Pending), passed one round, failed none yet
  final microsoft = companies[1];
  final reg1 = RegistrationModel(
    registrationId: 'reg-${uuid.v4().substring(0, 8)}',
    userId: userId,
    companyId: microsoft.companyId,
    registeredAt: now.subtract(const Duration(days: 14)),
    roundStatus: {
      'Online Coding': 'cleared',
      'System Design': 'pending',
    },
    finalStatus: RegistrationStatus.pending,
  );
  batch.set(firestore.collection('registrations').doc(reg1.registrationId),
      reg1.toJson());

  // Registration 2: Amazon - "Selected" (Success!), passed all rounds
  final amazon = companies[2];
  final reg2 = RegistrationModel(
    registrationId: 'reg-${uuid.v4().substring(0, 8)}',
    userId: userId,
    companyId: amazon.companyId,
    registeredAt: now.subtract(const Duration(days: 25)),
    roundStatus: {
      'Online Assessment': 'cleared',
      'Technical Interview': 'cleared',
      'Bar Raiser': 'cleared',
    },
    finalStatus: RegistrationStatus.selected,
  );
  batch.set(firestore.collection('registrations').doc(reg2.registrationId),
      reg2.toJson());

  // Registration 3: Google - "Not Selected" (Failed at round 2)
  final google = companies[0];
  final reg3 = RegistrationModel(
    registrationId: 'reg-${uuid.v4().substring(0, 8)}',
    userId: userId,
    companyId: google.companyId,
    registeredAt: now.subtract(const Duration(days: 8)),
    roundStatus: {
      'Online Assessment': 'cleared',
      'Technical Interview 1': 'failed',
    },
    finalStatus: RegistrationStatus.not_selected,
  );
  batch.set(firestore.collection('registrations').doc(reg3.registrationId),
      reg3.toJson());

  // Wait for all writes
  await batch.commit();
}
