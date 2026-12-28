package game;

enum LevelEvent {
  Cue(sound: SoundCue);
  Music(command: MusicCommand);
  Video(name: String);
  StopVideo;
}

enum MusicCommand {
  Stop;
  Restart;
  Resume;
}

enum abstract SoundCue(String) {
  var JumpCycle = "zip4";
  var Fall = "hey";
  var RejectedInput = "nokey";
  var Jump = "zip2";
  var Shield = "kalkanses";
  var Soda = "teneke";

  public function assetName(): String
    return this;
}
