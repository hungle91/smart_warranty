import '../../../core/env.dart';

typedef DeviceDetails = ({String model, String android});

Uri feedbackUri({required String subject, required List<String> lines}) {
  final body = '\n\n---\n${lines.join('\n')}\n';
  return Uri.parse(
    'mailto:${Env.supportEmail}'
    '?subject=${Uri.encodeComponent(subject)}'
    '&body=${Uri.encodeComponent(body)}',
  );
}
