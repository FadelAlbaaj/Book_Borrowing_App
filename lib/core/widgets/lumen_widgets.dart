import 'package:material_ui/material_ui.dart';

//avatar
class LumenAvatarBadge extends StatelessWidget {
  final double size;
  final ColorScheme? cs;

  const LumenAvatarBadge({super.key, required this.size, this.cs});

  @override
  Widget build(BuildContext context) {
    final colors = cs ?? Theme.of(context).colorScheme;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cachePx = (size * dpr).round();
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.primaryContainer,
        border: Border.all(color: colors.secondary, width: 2),
        boxShadow: [
          BoxShadow(
            color: colors.secondary.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/images/lumen_avatar.png',
          fit: BoxFit.cover,
          cacheHeight: cachePx,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.auto_stories_rounded,
            size: size * 0.48,
            color: colors.secondary,
          ),
        ),
      ),
    );
  }
}

///loading
class LumenLoadingView extends StatelessWidget {
  final String message;

  const LumenLoadingView({
    super.key,
    this.message = 'Lumen is gathering the shelves...',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: cs.primary,
                  ),
                ),
                LumenAvatarBadge(size: 56, cs: cs),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(message, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

///  errors state
class LumenStatusView extends StatelessWidget {
  final String message;
  final VoidCallback? onTap;

  const LumenStatusView({super.key, required this.message, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          LumenAvatarBadge(size: 60, cs: cs),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );

    return Center(
      child: onTap != null
          ? InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(16),
              child: Padding(padding: const EdgeInsets.all(16), child: content),
            )
          : content,
    );
  }
}

void showLumenSnackBar(
  BuildContext context, {
  required String message,
  IconData icon = Icons.check_circle_outline_rounded,
  bool isError = false,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final cs = Theme.of(context).colorScheme;
  final messenger = ScaffoldMessenger.of(context);

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        persist: false,
        behavior: SnackBarBehavior.floating,
        backgroundColor: isError ? cs.error : cs.inverseSurface,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : icon,
              size: 18,
              color: isError ? cs.onError : cs.onPrimaryContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  color: isError ? cs.onError : cs.onPrimaryContainer,
                ),
              ),
            ),
          ],
        ),
        action: (actionLabel != null && onAction != null)
            ? SnackBarAction(
                label: actionLabel,
                textColor: isError ? cs.onError : cs.onPrimaryContainer,
                onPressed: onAction,
              )
            : null,
      ),
    );
}
