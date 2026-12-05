import 'package:flutter/material.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/theme/stage.dart';

/// Slightly uneven corners, like a shape cut with scissors.
const _handRadius = BorderRadius.only(
  topLeft: Radius.circular(22),
  topRight: Radius.circular(18),
  bottomRight: Radius.circular(24),
  bottomLeft: Radius.circular(17),
);

/// The one primary action on a screen: a strip of spike tape you press.
class TapeButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  const TapeButton({super.key, required this.icon, required this.label, this.onPressed, this.expand = true});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: enabled ? s.tape : s.tape.withValues(alpha: .45),
        shape: const RoundedRectangleBorder(borderRadius: _handRadius),
        child: InkWell(
          onTap: onPressed,
          customBorder: const RoundedRectangleBorder(borderRadius: _handRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: s.onTape, size: 24),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(label,
                        overflow: TextOverflow.ellipsis,
                        style: hand(17, weight: 750, informal: 40, color: s.onTape)),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A secondary action drawn as a marker outline on the floor.
class InkButton extends StatelessWidget {
  final IconData? icon;
  final String label;
  final VoidCallback? onPressed;
  final bool active; // a state the button holds (e.g. saved)
  final String? semanticLabel; // for icon-only buttons

  const InkButton({super.key, this.icon, required this.label, this.onPressed, this.active = false, this.semanticLabel});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final fg = s.onFloor;
    final button = Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: _handRadius,
          // Held state: the outline turns to spike tape; the fill stays clear
          // so the one solid yellow on screen remains the primary action.
          side: BorderSide(color: active ? s.tape : s.onFloor, width: active ? 3 : 2),
        ),
        child: InkWell(
          onTap: onPressed,
          customBorder: const RoundedRectangleBorder(borderRadius: _handRadius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52, minWidth: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) Icon(icon, size: 22, color: fg),
                  if (icon != null && label.isNotEmpty) const SizedBox(width: 6),
                  if (label.isNotEmpty)
                    Flexible(
                      child: Text(label,
                          overflow: TextOverflow.ellipsis,
                          style: hand(16, weight: 700, informal: 30, color: fg)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return label.isEmpty && semanticLabel != null ? Tooltip(message: semanticLabel!, child: button) : button;
  }
}

/// A selectable chip: outlined at rest, spike tape when chosen.
/// [onPaper] switches the outline/ink to the paper palette.
class MarkChip extends StatelessWidget {
  final Widget child;
  final String semanticLabel;
  final bool selected;
  final bool enabled;
  final VoidCallback? onTap;
  final bool onPaper;

  const MarkChip({
    super.key,
    required this.child,
    required this.semanticLabel,
    required this.selected,
    this.enabled = true,
    this.onTap,
    this.onPaper = false,
  });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final rest = onPaper ? s.ink : s.onFloor;
    final fg = selected ? s.onTape : rest;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: selected ? s.tape : Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: selected ? s.tape : rest.withValues(alpha: enabled ? .85 : .35), width: 1.6),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          customBorder: const StadiumBorder(),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Center(
                widthFactor: 1,
                child: DefaultTextStyle.merge(
                  style: hand(16, weight: selected ? 750 : 600, informal: 30, color: fg),
                  child: IconTheme.merge(
                    data: IconThemeData(color: fg),
                    child: Opacity(opacity: enabled ? 1 : .4, child: child),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The one save control, used everywhere a chord can be saved.
/// Tapes the chord to Saved and confirms with an undo-able snackbar.
class SaveChordButton extends StatelessWidget {
  final String chordName; // library name
  final bool compact; // icon-only (app bars, sheets)

  const SaveChordButton({super.key, required this.chordName, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: StorageService.savedChords,
      builder: (context, saved, _) {
        final isSaved = saved.contains(chordName);
        final label = isSaved ? 'Saved' : 'Save';
        void toggle() => toggleChordWithFeedback(context, chordName);
        if (compact) {
          final s = Stage.of(context);
          return IconButton(
            onPressed: toggle,
            tooltip: isSaved ? 'Remove ${displayChord(chordName)} from Saved' : 'Save ${displayChord(chordName)}',
            isSelected: isSaved,
            style: IconButton.styleFrom(
              backgroundColor: isSaved ? s.tape : null,
              minimumSize: const Size(48, 48),
            ),
            icon: Icon(Icons.bookmark_add_outlined, color: s.onFloor),
            selectedIcon: Icon(Icons.bookmark_added_rounded, color: s.onTape),
          );
        }
        return InkButton(
          icon: isSaved ? Icons.bookmark_added_rounded : Icons.bookmark_add_outlined,
          label: label,
          active: isSaved,
          onPressed: toggle,
        );
      },
    );
  }
}

Future<void> toggleChordWithFeedback(BuildContext context, String chordName) async {
  final messenger = ScaffoldMessenger.of(context);
  final wasSaved = StorageService.isSaved(chordName);
  await StorageService.toggleSave(chordName);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(wasSaved
          ? '${displayChord(chordName)} taken off Saved'
          : '${displayChord(chordName)} taped to Saved'),
      action: SnackBarAction(label: 'Undo', onPressed: () => StorageService.toggleSave(chordName)),
      duration: const Duration(seconds: 3),
    ));
}

Future<void> toggleProgressionWithFeedback(
    BuildContext context, String id, String keyRoot, String title) async {
  final messenger = ScaffoldMessenger.of(context);
  final wasSaved = StorageService.isProgressionSaved(id, keyRoot);
  await StorageService.toggleSaveProgression(id, keyRoot);
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(wasSaved ? '$title taken off Saved' : '$title taped to Saved'),
      action: SnackBarAction(
          label: 'Undo', onPressed: () => StorageService.toggleSaveProgression(id, keyRoot)),
      duration: const Duration(seconds: 3),
    ));
}

/// A heading written on the floor. More room above than below.
class FloorHeading extends StatelessWidget {
  final String text;
  final Widget? trailing;
  const FloorHeading(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 10),
      child: Semantics(
        header: true,
        child: Row(
          children: [
            Expanded(child: Text(text, style: hand(20, weight: 750, informal: 45, color: s.onFloor))),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
