import 'package:flutter/material.dart';

enum MessageType { text, actionChoices, formField, loading, result }

class ActionChoice {
  final String id;
  final String label;
  final String subtitle;
  final IconData icon;
  final Color color;

  const ActionChoice({
    required this.id,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

class FormFieldData {
  final String prompt;
  final String fieldKey;
  final String? hintText;
  final bool isOptional;
  final List<String>? options;

  const FormFieldData({
    required this.prompt,
    required this.fieldKey,
    this.hintText,
    this.isOptional = false,
    this.options,
  });
}

class ResultData {
  final bool isSuccess;
  final String title;
  final String message;
  final List<String>? details;

  const ResultData({
    required this.isSuccess,
    required this.title,
    required this.message,
    this.details,
  });
}

class ChatMessage {
  final bool isUser;
  final MessageType type;
  final String? text;
  final List<ActionChoice>? actionChoices;
  final FormFieldData? formField;
  final ResultData? result;
  final String? flowId;

  const ChatMessage({
    this.isUser = false,
    this.type = MessageType.text,
    this.text,
    this.actionChoices,
    this.formField,
    this.result,
    this.flowId,
  });

  factory ChatMessage.text(String text, {bool isUser = false, String? flowId}) {
    return ChatMessage(
      isUser: isUser,
      type: MessageType.text,
      text: text,
      flowId: flowId,
    );
  }

  factory ChatMessage.actionChoices({
    required String text,
    required List<ActionChoice> choices,
    String? flowId,
  }) {
    return ChatMessage(
      type: MessageType.actionChoices,
      text: text,
      actionChoices: choices,
      flowId: flowId,
    );
  }

  factory ChatMessage.formField({
    required String prompt,
    required String fieldKey,
    String? hintText,
    bool isOptional = false,
    List<String>? options,
    String? flowId,
  }) {
    return ChatMessage(
      type: MessageType.formField,
      formField: FormFieldData(
        prompt: prompt,
        fieldKey: fieldKey,
        hintText: hintText,
        isOptional: isOptional,
        options: options,
      ),
      flowId: flowId,
    );
  }

  factory ChatMessage.loading(String text, {String? flowId}) {
    return ChatMessage(
      type: MessageType.loading,
      text: text,
      flowId: flowId,
    );
  }

  factory ChatMessage.result({
    required bool isSuccess,
    required String title,
    required String message,
    List<String>? details,
    String? flowId,
  }) {
    return ChatMessage(
      type: MessageType.result,
      result: ResultData(
        isSuccess: isSuccess,
        title: title,
        message: message,
        details: details,
      ),
      flowId: flowId,
    );
  }
}
