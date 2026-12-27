package game;

import haxe.io.Bytes;

class Utf8Util {
  public static function len(bytes: Bytes): Null<Int> {
    var count = 0;
    var i = 0;
    while (i < bytes.length) {
      var lead = bytes.get(i++);
      count++;
      if (lead < 0x80)
        continue;
      if (lead < 0xC2 || lead > 0xF4)
        return null;
      var extra = lead < 0xE0 ? 1 : lead < 0xF0 ? 2 : 3;
      if (i + extra > bytes.length)
        return null;
      var second = bytes.get(i);
      if ((lead == 0xE0 && second < 0xA0) || (lead == 0xED && second >= 0xA0) || (lead == 0xF0 && second < 0x90) || (lead == 0xF4 && second >= 0x90))
        return null;
      for (_ in 0...extra)
        if ((bytes.get(i++) & 0xC0) != 0x80)
          return null;
    }
    return count;
  }

  public static function backspaceSlice(value: String): String {
    var bytes = Bytes.ofString(value);
    if (bytes.length == 0)
      return value;
    var last = bytes.length - 1;
    while (last > 0 && (bytes.get(last) & 0xC0) == 0x80)
      last--;
    return bytes.getString(0, last);
  }
}
