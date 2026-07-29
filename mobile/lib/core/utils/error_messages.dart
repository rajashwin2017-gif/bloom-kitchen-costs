import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../data/repositories/auth_repository.dart';

/// Turns a caught exception into short, human-readable text safe to put in a
/// snackbar. Without this, Postgrest/Auth exceptions render their raw
/// `toString()` (e.g. `PostgrestException(message: ..., code: 23505, ...)`)
/// straight into the UI.
String friendlyErrorMessage(Object error) {
  if (error is PostgrestException) {
    switch (error.code) {
      case '23505':
        return 'That already exists.';
      case '23503':
        return 'This is still linked to other data, so it can\'t be changed.';
      case '42501':
      case 'PGRST301':
        return 'You don\'t have permission to do that. Try signing in again.';
    }
    return error.message.isNotEmpty ? error.message : 'The server rejected that request.';
  }
  if (error is AuthException) return error.message;
  if (error is AuthFailure) return error.message;
  if (error is SocketException || error is TimeoutException) {
    return 'No internet connection. Check your network and try again.';
  }
  return 'Something went wrong. Please try again.';
}
