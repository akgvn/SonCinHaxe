import format.png.Reader;
import format.png.Tools;
import format.png.Writer;
import haxe.io.Bytes;
import haxe.io.BytesInput;
import haxe.io.BytesOutput;
import haxe.io.Path;
import sys.FileSystem;
import sys.io.File;

class BakeMatte {
  static function main(): Void {
    var args = Sys.args();
    if (args.length != 2) {
      Sys.stderr().writeString("Usage: haxe -cp tools -lib format:3.8.0 --run BakeMatte <director-casts> <output>\n");
      Sys.exit(1);
    }
    var source = args[0];
    var target = args[1];
    bakeCast(source, target, "menu", [61, 140, 195, 196, 211, 222, 246, 341, 342, 343], [
      21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 39, 40, 46, 86, 89, 181, 182, 183, 184, 186, 187, 191, 192, 207, 221, 223, 224, 225, 226, 227, 231, 232,
      233, 234, 235, 237, 241, 244, 245, 301, 302, 303, 331, 371, 372, 373
    ]);

    var sharedMatte = [39, 41, 48, 78];
    for (member in 21...38) {
      sharedMatte.push(member);
      sharedMatte.push(member + 70);
    }
    bakeCast(source, target, "levshr", sharedMatte, [1, 325]);

    for (district in 1...8) {
      // Taksim's far backdrop uses Copy ink; both of its post sprites already have alpha.
      var matte = district == 7 ? [3] : [3, 7, 41, 42];
      var plain = district == 7 ? [112, 117, 161, 7, 41, 42] : [112, 117, 161];
      if (district == 1)
        matte = matte.concat([113, 114, 115]);
      bakeCast(source, target, 'lev$district', matte, plain);
    }
  }

  static function bakeCast(source: String, target: String, castName: String, matte: Array<Int>, plain: Array<Int>): Void {
    var input = Path.join([source, castName]);
    var output = Path.join([target, castName]);
    FileSystem.createDirectory(output);
    for (member in matte) {
      var file = Path.join([input, '$member.png']);
      try {
        var png = new Reader(new BytesInput(File.getBytes(file))).read();
        var header = Tools.getHeader(png);
        if (header.interlaced)
          throw "Interlaced PNGs are not supported";
        var pixels = Tools.extract32(png);
        applyMatte(pixels, header.width, header.height);

        var encoded = new BytesOutput();
        new Writer(encoded).write(Tools.build32BGRA(header.width, header.height, pixels, 6));
        File.saveBytes(Path.join([output, '$member.png']), encoded.getBytes());
      } catch (error:Dynamic) {
        throw 'Could not bake $file: $error';
      }
    }
    for (member in plain) {
      File.copy(Path.join([input, '$member.png']), Path.join([output, '$member.png']));
    }
  }

  static function applyMatte(pixels: Bytes, width: Int, height: Int): Void {
    var pending: Array<Int> = [];
    function visit(x: Int, y: Int): Void {
      var index = y * width + x;
      var offset = index * 4;
      if (pixels.get(offset) == 255
        && pixels.get(offset + 1) == 255
        && pixels.get(offset + 2) == 255
        && pixels.get(offset + 3) > 0) {
        pixels.fill(offset, 4, 0);
        pending.push(index);
      }
    }

    // Start at the border so white details inside a sprite keep their opacity.
    for (x in 0...width) {
      visit(x, 0);
      visit(x, height - 1);
    }
    for (y in 0...height) {
      visit(0, y);
      visit(width - 1, y);
    }
    while (pending.length > 0) {
      var index = pending.pop();
      var x = index % width;
      var y = Std.int(index / width);
      if (x > 0)
        visit(x - 1, y);
      if (x + 1 < width)
        visit(x + 1, y);
      if (y > 0)
        visit(x, y - 1);
      if (y + 1 < height)
        visit(x, y + 1);
    }
  }
}
