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

/// Runs a data call and reports failure instead of throwing into the UI.
/// Returns true on success so forms only close once the data is saved.
Future<bool> runAction(Future<void> Function() action, {String? done}) async {
  try {
    await action();
    if (done != null) showToast(message: done);
    return true;
  } catch (e) {
    showToast(
        message: "That didn't save. Check your connection and try again.");
    debugPrint('Action failed: $e');
    return false;
  }
}
