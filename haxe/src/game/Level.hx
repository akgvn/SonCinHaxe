package game;

import game.Courses.Post;
import game.LevelEvent.MusicCommand;
import game.LevelEvent.SoundCue;

typedef Backdrop = {
  var x: Int;
  var secondX: Int;
  var width: Int;
}

typedef Platform = {
  var x: Int;
  var y: Int;
  var weak: Bool;
  var finish: Bool;
}

typedef JumpState = {
  var distance: Int;
  var steps: Int;
}

typedef FallState = {
  var index: Int;
  var x: Int;
  var y: Int;
  var fx: Int;
  var fy: Int;
}

typedef SodaState = {
  var loc: Int;
  var x: Int;
  var rotation: Int;
  var lastSpawn: Int;
  var active: Bool;
  var visible: Bool;
}

typedef LevelOptions = {
  ?lives: Int,
  ?skipLaugh: Bool
}

class Level {
  static inline var scoreInterval = 1 / 21;
  static inline var directorTick = 1 / 60;
  static final platformX = [747, 637, 527, 417, 307, 197, 87, -23, -133, -243];
  static final platformY = [595, 545, 495, 700];
  static final characterY = [277, 227, 177];

  // levshr/170.ls: the three heights c0,c1,c2 select legal instructions.
  static final jumpRules = [
    111 => "JL",
    112 => "L",
    114 => "L",
    121 => "U",
    122 => "U",
    123 => "U",
    124 => "U",
    141 => "J",
    211 => "D",
    212 => "JD",
    213 => "D",
    214 => "D",
    221 => "L",
    222 => "JL",
    223 => "L",
    224 => "L",
    231 => "U",
    232 => "U",
    233 => "U",
    234 => "U",
    242 => "J",
    321 => "D",
    322 => "D",
    323 => "JD",
    324 => "D",
    331 => "L",
    332 => "L",
    333 => "JL",
    334 => "L",
    343 => "J"
  ];
  // levshr/164.ls: authored registration coordinates for sprite 21.
  static final fallX = [
    549, 540, 532, 524, 516, 508, 500, 492, 483, 474, 464, 453, 442, 433, 426, 417, 411, 407, 403, 400, 398, 395, 393, 391, 389, 387, 385, 383, 380, 380,
    380
  ];
  static final fallY = [
    261, 254, 247, 239, 231, 223, 216, 208, 201, 195, 190, 186, 187, 192, 201, 227, 254, 281, 308, 335, 362, 390, 417, 444, 472, 499, 526, 554, 581, 600,
    700
  ];

  public final number: Int;
  public final expert: Bool;
  public final playerName: String;

  final emit: LevelEvent -> Void;
  final videoPlaying: Void -> Bool;

  public final posts: OneBasedArray<Post>;

  final sodaSpawns: Map<Int, Bool>;
  final introSeconds: Null<Float>;
  final skipLaugh: Bool;

  public final soda: SodaState = {
    loc: -100,
    x: 400,
    rotation: 0,
    lastSpawn: -5,
    active: false,
    visible: false
  };
  public var currentBaba = 2;
  public var bonus: Int;
  public final dusmebonusu = 500;
  public var canlar: Int;
  public var kackalkan = 5;
  public var cel = 21;
  public var cinX = 549;
  public var cinY = 177;
  public var platforms: OneBasedArray<Platform>;
  public final backdrops: Array<Backdrop> = [{x: -340, secondX: -1160, width: 1140}, {x: -343, secondX: -1173, width: 1143}];
  public var frame = 1;
  public var clock = 0.0;

  var pendingTime = 0.0;

  public var falls = 0;
  public var shieldAt: Null<Float>;
  public var jump: Null<JumpState>;
  public var falling: Null<FallState>;
  public var paused = false;
  public var musicDisabled = false;
  public var tusenable = false;
  public var result: Null<LevelOutcome>;
  public var flawlessBonus = 0;

  public function new(number: Int, mode: Difficulty, playerName: String, emit: LevelEvent -> Void, videoPlaying: Void -> Bool, ?options: LevelOptions) {
    this.number = number;
    expert = mode == Expert;
    this.playerName = playerName;
    this.emit = emit;
    this.videoPlaying = videoPlaying;
    var course = Courses.create(number);
    posts = course.posts;
    sodaSpawns = course.sodaSpawns;
    introSeconds = course.introSeconds;
    bonus = expert ? 10000 : 5000;
    skipLaugh = number >= 4 && options != null && options.skipLaugh == true;
    if (skipLaugh)
      bonus -= 3000;
    canlar = options != null && options.lives != null ? options.lives : 5;
    babalariDiz();
  }

  // Director channels 24–33: snap onto the grid on landings and retries.
  public function babalariDiz(): Void {
    platforms = new OneBasedArray<Platform>();
    for (slot in 1...platformX.length + 1) {
      var index = slot + currentBaba - 2;
      var post = posts.get(index);
      if (post != null)
        platforms.push({
          x: platformX[slot - 1],
          y: platformY[post.height - 1],
          weak: post.weak,
          finish: index == posts.length
        });
    }
  }

  public function positionCin(): Void {
    var height = posts.get(currentBaba).height;
    if (height <= characterY.length)
      cinY = characterY[height - 1];
  }

  public function idlex(): String {
    var k0 = posts.get(currentBaba);
    var k1 = posts.get(currentBaba + 1);
    if (k1 == null)
      return "";
    var k2 = posts.get(currentBaba + 2);
    if (k2 == null)
      k2 = k1;
    var moves = jumpRules.get(k0.height * 100 + k1.height * 10 + k2.height);
    return moves == null ? "" : moves;
  }

  function go(frame: Int): Void {
    this.frame = frame;
    switch (frame) {
      case 27, 52:
        emit(Video("dus"));
      case 70:
        emit(Video("win" + StringTools.lpad(Std.string(number), "0", 2)));
      case 35, 58, 75:
        emit(StopVideo);
      default:
    }
  }

  function fall(frame: Int): Void {
    jump = null;
    tusenable = false;
    canlar--;
    falls++;
    emit(Cue(Fall));
    go(frame);
    var height = posts.get(currentBaba).height;
    // Lingo only defines fya for intact heights 1–3.
    var heightCorrection = height <= characterY.length ? (height - 1) * 50 : 0;
    falling = {
      index: 0,
      x: cinX,
      y: cinY,
      fx: cinX - fallX[0],
      fy: cinY - fallY[0] + heightCorrection
    };
    if (frame == 22 && !musicDisabled)
      emit(Music(Restart));
  }

  function stepFall(): Void {
    var path = falling;
    path.index++;
    if (frame == 22) {
      path.x = fallX[path.index - 1] - path.fx;
      path.y = fallY[path.index - 1] - path.fy;
    } else {
      path.y += 30;
    }
    var length = frame == 22 ? fallX.length : 20;
    if (path.index == length)
      go(frame + 1);
  }

  function ziplat(): Void {
    cel++;
    if (cel > 37) {
      cel = 21;
      emit(Cue(JumpCycle));
    }
    if (shieldAt != null && clock - shieldAt > 100 * directorTick)
      shieldAt = null;
    tusenable = cel <= 27 || cel >= 36;
    var post = posts.get(currentBaba);
    if (cel == 36 && post.height == 4) {
      fall(47);
    } else if (cel == 25 && post.weak) {
      post.height = 4;
      platforms.get(2).y += 200;
    }
  }

  // levshr/169.ls: test the old horizontal position before advancing the can.
  public function sodaziki(scroll: Int): Void {
    if (!soda.active) {
      if (!sodaSpawns.exists(currentBaba) || soda.lastSpawn == currentBaba)
        return;
      soda.active = true;
      soda.lastSpawn = currentBaba;
      emit(Cue(Soda));
    }
    var hit = soda.x >= cinX && shieldAt == null;
    if (hit || soda.loc > 800) {
      soda.active = soda.visible = false;
      soda.loc = soda.x = -100;
      if (hit)
        fall(47);
      return;
    }
    soda.loc += scroll == 0 ? 25 : (scroll == 1 ? 4 : 2);
    soda.x = soda.loc;
    soda.visible = true;
    soda.rotation = (soda.rotation + 30) % 360;
  }

  static function shiftBackdrop(layer: Backdrop, displacement: Int): Void {
    layer.x += displacement;
    if (layer.x > -30)
      layer.secondX = layer.x - layer.width;
    if (layer.secondX > -30) {
      layer.x = layer.secondX;
      layer.secondX = layer.x - layer.width;
    }
  }

  function stepJump(): Void {
    var motion = jump;
    var scroll = motion.distance == 2 && motion.steps <= 6 ? 2 : 1;
    for (slot in 1...platformX.length + 1) {
      var platform = platforms.get(slot);
      if (platform != null)
        platform.x += 17;
      // All ten Director channels advance the soda, even empty ones.
      sodaziki(scroll);
      if (jump == null)
        return;
    }
    ziplat();
    if (jump == null)
      return; // The weak-post fall takes precedence.
    shiftBackdrop(backdrops[0], 2);
    shiftBackdrop(backdrops[1], 4);
    motion.steps--;
    if (motion.steps == 0) {
      jump = null;
      currentBaba += motion.distance;
      positionCin();
      babalariDiz();
      if (currentBaba == posts.length) {
        tusenable = false;
        go(67);
      }
    }
  }

  public function keyUp(key: GameKey): Void {
    if (result != null)
      return;
    if (key == P) {
      paused = !paused;
      return;
    } else if (key == S) {
      musicDisabled = !musicDisabled;
      emit(Music(musicDisabled ? Stop : Resume));
      return;
    }
    if (paused || frame != 16 || jump != null)
      return;
    if (key == Space && shieldAt == null && kackalkan > 0) {
      kackalkan--;
      shieldAt = clock;
      emit(Cue(Shield));
      return;
    }
    var direction = switch (key) {
      case Up: "U";
      case Left: "L";
      case Down: "D";
      default: return;
    };
    if (!tusenable) {
      emit(Cue(RejectedInput));
      return;
    }
    var rules = idlex();
    var distance = 0;
    if (key == Up && rules.indexOf("J") >= 0)
      distance = 2;
    else if (rules.indexOf(direction) >= 0)
      distance = 1;
    if (distance == 0) {
      fall(22);
    } else {
      if (currentBaba + distance > posts.length)
        distance = 1;
      tusenable = false;
      jump = {distance: distance, steps: distance * 6};
      emit(Cue(Jump));
    }
    pendingTime = 0;
  }

  function dustusonuscr(): Void {
    var post = posts.get(currentBaba);
    if ((post.height == 4 || post.weak) && currentBaba < posts.length) {
      currentBaba++;
      positionCin();
      posts.get(currentBaba).weak = false;
      babalariDiz();
    }
    if (posts.get(currentBaba).height == 4 && currentBaba < posts.length) {
      currentBaba++;
      positionCin();
      posts.get(currentBaba).weak = false;
      babalariDiz();
    }
    falling = null;
    go(12);
  }

  public function abort(): Void {
    if (bonus > 0)
      bonus = 0;
    go(265);
    result = GameOver;
  }

  function exitFrame(): Void {
    var frame = this.frame;
    if (frame == 9) {
      babalariDiz();
      positionCin();
      if (!musicDisabled)
        emit(Music(Restart));
    } else if (frame == 12) {
      shieldAt = null;
      soda.active = soda.visible = false;
      soda.lastSpawn = currentBaba;
    } else if (frame == 16) {
      if (!paused) {
        ziplat();
        bonus--;
        if (this.frame == 16)
          sodaziki(0);
      }
      return;
    } else if (skipLaugh && (frame == 24 || frame == 49)) {
      go(frame == 24 ? 35 : 60);
      return;
    } else if ((frame == 32 || frame == 56 || frame == 73) && videoPlaying()) {
      return;
    } else if (frame == 35 || frame == 60) {
      bonus -= dusmebonusu;
      if (expert && canlar == 0) {
        go(265);
        result = GameOver;
        return;
      }
    } else if (frame == 45 || frame == 64) {
      dustusonuscr();
      return;
    } else if (frame == 78) {
      go(210);
      flawlessBonus = falls == 0 ? (expert ? 3000 : 2000) : 0;
      bonus += flawlessBonus;
      result = Clear;
      return;
    }
    go(frame + 1);
  }

  public function update(dt: Float): Void {
    clock += dt;
    pendingTime += dt;
    while (result == null) {
      var fallStep = frame == 22 || frame == 47;
      var interval = scoreInterval;
      if (jump != null || fallStep)
        interval = directorTick;
      else if (frame == 3 && introSeconds != null)
        interval = introSeconds;
      if (pendingTime < interval)
        break;
      pendingTime -= interval;
      if (jump != null)
        stepJump();
      else if (fallStep)
        stepFall();
      else
        exitFrame();
    }
  }
}
