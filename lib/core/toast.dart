import 'package:flutter/material.dart';

final messengerKey = GlobalKey<ScaffoldMessengerState>();

void showToast({required String message}) {
  messengerKey.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
