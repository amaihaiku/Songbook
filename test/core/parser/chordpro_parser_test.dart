import 'package:flutter_test/flutter_test.dart';
import 'package:app/core/parser/chordpro_parser.dart';

void main() {
  group('ChordProParser', () {
    test('parses metadata', () {
      final song = ChordProParser.parse('{title: My Song}\n{artist: Me}');
      expect(song.title, 'My Song');
      expect(song.artist, 'Me');
    });

    test('parses chords and text', () {
      final song = ChordProParser.parse('[C]Hello [G]world');
      expect(song.lines.length, 1);
      final line = song.lines[0];
      expect(line.type, LineType.chordText);
      expect(line.text, 'Hello world');
      expect(line.chords.length, 2);
      expect(line.chords[0].originalChord, 'C');
      expect(line.chords[0].position, 0);
      expect(line.chords[1].originalChord, 'G');
      expect(line.chords[1].position, 6);
    });

    test('parses chorus block', () {
      final song = ChordProParser.parse('{soc}\n[C]Chorus line\n{eoc}');
      expect(song.lines.length, 1);
      expect(song.lines[0].isChorus, true);
      expect(song.lines[0].text, 'Chorus line');
    });

    test('parses tab block', () {
      final song = ChordProParser.parse('{sot}\nE|---\n{eot}');
      expect(song.lines.length, 1);
      expect(song.lines[0].type, LineType.tab);
      expect(song.lines[0].text, 'E|---');
    });
  });
}
