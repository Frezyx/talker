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

    return Padding(
      padding: widget.margin ?? const EdgeInsets.only(bottom: 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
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
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 4,
                              height: 36,
                              decoration: BoxDecoration(
                                color: widget.color,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.data.title ??
                                        widget.data.key ??
                                        'Log',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: foreground,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.data.displayTime(),
                                    style: TextStyle(
                                      color: secondary,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (widget.onCopyTap != null)
                              IconButton(
                                tooltip: 'Copy log',
                                onPressed: widget.onCopyTap,
                                icon: Icon(
                                  Icons.copy_rounded,
                                  color: foreground,
                                ),
                              ),
                            Icon(
                              _expanded
                                  ? Icons.keyboard_arrow_up_rounded
                                  : Icons.keyboard_arrow_down_rounded,
                              color: secondary,
                            ),
                          ],
                        ),
                        if (message != null && message.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            message,
                            maxLines: _expanded ? null : 2,
                            overflow: _expanded ? null : TextOverflow.ellipsis,
                            style: TextStyle(
                              color: foreground,
                              fontSize: 14,
                              height: 1.45,
                            ),
                          ),
                        ],
                        if (_expanded && hasDetails) ...[
                          const SizedBox(height: 12),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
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
