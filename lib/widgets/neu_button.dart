import 'package:flutter/material.dart';
import 'package:tambola_master_house/core/utils/ui_feedback.dart';
import 'package:tambola_master_house/widgets/neu_surface.dart';

class NeuButton extends StatefulWidget {
  const NeuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.fontSize,
    this.iconOnly = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expanded;
  final double? fontSize;
  /// When true, shows only [icon] (no label). Use [Tooltip] on the parent if needed.
  final bool iconOnly;

  @override
  State<NeuButton> createState() => _NeuButtonState();
}

class _NeuButtonState extends State<NeuButton> {
  bool _pressed = false;

  void _setPressed(bool v) {
    if (_pressed == v) return;
    setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final textStyle = TextStyle(
      fontWeight: FontWeight.w600,
      color: onSurface,
      letterSpacing: 0.4,
      fontSize: widget.fontSize,
    );

    final child = NeuSurface(
      style: _pressed ? NeuStyle.pressed : NeuStyle.raised,
      borderRadius: BorderRadius.circular(999),
      padding: widget.iconOnly
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 14)
          : const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: widget.iconOnly && widget.icon != null
          ? Icon(widget.icon, size: 24, color: onSurface)
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  Icon(widget.icon, size: 20, color: onSurface),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: widget.fontSize != null
                      ? Text(
                          widget.label,
                          textAlign: TextAlign.center,
                          style: textStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          softWrap: false,
                        )
                      : FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.center,
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: textStyle,
                            maxLines: 1,
                            softWrap: false,
                          ),
                        ),
                ),
              ],
            ),
    );

    final btn = Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        highlightColor: Colors.transparent,
        splashColor: Colors.transparent,
        onHighlightChanged: (v) => _setPressed(v),
        onTapDown: (_) {
          if (widget.onPressed == null) return;
          playUiClick();
        },
        onTap: widget.onPressed,
        child: Opacity(
          opacity: widget.onPressed == null ? 0.45 : 1,
          child: child,
        ),
      ),
    );

    if (widget.expanded) {
      return SizedBox(width: double.infinity, child: btn);
    }
    return btn;
  }
}

