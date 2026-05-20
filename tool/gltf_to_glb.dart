import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Minimal glTF (separate .bin) -> .glb converter.
/// Embeds the .bin buffer into a single GLB file so the model can be loaded
/// without any relative resource fetches (works around the model_viewer_plus
/// proxy bug on Android with multi-file glTF).
void main(List<String> args) {
  final pairs = <List<String>>[
    ['assets/3d/body/scene.gltf', 'assets/3d/body/scene.bin', 'assets/3d/body/scene.glb'],
    ['assets/3d/female_body/scene.gltf', 'assets/3d/female_body/scene.bin', 'assets/3d/female_body/scene.glb'],
  ];

  for (final pair in pairs) {
    final gltfPath = pair[0];
    final binPath = pair[1];
    final glbPath = pair[2];

    final gltfFile = File(gltfPath);
    final binFile = File(binPath);
    if (!gltfFile.existsSync()) {
      stderr.writeln('Missing: $gltfPath');
      continue;
    }
    if (!binFile.existsSync()) {
      stderr.writeln('Missing: $binPath');
      continue;
    }

    final gltfJson = jsonDecode(gltfFile.readAsStringSync()) as Map<String, dynamic>;
    final binBytes = binFile.readAsBytesSync();

    final buffers = (gltfJson['buffers'] as List).cast<Map<String, dynamic>>();
    if (buffers.isEmpty) {
      stderr.writeln('No buffers in $gltfPath');
      continue;
    }
    buffers[0].remove('uri');
    buffers[0]['byteLength'] = binBytes.length;

    final jsonBytesRaw = utf8.encode(jsonEncode(gltfJson));
    final jsonPad = (4 - (jsonBytesRaw.length % 4)) % 4;
    final jsonBytes = Uint8List(jsonBytesRaw.length + jsonPad);
    jsonBytes.setRange(0, jsonBytesRaw.length, jsonBytesRaw);
    for (var i = jsonBytesRaw.length; i < jsonBytes.length; i++) {
      jsonBytes[i] = 0x20;
    }

    final binPad = (4 - (binBytes.length % 4)) % 4;
    final binChunkData = Uint8List(binBytes.length + binPad);
    binChunkData.setRange(0, binBytes.length, binBytes);

    final totalLength = 12 + 8 + jsonBytes.length + 8 + binChunkData.length;
    final glb = ByteData(totalLength);
    var offset = 0;

    glb.setUint32(offset, 0x46546C67, Endian.little); offset += 4;
    glb.setUint32(offset, 2, Endian.little); offset += 4;
    glb.setUint32(offset, totalLength, Endian.little); offset += 4;

    glb.setUint32(offset, jsonBytes.length, Endian.little); offset += 4;
    glb.setUint32(offset, 0x4E4F534A, Endian.little); offset += 4;
    for (var i = 0; i < jsonBytes.length; i++) {
      glb.setUint8(offset + i, jsonBytes[i]);
    }
    offset += jsonBytes.length;

    glb.setUint32(offset, binChunkData.length, Endian.little); offset += 4;
    glb.setUint32(offset, 0x004E4942, Endian.little); offset += 4;
    for (var i = 0; i < binChunkData.length; i++) {
      glb.setUint8(offset + i, binChunkData[i]);
    }

    File(glbPath).writeAsBytesSync(glb.buffer.asUint8List());
    stdout.writeln('Wrote $glbPath (${glb.lengthInBytes} bytes)');
  }
}
