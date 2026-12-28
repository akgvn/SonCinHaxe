package game;

enum MenuAction {
  Open(screen: MenuScreen);
  ChangeDifficulty(mode: Difficulty);
  SelectProfile(index: Int);
  ReplayIntro;
  Quit;
  Help;
  Back;
  Play;
  Restart;
  Erase;
  ToggleLaugh;
  Record;
}
