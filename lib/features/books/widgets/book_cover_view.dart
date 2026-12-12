import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:flutter/material.dart';



class BookCoverView extends StatelessWidget {
  final BookModel book;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool compact;
  final bool showShadow;
  final bool showSpine;
  final bool reserveFavSpace;
  final String? heroTag;

  const BookCoverView({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.compact = false,
    this.showShadow = true,
    this.showSpine = true,
    this.reserveFavSpace = false,
    this.heroTag,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasCover = book.coverUrl != null && book.coverUrl!.isNotEmpty;

    final cover = Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: cs.secondary.withValues(alpha: 0.30)),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [cs.primary, cs.primaryContainer],
        ),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 6,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasCover)
            Image.network(
              book.coverUrl!,
              fit: BoxFit.cover,
              cacheWidth: compact ? 160 : 320,
              errorBuilder: (_, _, _) => _FallbackCoverContent(
                book: book,
                theme: theme,
                cs: cs,
                compact: compact,
                reserveFavSpace: reserveFavSpace,
              ),
            )
          else
            _FallbackCoverContent(
              book: book,
              theme: theme,
              cs: cs,
              compact: compact,
              reserveFavSpace: reserveFavSpace,
            ),
          if (showSpine)
            PositionedDirectional(
              start: 0,
              top: 0,
              bottom: 0,
              width: compact ? 4 : 7,
              child: ColoredBox(color: Colors.black.withValues(alpha: 0.22)),
            ),
        ],
      ),
    );

    if (heroTag == null) return cover;

    return Hero(
      tag: heroTag!,
      child: Material(type: MaterialType.transparency, child: cover),
    );
  }
}

class _FallbackCoverContent extends StatelessWidget {
  final BookModel book;
  final ThemeData theme;
  final ColorScheme cs;
  final bool compact;
  final bool reserveFavSpace;

  const _FallbackCoverContent({
    required this.book,
    required this.theme,
    required this.cs,
    required this.compact,
    required this.reserveFavSpace,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(7, 6, 5, 6),
        child: Text(
          book.title,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: cs.onPrimary,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(13, 10, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(end: reserveFavSpace ? 30 : 0),
            child: Text(
              book.title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: cs.onPrimary,
                fontSize: 13,
                height: 1.18,
              ),
            ),
          ),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: cs.secondary, fontSize: 9.5),
          ),
        ],
      ),
    );
  }
}
