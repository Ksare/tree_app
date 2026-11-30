import 'dart:convert';
import 'dart:js_interop';
import 'package:web/web.dart' as web;

Future<bool> exportDataPlatform(String json, String filename) async {
  try {
    final bytes = utf8.encode(json);
    final jsArray = bytes.toJS;
    final blob = web.Blob([jsArray].toJS,
        web.BlobPropertyBag(type: 'application/json'));
    final url = web.URL.createObjectURL(blob);
    final anchor = web.document.createElement('a') as web.HTMLAnchorElement
      ..href = url
      ..download = filename;
    web.document.body!.append(anchor);
    anchor.click();
    anchor.remove();
    web.URL.revokeObjectURL(url);
    return true;
  } catch (_) {
    return false;
  }
}
