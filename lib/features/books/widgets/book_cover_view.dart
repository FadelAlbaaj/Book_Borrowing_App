import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class BookCoverView extends StatelessWidget {
  final BookModel book;
  final double? width;
  final double? height;
  final double borderRadius;
  final bool compact;
  final bool showShadow;
  final bool showSpine;
  final bool reserveFavSpace;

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
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final url = book.coverUrl?.trim() ?? '';
    final hasCover = url.startsWith('http://') || url.startsWith('https://');

    final dpr = MediaQuery.devicePixelRatioOf(context);
    final memCacheWidth = (width != null && width!.isFinite)
        ? (width! * dpr).round().clamp(1, 1024)
        : (compact ? 160 : 320);

    final fallback = _FallbackCoverContent(
      book: book,
      theme: theme,
      cs: cs,
      compact: compact,
      reserveFavSpace: reserveFavSpace,
    );

    return Container(
      width: width,
      height: height,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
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
            CachedNetworkImage(
              imageUrl: url,
              fit: BoxFit.cover,
              memCacheWidth: memCacheWidth,
              fadeInDuration: const Duration(milliseconds: 180),
              placeholder: (_, _) => fallback,
              errorWidget: (_, _, error) {
                debugPrint(error.toString());
                return fallback;
              },
            )
          else
            fallback,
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
