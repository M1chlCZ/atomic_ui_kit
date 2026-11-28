import 'package:material_ui/material_ui.dart';

import 'atomic_theme.dart';
import 'neu_theme.dart';
import 'neumorphic_card.dart';

/// A neumorphic modal dialog with an optional title, message, content, and
/// actions.
///
/// The surface uses the same resolution order as [NeumorphicCard]: the
/// explicit argument, the ambient [NeuTheme], the ambient [AtomicTheme], then
/// the built-in defaults.
class AtomicDialog extends StatelessWidget {
  /// Creates an [AtomicDialog].
  ///
  /// The dialog must contain a [title], a [message], or [content].
  const AtomicDialog({
    super.key,
    this.title,
    this.message,
    this.content,
    this.icon,
    this.actions = const <Widget>[],
    this.maxWidth = 420,
    this.padding = const EdgeInsets.all(24),
    this.radius,
    this.color,
  }) : assert(
         title != null || message != null || content != null,
         'An AtomicDialog needs a title, a message, or content.',
       );

  /// Title shown at the top of the dialog.
  final String? title;

  /// Plain text shown below the title.
  ///
  /// Use [content] for widgets other than a single paragraph.
  final String? message;

  /// Widget shown below the title and the message.
  final Widget? content;

  /// Widget shown above the title, typically an [Icon].
  final Widget? icon;

  /// Widgets shown in a right-aligned row at the bottom.
  ///
  /// [AtomicDialogAction] gives the actions the package styling.
  final List<Widget> actions;

  /// Largest width of the dialog surface in logical pixels.
  final double maxWidth;

  /// Padding between the surface edge and the dialog content.
  final EdgeInsetsGeometry padding;

  /// Border radius of the surface.
  ///
  /// When null, the dialog uses twice the ambient [NeuTheme.borderRadius],
  /// then twice [AtomicTheme.radius].
  final double? radius;

  /// Background color of the surface.
  ///
  /// When null, the dialog uses [NeuTheme.keyBackgroundColor], then
  /// [AtomicTheme.baseColor], then [ThemeData.canvasColor].
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = theme.extension<NeuTheme>();
    final atomicTheme = AtomicTheme.of(context);
    final baseRadius =
        neuTheme?.borderRadius ?? atomicTheme.radius;
    final bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final dialog = Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: SingleChildScrollView(
          child: NeumorphicCard(
            padding: padding,
            radius: radius ?? baseRadius * 2,
            color: color,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (icon != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Align(alignment: Alignment.centerLeft, child: icon),
                  ),
                if (title != null)
                  Text(title!, style: theme.textTheme.titleLarge),
                if (message != null)
                  Padding(
                    padding: EdgeInsets.only(top: title == null ? 0 : 8),
                    child: Text(message!, style: bodyStyle),
                  ),
                if (content != null)
                  Padding(
                    padding: EdgeInsets.only(
                      top: title == null && message == null ? 0 : 16,
                    ),
                    child: content,
                  ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 24),
                    child: Wrap(
                      alignment: WrapAlignment.end,
                      spacing: 8,
                      runSpacing: 8,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    return Semantics(namesRoute: true, child: dialog);
  }
}

/// A text button sized for the action row of an [AtomicDialog].
class AtomicDialogAction extends StatelessWidget {
  /// Creates an [AtomicDialogAction].
  const AtomicDialogAction({
    super.key,
    required this.label,
    this.onPressed,
    this.isPrimary = false,
    this.isDestructive = false,
  });

  /// Text shown on the button.
  final String label;

  /// Called when the button is pressed.
  ///
  /// When null, the button is disabled.
  final VoidCallback? onPressed;

  /// Whether the action is the main action of the dialog.
  ///
  /// A primary action is filled; other actions are flat text buttons.
  final bool isPrimary;

  /// Whether the action destroys data, such as a delete confirmation.
  ///
  /// A destructive action uses the error color of the theme.
  final bool isDestructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    if (isPrimary) {
      return FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: isDestructive ? scheme.error : null,
          foregroundColor: isDestructive ? scheme.onError : null,
        ),
        child: Text(label),
      );
    }
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: isDestructive ? scheme.error : scheme.primary,
      ),
      child: Text(label),
    );
  }
}

/// Shows an [AtomicDialog] and returns the value passed to `Navigator.pop`.
///
/// [child] is usually an [AtomicDialog]; the actions close the route with
/// `Navigator.of(context).pop(value)`.
Future<T?> showAtomicDialog<T>({
  required BuildContext context,
  required Widget child,
  bool barrierDismissible = true,
  Color? barrierColor,
  String? barrierLabel,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierColor: barrierColor,
    barrierLabel:
        barrierLabel ?? MaterialLocalizations.of(context).modalBarrierDismissLabel,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (_) => child,
  );
}
