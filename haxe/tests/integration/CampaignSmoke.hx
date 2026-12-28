import game.Courses;
import game.Level;
import game.LevelOutcome;
import game.MenuModel;
import game.MenuModel.Store;
import haxe.io.Path;
import host.FileStore;
import lime.media.VideoSource;
import openfl.display.Sprite;
import openfl.events.Event;
import openfl.events.KeyboardEvent;
import openfl.ui.Keyboard;
#if html5
import js.Browser;
import js.html.Element;
#end

@:access(Main)
@:access(host.CutscenePlayer)
class CampaignSmoke extends Sprite {
  static final intros = ["mmjen", "mavijen", "jen"];
  static inline var scoreName = "Oyuncu 1 Çınar";

  final store: Store;
  final app: Main;
  var deadline: Null<Float>;
  #if html5
  final status: Element;
  #end
  final finishedClips: Array<String> = [];
  var observedSource: Null<VideoSource>;
  var clipName = "";
  var videoError: Null<String>;
  var forcedFall = false;
  var pause: Null<{time: Int, resumeAt: Float}>;
  var resumedFall = false;
  var sawNews = false;
  var clears = 0;
  var enteredScore = false;

  public function new() {
    super();
    #if html5
    // A fresh localStorage namespace for each run, even in multiple tabs.
    store = FileStore.create('soncin-campaign-smoke:${Date.now().getTime()}:${Math.random()}');
    status = Browser.document.createElement("output");
    status.id = "campaign-smoke-status";
    status.setAttribute("aria-live", "polite");
    status.setAttribute("data-result", "waiting");
    status.style.cssText = "position:fixed;left:0;bottom:0;z-index:1000;padding:6px 12px;"
      + "background:#111;color:#fff;font:14px sans-serif;pointer-events:none";
    status.textContent = "Campaign test ready — click Başlat or press Enter.";
    Browser.document.body.appendChild(status);
    #else
    var directory = Sys.getEnv("SONCIN_SMOKE_SAVE_DIR");
    if (directory == null || directory == "")
      throw "Start this build with tools/test-native-campaign.ps1.";
    store = FileStore.create(directory);
    #end
    app = new Main(store);
    addChild(app);
    addEventListener(Event.ENTER_FRAME, step);
  }

  function step(_: Event): Void {
    try {
      if (app.menu == null || app.waitingForClick)
        return;
      var now = haxe.Timer.stamp();
      if (deadline == null) {
        deadline = now + 420;
        #if html5
        status.setAttribute("data-result", "running");
        status.textContent = "Running the campaign test.";
        #end
      }
      require(now < deadline, "Campaign driver timed out");
      observeCutscene();
      if (app.introIndex >= 0)
        return;
      if (app.level == null)
        driveMenu();
      else
        driveLevel(app.level);
    } catch (error:haxe.Exception) {
      var state = app.level == null ? 'menu ${app.menu?.screen}' : 'district ${app.level.number}, Score ${app.level.frame}, post ${app.level.currentBaba}, cel ${app.level.cel}';
      finish(false, 'FAIL: ${error.message} ($state; clip $clipName)');
    }
  }

  function observeCutscene(): Void {
    var cutscene = app.cutscene;
    if (videoError != null)
      fail(videoError);
    require(!cutscene.failed, 'Decode error in $clipName');
    var source = cutscene.source;
    if (source == observedSource)
      return;
    observedSource = source;
    if (source == null)
      return;

    var name = Path.withoutExtension(Path.withoutDirectory(source.source));
    clipName = name;
    // Shorten the wait without seeking or substituting for the real decoder.
    source.rate = 4;
    source.onComplete.add(() -> {
      if (!source.hasAudio || !source.hasVideo) {
        videoError = 'Missing audio or video stream in $name';
      } else if (!cutscene.visible) {
        videoError = 'No picture was displayed for $name';
      } else {
        finishedClips.push(name);
        log('Played $name');
      }
    });
    source.onError.add(message -> videoError = message);
  }

  function driveMenu(): Void {
    var menu = app.menu;
    switch (menu.screen) {
      case MainMenu:
        require(finishedClips.join(",") == intros.join(","), "Intro clips did not finish in order");
        release(Keyboard.F3);
        release(Keyboard.ENTER);
      case Start:
        if (enteredScore) {
          verifySave();
          finish(true, "PASS: campaign smoke test");
          return;
        }
        require(menu.player().nextLevel == clears + 1 && menu.canPlay(), "Next district is not playable");
        release(Keyboard.ENTER);
        require(app.level != null && app.level.number == clears + 1, "Play did not start the expected district");
      case Result:
        var number = menu.result.number;
        if (number == clears)
          return;
        require(menu.result.result == LevelOutcome.Clear && number == clears + 1, "Unexpected district result");
        require(finishedClips[finishedClips.length - 1] == 'win0$number', "Result appeared before the victory clip finished");
        clears = number;
        log('Cleared district $number with ${menu.result.bonus} points');
      case News:
        require(clears == 3, "News screen appeared after the wrong district");
        sawNews = true;
      case ScoreName:
        require(clears == Courses.count && sawNews && resumedFall, "Campaign checkpoints incomplete");
        require(stage.window.textInputEnabled, "Score entry did not enable text input");
        stage.window.onTextInput.dispatch(" Çınar");
        require(menu.input == scoreName, "Turkish score name did not reach the menu");
        release(Keyboard.ENTER);
        require(menu.screen == Start, "Score entry did not return to the start screen");
        enteredScore = true;
      default:
        fail('Unexpected menu screen ${menu.screen}');
    }
  }

  function driveLevel(level: Level): Void {
    if (pause != null) {
      if (haxe.Timer.stamp() < pause.resumeAt)
        return;
      require(app.confirmExit && level.frame == 32 && !observedSource.playing, "Exit prompt did not hold the fall");
      require(Math.abs(observedSource.currentTime - pause.time) < 30, "Fall clip advanced while paused");
      release(Keyboard.ESCAPE);
      require(!app.confirmExit && observedSource.playing, "Fall clip did not resume");
      resumedFall = true;
      pause = null;
    }
    if (forcedFall && !resumedFall && level.frame == 32 && clipName == "dus" && app.cutscene.isPlaying) {
      release(Keyboard.ESCAPE);
      require(app.confirmExit && !observedSource.playing, "Exit prompt did not pause the fall clip");
      pause = {time: observedSource.currentTime, resumeAt: haxe.Timer.stamp() + 0.2};
      return;
    }
    if (level.frame != 16 || !level.tusenable || level.jump != null)
      return;

    if (!forcedFall) {
      require(level.number == 1 && level.currentBaba == 2, "Expected to start at Adalar post 2");
      release(Keyboard.DOWN);
      require(level.frame == 22, "Wrong arrow did not trigger the authored fall");
      forcedFall = true;
      return;
    }

    var moves = level.idlex();
    if (moves.indexOf("U") >= 0)
      release(Keyboard.UP);
    else if (moves.indexOf("L") >= 0)
      release(Keyboard.LEFT);
    else if (moves.indexOf("J") >= 0)
      release(Keyboard.UP);
    else if (moves.indexOf("D") >= 0)
      release(Keyboard.DOWN);
    else
      fail("No legal jump in an open input window");
  }

  function verifySave(): Void {
    var loaded = new MenuModel(store, (_, _) -> {}, () -> {}, () -> {});
    var profile = loaded.player();
    require(profile.nextLevel == Courses.count + 1 && !loaded.canPlay(), "Finished campaign was not persisted");
    for (number in 1...Courses.count + 1)
      require(profile.scores.exists(number), 'Score missing for district $number');
    require(loaded.ranking.length == 1 && loaded.ranking[0].name == scoreName && loaded.ranking[0].points == MenuModel.total(profile),
      "High score did not survive reopening the save");
    var expected = intros.concat([for (number in 1...Courses.count + 1) 'win0$number']);
    require(finishedClips.filter(name -> name != "dus").join(",") == expected.join(","), "Cutscene order changed");
    require(finishedClips.contains("dus"), "Fall clip did not finish");
  }

  function release(keyCode: Int): Void {
    stage.dispatchEvent(new KeyboardEvent(KeyboardEvent.KEY_UP, true, false, 0, keyCode));
  }

  function log(message: String): Void {
    #if html5
    status.textContent = message;
    Browser.console.log(message);
    #else
    Sys.println(message);
    #end
  }

  function finish(passed: Bool, message: String): Void {
    removeEventListener(Event.ENTER_FRAME, step);
    if (app.audio != null)
      app.stopMedia();
    #if html5
    status.textContent = message;
    status.setAttribute("data-result", passed ? "pass" : "fail");
    if (passed)
      Browser.console.log(message);
    else
      Browser.console.error(message);
    #else
    if (passed)
      Sys.println(message);
    else
      Sys.stderr().writeString(message + "\n");
    Sys.exit(passed ? 0 : 1);
    #end
  }

  static function require(ok: Bool, message: String): Void {
    if (!ok)
      fail(message);
  }

  static function fail(message: String): Void
    throw new haxe.Exception(message);
}
