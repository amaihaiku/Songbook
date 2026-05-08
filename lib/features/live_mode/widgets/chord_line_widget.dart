import 'package:flutter/material.dart';
import 'package:app/core/parser/chordpro_parser.dart';
import 'package:app/core/parser/transposer.dart';

class ChordLineWidget extends StatelessWidget {
  final SongLine line;
  final int transposeAmount;
  final bool isHungarian;
  final String? targetKey;

  const ChordLineWidget({
    super.key,
    required this.line,
    this.transposeAmount = 0,
    this.isHungarian = false,
    this.targetKey,
  });

  @override
  Widget build(BuildContext context) {
    if (line.type == LineType.text) {
      return Text(
        line.text,
        style: Theme.of(context).textTheme.bodyLarge,
      );
    }

    if (line.type == LineType.tab) {
      return Text(
        line.text,
        style: Theme.of(context).textTheme.labelLarge,
      );
    }

    if (line.type == LineType.metadata) {
      return const SizedBox.shrink(); // Metadata is usually handled at the song level
    }

    // It's a chordText line. We need to render chords perfectly above lyrics.
    return LayoutBuilder(
      builder: (context, constraints) {
        // A simple heuristic for character width based on font size (approximate for fixed-width/proportional)
        // For pixel-perfect, we use Stack with TextSpans or Positioned.
        // A robust way in Flutter is to build the lyric line, and use a Stack to place chords
        // at the approximate width of the string up to the chord position.

        final lyricStyle = Theme.of(context).textTheme.bodyLarge!;
        final chordStyle = Theme.of(context).textTheme.labelLarge!.copyWith(
          color: Theme.of(context).colorScheme.primary,
        );

        // Pre-calculate positions
        final List<Widget> chordWidgets = [];

        for (final chordItem in line.chords) {
          final transposedChord = Transposer.transposeChord(
            chordItem.originalChord,
            transposeAmount,
            isHungarian: isHungarian,
            targetKey: targetKey,
          );

          // Calculate text width up to this point
          final textUpToChord = line.text.substring(0, chordItem.position);
          final textSpan = TextSpan(text: textUpToChord, style: lyricStyle);
          final textPainter = TextPainter(
            text: textSpan,
            textDirection: TextDirection.ltr,
          );
          textPainter.layout();

          chordWidgets.add(
            Positioned(
              left: textPainter.width,
              bottom: 0,
              child: Text(transposedChord, style: chordStyle),
            ),
          );
        }

        // We need to know the height of the chord line
        final chordPainter = TextPainter(
          text: TextSpan(text: 'A#', style: chordStyle),
          textDirection: TextDirection.ltr,
        );
        chordPainter.layout();
        final chordHeight = chordPainter.height;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (chordWidgets.isNotEmpty)
              SizedBox(
                height: chordHeight,
                width: constraints.maxWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: chordWidgets,
                ),
              ),
            Text(line.text, style: lyricStyle),
          ],
        );
      },
    );
  }
}
