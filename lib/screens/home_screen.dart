import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/milestone.dart';
import '../providers/providers.dart';
import '../widgets/milestone_unlock_dialog.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final journey = ref.watch(journeyProvider);
    final progress = ref.watch(progressProvider);
    final pct = journey.totalDistanceKm > 0
        ? (progress.totalDistanceKm / journey.totalDistanceKm).clamp(0.0, 1.0)
        : 0.0;
    final unlockedCount = progress.unlockedMilestoneIndices.length;

    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D1A),
        title: const Text(
          'Stats',
          style: TextStyle(
              color: Color(0xFFC9A84C),
              fontWeight: FontWeight.bold,
              fontSize: 16),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Journey card
          _JourneyCard(
            name: journey.name,
            pct: pct,
            totalDistanceKm: progress.totalDistanceKm,
            journeyTotalKm: journey.totalDistanceKm,
          ),
          const SizedBox(height: 16),

          // Stats grid
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.directions_walk,
                  label: 'Distance',
                  value:
                      '${(progress.totalDistanceKm * 10).round() / 10} km',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.flag,
                  label: 'Milestones',
                  value: '$unlockedCount / ${journey.milestones.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.percent,
                  label: 'Complete',
                  value: '${(pct * 100).round()}%',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.route,
                  label: 'Remaining',
                  value: progress.totalDistanceKm >= journey.totalDistanceKm
                      ? 'Done!'
                      : '${((journey.totalDistanceKm - progress.totalDistanceKm) * 10).round() / 10} km',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Milestones list
          const Text(
            'MILESTONES',
            style: TextStyle(
              color: Color(0xFFC9A84C),
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < journey.milestones.length; i++)
            _MilestoneListTile(
              milestone: journey.milestones[i],
              index: i,
              isUnlocked: progress.unlockedMilestoneIndices.contains(i),
              isCurrent: i == progress.currentMilestoneIndex,
              onTap: () {
                if (progress.unlockedMilestoneIndices.contains(i)) {
                  showDialog(
                    context: context,
                    builder: (_) => MilestoneUnlockDialog(
                        milestone: journey.milestones[i]),
                  );
                }
              },
            ),
          const SizedBox(height: 24),

          // Debug tools
          _DebugPanel(ref: ref),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────

class _JourneyCard extends StatelessWidget {
  final String name;
  final double pct;
  final double totalDistanceKm;
  final double journeyTotalKm;

  const _JourneyCard({
    required this.name,
    required this.pct,
    required this.totalDistanceKm,
    required this.journeyTotalKm,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1E1030), Color(0xFF16213E)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFC9A84C).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ACTIVE JOURNEY',
            style: TextStyle(
              color: Color(0xFFC9A84C),
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            name,
            style: const TextStyle(
              color: Color(0xFFE8DCC8),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${(totalDistanceKm * 10).round() / 10} km',
                style: const TextStyle(
                    color: Color(0xFFC9A84C), fontSize: 13),
              ),
              Text(
                '${journeyTotalKm.toStringAsFixed(0)} km total',
                style: const TextStyle(
                    color: Color(0xFF9E9E9E), fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              minHeight: 8,
              backgroundColor: const Color(0xFF0F3460),
              valueColor:
                  const AlwaysStoppedAnimation<Color>(Color(0xFFC9A84C)),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatCard(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16213E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1C2A4A)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: const Color(0xFFC9A84C), size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFFE8DCC8),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(
                  color: Color(0xFF9E9E9E), fontSize: 11)),
        ],
      ),
    );
  }
}

class _MilestoneListTile extends StatelessWidget {
  final Milestone milestone;
  final int index;
  final bool isUnlocked;
  final bool isCurrent;
  final VoidCallback onTap;

  const _MilestoneListTile({
    required this.milestone,
    required this.index,
    required this.isUnlocked,
    required this.isCurrent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: isUnlocked ? onTap : null,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isCurrent
                ? const Color(0xFF1A1035)
                : const Color(0xFF0F1A2E),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isCurrent
                  ? const Color(0xFFC9A84C).withOpacity(0.6)
                  : isUnlocked
                      ? const Color(0xFF1C2A4A)
                      : const Color(0xFF0F1A2E),
            ),
          ),
          child: Row(
            children: [
              // Number badge
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isUnlocked
                      ? const Color(0xFFC9A84C).withOpacity(0.15)
                      : const Color(0xFF1C2A4A),
                  border: Border.all(
                    color: isUnlocked
                        ? const Color(0xFFC9A84C)
                        : const Color(0xFF3A4A6A),
                  ),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isUnlocked
                          ? const Color(0xFFC9A84C)
                          : const Color(0xFF3A4A6A),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Emoji + name
              Text(milestone.emoji,
                  style: TextStyle(
                      fontSize: 18,
                      color: isUnlocked ? null : Colors.grey)),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      milestone.name,
                      style: TextStyle(
                        color: isUnlocked
                            ? const Color(0xFFE8DCC8)
                            : const Color(0xFF5A6A8A),
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${milestone.distanceKm} km',
                      style: const TextStyle(
                          color: Color(0xFF9E9E9E), fontSize: 11),
                    ),
                  ],
                ),
              ),

              // Status icon
              Icon(
                isUnlocked
                    ? (isCurrent
                        ? Icons.person_pin_circle
                        : Icons.check_circle)
                    : Icons.lock_outline,
                color: isUnlocked
                    ? (isCurrent
                        ? const Color(0xFFC9A84C)
                        : const Color(0xFF4CAF50))
                    : const Color(0xFF3A4A6A),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Debug panel
// ──────────────────────────────────────────────────────────────────────────────

class _DebugPanel extends StatelessWidget {
  final WidgetRef ref;
  const _DebugPanel({required this.ref});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: const Color(0xFF1C2A4A),
      ),
      child: ExpansionTile(
        collapsedIconColor: const Color(0xFF5A6A8A),
        iconColor: const Color(0xFFC9A84C),
        title: const Text(
          'Debug Tools',
          style: TextStyle(
            color: Color(0xFF9E9E9E),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Simulate walking distance to test progression:',
                  style: TextStyle(color: Color(0xFF9E9E9E), fontSize: 12),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _DebugButton(
                      label: '+100 m',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(0.1),
                    ),
                    _DebugButton(
                      label: '+500 m',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(0.5),
                    ),
                    _DebugButton(
                      label: '+1 km',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(1.0),
                    ),
                    _DebugButton(
                      label: '+2 km',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(2.0),
                    ),
                    _DebugButton(
                      label: '+10 km',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(10.0),
                    ),
                    _DebugButton(
                      label: '+50 km',
                      onPressed: () => ref
                          .read(progressProvider.notifier)
                          .addTestDistance(50.0),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _confirmReset(context, ref),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red.shade400,
                    side: BorderSide(color: Colors.red.shade900),
                  ),
                  icon: const Icon(Icons.restart_alt, size: 16),
                  label: const Text('Reset Journey Progress'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF16213E),
        title: const Text('Reset Progress?',
            style: TextStyle(color: Color(0xFFE8DCC8))),
        content: const Text(
          'This will clear all distance and milestone progress.',
          style: TextStyle(color: Color(0xFF9E9E9E)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: Color(0xFF9E9E9E))),
          ),
          TextButton(
            onPressed: () {
              ref.read(progressProvider.notifier).resetProgress();
              Navigator.pop(ctx);
            },
            child: Text('Reset',
                style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }
}

class _DebugButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _DebugButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF16213E),
        foregroundColor: const Color(0xFFC9A84C),
        side: const BorderSide(color: Color(0xFF1C2A4A)),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        textStyle: const TextStyle(fontSize: 12),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(label),
    );
  }
}
