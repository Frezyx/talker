import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/talker_flutter.dart';

class TalkerViewAppBar extends StatelessWidget {
  const TalkerViewAppBar({
    super.key,
    required this.title,
    required this.leading,
    required this.talker,
    required this.talkerTheme,
    required this.onMonitorTap,
    required this.onSettingsTap,
    required this.onActionsTap,
  });

  final String? title;
  final Widget? leading;
  final Talker talker;
  final TalkerScreenTheme talkerTheme;
  final VoidCallback onMonitorTap;
  final VoidCallback onSettingsTap;
  final VoidCallback onActionsTap;

  @override
  Widget build(BuildContext context) {
    const height = 48.0;
    final foreground = talkerTheme.textColor;
    return SizedBox(
      height: height + MediaQuery.paddingOf(context).top,
      child: AppBar(
        toolbarHeight: height,
        backgroundColor: talkerTheme.backgroundColor,
        foregroundColor: foreground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: leading,
        leadingWidth: 44,
        titleSpacing: 12,
        centerTitle: false,
        title: title == null
            ? null
            : Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: foreground,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
        actions: [
          _MonitorButton(
            talker: talker,
            onPressed: onMonitorTap,
            talkerTheme: talkerTheme,
          ),
          IconButton(
            tooltip: 'Log settings',
            onPressed: onSettingsTap,
            icon: Icon(Icons.tune_rounded, size: 20, color: foreground),
          ),
          IconButton(
            tooltip: 'More log actions',
            onPressed: onActionsTap,
            icon: Icon(Icons.more_horiz_rounded, size: 22, color: foreground),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _MonitorButton extends StatelessWidget {
  const _MonitorButton({
    Key? key,
    required this.talker,
    required this.onPressed,
    required this.talkerTheme,
  }) : super(key: key);

  final Talker talker;
  final TalkerScreenTheme talkerTheme;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TalkerBuilder(
      talker: talker,
      builder: (context, data) {
        final haveErrors = data
            .where((e) => e is TalkerError || e is TalkerException)
            .isNotEmpty;
        return Stack(
          children: [
            Center(
              child: IconButton(
                tooltip: 'Open log monitor',
                onPressed: onPressed,
                icon: Icon(
                  Icons.monitor_heart_outlined,
                  size: 20,
                  color: talkerTheme.textColor,
                ),
              ),
            ),
            if (haveErrors)
              Positioned(
                right: 6,
                top: 8,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  height: 7,
                  width: 7,
                ),
              ),
          ],
        );
      },
    );
  }
}
