import 'dart:io';

import 'package:path/path.dart' as p;

import '../models/library_exception.dart';

const int maxPdfBytes = 160 * 1024 * 1024;
const int maxCoverBytes = 12 * 1024 * 1024;

Future<void> validatePdfSource(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw const LibraryException(LibraryErrorCode.sourceMissing);
  }
  final size = await file.length();
  if (size > maxPdfBytes) {
    throw const LibraryException(LibraryErrorCode.fileTooLarge);
  }
  if (size < 5) {
    throw const LibraryException(LibraryErrorCode.invalidPdf);
  }
  final handle = await file.open();
  try {
    final header = await handle.read(5);
    if (String.fromCharCodes(header) != '%PDF-') {
      throw const LibraryException(LibraryErrorCode.invalidPdf);
    }
  } finally {
    await handle.close();
  }
}

Future<String> validateCoverSource(String path) async {
  final file = File(path);
  if (!await file.exists()) {
    throw const LibraryException(LibraryErrorCode.sourceMissing);
  }
  final size = await file.length();
  if (size > maxCoverBytes) {
    throw const LibraryException(LibraryErrorCode.fileTooLarge);
  }
  final extension = p.extension(path).toLowerCase();
  String normalized;
  switch (extension) {
    case '.jpg':
    case '.jpeg':
      normalized = 'jpg';
      break;
    case '.png':
      normalized = 'png';
      break;
    case '.webp':
      normalized = 'webp';
      break;
    default:
      throw const LibraryException(LibraryErrorCode.invalidCover);
  }
  final handle = await file.open();
  try {
    final header = await handle.read(12);
    final valid = switch (normalized) {
      'jpg' => header.length >= 3 &&
          header[0] == 0xFF &&
          header[1] == 0xD8 &&
          header[2] == 0xFF,
      'png' => header.length >= 8 &&
          header[0] == 0x89 &&
          header[1] == 0x50 &&
          header[2] == 0x4E &&
          header[3] == 0x47 &&
          header[4] == 0x0D &&
          header[5] == 0x0A &&
          header[6] == 0x1A &&
          header[7] == 0x0A,
      'webp' => header.length >= 12 &&
          header[0] == 0x52 &&
          header[1] == 0x49 &&
          header[2] == 0x46 &&
          header[3] == 0x46 &&
          header[8] == 0x57 &&
          header[9] == 0x45 &&
          header[10] == 0x42 &&
          header[11] == 0x50,
      _ => false,
    };
    if (!valid) {
      throw const LibraryException(LibraryErrorCode.invalidCover);
    }
    return normalized;
  } finally {
    await handle.close();
  }
}
