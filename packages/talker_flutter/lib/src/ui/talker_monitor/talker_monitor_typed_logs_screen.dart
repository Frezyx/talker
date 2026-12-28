import 'package:material_ui/material_ui.dart';
import 'package:talker_flutter/src/utils/copy_to_clipboard.dart';
import 'package:talker_flutter/talker_flutter.dart';

class TalkerMonitorTypedLogsScreen extends StatelessWidget {
  const TalkerMonitorTypedLogsScreen({
    Key? key,
    required this.exceptions,
    required this.theme,
    required this.typeName,
  }) : super(key: key);

  final String typeName;
  final TalkerScreenTheme theme;
  final List<TalkerData> exceptions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: theme.backgroundColor,
      appBar: AppBar(title: Text('Talker Monitor $typeName')),
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(child: SizedBox(height: 10)),
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final data = exceptions[index];
              return TalkerDataCard(
                data: data,
                onCopyTap: () => _copyTalkerDataItemText(context, data),
                color: data.getFlutterColor(theme),
                backgroundColor: theme.cardColor,
              );
            }, childCount: exceptions.length),
          ),
        ],
      ),
    );
  }

  void _copyTalkerDataItemText(BuildContext context, TalkerData data) {
    copyToClipboard(
      context,
      data.generateTextMessage(),
      success: 'Log item is copied in clipboard',
      failure: 'Could not copy the log item, it may be too large',
    );
  }
}
