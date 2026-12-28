package view;

import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.Sprite;
import openfl.text.TextField;
import openfl.text.TextFormat;
import openfl.text.TextFormatAlign;
import openfl.utils.Assets;

private class DrawSlot extends Sprite {
  public var bitmap: Bitmap;
  public var label: TextField;
  public var format: TextFormat;

  public function new() {
    super();
  }
}

class ScoreView extends Sprite {
  static final font = "assets/fonts/AtkinsonHyperlegible-Regular.ttf";
  static final artCache: Map<String, BitmapData> = [];
  static final formats: Map<String, TextFormat> = [];

  final slots: Array<DrawSlot> = [];
  var used = 0;

  public function new() {
    super();
    mouseEnabled = false;
    mouseChildren = false;
  }

  public function begin(): Void
    used = 0;

  public function end(): Void {
    for (i in used...slots.length)
      slots[i].visible = false;
  }

  function nextSlot(): DrawSlot {
    if (used == slots.length) {
      var slot = new DrawSlot();
      slots.push(slot);
      addChild(slot);
    }
    var slot = slots[used++];
    slot.visible = true;
    slot.x = slot.y = slot.rotation = 0;
    slot.graphics.clear();
    if (slot.bitmap != null)
      slot.bitmap.visible = false;
    if (slot.label != null)
      slot.label.visible = false;
    return slot;
  }

  function bitmap(castName: String, member: Int, x: Float, y: Float, regX = 0, regY = 0, alpha = 1.0, width: Null<Int> = null, height: Null<Int> = null,
      rotation = 0): Void {
    var key = 'assets/casts/$castName/$member.png';
    var data = artCache.get(key);
    if (data == null) {
      data = Assets.getBitmapData(key);
      if (data == null)
        throw 'Missing cast member: $key';
      artCache.set(key, data);
    }
    var slot = nextSlot();
    slot.x = x;
    slot.y = y;
    slot.rotation = rotation;
    if (slot.bitmap == null) {
      slot.bitmap = new Bitmap(null, null, true);
      slot.addChild(slot.bitmap);
    }
    var image = slot.bitmap;
    if (image.bitmapData != data)
      image.bitmapData = data;
    image.visible = true;
    image.alpha = alpha;
    image.scaleX = width == null ? 1 : width / data.width;
    image.scaleY = height == null ? 1 : height / data.height;
    image.x = -regX * image.scaleX;
    image.y = -regY * image.scaleY;
  }

  public function box(x: Float, y: Float, width: Float, height: Float, color: Int, alpha: Float, radius = 0): Void {
    var shape = nextSlot().graphics;
    shape.beginFill(color, alpha);
    if (radius == 0)
      shape.drawRect(x, y, width, height);
    else
      shape.drawRoundRect(x, y, width, height, 2 * radius, 2 * radius);
    shape.endFill();
  }

  public function text(value: String, x: Float, y: Float, width = 800, size = 22, align: TextFormatAlign = LEFT, color = 0xFFFFFF, wrap = false): Void {
    var slot = nextSlot();
    if (slot.label == null) {
      slot.label = new TextField();
      slot.label.selectable = false;
      slot.label.embedFonts = true;
      slot.addChild(slot.label);
    }
    var key = '$size:$align:$color';
    var format = formats.get(key);
    if (format == null) {
      format = new TextFormat(Assets.getFont(font).fontName, size, color, null, null, null, null, null, align);
      formats.set(key, format);
    }
    var field = slot.label;
    field.visible = true;
    field.x = x - 2;
    field.y = y - 2;
    field.width = width + 4;
    field.height = wrap ? size * 3 + 4 : size * 1.4 + 4;
    field.multiline = wrap;
    field.wordWrap = wrap;
    if (slot.format != format) {
      field.defaultTextFormat = format;
      slot.format = format;
      field.text = value;
    } else if (field.text != value) {
      field.text = value;
    }
  }
}
