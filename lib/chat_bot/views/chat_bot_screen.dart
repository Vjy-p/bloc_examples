import 'package:bloc_examples/chat_bot/bloc/chat_bot_bloc.dart';
import 'package:bloc_examples/chat_bot/bloc/chat_bot_event.dart';
import 'package:bloc_examples/chat_bot/bloc/chat_bot_state.dart';
import 'package:bloc_examples/chat_bot/models/chat_model.dart';
import 'package:bloc_examples/utils/theme/colors.dart';
import 'package:bloc_examples/utils/widgets/aurora_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class ChatBotScreen extends StatelessWidget {
  const ChatBotScreen({super.key});
  static final TextEditingController textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AuroraScaffold(
      isSecondary: true,
      title: "NEURAL SUPPORT",
      child: Column(
        children: [
          Expanded(
            child: BlocBuilder<ChatBotBloc, ChatBotState>(
              builder: (context, state) {
                return ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final msg = state.messages[index];
                    final isUser = msg.role == ChatRole.user;
                    return Container(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: isUser
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          if (msg.image != null)
                            ClipRRect(
                              borderRadius: BorderRadiusGeometry.circular(12),
                              child: Image.file(msg.image!, width: 150),
                            ),
                          if (msg.text.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? AppColors.cyan.withValues(alpha: .12)
                                    : Colors.white.withValues(alpha: .045),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.text.withValues(
                                      alpha: 0.01,
                                    ),
                                    offset: const Offset(1, 2),
                                    blurRadius: 1,
                                    spreadRadius: 0,
                                  ),
                                ],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: MarkdownBody(data: msg.text),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Image Preview & Loading Indicator
          BlocBuilder<ChatBotBloc, ChatBotState>(
            builder: (context, state) {
              return Column(
                children: [
                  if (state.isLoading) const LinearProgressIndicator(),
                  if (state.selectedImage != null)
                    ClipRRect(
                      borderRadius: BorderRadiusGeometry.circular(12),
                      child: Stack(
                        children: [
                          Image.file(
                            state.selectedImage!,
                            height: 100,
                            fit: BoxFit.contain,
                          ),
                          IconButton(
                            style: const ButtonStyle(
                              shape: WidgetStatePropertyAll(CircleBorder()),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            onPressed: () {
                              context.read<ChatBotBloc>().add(
                                RemoveImageEvent(),
                              );
                            },
                            icon: const Icon(
                              Icons.remove_circle,
                              color: AppColors.danger,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              );
            },
          ),

          // Input Area
          SafeArea(
            top: false,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.muted),
                color: AppColors.muted,
              ),
              margin: const EdgeInsets.symmetric(horizontal: 12),
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.image_outlined),
                    onPressed: () =>
                        context.read<ChatBotBloc>().add(PickImageEvent()),
                  ),
                  Expanded(
                    child: TextField(
                      controller: textController,
                      minLines: 1,
                      maxLines: 5,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        enabled: true,
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.background,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        disabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Colors.transparent,
                          ),
                        ),
                      ),
                    ),
                  ),
                  BlocBuilder<ChatBotBloc, ChatBotState>(
                    builder: (context, state) {
                      return IconButton(
                        icon: const Icon(Icons.send),
                        onPressed: state.isLoading
                            ? null
                            : () {
                                context.read<ChatBotBloc>().add(
                                  SendMessageEvent(
                                    textController.text,
                                    state.selectedImage,
                                  ),
                                );
                                textController.clear();
                              },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
