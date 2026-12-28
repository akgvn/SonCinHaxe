import game.Courses;
import game.Level;
import game.LevelEvent;
import game.LevelOutcome;
import haxe.io.Path;
import utest.Assert;

class CoursesTest extends utest.Test {
  static final counts = [50, 60, 72, 84, 100, 112, 124];
  static inline var dt = 1 / 60;

  #if sys
  function testDirectorLayouts(): Void {
    Assert.equals(counts.length, Courses.count);
    for (number in 1...Courses.count + 1) {
      var course = Courses.create(number);
      var expected = counts[number - 1];
      var path = Path.join(["source-assets", "director-casts", "levshr", '${180 + number}.ls']);
      var source = sys.io.File.getContent(path);
      var re = ~/add\([^,]+, \[(\d), (b\w+)\]\)/;
      var offset = 0;
      var position = 0;
      while (re.matchSub(source, offset)) {
        position++;
        var match = re.matchedPos();
        offset = match.pos + match.len;
        var height = number > 1 && position == expected ? course.posts.get(position - 1).height : Std.parseInt(re.matched(1));
        var weak = re.matched(2) == "bcuru" && (number == 1 || position < expected - 1);
        var post = course.posts.get(position);
        Assert.isTrue(post != null && post.height == height && post.weak == weak, 'Course $number post $position');
      }
      Assert.equals(expected, position);
      Assert.equals(expected, course.posts.length);
      var spawns = ~/sodaGelenYerler = \[([^\]]*)\]/;
      if (!spawns.match(source))
        throw 'Missing sodaGelenYerler in $path';
      var expectedSpawns = [
        for (text in spawns.matched(1).split(","))
          if (StringTools.trim(text) != "") Std.parseInt(text)
      ];
      Assert.equals(expectedSpawns.length, Lambda.count(course.sodaSpawns));
      for (spawn in expectedSpawns)
        Assert.isTrue(course.sodaSpawns.exists(spawn));
    }
  }
  #end

  function untilState(level: Level, predicate: Level -> Bool): Void {
    for (_ in 0...6000) {
      if (predicate(level))
        return;
      level.update(dt);
    }
    throw 'State not reached: course ${level.number}, Score ${level.frame}, post ${level.currentBaba}';
  }

  function testClearEveryCourse(): Void {
    for (number in 1...Courses.count + 1) {
      var videos = [];
      var level = new Level(number, Novice, "Test", event -> {
        switch (event) {
          case Video(name): videos.push(name);
          default:
        }
      }, () -> false);
      for (_ in 0...250) {
        untilState(level, run -> run.result != null || (run.frame == 16 && run.tusenable && run.jump == null));
        if (level.result != null)
          break;
        var moves = level.idlex();
        if (moves.indexOf("U") >= 0)
          level.keyUp(Up);
        else if (moves.indexOf("L") >= 0)
          level.keyUp(Left);
        else if (moves.indexOf("J") >= 0)
          level.keyUp(Up);
        else if (moves.indexOf("D") >= 0)
          level.keyUp(Down);
        else
          throw 'No legal move on course $number at post ${level.currentBaba}';
        untilState(level, run -> run.jump == null);
      }
      Assert.equals(LevelOutcome.Clear, level.result);
      Assert.equals(counts[number - 1], level.currentBaba);
      Assert.contains("win0" + number, videos);
    }
  }

  function testSodaShieldAndPaidLaughSkip(): Void {
    var events: Array<LevelEvent> = [];
    var level = new Level(4, Expert, "Test", event -> events.push(event), () -> false, {lives: 3, skipLaugh: true});
    Assert.equals(3, level.canlar);
    Assert.equals(7000, level.bonus);
    level.frame = 16;
    level.currentBaba = 4;
    level.sodaziki(0);
    Assert.equals(-75, level.soda.x);
    Assert.isTrue(level.soda.visible);
    Assert.isTrue(Lambda.exists(events, event -> Type.enumEq(Cue(Soda), event)));
    level.soda.x = level.soda.loc = 550;
    level.shieldAt = 0;
    level.sodaziki(1);
    Assert.equals(16, level.frame);
    Assert.equals(554, level.soda.x);
    level.shieldAt = null;
    level.sodaziki(2);
    Assert.equals(47, level.frame);
    Assert.equals(2, level.canlar);
    Assert.isFalse(level.soda.visible);
    untilState(level, run -> run.frame == 12);
    Assert.equals(6500, level.bonus);
    Assert.isFalse(Lambda.exists(events, event -> Type.enumEq(Video("dus"), event)));
  }
}
