enum AppErrorKind { noConnection, timeout, server }

class AppError implements Exception {
  const AppError(this.kind);

  final AppErrorKind kind;

  String get message => switch (kind) {
        AppErrorKind.noConnection =>
          "You're offline. Check your connection and try again.",
        AppErrorKind.timeout =>
          'MealMate is taking too long to respond. Try again.',
        AppErrorKind.server => 'Something went wrong loading meals. Try again.',
      };

  @override
  String toString() => 'AppError($kind)';
}
