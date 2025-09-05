// lib/core/errors/failures_extended.dart

import 'failures.dart';

/// Failure pour les erreurs inattendues
class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message, [super.stackTrace]);

  @override
  String toString() => 'UnexpectedFailure: $message';
}
