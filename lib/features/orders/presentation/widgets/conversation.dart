import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bottom_action.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_chip.dart';
import '../../../../core/widgets/app_icon.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../domain/order.dart';

/// Mensajes con la barra para escribir. La usan Preguntas (14) y Chat (17).
class Conversation extends StatefulWidget {
  const Conversation({
    super.key,
    required this.messages,
    required this.hint,
    required this.quickReplies,
    required this.onSend,
    required this.emptyText,
    this.footnote,
    this.errorOf,
  });

  final List<ChatMessage> messages;
  final String hint;
  final List<String> quickReplies;
  final ValueChanged<String> onSend;
  final String emptyText;
  final String? footnote;

  /// Mensaje si el texto no se puede enviar.
  final String? Function(String text)? errorOf;

  @override
  State<Conversation> createState() => _ConversationState();
}

class _ConversationState extends State<Conversation> {
  final _text = TextEditingController();
  final _scroll = ScrollController();
  String? _error;

  @override
  void didUpdateWidget(Conversation old) {
    super.didUpdateWidget(old);
    if (widget.messages.length > old.messages.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scroll.hasClients) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isEmpty) return;
    // Se deja escrito para poder corregirlo.
    setState(() => _error = widget.errorOf?.call(text));
    if (_error != null) return;
    _text.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(18, 4, 18, 12),
            itemCount: widget.messages.length + 1,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) => i == 0
                ? Text(
                    widget.messages.isEmpty ? widget.emptyText : 'Hoy',
                    textAlign: TextAlign.center,
                    style: AppText.note.copyWith(fontSize: 11),
                  )
                : _Bubble(widget.messages[i - 1]),
          ),
        ),
        AppBottomAction(
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final reply in widget.quickReplies)
                  AppChip(
                    reply,
                    small: true,
                    onTap: () => widget.onSend(reply),
                  ),
              ],
            ),
            Row(
              spacing: 8,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _text,
                    semanticLabel: widget.hint,
                    hint: widget.hint,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                  ),
                ),
                AppButton(
                  label: 'Enviar',
                  icon: AppIcons.enviar,
                  small: true,
                  expand: false,
                  onPressed: _send,
                ),
              ],
            ),
            if (_error ?? widget.footnote case final note?)
              Semantics(
                liveRegion: _error != null,
                child: Text(
                  note,
                  textAlign: TextAlign.center,
                  style: AppText.note.copyWith(
                    fontSize: 11,
                    color: _error == null ? null : AppColors.error,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.message);

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final mine = message.mine;

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 290),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: mine ? AppColors.brand : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: mine ? AppColors.brand : AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 2,
          children: [
            Text(
              message.text,
              style: AppText.body(
                13,
                height: 1.4,
                color: mine ? AppColors.onBrand : AppColors.text,
              ),
            ),
            Text(
              formatTime(message.time),
              style: AppText.note.copyWith(
                fontSize: 11,
                color: mine ? AppColors.onBrandSoft : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
