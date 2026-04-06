import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:async';

import '../../../auth/presentation/notifiers/auth_notifier.dart';
import '../../data/resume_scoring_service.dart';

enum ResumeState { upload, analysing, results }

class ResumeCheckerScreen extends ConsumerStatefulWidget {
  const ResumeCheckerScreen({super.key});

  @override
  ConsumerState<ResumeCheckerScreen> createState() =>
      _ResumeCheckerScreenState();
}

class _ResumeCheckerScreenState extends ConsumerState<ResumeCheckerScreen>
    with SingleTickerProviderStateMixin {
  ResumeState _currentState = ResumeState.upload;
  ResumeScore? _scoreResult;
  double _fakeProgress = 0.0;
  Timer? _progressTimer;

  @override
  void dispose() {
    _progressTimer?.cancel();
    super.dispose();
  }

  void _pickAndAnalyzeResume() async {
    try {
      final user = ref.read(authNotifierProvider).value;
      if (user == null || user.uid.isEmpty) return;

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;
      if (file.bytes == null) return;
      if (file.size > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File must be smaller than 5MB.')),
          );
        }
        return;
      }

      setState(() {
        _currentState = ResumeState.analysing;
        _fakeProgress = 0.0;
      });

      // Start fake progress
      _progressTimer =
          Timer.periodic(const Duration(milliseconds: 300), (timer) {
        if (_fakeProgress < 0.9) {
          setState(() {
            _fakeProgress += 0.1;
          });
        }
      });

      final scoringService = ref.read(resumeScoringServiceProvider);

      // Upload and process simultaneously
      final uploadFuture =
          scoringService.uploadResume(file.bytes!, file.name, user.uid);
      final textFuture = scoringService.extractText(file.bytes!);
      final pageCountFuture = scoringService.getPageCount(file.bytes!);

      final results =
          await Future.wait([uploadFuture, textFuture, pageCountFuture]);
      final extractedText = results[1] as String;
      final pageCount = results[2] as int;

      final score = scoringService.scoreResume(extractedText, pageCount);

      // Ensure at least 3 seconds of animation
      await Future.delayed(const Duration(seconds: 2));

      _progressTimer?.cancel();
      setState(() {
        _fakeProgress = 1.0;
        _scoreResult = score;
        _currentState = ResumeState.results;
      });
    } catch (e) {
      _progressTimer?.cancel();
      setState(() {
        _currentState = ResumeState.upload;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error analyzing resume: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Checker'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    switch (_currentState) {
      case ResumeState.upload:
        return _buildUploadState();
      case ResumeState.analysing:
        return _buildAnalysingState();
      case ResumeState.results:
        return _buildResultsState();
    }
  }

  Widget _buildUploadState() {
    final user = ref.watch(authNotifierProvider).value;
    final hasResume = user?.resumeUrl != null && user!.resumeUrl!.isNotEmpty;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.document_scanner_outlined,
                size: 100, color: Colors.blueAccent),
            const SizedBox(height: 24),
            Text(
              'Check Your Resume Score',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Upload your PDF resume and get instant feedback on how recruiter-ready it is.',
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: Colors.grey[700]),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            if (hasResume)
              Text(
                'Previously uploaded resume is active.',
                style: TextStyle(
                    color: Colors.green[700], fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 32),
            InkWell(
              onTap: _pickAndAnalyzeResume,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  border: Border.all(
                      color: Colors.blueAccent,
                      style: BorderStyle.solid,
                      width: 2),
                  borderRadius: BorderRadius.circular(16),
                  color: Colors.blueAccent.withOpacity(0.05),
                ),
                child: Column(
                  children: [
                    const Icon(Icons.upload_file,
                        size: 48, color: Colors.blueAccent),
                    const SizedBox(height: 16),
                    Text(
                      hasResume
                          ? 'Re-upload PDF (Max 5MB)'
                          : 'Upload PDF (Max 5MB)',
                      style: const TextStyle(
                          color: Colors.blueAccent,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalysingState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.analytics_outlined,
                size: 100, color: Colors.blueGrey),
            const SizedBox(height: 32),
            const Text(
              'Analysing your resume...',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            LinearProgressIndicator(
              value: _fakeProgress,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 16),
            Text('${(_fakeProgress * 100).toInt()}%',
                style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsState() {
    if (_scoreResult == null) return const SizedBox.shrink();

    final score = _scoreResult!.totalScore;
    Color scoreColor = Colors.green;
    String grade = "Excellent";
    if (score < 50) {
      scoreColor = Colors.redAccent;
      grade = "Poor";
    } else if (score < 75) {
      scoreColor = Colors.amber;
      grade = "Needs Work";
    } else if (score < 90) {
      grade = "Good";
    }

    final failedSections =
        _scoreResult!.sections.where((s) => !s.isPassed).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Score Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: scoreColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 120,
                      height: 120,
                      child: CircularProgressIndicator(
                        value: score / 100,
                        strokeWidth: 12,
                        backgroundColor: Colors.white,
                        color: scoreColor,
                      ),
                    ),
                    Text(
                      '$score',
                      style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: scoreColor),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Recruiter Readiness Score',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 8),
                Chip(
                  label: Text(grade,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold)),
                  backgroundColor: scoreColor,
                )
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Breakdown
          const Text('Section Breakdown',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 8),
          ..._scoreResult!.sections.map((sec) {
            Color statusColor = sec.isPassed
                ? Colors.green
                : (sec.isPartial ? Colors.amber : Colors.redAccent);
            IconData icon = sec.isPassed
                ? Icons.check_circle
                : (sec.isPartial ? Icons.warning_amber_rounded : Icons.cancel);

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: statusColor.withOpacity(0.3)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16.0, vertical: 12.0),
                child: Row(
                  children: [
                    Icon(icon, color: statusColor),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(sec.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 8),
                    Text('${sec.earned} / ${sec.maxPoints}',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 16)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 24),

          // Tips
          if (failedSections.isNotEmpty) ...[
            const Text('Improvement Tips',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainer,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.amber.withOpacity(0.5)),
              ),
              child: Column(
                children: failedSections.map((sec) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.lightbulb_outline,
                            color: Colors.amber, size: 20),
                        const SizedBox(width: 8),
                        Expanded(child: Text(sec.tip)),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
          ],

          const SizedBox(height: 32),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _currentState = ResumeState.upload;
              });
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Upload New Resume'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
