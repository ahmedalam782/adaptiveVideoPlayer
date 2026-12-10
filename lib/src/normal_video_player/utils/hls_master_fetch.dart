export 'hls_master_fetch_stub.dart'
    if (dart.library.js_interop) 'hls_master_fetch_web.dart'
    if (dart.library.io) 'hls_master_fetch_io.dart';
