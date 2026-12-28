package host;

import openfl.events.Event;
import openfl.media.Sound;
import openfl.media.SoundChannel;
import openfl.utils.Assets;

class AudioHost {
  static final cueChannels = ["zip4" => 1, "hey" => 1, "nokey" => 2, "zip2" => 2, "kalkanses" => 3];

  final cues: Map<String, Sound> = [];
  final channels: Map<Int, SoundChannel> = [];
  final menuMusic: Sound;
  final levelMusic: Sound;
  var musicChannel: SoundChannel;

  public function new() {
    var extension = #if html5 ".mp3" #else ".ogg" #end;
    menuMusic = Assets.getMusic("assets/audio/18" + extension);
    levelMusic = Assets.getMusic("assets/audio/level1" + extension);
    for (name in cueChannels.keys())
      cues.set(name, Assets.getSound("assets/audio/" + name + ".wav"));
  }

  function playMusic(track: Sound): Void {
    if (musicChannel != null)
      return;
    var channel = track.play();
    if (channel == null)
      return;
    musicChannel = channel;
    channel.addEventListener(Event.SOUND_COMPLETE, _ -> {
      if (musicChannel == channel) {
        musicChannel = null;
        playMusic(track);
      }
    });
  }

  public function playMenu(): Void
    playMusic(menuMusic);

  public function stopMusic(): Void {
    if (musicChannel != null)
      musicChannel.stop();
    musicChannel = null;
  }

  public function finishLevel(): Void {
    stopAll();
    playMenu();
  }

  public function stopAll(): Void {
    stopMusic();
    for (channel in channels)
      channel.stop();
    channels.clear();
  }

  public function playEvent(kind: String, value: String): Void {
    switch (kind) {
      case "music":
        if (value == "stop" || value == "restart")
          stopMusic();
        if (value != "stop")
          playMusic(levelMusic);
      case "cue":
        var index = cueChannels.get(value);
        var previous = channels.get(index);
        if (previous != null)
          previous.stop();
        var channel = cues.get(value).play();
        if (channel == null)
          channels.remove(index);
        else
          channels.set(index, channel);
      default:
    }
  }
}
