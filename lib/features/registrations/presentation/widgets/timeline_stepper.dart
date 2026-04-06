import 'package:flutter/material.dart';
import 'dart:math' as math;

enum RoundStepStatus { pending, active, cleared, failed }

class RoundStep {
  final String name;
  final RoundStepStatus status;
  final DateTime? date;
  final IconData icon;

  RoundStep({
    required this.name,
    required this.status,
    this.date,
    required this.icon,
  });
}

class TimelineStepper extends StatefulWidget {
  final List<RoundStep> steps;

  const TimelineStepper({super.key, required this.steps});

  @override
  State<TimelineStepper> createState() => _TimelineStepperState();
}

class _TimelineStepperState extends State<TimelineStepper>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  final List<AnimationController> _entranceControllers = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))
      ..repeat(reverse: true);

    for (int i = 0; i < widget.steps.length; i++) {
      final ctrl = AnimationController(
          vsync: this, duration: const Duration(milliseconds: 400));
      _entranceControllers.add(ctrl);
      Future.delayed(Duration(milliseconds: 150 * i), () {
        if (mounted) ctrl.forward();
      });
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    for (var c in _entranceControllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: widget.steps.length,
      itemBuilder: (context, index) {
        final step = widget.steps[index];
        final isLast = index == widget.steps.length - 1;

        return AnimatedBuilder(
          animation: _entranceControllers[index],
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - _entranceControllers[index].value)),
              child: Opacity(
                opacity: _entranceControllers[index].value,
                child: child,
              ),
            );
          },
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 60,
                  child: Column(
                    children: [
                      _buildNode(step),
                      if (!isLast)
                        Expanded(
                          child: CustomPaint(
                            painter: _LinePainter(
                              isCleared: step.status == RoundStepStatus.cleared,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 32.0),
                    child: _buildContent(step),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNode(RoundStep step) {
    Widget inner;
    switch (step.status) {
      case RoundStepStatus.cleared:
        inner = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Colors.green,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check, color: Colors.white, size: 24),
        );
        break;
      case RoundStepStatus.failed:
        inner = Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            color: Colors.red,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.close, color: Colors.white, size: 24),
        );
        break;
      case RoundStepStatus.pending:
        inner = Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.grey[200],
            shape: BoxShape.circle,
            border: Border.all(color: Colors.grey, width: 2),
          ),
          child: Icon(step.icon, color: Colors.grey, size: 20),
        );
        break;
      case RoundStepStatus.active:
        inner = AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1.0 + (_pulseController.value * 0.15);
            return Transform.scale(
              scale: scale,
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 2),
                ),
                child: Icon(step.icon, color: Colors.blue, size: 20),
              ),
            );
          },
        );
        break;
    }
    return Padding(
      padding: const EdgeInsets.only(top: 4.0),
      child: inner,
    );
  }

  Widget _buildContent(RoundStep step) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          step.name,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _buildStatusChip(step.status),
            if (step.date != null) ...[
              const SizedBox(width: 8),
              Text(
                "${step.date!.day}/${step.date!.month}/${step.date!.year}",
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ]
          ],
        ),
      ],
    );
  }

  Widget _buildStatusChip(RoundStepStatus status) {
    Color color;
    String label;
    switch (status) {
      case RoundStepStatus.cleared:
        color = Colors.green;
        label = 'Cleared';
        break;
      case RoundStepStatus.failed:
        color = Colors.red;
        label = 'Failed';
        break;
      case RoundStepStatus.pending:
        color = Colors.grey;
        label = 'Pending';
        break;
      case RoundStepStatus.active:
        color = Colors.blue;
        label = 'In Progress';
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style:
            TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final bool isCleared;

  _LinePainter({required this.isCleared});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    if (isCleared) {
      paint.color = Colors.green;
      canvas.drawLine(const Offset(0, 0), Offset(0, size.height), paint);
    } else {
      paint.color = Colors.grey[400]!;
      const dashWidth = 5.0;
      const dashSpace = 5.0;
      double startY = 0;
      while (startY < size.height) {
        canvas.drawLine(
          Offset(0, startY),
          Offset(0, math.min(startY + dashWidth, size.height)),
          paint,
        );
        startY += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
