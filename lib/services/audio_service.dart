import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_midi_pro/flutter_midi_pro.dart';
import 'package:chord_sense/models/chord_data.dart';

/// Guitar playback, played the way hands play it.
///
/// A real strum is not six notes at once: the pick crosses the strings low
/// to high (down) or high to low (up) over a few tens of milliseconds, the
/// first string it hits is loudest, each string is a little uneven, and a
/// string that is struck again stops ringing its previous note. Doing that
/// here is what makes a General MIDI steel guitar read as acoustic.
class AudioService {
  static final _midi = MidiPro();
  static final _rand = Random();
  static int? _sfId;
  static bool _loadFailed = false;

  static const _openStrings = [40, 45, 50, 55, 59, 64]; // low E → high E
  static const _channel = 0;

  // The guitar. assets/soundfonts/guitar.sf2 is GeneralUser GS v2.0.3
  // (S. Christian Collins, licence beside it) cut down to its two guitars:
  // program 25 'Steel Guitar', 24 'Nylon Guitar'.
  // Alternative: 'Guitar Acoustic (963KB).sf2' (public domain), programs
  // 0 Acoustic, 4 Warm, 6 Soft, 8 12-string. Swap both lines to try it.
  static const _soundfont = 'assets/soundfonts/guitar.sf2';
  static const _steelGuitar = 25;

  /// What each string is ringing right now (string index → MIDI note).
  static final Map<int, int> _ringing = {};
  static int _ringToken = 0;

  static Future<void> _ensureLoaded() async {
    if (_sfId != null || _loadFailed) return;
    try {
      final id = await _midi.loadSoundfontAsset(
        assetPath: _soundfont,
        bank: 0,
        program: _steelGuitar,
      );
      await _midi.selectInstrument(sfId: id, channel: _channel, bank: 0, program: _steelGuitar);
      // A small room around the guitar, a touch of body, a bit softer than full.
      await _midi.controlChange(sfId: id, channel: _channel, controller: 91, value: 52); // reverb
      await _midi.controlChange(sfId: id, channel: _channel, controller: 93, value: 14); // chorus
      await _midi.controlChange(sfId: id, channel: _channel, controller: 7, value: 108); // volume
      _sfId = id;
    } catch (e) {
      _loadFailed = true;
      debugPrint('AudioService: soundfont load failed — $e');
    }
  }

  /// (string index, MIDI note) for every sounding string of a shape.
  static List<(int, int)> _voice(String frets, int baseFret) {
    final values = frets.trim().split(RegExp(r'\s+')).map(int.parse).toList();
    return [
      for (var i = 0; i < values.length && i < _openStrings.length; i++)
        if (values[i] != -1)
          (i, values[i] == 0 ? _openStrings[i] : _openStrings[i] + (baseFret - 1) + values[i]),
    ];
  }

  static int _clampVel(num v) => v.round().clamp(1, 127);

  /// One pass of the pick across the strings.
  ///
  /// [gapMs] is the time between strings, [force] 0–1 scales loudness.
  /// Upstrokes catch only the top strings, lighter, high to low.
  static Future<void> _strum(
    List<(int, int)> voice, {
    bool up = false,
    double force = 1,
    double gapMs = 14,
    bool accentBass = false,
  }) async {
    final sf = _sfId;
    if (sf == null || voice.isEmpty) return;
    final strings = up ? voice.reversed.take(min(4, voice.length)).toList() : voice;
    for (var k = 0; k < strings.length; k++) {
      final (string, note) = strings[k];
      if (k > 0) {
        final jitter = gapMs * (.75 + _rand.nextDouble() * .5);
        await Future.delayed(Duration(microseconds: (jitter * 1000).round()));
      }
      // A string struck again stops its old note first.
      final old = _ringing[string];
      if (old != null) _midi.stopNote(sfId: sf, channel: _channel, key: old);
      // Loudest where the pick lands, easing off across the strings.
      var vel = 96 * force - k * (up ? 5 : 3) + (_rand.nextDouble() * 10 - 5);
      if (accentBass && k == 0) vel += 12;
      _midi.playNote(sfId: sf, channel: _channel, key: note, velocity: _clampVel(vel));
      _ringing[string] = note;
    }
  }

  /// Let everything ring, then damp it after [ms] unless something newer played.
  static void _letRing(int ms) {
    final token = ++_ringToken;
    Future.delayed(Duration(milliseconds: ms), () {
      if (token == _ringToken) stopAll();
    });
  }

  /// Damp every string.
  static void stopAll() {
    final sf = _sfId;
    if (sf == null) return;
    for (final note in _ringing.values) {
      _midi.stopNote(sfId: sf, channel: _channel, key: note);
    }
    _ringing.clear();
  }

  static Future<bool> playChord(ChordMeta chord) => playFrets(chord.frets, chord.baseFret);

  /// One unhurried downstroke, left to ring: how you check a shape.
  /// Returns false when the guitar sound could not load.
  static Future<bool> playFrets(String frets, int baseFret) async {
    await _ensureLoaded();
    if (_sfId == null) return false;
    final voice = _voice(frets, baseFret);
    _ringToken++; // a fresh strum keeps ringing past an older one's damp
    await _strum(voice, gapMs: 30, force: .95, accentBass: true);
    _letRing(3800);
    return true;
  }

  /// Strumming pattern for one 4/4 bar, in eighth notes: D · D U · U D U.
  /// (true = downstroke, false = upstroke, null = the hand passes silently.)
  static const kPattern = <bool?>[true, null, true, false, null, false, true, false];

  /// Strum one bar of [kPattern] on a shape at [bpm]. Stops early, and damps
  /// the strings, as soon as [alive] returns false. Returns false when the
  /// guitar sound could not load.
  static Future<bool> playBar(String frets, int baseFret, int bpm, bool Function() alive) async {
    await _ensureLoaded();
    if (_sfId == null) return false;
    final voice = _voice(frets, baseFret);
    final eighth = 60000 / bpm / 2;
    final start = DateTime.now();
    _ringToken++;
    for (var i = 0; i < kPattern.length; i++) {
      // Wait for this eighth's slot (measured from the bar start, so no drift
      // builds up), with a few ms of human looseness.
      final due = eighth * i + (i == 0 ? 0 : _rand.nextDouble() * 8 - 4);
      final wait = due - DateTime.now().difference(start).inMicroseconds / 1000;
      if (wait > 0) await Future.delayed(Duration(microseconds: (wait * 1000).round()));
      if (!alive()) {
        stopAll();
        return true;
      }
      final stroke = kPattern[i];
      if (stroke == null) continue;
      final onBeat = i.isEven;
      await _strum(
        voice,
        up: !stroke,
        force: i == 0 ? 1 : (onBeat ? .86 : .7),
        gapMs: stroke ? 11 : 8,
        accentBass: i == 0,
      );
    }
    final rest = eighth * kPattern.length - DateTime.now().difference(start).inMicroseconds / 1000;
    if (rest > 0) await Future.delayed(Duration(microseconds: (rest * 1000).round()));
    if (!alive()) stopAll();
    return true;
  }
}

/// Play a shape and tell the player, plainly, if the sound is unavailable.
Future<bool> playWithFeedback(BuildContext context, String frets, int baseFret) async {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final ok = await AudioService.playFrets(frets, baseFret);
  if (!ok) showSoundUnavailable(messenger);
  return ok;
}

void showSoundUnavailable(ScaffoldMessengerState? messenger) {
  messenger
    ?..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(
      content: Text("The guitar sound didn't load. Close and reopen ChordSense to try again."),
      duration: Duration(seconds: 5),
    ));
}
