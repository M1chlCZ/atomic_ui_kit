import 'package:material_ui/material_ui.dart';

import 'atomic_theme.dart';
import 'neu_theme.dart';

/// A bottom sheet surface with an optional drag handle, a title, and a child.
///
/// [AtomicSheet] paints a rounded surface with the top corners only. It uses
/// the same color resolution order as the other widgets: the explicit
/// argument, the ambient [NeuTheme], the ambient [AtomicTheme], then
/// [ThemeData].canvasColor.
class AtomicSheet extends StatelessWidget {
  /// Creates an [AtomicSheet].
  const AtomicSheet({
    super.key,
    this.title,
    this.child,
    this.trailing,
    this.showDragHandle = true,
    this.scrollable = true,
    this.padding = const EdgeInsets.fromLTRB(24, 8, 24, 24),
    this.radius,
    this.color,
    this.maxHeightFactor = 0.9,
  });

  /// Title shown at the top of the sheet.
  final String? title;

  /// Widget shown below the title.
  final Widget? child;

  /// Widget shown at the end of the title row.
  final Widget? trailing;

  /// Whether the sheet paints the drag handle at the top.
  final bool showDragHandle;

  /// Whether the child scrolls inside the sheet.
  ///
  /// When false, the child is laid out directly and must fit the sheet.
  final bool scrollable;

  /// Padding around the content below the drag handle.
  final EdgeInsetsGeometry padding;

  /// Border radius of the top corners.
  ///
  /// When null, the sheet uses the ambient [NeuTheme.borderRadius], then
  /// [AtomicTheme.radius].
  final double? radius;

  /// Background color of the surface.
  ///
  /// When null, the sheet uses [NeuTheme.keyBackgroundColor], then
  /// [AtomicTheme.baseColor], then [ThemeData.canvasColor].
  final Color? color;

  /// Largest share of the screen height the sheet may occupy.
  ///
  /// The value is clamped between `0` and `1`.
  final double maxHeightFactor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final neuTheme = theme.extension<NeuTheme>();
    final atomicTheme = AtomicTheme.of(context);
    final resolvedRadius =
        radius ?? neuTheme?.borderRadius ?? atomicTheme.radius;
    final resolvedColor =
        color ??
        neuTheme?.keyBackgroundColor ??
        atomicTheme.baseColor ??
        theme.canvasColor;
    final factor = maxHeightFactor.clamp(0.0, 1.0);
    final hasHeader = title != null || trailing != null;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * factor,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: resolvedColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(resolvedRadius),
          ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (showDragHandle)
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.4,
                        ),
                        borderRadius: const BorderRadius.all(Radius.circular(2)),
                      ),
                    ),
                  ),
                ),
              if (hasHeader)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
                  child: Row(
                    children: <Widget>[
                      if (title != null)
                        Expanded(
                          child: Text(
                            title!,
                            style: theme.textTheme.titleLarge,
                          ),
                        )
                      else
                        const Spacer(),
                      ?trailing,
                    ],
                  ),
                ),
              if (child != null)
                Flexible(
                  child: Padding(
                    padding: padding,
                    child: scrollable
                        ? SingleChildScrollView(child: child)
                        : child,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shows an [AtomicSheet] as a modal bottom sheet.
///
/// [child] is usually an [AtomicSheet]; the content closes the route with
/// `Navigator.of(context).pop(value)`.
Future<T?> showAtomicSheet<T>({
  required BuildContext context,
  required Widget child,
  bool isDismissible = true,
  bool enableDrag = true,
  bool isScrollControlled = true,
  bool useSafeArea = true,
  Color? barrierColor,
  bool useRootNavigator = false,
  RouteSettings? routeSettings,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Colors.transparent,
    elevation: 0,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    isScrollControlled: isScrollControlled,
    useSafeArea: useSafeArea,
    barrierColor: barrierColor,
    useRootNavigator: useRootNavigator,
    routeSettings: routeSettings,
    builder: (_) => child,
  );
}
