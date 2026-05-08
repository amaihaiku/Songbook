class Transposer {
  // 12-tone chromatic scale
  // We use indices 0-11

  static const List<String> _sharps = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'B'
  ];

  static const List<String> _flats = [
    'C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'
  ];

  // Hungarian/German notation where 'B' is 'H', and 'Bb' is 'B'
  static const List<String> _huSharps = [
    'C', 'C#', 'D', 'D#', 'E', 'F', 'F#', 'G', 'G#', 'A', 'A#', 'H'
  ];

  static const List<String> _huFlats = [
    'C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'B', 'H'
  ];

  /// Set of keys that naturally use flats.
  static const Set<String> _flatKeys = {
    'F', 'Bb', 'Eb', 'Ab', 'Db', 'Gb', 'Cb',
    'Dm', 'Gm', 'Cm', 'Fm', 'Bbm', 'Ebm', 'Abm'
  };

  /// Transposes a single chord by a given amount of semitones.
  ///
  /// [chord] The input chord (e.g., 'C#m7', 'Bb', 'G/B')
  /// [semitones] The amount to transpose. Can be positive or negative.
  /// [targetKey] The key to transpose into (determines sharp/flat usage).
  /// [isHungarian] Whether to output in Hungarian/German notation.
  static String transposeChord(String chord, int semitones, {String? targetKey, bool isHungarian = false}) {
    if (semitones % 12 == 0 && targetKey == null) return chord;

    // We need to handle bass chords like G/B
    if (chord.contains('/')) {
      final parts = chord.split('/');
      final mainChord = transposeChord(parts[0], semitones, targetKey: targetKey, isHungarian: isHungarian);
      final bassNote = transposeChord(parts[1], semitones, targetKey: targetKey, isHungarian: isHungarian);
      return '$mainChord/$bassNote';
    }

    // Extract the root note and the rest of the chord
    final match = RegExp(r'^([A-H][#b]?)(.*)$').firstMatch(chord);
    if (match == null) return chord; // Not a recognized chord

    String root = match.group(1)!;
    final suffix = match.group(2)!;

    // Convert Hungarian 'H' and 'B' back to international for calculation
    if (root == 'H') {
      root = 'B';
    } else if (root == 'B' && isHungarian) {
      root = 'Bb';
    }

    // Find index
    int index = _sharps.indexOf(root);
    if (index == -1) index = _flats.indexOf(root);
    if (index == -1) return chord; // Fallback

    // Shift
    int newIndex = (index + semitones) % 12;
    if (newIndex < 0) newIndex += 12;

    // Determine if we should use flats or sharps
    bool useFlats = false;
    if (targetKey != null) {
      useFlats = _flatKeys.contains(targetKey);
    } else {
      // Guess based on original chord if no key provided
      useFlats = root.contains('b') || _flatKeys.contains(root);
    }

    // Get new root
    String newRoot;
    if (isHungarian) {
      newRoot = useFlats ? _huFlats[newIndex] : _huSharps[newIndex];
    } else {
      newRoot = useFlats ? _flats[newIndex] : _sharps[newIndex];
    }

    return '$newRoot$suffix';
  }
}
