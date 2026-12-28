package host;

import lime.media.VideoFrame;
import lime.media.VideoSource;
import openfl.display.Bitmap;
import openfl.display.BitmapData;
import openfl.display.Sprite;
#if html5
import js.Browser;
import js.html.CanvasRenderingContext2D;
#else
import haxe.io.Path;
import lime.system.System;
import lime.utils.ArrayBuffer;
import openfl.geom.Rectangle;
import openfl.utils.ByteArray;
#end

class CutscenePlayer extends Sprite {
  static inline var videoWidth = 800;
  static inline var videoHeight = 450;

  final frame = new VideoFrame();
  final surface: BitmapData;
  var source: Null<VideoSource>;
  var failed = false;

  #if html5
  final context: CanvasRenderingContext2D;
  #else
  final pixelBounds = new Rectangle(0, 0, videoWidth, videoHeight);
  var frameBuffer: ArrayBuffer;
  var pixels: ByteArray;
  #end

  public var isPlaying(get, never): Bool;

  function get_isPlaying(): Bool
    return source != null && !failed && source.playing;

  public function new() {
    super();
    #if html5
    var canvas = Browser.document.createCanvasElement();
    canvas.width = videoWidth;
    canvas.height = videoHeight;
    context = canvas.getContext2d();
    surface = BitmapData.fromCanvas(canvas, false);
    #else
    surface = new BitmapData(videoWidth, videoHeight, false);
    #end
    addChild(new Bitmap(surface, null, true));
    y = 75;
    visible = false;
    mouseEnabled = mouseChildren = false;
  }

  public function playNew(name: String): Void {
    stop();
    var path = 'assets/video/$name.mp4';
    #if sys
    path = Path.join([System.applicationDirectory, path]);
    if (!sys.FileSystem.exists(path))
      return;
    #end
    var next = new VideoSource();
    source = next;
    next.onError.add(message -> {
      if (source == next) {
        trace(message);
        failed = true;
      }
    });
    if (!next.open(path, ARGB) #if sys || !next.hasVideo #end) {
      trace('Cannot open cutscene: $path');
      stop();
      return;
    }
    update(); // Display the first frame as soon as it is available.
    if (source == next)
      next.play();
  }

  public function update(): Void {
    if (source == null)
      return;
    if (failed) {
      stop();
      return;
    }
    if (!source.readFrame(frame))
      return;
    #if html5
    context.drawImage(cast frame.src, 0, 0, videoWidth, videoHeight);
    // The canvas is the bitmap's backing image. Publish the new pixels to WebGL.
    surface.image.dirty = true;
    surface.image.version++;
    #else
    if (frame.width != videoWidth || frame.height != videoHeight) {
      trace('Unexpected cutscene dimensions: ${frame.width}×${frame.height}');
      stop();
      return;
    }
    if (pixels == null || frameBuffer != frame.data.buffer) {
      frameBuffer = frame.data.buffer;
      pixels = ByteArray.fromArrayBuffer(frameBuffer);
      pixels.endian = BIG_ENDIAN;
    }
    pixels.position = frame.data.byteOffset;
    surface.setPixels(pixelBounds, pixels);
    #end
    visible = true;
  }

  public function pause(): Void {
    if (source != null)
      source.pause();
  }

  public function resume(): Void {
    if (source != null && !failed)
      source.play();
  }

  public function stop(): Void {
    var current = source;
    source = null;
    failed = false;
    visible = false;
    frame.src = null;
    if (current != null)
      current.dispose();
  }
}
