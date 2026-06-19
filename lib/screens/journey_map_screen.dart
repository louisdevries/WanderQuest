import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/journey.dart';
import '../models/journey_progress.dart';
import '../models/milestone.dart';
import '../providers/providers.dart';
import '../widgets/milestone_unlock_dialog.dart';

// ──────────────────────────────────────────────────────────────────────────────
// Screen
// ──────────────────────────────────────────────────────────────────────────────

class JourneyMapScreen extends ConsumerStatefulWidget {
  const JourneyMapScreen({super.key});

  @override
  ConsumerState<JourneyMapScreen> createState() => _JourneyMapScreenState();
}

class _JourneyMapScreenState extends ConsumerState<JourneyMapScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 0.85, end: 1.15).animate(
      CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final journey = ref.watch(journeyProvider);
    final progress = ref.watch(progressProvider);

    // Show story dialog when milestone first unlocked
    ref.listen<JourneyProgress>(progressProvider, (previous, next) {
      if (previous == null) return;
      final newlyUnlocked = next.unlockedMilestoneIndices
          .where((i) => !previous.unlockedMilestoneIndices.contains(i))
          .toList();
      for (final i in newlyUnlocked) {
        if (i > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) _showStory(journey.milestones[i]);
          });
        }
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        title: Text(
          journey.name,
          style: const TextStyle(
            color: Color(0xFFC9A84C),
            fontSize: 16,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Color(0xFFC9A84C)),
            onPressed: () => _showJourneyInfo(context, journey),
          ),
        ],
      ),
      body: Column(
        children: [
          _ProgressHeader(progress: progress, journey: journey),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(constraints.maxWidth, constraints.maxHeight);
                final positions =
                    JourneyMapPainter.milestonePositions(size);

                return Stack(
                  children: [
                    // Painted map background
                    AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (_, _) => CustomPaint(
                        size: size,
                        painter: JourneyMapPainter(
                          milestones: journey.milestones,
                          progress: progress,
                          pulseValue: _pulseAnim.value,
                        ),
                      ),
                    ),
                    // Invisible tap targets over milestone nodes
                    for (var i = 0; i < journey.milestones.length; i++)
                      Positioned(
                        left: positions[i].dx - 22,
                        top: positions[i].dy - 22,
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _onMilestoneTap(i, journey, progress),
                          child: Container(color: Colors.transparent),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          _BottomPanel(progress: progress, journey: journey),
        ],
      ),
    );
  }

  void _onMilestoneTap(int i, Journey journey, JourneyProgress progress) {
    if (progress.unlockedMilestoneIndices.contains(i)) {
      _showStory(journey.milestones[i]);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF16213E),
          content: Text(
            'Keep walking to reach ${journey.milestones[i].name}',
            style: const TextStyle(color: Color(0xFFE8DCC8)),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showStory(Milestone milestone) {
    showDialog(
      context: context,
      barrierColor: Colors.black54,
      builder: (_) => MilestoneUnlockDialog(milestone: milestone),
    );
  }

  void _showJourneyInfo(BuildContext context, Journey journey) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(journey.name,
            style: const TextStyle(color: Color(0xFFC9A84C))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(journey.description,
                style: const TextStyle(
                    color: Color(0xFFE8DCC8), height: 1.5)),
            const SizedBox(height: 12),
            Text(
              '${journey.milestones.length} milestones • ${journey.totalDistanceKm} km total',
              style: const TextStyle(
                  color: Color(0xFFC9A84C), fontSize: 13),
            ),
            const SizedBox(height: 4),
            const Text(
              'Tap any unlocked milestone to read its story.',
              style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close',
                style: TextStyle(color: Color(0xFFC9A84C))),
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Sub-widgets
// ──────────────────────────────────────────────────────────────────────────────

class _ProgressHeader extends StatelessWidget {
  final JourneyProgress progress;
  final Journey journey;

  const _ProgressHeader({required this.progress, required this.journey});

  @override
  Widget build(BuildContext context) {
    final pct = journey.totalDistanceKm > 0
        ? (progress.totalDistanceKm / journey.totalDistanceKm).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      color: const Color(0xFF0D0D1A),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_fmt(progress.totalDistanceKm)} km walked',
                style: const TextStyle(
                  color: Color(0xFFC9A84C),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                '${(pct * 100).round()}% complete',
                style: const TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 7,
              backgroundColor: const Color(0xFF1C2A4A),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFC9A84C)),
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(double km) => (km * 10).round() / 10 == km.roundToDouble()
      ? km.toStringAsFixed(1)
      : km.toStringAsFixed(2);
}

class _BottomPanel extends StatelessWidget {
  final JourneyProgress progress;
  final Journey journey;

  const _BottomPanel({required this.progress, required this.journey});

  @override
  Widget build(BuildContext context) {
    final milestones = journey.milestones;
    final current = milestones[progress.currentMilestoneIndex];
    final hasNext = progress.currentMilestoneIndex < milestones.length - 1;
    final next = hasNext ? milestones[progress.currentMilestoneIndex + 1] : null;
    final kmToNext = next != null
        ? (next.distanceKm - progress.totalDistanceKm)
            .clamp(0.0, double.infinity)
        : 0.0;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: const BoxDecoration(
        color: Color(0xFF0D0D1A),
        border: Border(top: BorderSide(color: Color(0xFF1C2A4A))),
      ),
      child: Row(
        children: [
          Text(current.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  current.name,
                  style: const TextStyle(
                    color: Color(0xFFC9A84C),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                if (next != null)
                  Text(
                    'Next: ${next.name}  •  ${_fmtKm(kmToNext)} away',
                    style: const TextStyle(
                        color: Color(0xFF9E9E9E), fontSize: 12),
                  )
                else
                  const Text(
                    'Quest complete! 🎉',
                    style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmtKm(double km) {
    if (km >= 10) return '${km.round()} km';
    if (km >= 1) return '${(km * 10).round() / 10} km';
    return '${(km * 1000).round()} m';
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Custom Painter
// ──────────────────────────────────────────────────────────────────────────────

class JourneyMapPainter extends CustomPainter {
  final List<Milestone> milestones;
  final JourneyProgress progress;
  final double pulseValue;

  JourneyMapPainter({
    required this.milestones,
    required this.progress,
    required this.pulseValue,
  });

  // Milestone positions as fractions of canvas size.
  // Winding path from bottom-left (start) to top-right (Elyndor).
  static const List<Offset> _relPositions = [
    Offset(0.13, 0.88), // 0 Ashvale
    Offset(0.28, 0.73), // 1 Whispering Woods
    Offset(0.47, 0.68), // 2 Ridgeback Pass
    Offset(0.38, 0.52), // 3 Ancient Mill
    Offset(0.56, 0.40), // 4 Shadowmere Lake
    Offset(0.72, 0.46), // 5 Stone Bridge
    Offset(0.80, 0.28), // 6 Guardian's Tower
    Offset(0.88, 0.12), // 7 Elyndor
  ];

  static List<Offset> milestonePositions(Size size) => _relPositions
      .map((p) => Offset(p.dx * size.width, p.dy * size.height))
      .toList();

  // Alternating perpendicular offsets create a winding path.
  static const List<double> _curveSigns = [1, -1, 1, -1, 1, -1, 1];

  @override
  void paint(Canvas canvas, Size size) {
    final positions = milestonePositions(size);
    _drawBackground(canvas, size);
    _drawStars(canvas, size);
    _drawTerrainDecorations(canvas, size, positions);
    _drawPath(canvas, size, positions);
    _drawProgressMarker(canvas, size, positions);
    _drawMilestoneNodes(canvas, positions);
    _drawBorder(canvas, size);
  }

  // ── Background ──────────────────────────────────────────────────────────────

  void _drawBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0D0820), Color(0xFF0A1228), Color(0xFF080F1E)],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  void _drawStars(Canvas canvas, Size size) {
    final rng = math.Random(42);
    final paint = Paint()..color = Colors.white.withOpacity(0.4);
    for (var i = 0; i < 60; i++) {
      final x = rng.nextDouble() * size.width;
      final y = rng.nextDouble() * size.height;
      final r = rng.nextDouble() * 1.2 + 0.3;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  // ── Terrain decorations ─────────────────────────────────────────────────────

  void _drawTerrainDecorations(
      Canvas canvas, Size size, List<Offset> positions) {
    // Trees near Whispering Woods (milestone 1)
    _drawTreeCluster(canvas, positions[1] + Offset(size.width * 0.09, size.height * 0.04));
    _drawTreeCluster(canvas, positions[1] + Offset(-size.width * 0.07, -size.height * 0.02));

    // Mountains near Ridgeback Pass (milestone 2)
    _drawMountain(canvas, positions[2] + Offset(0, size.height * 0.06), 26);
    _drawMountain(canvas, positions[2] + Offset(size.width * 0.04, size.height * 0.07), 18);

    // Lake near Shadowmere (milestone 4)
    _drawLake(canvas, positions[4] + Offset(size.width * 0.05, size.height * 0.04));

    // Bridge near Stone Bridge (milestone 5)
    _drawBridge(canvas, positions[5] + Offset(0, size.height * 0.05));

    // Tower near Guardian's Tower (milestone 6)
    _drawTower(canvas, positions[6] + Offset(-size.width * 0.04, size.height * 0.05));
  }

  void _drawTreeCluster(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = const Color(0xFF1B5E20).withOpacity(0.55);
    for (var i = -1; i <= 1; i++) {
      final x = center.dx + i * 10.0;
      final path = Path()
        ..moveTo(x, center.dy - 14)
        ..lineTo(x - 8, center.dy + 2)
        ..lineTo(x + 8, center.dy + 2)
        ..close();
      canvas.drawPath(path, paint);
      // Trunk
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, center.dy + 6), width: 3, height: 6),
        Paint()..color = const Color(0xFF4E342E).withOpacity(0.5),
      );
    }
  }

  void _drawMountain(Canvas canvas, Offset center, double height) {
    final body = Paint()..color = const Color(0xFF4A3728).withOpacity(0.55);
    final snow = Paint()..color = Colors.white.withOpacity(0.35);
    final halfW = height * 1.1;

    final bodyPath = Path()
      ..moveTo(center.dx, center.dy - height)
      ..lineTo(center.dx - halfW, center.dy + 8)
      ..lineTo(center.dx + halfW, center.dy + 8)
      ..close();
    canvas.drawPath(bodyPath, body);

    final snowH = height * 0.4;
    final snowPath = Path()
      ..moveTo(center.dx, center.dy - height)
      ..lineTo(center.dx - halfW * 0.4, center.dy - height + snowH)
      ..lineTo(center.dx + halfW * 0.4, center.dy - height + snowH)
      ..close();
    canvas.drawPath(snowPath, snow);
  }

  void _drawLake(Canvas canvas, Offset center) {
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 44, height: 22),
      Paint()..color = const Color(0xFF0D47A1).withOpacity(0.45),
    );
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 54, height: 28),
      Paint()
        ..color = const Color(0xFF1565C0).withOpacity(0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  void _drawBridge(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = const Color(0xFF795548).withOpacity(0.5)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Arch
    canvas.drawArc(
      Rect.fromCenter(center: center, width: 30, height: 16),
      math.pi,
      math.pi,
      false,
      paint,
    );
    // Rails
    canvas.drawLine(
        Offset(center.dx - 15, center.dy), Offset(center.dx + 15, center.dy), paint);
  }

  void _drawTower(Canvas canvas, Offset center) {
    final paint = Paint()..color = const Color(0xFF546E7A).withOpacity(0.5);
    canvas.drawRect(
      Rect.fromCenter(center: center + const Offset(0, 4), width: 12, height: 24),
      paint,
    );
    // Battlements
    for (var i = -1; i <= 1; i++) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(center.dx + i * 5.0, center.dy - 9),
          width: 4,
          height: 5,
        ),
        paint,
      );
    }
  }

  // ── Path ────────────────────────────────────────────────────────────────────

  void _drawPath(Canvas canvas, Size size, List<Offset> positions) {
    final completedPaint = Paint()
      ..color = const Color(0xFFC9A84C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final incompletePaint = Paint()
      ..color = const Color(0xFF5D4037).withOpacity(0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dashPaint = Paint()
      ..color = const Color(0xFF3E2723).withOpacity(0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < positions.length - 1; i++) {
      final start = positions[i];
      final end = positions[i + 1];
      final sign = _curveSigns[i];
      final magnitude = size.shortestSide * 0.06;

      final cp1 = _controlPoint(start, end, sign, magnitude, 0.33);
      final cp2 = _controlPoint(start, end, -sign, magnitude, 0.67);

      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, end.dx, end.dy);

      final isCompleted = i < progress.currentMilestoneIndex;
      canvas.drawPath(path, isCompleted ? completedPaint : incompletePaint);
      if (!isCompleted) canvas.drawPath(path, dashPaint);
    }
  }

  Offset _controlPoint(
      Offset start, Offset end, double sign, double magnitude, double t) {
    final dx = end.dx - start.dx;
    final dy = end.dy - start.dy;
    final len = math.sqrt(dx * dx + dy * dy);
    if (len == 0) return (start + end) / 2;
    // Perpendicular unit vector
    final perpX = -dy / len * magnitude * sign;
    final perpY = dx / len * magnitude * sign;
    return Offset(
      start.dx + dx * t + perpX,
      start.dy + dy * t + perpY,
    );
  }

  // ── Progress marker ─────────────────────────────────────────────────────────

  void _drawProgressMarker(Canvas canvas, Size size, List<Offset> positions) {
    final pos = _markerPosition(positions);

    // Outer glow
    final glowPaint = Paint()
      ..color = const Color(0xFFC9A84C).withOpacity(0.25 * pulseValue)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawCircle(pos, 18 * pulseValue, glowPaint);

    // Bright dot
    canvas.drawCircle(pos, 7,
        Paint()..color = const Color(0xFFFFD700));
    // White inner
    canvas.drawCircle(pos, 3, Paint()..color = Colors.white);
    // Ring
    canvas.drawCircle(
      pos,
      9,
      Paint()
        ..color = const Color(0xFFC9A84C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  Offset _markerPosition(List<Offset> positions) {
    final idx = progress.currentMilestoneIndex;
    if (idx >= positions.length - 1) return positions.last;

    final current = milestones[idx];
    final next = milestones[idx + 1];
    final span = next.distanceKm - current.distanceKm;
    if (span <= 0) return positions[idx];

    final t = ((progress.totalDistanceKm - current.distanceKm) / span)
        .clamp(0.0, 1.0);

    final start = positions[idx];
    final end = positions[idx + 1];
    final sign = _curveSigns[idx];
    final magnitude = 30.0; // approximation for marker position

    final cp1 = _controlPoint(start, end, sign, magnitude, 0.33);
    final cp2 = _controlPoint(start, end, -sign, magnitude, 0.67);

    return _cubicBezier(start, cp1, cp2, end, t);
  }

  Offset _cubicBezier(Offset p0, Offset p1, Offset p2, Offset p3, double t) {
    final mt = 1.0 - t;
    return Offset(
      mt * mt * mt * p0.dx +
          3 * mt * mt * t * p1.dx +
          3 * mt * t * t * p2.dx +
          t * t * t * p3.dx,
      mt * mt * mt * p0.dy +
          3 * mt * mt * t * p1.dy +
          3 * mt * t * t * p2.dy +
          t * t * t * p3.dy,
    );
  }

  // ── Milestone nodes ─────────────────────────────────────────────────────────

  void _drawMilestoneNodes(Canvas canvas, List<Offset> positions) {
    for (var i = 0; i < positions.length; i++) {
      final pos = positions[i];
      final isUnlocked = progress.unlockedMilestoneIndices.contains(i);
      final isCurrent = i == progress.currentMilestoneIndex;

      // Glow ring for current milestone
      if (isCurrent) {
        canvas.drawCircle(
          pos,
          20 * pulseValue,
          Paint()
            ..color = const Color(0xFFC9A84C).withOpacity(0.2 * pulseValue)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
        );
      }

      // Background circle
      canvas.drawCircle(
        pos,
        15,
        Paint()
          ..color = isUnlocked
              ? const Color(0xFF1A1035)
              : const Color(0xFF121020).withOpacity(0.8),
      );

      // Border ring
      canvas.drawCircle(
        pos,
        15,
        Paint()
          ..color = isUnlocked
              ? (isCurrent
                  ? const Color(0xFFFFD700)
                  : const Color(0xFFC9A84C))
              : const Color(0xFF3E2D1E).withOpacity(0.7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = isUnlocked ? 2 : 1.5,
      );

      // Node label (number)
      _drawCenteredText(
        canvas,
        '${i + 1}',
        pos,
        TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isUnlocked
              ? (isCurrent ? const Color(0xFFFFD700) : const Color(0xFFC9A84C))
              : const Color(0xFF5D4037).withOpacity(0.6),
        ),
      );

      // Name label below node
      final name = milestones[i].name;
      final shortName = name.length > 12 ? '${name.substring(0, 11)}…' : name;
      _drawCenteredText(
        canvas,
        shortName,
        pos + const Offset(0, 22),
        TextStyle(
          fontSize: 7.5,
          color: isUnlocked
              ? const Color(0xFFD4C5A9)
              : const Color(0xFF4A3728).withOpacity(0.6),
        ),
      );
    }
  }

  void _drawCenteredText(Canvas canvas, String text, Offset center,
      TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  // ── Decorative border ───────────────────────────────────────────────────────

  void _drawBorder(Canvas canvas, Size size) {
    const inset = 6.0;
    final rect = Rect.fromLTWH(inset, inset, size.width - inset * 2,
        size.height - inset * 2);
    canvas.drawRect(
      rect,
      Paint()
        ..color = const Color(0xFFC9A84C).withOpacity(0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Corner ornaments
    const ornSize = 10.0;
    final corners = [
      rect.topLeft,
      rect.topRight,
      rect.bottomLeft,
      rect.bottomRight,
    ];
    final ornPaint = Paint()
      ..color = const Color(0xFFC9A84C).withOpacity(0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (final c in corners) {
      canvas.drawLine(c, c + Offset(ornSize, 0), ornPaint);
      canvas.drawLine(c, c + Offset(0, ornSize), ornPaint);
    }
  }

  @override
  bool shouldRepaint(JourneyMapPainter old) =>
      old.progress != progress || old.pulseValue != pulseValue;
}
