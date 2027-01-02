import 'dart:ui';

import 'package:book_borrowing_app/core/constants/app_colors.dart';
import 'package:book_borrowing_app/features/books/models/book_model.dart';
import 'package:book_borrowing_app/features/books/widgets/book_cover_view.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class BookDetailsHeader extends StatelessWidget {
  final BookModel book;
  final BookModel coverBook;
  final String genreLabel;
  final VoidCallback onBack;

  const BookDetailsHeader({
    super.key,
    required this.book,
    required this.coverBook,
    required this.genreLabel,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final url = coverBook.coverUrl?.trim() ?? '';
    final hasCover = url.startsWith('http://') || url.startsWith('https://');

    final fallbackBackdrop = DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [
                  AppColors.heroStartDark,
                  AppColors.heroMidDark,
                  AppColors.heroEndDark,
                ]
              : const [
                  AppColors.heroStartLight,
                  AppColors.heroMidLight,
                  AppColors.heroEndLight,
                ],
        ),
      ),
    );

    return Column(
      children: [
        Stack(
          children: [
            Positioned.fill(
              child: ClipRect(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                  child: hasCover
                      ? Transform.scale(
                          scale: 1.15,
                          child: CachedNetworkImage(
                            imageUrl: url,
                            fit: BoxFit.cover,
                            memCacheWidth: 320,
                            fadeInDuration: const Duration(milliseconds: 180),
                            placeholder: (_, _) => fallbackBackdrop,
                            errorWidget: (_, _, _) => fallbackBackdrop,
                          ),
                        )
                      : fallbackBackdrop,
                ),
              ),
            ),

            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 110,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      cs.scrim.withValues(alpha: 0.34),
                      cs.scrim.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),

            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.3, 0.8, 1.0],
                    colors: [
                      scaffoldBg.withValues(alpha: 0.0),
                      scaffoldBg.withValues(alpha: 0.78),
                      scaffoldBg,
                    ],
                  ),
                ),
              ),
            ),

            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Material(
                          color: cs.scrim.withValues(alpha: 0.30),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: onBack,
                            child: SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.arrow_back_ios_new_rounded,
                                color: cs.onPrimary,
                                size: 17,
                              ),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: cs.secondary,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            genreLabel,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: cs.onSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: BookCoverView(
                        book: coverBook,
                        width: 136,
                        height: 194,
                        showShadow: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 4),
          child: Column(
            children: [
              Text(
                book.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontSize: 22,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                book.author,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
