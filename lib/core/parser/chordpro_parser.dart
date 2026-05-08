enum LineType {
  text,
  chordText,
  tab,
  chorus,
  metadata,
}

class SongLine {
  final LineType type;
  final String rawText;
  final List<ChordItem> chords; // For chordText lines
  final String text; // For text/chordText lines
  final Map<String, String> metadata; // For metadata lines
  final bool isChorus;

  SongLine({
    required this.type,
    this.rawText = '',
    this.chords = const [],
    this.text = '',
    this.metadata = const {},
    this.isChorus = false,
  });
}

class ChordItem {
  final String originalChord;
  final int position;

  ChordItem({required this.originalChord, required this.position});
}

class ParsedSong {
  final Map<String, String> metadata;
  final List<SongLine> lines;

  ParsedSong({required this.metadata, required this.lines});

  String get title => metadata['title'] ?? 'Unknown Title';
  String get artist => metadata['artist'] ?? 'Unknown Artist';
  String get key => metadata['key'] ?? '';
  String? get audio => metadata['audio'];
}

class ChordProParser {
  /// Parses ChordPro text into a structured ParsedSong object.
  static ParsedSong parse(String content) {
    final lines = content.split('\n');
    final Map<String, String> metadata = {};
    final List<SongLine> parsedLines = [];

    bool inChorus = false;
    bool inTab = false;

    // Regex patterns
    final metaPattern = RegExp(r'^\{([^:]+):\s*(.+)\}$');
    final blockStartPattern = RegExp(r'^\{start_of_([a-z]+)\}$|^\{so([a-z])\}$');
    final blockEndPattern = RegExp(r'^\{end_of_([a-z]+)\}$|^\{eo([a-z])\}$');
    final chordPattern = RegExp(r'\[([^\]]+)\]');

    for (String line in lines) {
      final trimmedLine = line.trim();

      // Ignore empty lines unless we need spacing
      if (trimmedLine.isEmpty) {
        parsedLines.add(SongLine(type: LineType.text, text: '', isChorus: inChorus));
        continue;
      }

      // Check for block start
      final blockStartMatch = blockStartPattern.firstMatch(trimmedLine);
      if (blockStartMatch != null) {
        final blockType = blockStartMatch.group(1) ?? blockStartMatch.group(2);
        if (blockType == 'chorus' || blockType == 'c') {
          inChorus = true;
        } else if (blockType == 'tab' || blockType == 't') {
          inTab = true;
        }
        continue;
      }

      // Check for block end
      final blockEndMatch = blockEndPattern.firstMatch(trimmedLine);
      if (blockEndMatch != null) {
        final blockType = blockEndMatch.group(1) ?? blockEndMatch.group(2);
        if (blockType == 'chorus' || blockType == 'c') {
          inChorus = false;
        } else if (blockType == 'tab' || blockType == 't') {
          inTab = false;
        }
        continue;
      }

      // Tab line
      if (inTab) {
        parsedLines.add(SongLine(type: LineType.tab, rawText: line, text: line, isChorus: inChorus));
        continue;
      }

      // Check for metadata
      final metaMatch = metaPattern.firstMatch(trimmedLine);
      if (metaMatch != null) {
        final key = metaMatch.group(1)!.trim();
        final value = metaMatch.group(2)!.trim();
        metadata[key] = value;
        parsedLines.add(SongLine(type: LineType.metadata, metadata: {key: value}));
        continue;
      }

      // Check for chords and text
      if (chordPattern.hasMatch(line)) {
        final chords = <ChordItem>[];
        var text = '';
        var lastEnd = 0;
        int currentTextPosition = 0;

        for (final match in chordPattern.allMatches(line)) {
          // Add text before the chord
          final textSegment = line.substring(lastEnd, match.start);
          text += textSegment;
          currentTextPosition += textSegment.length;

          chords.add(ChordItem(originalChord: match.group(1)!, position: currentTextPosition));
          lastEnd = match.end;
        }
        // Add remaining text
        text += line.substring(lastEnd);

        parsedLines.add(SongLine(
          type: LineType.chordText,
          chords: chords,
          text: text,
          rawText: line,
          isChorus: inChorus,
        ));
      } else {
        // Plain text line
        parsedLines.add(SongLine(
          type: LineType.text,
          text: line,
          rawText: line,
          isChorus: inChorus,
        ));
      }
    }

    return ParsedSong(metadata: metadata, lines: parsedLines);
  }
}
