enum LibraryErrorCode {
  invalidDraft,
  invalidPdf,
  invalidCover,
  fileTooLarge,
  sourceMissing,
  saveFailed,
  notFound,
  passwordTooShort,
  notInitialized,
  exportFailed,
}

class LibraryException implements Exception {
  const LibraryException(this.code, [this.cause]);

  final LibraryErrorCode code;
  final Object? cause;

  @override
  String toString() => 'LibraryException(${code.name})';
}
