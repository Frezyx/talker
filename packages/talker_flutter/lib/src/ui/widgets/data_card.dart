import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/ui/widgets/base_card.dart';
import 'package:talker_flutter/talker_flutter.dart';

class TalkerDataCard extends StatefulWidget {
  const TalkerDataCard({
    Key? key,
    required this.data,
    this.onCopyTap,
    this.onTap,
    this.expanded = true,
    this.margin,
    required this.color,
    this.backgroundColor = defaultCardBackgroundColor,
    this.textColor,
  }) : super(key: key);

  final TalkerData data;
  final VoidCallback? onCopyTap;
  final VoidCallback? onTap;
  final bool expanded;
  final EdgeInsets? margin;
  final Color color;
  final Color backgroundColor;
  final Color? textColor;

  @override
  State<TalkerDataCard> createState() => _TalkerDataCardState();
}

class _TalkerDataCardState extends State<TalkerDataCard> {
  var _expanded = false;

  @override
  void initState() {
    _expanded = widget.expanded;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant TalkerDataCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.expanded != widget.expanded) {
      _expanded = widget.expanded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final foreground =
        widget.textColor ??
        (ThemeData.estimateBrightnessForColor(widget.backgroundColor) ==
                Brightness.dark
            ? Colors.white
            : Colors.black87);
    final secondary = foreground.withValues(alpha: 0.78);
    final message = _message;
    final errorMessage = _errorMessage;
    final errorType = _type;
    final stackTrace = widget.data.stackTrace?.toString();
    final hasDetails =
        errorType != null || errorMessage != null || stackTrace != null;
    final title = widget.data.title ?? widget.data.key ?? 'Log';
    final time = widget.data.displayTime();

    return Padding(
      padding: widget.margin ?? const EdgeInsets.only(bottom: 6),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: TalkerBaseCard(
            padding: EdgeInsets.zero,
            color: widget.color.withValues(alpha: 0.55),
            backgroundColor: widget.backgroundColor,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              clipBehavior: Clip.antiAlias,
              child: Semantics(
                expanded: _expanded,
                child: InkWell(
                  onTap: _onTap,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 3,
                              height: 24,
                              decoration: BoxDecoration(
                                color: widget.color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final titleText = Text(
                                    title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  );
                                  final timeText = Text(
                                    time,
                                    maxLines: 1,
                                    style: TextStyle(
                                      color: secondary,
                                      fontSize: 11.5,
                                    ),
                                  );
                                  if (constraints.maxWidth < 280) {
                                    return Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [titleText, timeText],
                                    );
                                  }
                                  return Row(
                                    children: [
                                      Expanded(child: titleText),
                                      const SizedBox(width: 8),
                                      timeText,
                                    ],
                                  );
                                },
                              ),
                            ),
                            if (widget.onCopyTap != null)
                              IconButton(
                                tooltip: 'Copy log',
                                onPressed: widget.onCopyTap,
                                constraints: const BoxConstraints(
                                  minWidth: 44,
                                  minHeight: 44,
                                ),
                                padding: EdgeInsets.zero,
                                icon: Icon(
                                  Icons.copy_rounded,
                                  color: foreground,
                                  size: 19,
                                ),
                              ),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: secondary,
                              size: 18,
                            ),
                          ],
                        ),
                        if (message != null && message.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            message,
                            maxLines: _expanded ? null : 2,
                            overflow: _expanded ? null : TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                          ),
                        ],
                        if (_expanded && hasDetails) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: foreground.withValues(alpha: 0.07),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (errorType != null) ...[
                                  Text(
                                    errorType,
                                    style: TextStyle(
                                      color: secondary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                ],
                                if (errorMessage != null)
                                  Text(
                                    errorMessage,
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 13,
                                      height: 1.45,
                                    ),
                                  ),
                                if (stackTrace != null) ...[
                                  if (errorMessage != null)
                                    const SizedBox(height: 12),
                                  Text(
                                    stackTrace,
                                    style: TextStyle(
                                      color: secondary,
                                      fontFamily: 'monospace',
                                      fontSize: 12,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTap() {
    if (widget.onTap != null) {
      widget.onTap?.call();
      return;
    }
    setState(() => _expanded = !_expanded);
  }

  String? get _message {
    final isHttpLog = [
      TalkerKey.httpError,
      TalkerKey.httpRequest,
      TalkerKey.httpResponse,
    ].contains(widget.data.key);
    if (isHttpLog) {
      return widget.data.generateTextMessage();
    }
    return widget.data.displayMessage;
  }

  String? get _errorMessage {
    var txt =
        widget.data.exception?.toString() ?? widget.data.error?.toString();

    if ((txt?.isNotEmpty ?? false) && txt!.contains('Source stack:')) {
      txt = 'Data: ${txt.split('Source stack:').first.replaceAll('\n', '')}';
    }
    return txt;
  }

  String? get _type {
    if (widget.data.exception == null && widget.data.error == null) {
      return null;
    }
    final exceptionType = widget.data.exception?.runtimeType.toString();
    final errorType = widget.data.error?.runtimeType.toString();
    return 'Type: ${exceptionType ?? errorType}';
  }
}
