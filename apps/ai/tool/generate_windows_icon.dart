// Generate Windows ICO from PNG
// Usage: dart run tool/generate_windows_icon.dart

import 'dart:developer';
import 'dart:io';
import 'dart:typed_data';

void main() {
  final pngPath = 'assets/icons/icon.png';
  final icoPath = 'windows/runner/resources/app_icon.ico';

  final pngBytes = File(pngPath).readAsBytesSync();

  if (pngBytes.isEmpty) {
    log('Error: PNG file is empty');
    exit(1);
  }

  // Create ICO file with a single 256x256 PNG entry
  final ico = createIco(pngBytes);
  File(icoPath).writeAsBytesSync(ico);
  log('Windows ICO generated: $icoPath (${ico.length} bytes)');
}

Uint8List createIco(Uint8List pngData) {
  // ICO header
  final header = ByteData(6)
    ..setInt16(0, 0, Endian.little) // reserved
    ..setInt16(2, 1, Endian.little) // type: ICO
    ..setInt16(4, 1, Endian.little); // count: 1 image

  // Directory entry
  final entry = ByteData(16)
    ..setUint8(0, 0) // width: 0 means 256
    ..setUint8(1, 0) // height: 0 means 256
    ..setUint8(2, 0) // color palette
    ..setUint8(3, 0) // reserved
    ..setInt16(4, 1, Endian.little) // color planes
    ..setInt16(6, 32, Endian.little) // bits per pixel
    ..setInt32(8, pngData.length, Endian.little) // size of image data
    ..setInt32(12, 22, Endian.little); // offset from beginning of file

  // Combine: header + entry + png data
  final ico = Uint8List(6 + 16 + pngData.length);
  ico.setAll(0, header.buffer.asUint8List());
  ico.setAll(6, entry.buffer.asUint8List());
  ico.setAll(22, pngData);

  return ico;
}