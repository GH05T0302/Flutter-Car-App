import 'package:flutter/material.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showToast({required String message}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

/// Shows [message] with an Undo button; completes with true if Undo was tapped.
Future<bool> showUndo(String message) async {
  final m = messengerKey.currentState;
  if (m == null) return false;
  m.hideCurrentSnackBar();
  final reason = await m
      .showSnackBar(SnackBar(
        content: Text(message),
        persist: false,
        action: SnackBarAction(label: 'Undo', onPressed: () {}),
      ))
      .closed;
  return reason == SnackBarClosedReason.action;
}
