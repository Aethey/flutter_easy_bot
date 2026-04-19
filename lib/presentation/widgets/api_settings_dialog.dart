import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/app_config.dart';
import '../bloc/api_settings/api_settings_bloc.dart';
import '../bloc/api_settings/api_settings_event.dart';
import '../bloc/api_settings/api_settings_state.dart';

Future<void> showApiSettingsDialog(
  BuildContext context, {
  required bool mandatory,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: !mandatory,
    builder: (_) => BlocProvider.value(
      value: context.read<ApiSettingsBloc>(),
      child: _ApiSettingsDialog(mandatory: mandatory),
    ),
  );
}

class _ApiSettingsDialog extends StatefulWidget {
  const _ApiSettingsDialog({required this.mandatory});

  final bool mandatory;

  @override
  State<_ApiSettingsDialog> createState() => _ApiSettingsDialogState();
}

class _ApiSettingsDialogState extends State<_ApiSettingsDialog> {
  late LlmProvider _provider;
  final TextEditingController _keyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _provider = context.read<ApiSettingsBloc>().state.provider;
    context.read<ApiSettingsBloc>().add(const ApiSettingsStatusCleared());
  }

  @override
  void dispose() {
    _keyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return BlocListener<ApiSettingsBloc, ApiSettingsState>(
      listenWhen: (prev, curr) => prev.successTick != curr.successTick,
      listener: (context, state) => Navigator.of(context).pop(),
      child: AlertDialog(
        title: const Text('API Configuration'),
        content: BlocBuilder<ApiSettingsBloc, ApiSettingsState>(
          builder: (context, state) {
            return SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  RadioGroup<LlmProvider>(
                    groupValue: _provider,
                    onChanged: (v) {
                      if (v != null) {
                        setState(() => _provider = v);
                      }
                    },
                    child: Column(
                      children: const [
                        RadioListTile<LlmProvider>(
                          value: LlmProvider.gemini,
                          title: Text('Gemini'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        RadioListTile<LlmProvider>(
                          value: LlmProvider.openai,
                          title: Text('GPT'),
                          contentPadding: EdgeInsets.zero,
                        ),
                        RadioListTile<LlmProvider>(
                          value: LlmProvider.deepseek,
                          title: Text('DeepSeek'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _keyController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'API Key',
                      hintText: 'Paste your API key',
                      border: const OutlineInputBorder(),
                      errorText: state.errorMessage,
                    ),
                  ),
                  if (state.isSaving) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: cs.primary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Validating key...',
                          style: TextStyle(
                            fontSize: 12,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        actions: [
          if (!widget.mandatory)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
          FilledButton(
            onPressed: () {
              context.read<ApiSettingsBloc>().add(
                    ApiSettingsSaveRequested(
                      provider: _provider,
                      apiKey: _keyController.text,
                    ),
                  );
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
