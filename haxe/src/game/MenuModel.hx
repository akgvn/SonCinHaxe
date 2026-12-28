package game;

import haxe.io.Bytes;
import haxe.io.BytesBuffer;

typedef Store = {
  read: String -> Null<String>,
  write: String -> String -> Void
}

typedef Player = {
  var name: String;
  var nextLevel: Int;
  var lives: Int;
  var mode: Difficulty;
  var scores: Map<Int, Int>;
}

typedef ScoreEntry = {name: String, points: Int}
typedef LevelResultData = {number: Int, bonus: Int, canlar: Int, result: LevelOutcome, flawlessBonus: Int}

class MenuButton {
  public final action: MenuAction;
  public final x: Int;
  public final y: Int;

  final w: Int;
  final h: Int;

  public function new(action: MenuAction, x: Int, y: Int, w: Int, h: Int) {
    this.action = action;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
  }

  public function contains(x: Float, y: Float): Bool
    return x >= this.x && x < this.x + w && y >= this.y && y < this.y + h;
}

class MenuModel {
  static inline var savePath = "menu-players.tsv";
  public static final mainButtons = [
    new MenuButton(Open(Start), 598, 29, 130, 55),
    new MenuButton(Open(Players), 584, 106, 148, 54),
    new MenuButton(Open(Credits), 601, 173, 128, 57),
    new MenuButton(ReplayIntro, 570, 235, 159, 64),
    new MenuButton(Quit, 613, 306, 118, 55),
    new MenuButton(Open(Scores), 17, 501, 150, 94),
    new MenuButton(Open(Rules), 744, 410, 50, 50),
    new MenuButton(Open(Surprise), 744, 477, 50, 50),
    new MenuButton(Help, 743, 542, 50, 50)
  ];
  public static final levelRows = [102, 168, 236, 305, 373, 441, 510];
  static final continueButton = new MenuButton(Back, 70, 38, 95, 55);
  static final eraseButton = new MenuButton(Erase, 70, 115, 95, 55);
  static final profileHelp = new MenuButton(Help, 737, 542, 50, 50);
  static final profileRows = [
    for (i in 1...7)
      new MenuButton(SelectProfile(i), 383, 49 + (i - 1) * 47, 331, 45)
  ];
  static final startButtons = [
    new MenuButton(Play, 6, 376, 93, 53), new MenuButton(Back, 103, 376, 93, 53),
    new MenuButton(Restart, 21, 433, 157, 48), new MenuButton(ChangeDifficulty(Novice), 288, 73, 90, 85),
    new MenuButton(ChangeDifficulty(Expert), 391, 73, 88, 85), new MenuButton(Help, 746, 107, 50, 50)
  ];
  static final backButtons: Map<MenuScreen, MenuButton> = [
    Rules => new MenuButton(Back, 683, 11, 93, 53),
    Scores => new MenuButton(Back, 20, 442, 93, 53),
    Credits => new MenuButton(Back, 674, 542, 93, 53),
    ScoreName => new MenuButton(Record, 42, 521, 95, 55)
  ];
  static final laughButtons = [
    for (number in 4...Courses.count + 1)
      number => new MenuButton(ToggleLaugh, 652, levelRows[number - 1], 142, 59)
  ];

  final store: Store;
  final launch: (Player, Bool) -> Void;
  final replayIntro: Void -> Void;
  final quit: Void -> Void;

  public final players: OneBasedArray<Player> = new OneBasedArray();
  public final ranking: Array<ScoreEntry> = [];
  public var selected(default, null) = 1;
  public var screen(default, null): MenuScreen = MainMenu;
  public var elapsed(default, null) = 0.0;
  public var hover: Null<MenuButton>;
  public var editing(default, null) = false;
  public var input(default, null) = "";
  public var skipLaugh(default, null) = false;
  public var result(default, null): LevelResultData;

  var lastClick: Null<{index: Int, time: Float}>;

  public function new(store: Store, launch: (Player, Bool) -> Void, replayIntro: Void -> Void, quit: Void -> Void) {
    this.store = store;
    this.launch = launch;
    this.replayIntro = replayIntro;
    this.quit = quit;
    for (i in 1...7)
      players.push(profile(i, Novice));
    var contents = store.read(savePath);
    if (contents == null)
      return;
    for (line in ~/\r\n|\n|\r/g.split(contents)) {
      var columns = line.split("\t");
      var index = integer(columns[1]);
      var player = index != null ? players.get(index) : null;
      switch (columns[0]) {
        case "selected" if (player != null):
          selected = index;
        case "player" if (player != null && columns.length == 13):
          var name = decode(columns[2]);
          if (name != null)
            player.name = name;
          player.mode = columns[3] == "uzman" ? Expert : Novice;
          var next = integer(columns[4]);
          var lives = integer(columns[5]);
          player.nextLevel = next == null ? 1 : Std.int(Math.max(1, Math.min(8, next)));
          player.lives = lives == null ? 5 : Std.int(Math.min(5, lives));
          for (n in 1...8) {
            var value = integer(columns[5 + n]);
            if (value != null)
              player.scores.set(n, value);
            else
              player.scores.remove(n);
          }
        case "score" if (index != null && columns.length >= 3):
          var name = decode(columns[2]);
          if (name != null)
            ranking.push({name: name, points: index});
        default:
      }
    }
  }

  static function profile(index: Int, mode: Difficulty): Player
    return {
      name: "Oyuncu " + index,
      nextLevel: 1,
      lives: 5,
      mode: mode,
      scores: []
    };

  static function integer(text: Null<String>): Null<Int>
    return text != null && ~/^[+-]?[0-9]+$/.match(StringTools.trim(text)) ? Std.parseInt(StringTools.trim(text)) : null;

  static function encode(name: String): String
    return ~/[%\t\r\n]/g.map(name, re -> "%" + StringTools.hex(re.matched(0).charCodeAt(0), 2));

  static function decode(name: String): Null<String> {
    var source = Bytes.ofString(name);
    var buffer = new BytesBuffer();
    var i = 0;
    while (i < source.length) {
      var byte = source.get(i++);
      if (byte == 37 && i + 1 < source.length) {
        var hex = String.fromCharCode(source.get(i)) + String.fromCharCode(source.get(i + 1));
        if (~/^[0-9A-Fa-f]{2}$/.match(hex)) {
          byte = Std.parseInt("0x" + hex);
          i += 2;
        }
      }
      buffer.addByte(byte);
    }
    var bytes = buffer.getBytes();
    return Utf8Util.len(bytes) != null ? bytes.toString() : null;
  }

  function save(): Void {
    var lines = ["selected\t" + selected];
    for (index in 1...7) {
      var entry = players.get(index);
      var mode = entry.mode == Expert ? "uzman" : "caylak";
      var row = [
        "player",
        Std.string(index),
        encode(entry.name),
        mode,
        Std.string(entry.nextLevel),
        Std.string(entry.lives)
      ];
      for (number in 1...8)
        row.push(entry.scores.exists(number) ? Std.string(entry.scores.get(number)) : "");
      lines.push(row.join("\t"));
    }
    for (score in ranking)
      lines.push(["score", Std.string(score.points), encode(score.name)].join("\t"));
    store.write(savePath, lines.join("\n"));
  }

  public static function total(player: Player): Int {
    var points = 0;
    for (score in player.scores)
      points += score;
    return points;
  }

  public function player(): Player
    return players.get(selected);

  function go(screen: MenuScreen): Void {
    this.screen = screen;
    elapsed = 0;
    hover = null;
    lastClick = null;
    editing = false;
    if (screen == Start)
      skipLaugh = false;
  }

  public function scoreFrame(): Int {
    var action = hover != null ? hover.action : null;
    return switch (screen) {
      case MainMenu:
        switch (action) {
          case Open(Players): 39;
          case Open(Credits): 44;
          case ReplayIntro: 49;
          case Quit: 54;
          case Open(Scores): 59;
          default: 34;
        }
      case Surprise: 34;
      case Credits: 94;
      case Rules: 104;
      case Players:
        switch (action) {
          case Back: 124;
          case Erase: 129;
          case SelectProfile(index): 129 + 5 * index;
          default: 119;
        }
      case Start: 184;
      case Scores: 194;
      case Result: 214;
      case ScoreName: 229;
      case News: 249;
      case GameOver: 267;
    };
  }

  public function canPlay(): Bool {
    var entry = player();
    return entry.nextLevel <= Courses.count && (entry.mode != Expert || entry.lives > 0);
  }

  public function canSkipLaugh(): Bool
    return laughButtons.exists(player().nextLevel);

  public function acceptsText(): Bool
    return editing || screen == ScoreName;

  public function hit(x: Float, y: Float): Null<MenuButton> {
    if (screen == MainMenu || screen == Start) {
      var entry = player();
      for (button in (screen == MainMenu ? mainButtons : startButtons)) {
        if (!button.contains(x, y))
          continue;
        var enabled = switch (button.action) {
          case Play: canPlay();
          case ChangeDifficulty(mode): entry.nextLevel == 1 || entry.mode == mode;
          default: true;
        };
        if (enabled)
          return button;
      }
      if (screen == Start) {
        var laugh = laughButtons.get(entry.nextLevel);
        if (laugh != null && laugh.contains(x, y))
          return laugh;
      }
    } else if (screen == Players) {
      if (continueButton.contains(x, y))
        return continueButton;
      if (eraseButton.contains(x, y))
        return eraseButton;
      if (profileHelp.contains(x, y))
        return profileHelp;
      for (button in profileRows)
        if (button.contains(x, y))
          return button;
    } else {
      var back = backButtons.get(screen);
      if (back != null && back.contains(x, y))
        return back;
    }
    return null;
  }

  static function hasName(value: String): Bool
    return ~/[^ \t\r\n\x0b\x0c]/.match(value);

  function commitName(): Void {
    if (!editing)
      return;
    if (hasName(input))
      player().name = input;
    editing = false;
    save();
  }

  function recordScore(): Void {
    var entry = player();
    ranking.push({name: hasName(input) ? input : entry.name, points: total(entry)});
    haxe.ds.ArraySort.sort(ranking, (a, b) -> Reflect.compare(b.points, a.points));
    if (ranking.length > 10)
      ranking.resize(10);
    save();
    go(Start);
  }

  function act(action: MenuAction): Void {
    var entry = player();
    switch (action) {
      case Play:
        if (canPlay())
          launch(entry, skipLaugh);
      case ChangeDifficulty(mode):
        if (entry.nextLevel == 1) {
          entry.mode = mode;
          save();
        }
      case ToggleLaugh:
        skipLaugh = !skipLaugh;
      case Restart, Erase:
        var reset = profile(selected, action == Restart ? entry.mode : Novice);
        entry.name = action == Restart ? entry.name : reset.name;
        entry.mode = reset.mode;
        entry.nextLevel = reset.nextLevel;
        entry.lives = reset.lives;
        entry.scores = reset.scores;
        skipLaugh = false;
        save();
      case ReplayIntro:
        replayIntro();
      case Quit:
        quit();
      case Record:
        recordScore();
      case Back:
        go(MainMenu);
      case Open(destination):
        go(destination);
      case Help, SelectProfile(_):
    }
  }

  public function mouseUp(x: Float, y: Float, now: Float): Void {
    if (screen == Surprise) {
      go(MainMenu);
      return;
    }
    var button = hit(x, y);
    commitName();
    if (button == null)
      return;
    switch (button.action) {
      case SelectProfile(index):
        var rename = x < 573 && lastClick != null && lastClick.index == index && now - lastClick.time <= 0.4;
        selected = index;
        save();
        if (rename) {
          editing = true;
          input = "";
        }
        lastClick = {index: index, time: now};
      case action:
        act(action);
    }
  }

  public function textInput(text: String): Void {
    if (!acceptsText())
      return;
    var next = input + text;
    var length = Utf8Util.len(Bytes.ofString(next));
    if (length != null && length <= 24)
      input = next;
  }

  public function keyUp(key: GameKey): Void {
    if (acceptsText()) {
      switch (key) {
        case Backspace:
          input = Utf8Util.backspaceSlice(input);
        case Enter:
          if (screen == ScoreName)
            recordScore();
          else
            commitName();
        case Escape:
          if (screen == ScoreName)
            go(Start);
          else
            editing = false;
        default:
      }
    } else if (key == Enter && screen == MainMenu)
      go(Start);
    else if (key == Enter && screen == Start)
      act(Play);
    else if (key == Escape && screen == MainMenu)
      quit();
    else if (key == Escape && screen != Result && screen != GameOver && screen != News)
      go(MainMenu);
  }

  public function complete(level: LevelResultData): Void {
    var entry = player();
    result = level;
    entry.scores.set(level.number, level.bonus);
    switch (level.result) {
      case Clear:
        entry.nextLevel = level.number + 1;
        entry.lives = level.canlar;
        go(Result);
      case GameOver:
        entry.nextLevel = 8;
        entry.lives = 0;
        go(GameOver);
    }
    save();
  }

  public function update(dt: Float): Void {
    elapsed += dt;
    if (elapsed < 3)
      return;
    if (screen == Result) {
      var last = ranking.length >= 10 ? ranking[9] : null;
      if (result.number == Courses.count && total(player()) > (last != null ? last.points : 0)) {
        go(ScoreName);
        input = player().name;
      } else {
        go(result.number == 3 ? News : Start);
      }
    } else if (screen == GameOver || screen == News) {
      go(Start);
    }
  }

  public function showMain(): Void
    go(MainMenu);
}
