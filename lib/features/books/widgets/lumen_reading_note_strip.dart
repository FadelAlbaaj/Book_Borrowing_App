import 'package:material_ui/material_ui.dart';

class LumenReadingNoteStrip extends StatefulWidget {
  const LumenReadingNoteStrip({super.key});

  @override
  State<LumenReadingNoteStrip> createState() => _LumenReadingNoteStripState();
}

class _LumenReadingNoteStripState extends State<LumenReadingNoteStrip> {
  static const List<(String, String)> _quotes = [
    ('A room without books is like a body without a soul.', 'Cicero'),
    ('We read to know we are not alone.', 'C.S. Lewis'),
    (
      'Read not to contradict, nor to believe, but to weigh and consider.',
      'Francis Bacon',
    ),
    ('A book is a quiet lantern for a long evening.', 'Lumen'),
    (
      'The reading of all good books is like a conversation with the finest minds.',
      'René Descartes',
    ),
  ];

  late int _index;

  @override
  void initState() {
    super.initState();
    _index = DateTime.now().day % _quotes.length;
  }

  void _nextQuote() {
    setState(() => _index = (_index + 1) % _quotes.length);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final (quote, author) = _quotes[_index];

    return GestureDetector(
      onTap: _nextQuote,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cs.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: 3,
              height: 30,
              decoration: BoxDecoration(
                color: cs.primary,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                layoutBuilder: (currentChild, previousChildren) => Stack(
                  alignment: AlignmentGeometry.centerStart,
                  children: [...previousChildren, ?currentChild],
                ),
                child: Column(
                  key: ValueKey(_index),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '"$quote"',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.onSurface,
                        fontStyle: FontStyle.normal,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '— $author',
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 10.5,
                        color: cs.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
