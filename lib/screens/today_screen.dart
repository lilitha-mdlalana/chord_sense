import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_view.dart';
import 'package:chord_sense/widgets/hand_controls.dart';

/// The daily ritual: today's chord taped to the floor.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final ChordMeta _today = getDailyChord();
  late ChordMeta _chord = _today;
  int _position = 0;
  int _play = 0;
  int _swap = 0; // direction-aware key for the swap transition
  final int _streak = StorageService.getStreak();

  void _another() => setState(() {
        _chord = shuffleChord(excludeName: _chord.name);
        _position = 0;
        _swap++;
      });

  void _backToToday() => setState(() {
        _chord = _today;
        _position = 0;
        _swap++;
      });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final date = DateFormat('EEEE, d MMMM').format(DateTime.now());
    final shuffled = _chord.name != _today.name;
    final reduce = MediaQuery.of(context).disableAnimations;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: pagePadding(context, 12, 0),
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(shuffled ? 'Another chord' : "Today's chord",
                        style: hand(28, weight: 800, informal: 50, color: s.onFloor)),
                  ),
                ),
                _StreakMark(days: _streak),
              ],
            ),
            const SizedBox(height: 2),
            Text(date, style: hand(15, color: s.onFloorMuted)),
            const SizedBox(height: 18),
            GestureDetector(
              onHorizontalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0).abs() > 300) _another();
              },
              child: AnimatedSwitcher(
                duration: reduce ? Duration.zero : const Duration(milliseconds: 320),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(.08, 0), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: ChordStrip(
                  key: ValueKey('$_swap${_chord.name}'),
                  chord: _chord,
                  position: _position,
                  onPosition: (p) => setState(() => _position = p),
                  playToken: _play,
                ),
              ),
            ),
            const SizedBox(height: 18),
            ChordActions(
              chord: _chord,
              position: _position,
              onPlayed: () => setState(() => _play++),
              extra: InkButton(
                icon: Icons.shuffle_rounded,
                label: '',
                semanticLabel: 'Another chord',
                onPressed: _another,
              ),
            ),
            if (shuffled)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(foregroundColor: s.onFloor, minimumSize: const Size(48, 48)),
                    onPressed: _backToToday,
                    icon: const Icon(Icons.undo_rounded, size: 20),
                    label: Text("Back to today's ${displayChord(_today.name)}", style: hand(15, weight: 700)),
                  ),
                ),
              ),
            ChordContext(chord: _chord),
          ],
        ),
      ),
    );
  }
}

class _StreakMark extends StatelessWidget {
  final int days;
  const _StreakMark({required this.days});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    if (days <= 0) return const SizedBox.shrink();
    return Semantics(
      label: '$days day practice streak',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 5, 12, 5),
        decoration: BoxDecoration(
          border: Border.all(color: s.onFloor, width: 1.6),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(14),
            topRight: Radius.circular(10),
            bottomRight: Radius.circular(15),
            bottomLeft: Radius.circular(9),
          ),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.check_rounded, size: 18, color: s.onFloor),
          const SizedBox(width: 4),
          Text(days == 1 ? 'day 1' : 'day $days', style: hand(15, weight: 700, informal: 40, color: s.onFloor)),
        ]),
      ),
    );
  }
}
