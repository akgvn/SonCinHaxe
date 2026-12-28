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
  public final action: String;
  public final x: Int;
  public final y: Int;

  final w: Int;
  final h: Int;

  public final index: Int;

  public function new(action: String, x: Int, y: Int, w: Int, h: Int, index: Int = 0) {
    this.action = action;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;
    this.index = index;
  }

  public function contains(x: Float, y: Float): Bool
    return x >= this.x && x < this.x + w && y >= this.y && y < this.y + h;
}

class MenuModel {
  static inline var savePath = "menu-players.tsv";
  public static final mainButtons = [
    new MenuButton("start", 598, 29, 130, 55),
    new MenuButton("players", 584, 106, 148, 54),
    new MenuButton("credits", 601, 173, 128, 57),
    new MenuButton("intro", 570, 235, 159, 64),
    new MenuButton("quit", 613, 306, 118, 55),
    new MenuButton("scores", 17, 501, 150, 94),
    new MenuButton("rules", 744, 410, 50, 50),
    new MenuButton("surprise", 744, 477, 50, 50),
    new MenuButton("help", 743, 542, 50, 50)
  ];
  static final mainFrames = [
    "start" => 34,
    "players" => 39,
    "credits" => 44,
    "intro" => 49,
    "quit" => 54,
    "scores" => 59
  ];
  public static final levelRows = [102, 168, 236, 305, 373, 441, 510];
  static final continueButton = new MenuButton("back", 70, 38, 95, 55);
  static final eraseButton = new MenuButton("erase", 70, 115, 95, 55);
  static final profileHelp = new MenuButton("help", 737, 542, 50, 50);
  static final profileRows = [for (i in 1...7) new MenuButton("profile", 383, 49 + (i - 1) * 47, 331, 45, i)];
  static final startButtons = [
    new MenuButton("play", 6, 376, 93, 53), new MenuButton("back", 103, 376, 93, 53),
    new MenuButton("restart", 21, 433, 157, 48), new MenuButton("novice", 288, 73, 90, 85),
    new MenuButton("expert", 391, 73, 88, 85), new MenuButton("help", 746, 107, 50, 50)
  ];
  static final backButtons = [
    "rules" => new MenuButton("back", 683, 11, 93, 53),
    "scores" => new MenuButton("back", 20, 442, 93, 53),
    "credits" => new MenuButton("back", 674, 542, 93, 53),
    "name" => new MenuButton("record", 42, 521, 95, 55)
  ];
  static final laughButtons = [
    for (number in 4...Courses.count + 1)
      number => new MenuButton("laugh", 652, levelRows[number - 1], 142, 59)
  ];
  static final frames = [
    "main" => 34,
    "surprise" => 34,
    "credits" => 94,
    "rules" => 104,
    "players" => 119,
    "start" => 184,
    "scores" => 194,
    "result" => 214,
    "name" => 229,
    "news" => 249,
    "gameOver" => 267
  ];

  final store: Store;
  final launch: (Player, Bool) -> Void;
  final replayIntro: Void -> Void;
  final quit: Void -> Void;

  public final players: OneBasedArray<Player> = new OneBasedArray();
  public final ranking: Array<ScoreEntry> = [];
  public var selected(default, null) = 1;
  public var screen(default, null) = "main";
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

  function go(screen: String): Void {
    this.screen = screen;
    elapsed = 0;
    hover = null;
    lastClick = null;
    editing = false;
    if (screen == "start")
      skipLaugh = false;
  }

  public function scoreFrame(): Int {
    if (hover != null) {
      if (screen == "main" && mainFrames.exists(hover.action))
        return mainFrames.get(hover.action);
      if (screen == "players") {
        if (hover == continueButton)
          return 124;
        if (hover == eraseButton)
          return 129;
        if (hover.index > 0)
          return 129 + 5 * hover.index;
      }
    }
    return frames.get(screen);
  }

  public function canPlay(): Bool {
    var entry = player();
    return entry.nextLevel <= Courses.count && (entry.mode != Expert || entry.lives > 0);
  }

  public function canSkipLaugh(): Bool
    return laughButtons.exists(player().nextLevel);

  public function acceptsText(): Bool
    return editing || screen == "name";

  public function hit(x: Float, y: Float): Null<MenuButton> {
    if (screen == "main" || screen == "start") {
      var entry = player();
      for (button in (screen == "main" ? mainButtons : startButtons)) {
        var action = button.action;
        if (button.contains(x, y)
          && (action != "play" || canPlay())
          && (action != "expert" || entry.nextLevel == 1 || entry.mode == Expert)
          && (action != "novice" || entry.nextLevel == 1 || entry.mode == Novice))
          return button;
      }
      if (screen == "start") {
        var laugh = laughButtons.get(entry.nextLevel);
        if (laugh != null && laugh.contains(x, y))
          return laugh;
      }
    } else if (screen == "players") {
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
    go("start");
  }

  function act(action: String): Void {
    var entry = player();
    switch (action) {
      case "play":
        if (canPlay())
          launch(entry, skipLaugh);
      case "novice", "expert":
        if (entry.nextLevel == 1) {
          entry.mode = action == "expert" ? Expert : Novice;
          save();
        }
      case "laugh":
        skipLaugh = !skipLaugh;
      case "restart", "erase":
        var reset = profile(selected, action == "restart" ? entry.mode : Novice);
        entry.name = action == "restart" ? entry.name : reset.name;
        entry.mode = reset.mode;
        entry.nextLevel = reset.nextLevel;
        entry.lives = reset.lives;
        entry.scores = reset.scores;
        skipLaugh = false;
        save();
      case "intro":
        replayIntro();
      case "quit":
        quit();
      case "record":
        recordScore();
      case "back":
        go("main");
      case "help":
      default:
        go(action);
    }
  }

  public function mouseUp(x: Float, y: Float, now: Float): Void {
    if (screen == "surprise") {
      go("main");
      return;
    }
    var button = hit(x, y);
    var rename = button != null && button.index > 0 && x < 573 && lastClick != null && lastClick.index == button.index && now - lastClick.time <= 0.4;
    commitName();
    if (button == null)
      return;
    if (button.index > 0) {
      selected = button.index;
      save();
      if (rename) {
        editing = true;
        input = "";
      }
      lastClick = {index: selected, time: now};
    } else {
      act(button.action);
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
          if (screen == "name")
            recordScore();
          else
            commitName();
        case Escape:
          if (screen == "name")
            go("start");
          else
            editing = false;
        default:
      }
    } else if (key == Enter && screen == "main")
      go("start");
    else if (key == Enter && screen == "start")
      act("play");
    else if (key == Escape && screen == "main")
      quit();
    else if (key == Escape && screen != "result" && screen != "gameOver" && screen != "news")
      go("main");
  }

  public function complete(level: LevelResultData): Void {
    var entry = player();
    result = level;
    entry.scores.set(level.number, level.bonus);
    if (level.result == Clear) {
      entry.nextLevel = level.number + 1;
      entry.lives = level.canlar;
      go("result");
    } else {
      entry.nextLevel = 8;
      entry.lives = 0;
      go("gameOver");
    }
    save();
  }

  public function update(dt: Float): Void {
    elapsed += dt;
    if (elapsed < 3)
      return;
    if (screen == "result") {
      var last = ranking.length >= 10 ? ranking[9] : null;
      if (result.number == Courses.count && total(player()) > (last != null ? last.points : 0)) {
        go("name");
        input = player().name;
      } else {
        go(result.number == 3 ? "news" : "start");
      }
    } else if (screen == "gameOver" || screen == "news") {
      go("start");
    }
  }

  public function showMain(): Void
    go("main");
}
