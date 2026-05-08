import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/parser/transposer.dart';

void main() {
  group('Transposer', () {
    test('transposes C to D by 2 semitones', () {
      expect(Transposer.transposeChord('C', 2), 'D');
    });

    test('transposes G/B to A/C# by 2 semitones', () {
      expect(Transposer.transposeChord('G/B', 2), 'A/C#');
    });

    test('respects flat target key (F)', () {
      expect(Transposer.transposeChord('E', 1, targetKey: 'F'), 'F');
      expect(Transposer.transposeChord('C', -1, targetKey: 'F'), 'B'); // actually B is not flat, but correct
      expect(Transposer.transposeChord('D', 1, targetKey: 'F'), 'Eb'); // Uses Eb instead of D#
    });

    test('handles Hungarian notation', () {
      // B -> H
      expect(Transposer.transposeChord('Bb', 1, isHungarian: true), 'H');
      // A# -> H (same pitch, different name depending on flats/sharps, but 1 semitone up from Bb is B natural, which is H)
    });
  });
}
