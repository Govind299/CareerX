import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SectionResult {
  final String title;
  final int earned;
  final int maxPoints;
  final bool isPassed;
  final bool isPartial;
  final String tip;

  SectionResult({
    required this.title,
    required this.earned,
    required this.maxPoints,
    required this.isPassed,
    this.isPartial = false,
    required this.tip,
  });
}

class ResumeScore {
  final int totalScore;
  final List<SectionResult> sections;

  ResumeScore(this.totalScore, this.sections);
}

class ResumeScoringService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<String> extractText(Uint8List bytes) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      final String text = PdfTextExtractor(document).extractText();
      document.dispose();
      return text;
    } catch (e) {
      throw Exception('Failed to parse PDF document.');
    }
  }

  Future<int> getPageCount(Uint8List bytes) async {
    try {
      final PdfDocument document = PdfDocument(inputBytes: bytes);
      int count = document.pages.count;
      document.dispose();
      return count;
    } catch (e) {
      return 1;
    }
  }

  ResumeScore scoreResume(String text, int pageCount) {
    int total = 0;
    List<SectionResult> sections = [];
    final lowerText = text.toLowerCase();

    // 1. Length
    int lengthScore = 0;
    bool lengthPassed = false;
    bool lengthPartial = false;
    if (pageCount >= 1 && pageCount <= 2) {
      lengthScore = 25;
      lengthPassed = true;
    } else if (pageCount == 3) {
      lengthScore = 12;
      lengthPartial = true;
    } else {
      lengthScore = 0;
    }
    total += lengthScore;
    sections.add(SectionResult(
      title: 'Length (1–2 pages)',
      earned: lengthScore,
      maxPoints: 25,
      isPassed: lengthPassed,
      isPartial: lengthPartial,
      tip: 'Trim to 2 pages. Recruiters spend 6 seconds per resume.',
    ));

    // 2. Contact Info
    bool hasEmail = lowerText.contains('@');
    bool hasPhone = RegExp(r'\d{6,}').hasMatch(lowerText);
    int contactScore = (hasEmail || hasPhone) ? 10 : 0;
    total += contactScore;
    sections.add(SectionResult(
      title: 'Contact Info',
      earned: contactScore,
      maxPoints: 10,
      isPassed: contactScore == 10,
      tip: 'Include a professional email address and phone number.',
    ));

    // 3. Education
    bool hasEdu = RegExp(r'(education|academic)').hasMatch(lowerText);
    int eduScore = hasEdu ? 15 : 0;
    total += eduScore;
    sections.add(SectionResult(
      title: 'Education Section',
      earned: eduScore,
      maxPoints: 15,
      isPassed: hasEdu,
      tip: 'Include your degree, university name, and graduation year.',
    ));

    // 4. Experience/Projects
    bool hasExp =
        RegExp(r'(experience|projects|internship)').hasMatch(lowerText);
    int expScore = hasExp ? 20 : 0;
    total += expScore;
    sections.add(SectionResult(
      title: 'Experience & Projects',
      earned: expScore,
      maxPoints: 20,
      isPassed: hasExp,
      tip: 'List internships or notable projects with achievements.',
    ));

    // 5. Skills
    bool hasSkills = RegExp(r'(skills|technologies|tools)').hasMatch(lowerText);
    int skillsScore = hasSkills ? 20 : 0;
    total += skillsScore;
    sections.add(SectionResult(
      title: 'Skills Section',
      earned: skillsScore,
      maxPoints: 20,
      isPassed: hasSkills,
      tip: 'Add a dedicated Skills section listing your technical stack.',
    ));

    // 6. Action Verbs
    final actionVerbs = [
      'developed',
      'designed',
      'implemented',
      'managed',
      'built',
      'created',
      'led',
      'optimized',
      'automated',
      'delivered'
    ];
    int verbCount = 0;
    for (String verb in actionVerbs) {
      if (lowerText.contains(verb)) verbCount++;
    }
    int verbScore = verbCount >= 5 ? 10 : (verbCount > 0 ? 5 : 0);
    total += verbScore;
    sections.add(SectionResult(
      title: 'Action Verbs',
      earned: verbScore,
      maxPoints: 10,
      isPassed: verbScore == 10,
      isPartial: verbScore == 5,
      tip:
          'Start each bullet with a strong verb: Built, Designed, Optimised...',
    ));

    return ResumeScore(total, sections);
  }

  Future<String> uploadResume(
      Uint8List bytes, String fileName, String uid) async {
    try {
      final ref = _storage.ref().child('resumes/$uid/$fileName');
      final uploadTask =
          ref.putData(bytes, SettableMetadata(contentType: 'application/pdf'));
      final snapshot = await uploadTask.timeout(const Duration(seconds: 15));
      final downloadUrl = await snapshot.ref.getDownloadURL();

      await _firestore.collection('users').doc(uid).update({
        'resumeUrl': downloadUrl,
      });

      return downloadUrl;
    } catch (e) {
      // On web this is likely a CORS issue if it fails or times out.
      return '';
    }
  }
}

final resumeScoringServiceProvider = Provider<ResumeScoringService>((ref) {
  return ResumeScoringService();
});
