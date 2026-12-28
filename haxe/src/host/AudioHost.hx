package host;

import game.LevelEvent.MusicCommand;
import game.LevelEvent.SoundCue;
import openfl.events.Event;
import openfl.media.Sound;
import openfl.media.SoundChannel;
import openfl.utils.Assets;

class AudioHost {
  static final cueChannels: Map<SoundCue, Int> = [
    SoundCue.JumpCycle => 1,
    SoundCue.Fall => 1,
    SoundCue.RejectedInput => 2,
    SoundCue.Jump => 2,
    SoundCue.Shield => 3,
    SoundCue.Soda => 5
  ];
  static inline var extension = #if html5 ".mp3" #else ".ogg" #end;

  final cues: Map<SoundCue, Sound> = [];
  final channels: Map<Int, SoundChannel> = [];
  final menuMusic: Sound;
  var levelMusic: Sound;
  var musicChannel: SoundChannel;

  public function new() {
    menuMusic = Assets.getMusic("assets/audio/18" + extension);
    for (cue in cueChannels.keys())
      cues.set(cue, Assets.getSound("assets/audio/" + cue.assetName() + ".wav"));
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

  public function prepareLevel(number: Int): Void {
    stopMusic();
    levelMusic = Assets.getMusic('assets/audio/level$number' + extension);
  }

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

  public function playLevelMusic(command: MusicCommand): Void {
    if (command == Stop || command == Restart)
      stopMusic();
    if (command != Stop)
      playMusic(levelMusic);
  }

  public function playCue(cue: SoundCue): Void {
    var index = cueChannels.get(cue);
    var previous = channels.get(index);
    if (previous != null)
      previous.stop();
    var channel = cues.get(cue).play();
    if (channel == null)
      channels.remove(index);
    else
      channels.set(index, channel);
  }
}
