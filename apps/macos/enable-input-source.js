// Enables an input source through the Text Input Sources API, the same call
// System Settings makes. Writing AppleEnabledInputSources with `defaults` is not
// picked up by the running input-source server.
// Usage: osascript -l JavaScript enable-input-source.js <input-source-id>
ObjC.import('Carbon');

function run(argv) {
  var wanted = argv[0];
  var list = ObjC.castRefToObject($.TISCreateInputSourceList($(), true));
  for (var i = 0; i < list.count; i++) {
    var src = list.objectAtIndex(i);
    var id = ObjC.castRefToObject($.TISGetInputSourceProperty(src, $.kTISPropertyInputSourceID)).js;
    if (id === wanted) {
      var status = $.TISEnableInputSource(src);
      if (status !== 0) throw new Error('TISEnableInputSource failed (' + status + '): ' + wanted);
      return;
    }
  }
  throw new Error('input source not found: ' + wanted);
}
