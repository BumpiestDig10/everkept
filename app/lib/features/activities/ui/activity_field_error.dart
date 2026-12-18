import 'package:material_ui/material_ui.dart';

/// The red error line under a form field; nothing when [text] is `null`.
class ActivityFieldError extends StatelessWidget {
  /// Creates the line for [text].
  const ActivityFieldError(this.text, {super.key});

  /// The message, or `null`.
  final String? text;

  @override
  Widget build(BuildContext context) {
    final message = text;
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        message,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
