import format.ico.Data;
import format.ico.Reader;
import format.png.Writer;
import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import sys.io.File;

class ExtractIcon {
  static function main(): Void {
    var args = Sys.args();
    if (args.length != 2) {
      Sys.stderr().writeString("Usage: haxe -cp tools -lib format:3.8.0 --run ExtractIcon <input.ico> <output.png>\n");
      Sys.exit(1);
    }
    var input = args[0];
    var output = args[1];
    try {
      var ico = new Reader(new BytesInput(File.getBytes(input))).read();
      if (ico.entries.length == 0 || ico.datas.length != ico.entries.length) {
        throw "No icon entries found";
      }
      // Pick the largest frame, preferring higher color depth on ties.
      var best = 0;
      for (i in 1...ico.entries.length) {
        var a = ico.entries[i];
        var b = ico.entries[best];
        var areaA = (a.width == 0 ? 256 : a.width) * (a.height == 0 ? 256 : a.height);
        var areaB = (b.width == 0 ? 256 : b.width) * (b.height == 0 ? 256 : b.height);
        if (areaA > areaB || (areaA == areaB && a.bitCount > b.bitCount)) {
          best = i;
        }
      }
      switch (ico.datas[best]) {
        case PNG(bytes):
          File.saveBytes(output, bytes);
        case DIB(dib):
          var width = dib.width;
          var height = dib.height;
          var extracted = format.ico.Tools.extract(dib);
          // Tools.extract returns RGBA; build32BGRA expects BGRA.
          var bgra = Bytes.alloc(width * height * 4);
          for (i in 0...width * height) {
            bgra.set(i * 4, extracted[i * 4 + 2]);
            bgra.set(i * 4 + 1, extracted[i * 4 + 1]);
            bgra.set(i * 4 + 2, extracted[i * 4]);
            bgra.set(i * 4 + 3, extracted[i * 4 + 3]);
          }
          var encoded = new BytesOutput();
          new Writer(encoded).write(format.png.Tools.build32BGRA(width, height, bgra, 9));
          File.saveBytes(output, encoded.getBytes());
      }
    } catch (error:Dynamic) {
      throw 'Could not extract icon from ${input}: $error';
    }
  }
}
