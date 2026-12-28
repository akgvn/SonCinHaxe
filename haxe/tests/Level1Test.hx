import game.Level;
import utest.Assert;

class Level1Test extends utest.Test {
  static inline var dt = 1 / 60;

  var events: Array<String>;
  var playing: Bool;

  function run(mode = "caylak"): Level {
    events = [];
    playing = false;
    return new Level(1, mode, "Test", (kind, value) -> events.push(kind + ":" + value), () -> playing);
  }

  function untilState(level: Level, predicate: Level -> Bool): Void {
    for (_ in 0...5000) {
      if (predicate(level))
        return;
      level.update(dt);
    }
    throw 'State not reached: Score ${level.frame}, post ${level.currentBaba}';
  }

  function ready(level: Level): Bool
    return level.frame == 16 && level.tusenable && level.jump == null;

  function testInputFallAndScroll(): Void {
    var level = run();
    untilState(level, ready);
    Assert.equals("JL", level.idlex());
    Assert.equals(227, level.cinY);
    untilState(level, run -> run.cel == 28);
    level.keyUp("left");
    Assert.equals("cue:nokey", events[events.length - 1]);
    Assert.equals(0, level.falls);
    var score = level.bonus;
    level.keyUp("p");
    level.update(0.5);
    Assert.equals(28, level.cel);
    Assert.equals(score, level.bonus);
    level.keyUp("p");
    untilState(level, ready);
    score = level.bonus;
    level.keyUp("down");
    Assert.equals(22, level.frame);
    Assert.equals(4, level.canlar);
    Assert.equals(score, level.bonus);
    untilState(level, run -> run.frame == 32);
    Assert.contains("video:dus", events);
    playing = true;
    level.update(0.5);
    Assert.equals(32, level.frame);
    Assert.equals(score, level.bonus);
    playing = false;
    untilState(level, run -> run.frame == 12);
    Assert.contains("stopVideo:null", events);
    Assert.equals(2, level.currentBaba);
    Assert.equals(score - 500, level.bonus);
    untilState(level, ready);
    level.keyUp("space");
    Assert.equals(4, level.kackalkan);
    Assert.notNull(level.shieldAt);
    level.keyUp("up");
    untilState(level, run -> run.currentBaba == 4);
    Assert.equals(-316, level.backdrops[0].x);
    Assert.equals(-295, level.backdrops[1].x);
  }

  function testWeakPostAndExpertGameOver(): Void {
    var level = run("uzman");
    untilState(level, ready);
    level.currentBaba = 17;
    level.cel = 24;
    level.positionCin();
    level.babalariDiz();
    level.canlar = 2;
    untilState(level, run -> run.cel == 25);
    Assert.equals(4, level.posts.get(17).height);
    Assert.equals(695, level.platforms.get(2).y);
    untilState(level, run -> run.frame == 47);
    Assert.equals(1, level.canlar);
    untilState(level, run -> run.frame == 12);
    Assert.equals(19, level.currentBaba);
    untilState(level, ready);
    Assert.equals("J", level.idlex());
    level.keyUp("down");
    untilState(level, run -> run.result != null);
    Assert.equals("gameOver", level.result);
    Assert.equals(265, level.frame);
    Assert.equals(0, level.canlar);
  }

  function testFlawlessClear(): Void {
    var level = run();
    for (_ in 0...60) {
      untilState(level, run -> ready(run) || run.frame >= 67);
      if (level.frame >= 67)
        break;
      var moves = level.idlex();
      var key = if (moves.indexOf("U") >= 0) "up" else if (moves.indexOf("L") >= 0) "left" else if (moves.indexOf("J") >= 0) "up" else
        if (moves.indexOf("D") >= 0) "down" else throw 'No legal move at post ${level.currentBaba}';
      level.keyUp(key);
      untilState(level, run -> run.jump == null);
    }
    untilState(level, run -> run.frame == 73);
    Assert.contains("video:win01", events);
    playing = true;
    level.update(0.5);
    Assert.equals(73, level.frame);
    Assert.isNull(level.result);
    playing = false;
    untilState(level, run -> run.result != null);
    Assert.equals("stopVideo:null", events[events.length - 1]);
    Assert.equals("clear", level.result);
    Assert.equals(210, level.frame);
    Assert.equals(50, level.currentBaba);
    Assert.equals(0, level.falls);
    Assert.equals(2000, level.flawlessBonus);
  }

  function testZeroShieldAndAbort(): Void {
    var level = run();
    untilState(level, ready);
    level.shieldAt = 0.0;
    level.keyUp("space");
    Assert.equals(5, level.kackalkan);
    untilState(level, run -> run.shieldAt == null);
    level.abort();
    Assert.equals(0, level.bonus);
    level = run();
    level.bonus = -3;
    level.abort();
    Assert.equals(-3, level.bonus);
  }
}
