import game.GameKey;
import game.Level;
import game.LevelEvent;
import game.MenuModel;
import game.MenuModel.Player;
import game.MenuModel.Store;
import haxe.Timer;
import host.AudioHost;
import host.CutscenePlayer;
import host.FileStore;
import openfl.display.Sprite;
import openfl.display.StageAlign;
import openfl.display.StageScaleMode;
import openfl.events.Event;
import openfl.events.KeyboardEvent;
import openfl.events.MouseEvent;
import openfl.geom.Rectangle;
import openfl.ui.Keyboard;
import openfl.ui.Mouse;
import view.MenuView;
import view.ScoreView;
import view.StageView;

class Main extends Sprite {
  static final introClips = ["mmjen", "mavijen", "jen"];

  final canvas = new Sprite();
  final menuView = new MenuView();
  final stageView = new StageView();
  final cutscene = new CutscenePlayer();
  final overlay = new ScoreView();
  final profileStore: Null<Store>;
  var menu: MenuModel;
  var audio: AudioHost;
  var level: Null<Level>;
  var lastStamp: Float;
  var introIndex = -1;
  var confirmExit = false;
  var showTrace = false;
  var waitingForClick = #if html5 true #else false #end;

  public function new(?profileStore: Store) {
    super();
    this.profileStore = profileStore;
    if (stage != null)
      initialize();
    else
      addEventListener(Event.ADDED_TO_STAGE, _ -> initialize());
  }

  function initialize(): Void {
    stage.scaleMode = StageScaleMode.NO_SCALE;
    stage.align = StageAlign.TOP_LEFT;
    stage.color = 0x000000;
    canvas.scrollRect = new Rectangle(0, 0, 800, 600);
    addChild(canvas);
    canvas.addChild(menuView);
    canvas.addChild(stageView);
    canvas.addChild(cutscene);
    canvas.addChild(overlay);
    audio = new AudioHost();
    menu = new MenuModel(profileStore == null ? FileStore.create() : profileStore, startLevel, replayIntro, quit);
    stage.window.onClose.add(stopMedia);
    stage.addEventListener(Event.RESIZE, _ -> resize());
    stage.addEventListener(MouseEvent.MOUSE_UP, mouseUp);
    stage.addEventListener(KeyboardEvent.KEY_UP, keyUp);
    stage.window.onTextInput.add(text -> {
      if (level == null)
        menu.textInput(text);
    });
    #if html5
    stage.addEventListener(KeyboardEvent.KEY_DOWN, event -> {
      if ((!menu.acceptsText()
        && (event.keyCode == Keyboard.UP || event.keyCode == Keyboard.LEFT || event.keyCode == Keyboard.DOWN || event.keyCode == Keyboard.SPACE))
        || event.keyCode == Keyboard.F3)
        event.preventDefault();
    });
    #end
    if (!waitingForClick)
      replayIntro();
    resize();
    render();
    lastStamp = Timer.stamp();
    addEventListener(Event.ENTER_FRAME, _ -> update());
  }

  function resize(): Void {
    var scale = Math.min(stage.stageWidth / 800, stage.stageHeight / 600);
    if (scale <= 0)
      return;
    canvas.scaleX = canvas.scaleY = scale;
    canvas.x = (stage.stageWidth - 800 * scale) / 2;
    canvas.y = (stage.stageHeight - 600 * scale) / 2;
  }

  function startLevel(player: Player, skipLaugh: Bool): Void {
    cutscene.stop();
    audio.prepareLevel(player.nextLevel);
    level = new Level(player.nextLevel, player.mode, player.name, playEvent, () -> cutscene.isPlaying, {lives: player.lives, skipLaugh: skipLaugh});
    Mouse.hide();
  }

  function playEvent(event: LevelEvent): Void {
    switch (event) {
      case Video(name):
        cutscene.playNew(name);
      case StopVideo:
        cutscene.stop();
      case Cue(sound):
        audio.playCue(sound);
      case Music(command):
        audio.playLevelMusic(command);
    }
  }

  function replayIntro(): Void {
    waitingForClick = false;
    audio.stopMusic();
    introIndex = 0;
    nextIntro();
  }

  function nextIntro(): Void {
    while (introIndex < introClips.length) {
      cutscene.playNew(introClips[introIndex++]);
      if (cutscene.isPlaying)
        return;
    }
    finishIntro();
  }

  function finishIntro(): Void {
    cutscene.stop();
    introIndex = -1;
    menu.showMain();
    audio.playMenu();
  }

  function stopMedia(): Void {
    cutscene.stop();
    audio.stopAll();
  }

  function quit(): Void {
    stopMedia();
    #if html5
    waitingForClick = true;
    #else
    lime.system.System.exit(0);
    #end
  }

  function update(): Void {
    var now = Timer.stamp();
    var dt = Math.max(0, Math.min(0.25, now - lastStamp));
    lastStamp = now;
    if (!waitingForClick) {
      cutscene.update();
      if (introIndex >= 0) {
        if (!cutscene.isPlaying)
          nextIntro();
      } else if (level == null) {
        menu.update(dt);
        syncTextInput();
        menu.hover = menu.hit((stage.mouseX - canvas.x) / canvas.scaleX, (stage.mouseY - canvas.y) / canvas.scaleY);
      } else if (!confirmExit) {
        level.update(dt);
        if (level.result != null) {
          cutscene.stop();
          menu.complete({
            number: level.number,
            bonus: level.bonus,
            canlar: level.canlar,
            result: level.result,
            flawlessBonus: level.flawlessBonus
          });
          level = null;
          audio.finishLevel();
          Mouse.show();
        }
      }
    }
    render();
  }

  function render(): Void {
    menuView.visible = level == null && introIndex < 0;
    stageView.visible = level != null;
    if (menuView.visible)
      menuView.draw(menu);
    if (stageView.visible)
      stageView.draw(level);

    overlay.begin();
    if (level != null)
      StageView.drawOverlay(level, overlay);
    if (waitingForClick) {
      overlay.box(0, 0, 800, 600, 0, 0.55);
      overlay.box(250, 245, 300, 110, 0x0A0F24, 0.96, 8);
      overlay.text("Başlat", 250, 270, 300, 35, CENTER);
      overlay.text("Click or press Enter", 250, 318, 300, 16, CENTER);
    }
    if (confirmExit) {
      overlay.box(170, 165, 460, 270, 0x0A0F24, 0.92, 8);
      overlay.text("Oyundan çık?", 180, 182, 440, 35, CENTER);
      overlay.text("Evet: Enter   Hayır: Esc", 180, 246, 440, 22, CENTER);
    }
    if (showTrace && introIndex < 0) {
      overlay.box(0, 0, level == null ? 185 : 800, 26, 0, 0.85);
      var message = level == null ? "Menu Score " + menu.scoreFrame() : 'Score ${level.frame}   member ${level.cel}   currentBaba ${level.currentBaba}'
        + '   tusenable ${level.tusenable ? "1" : "0"}   idlex ${level.idlex()}   bonus ${level.bonus}';
      overlay.text(message, 8, 3, 790, 16);
    }
    overlay.end();
  }

  function syncTextInput(): Void {
    var editing = level == null && introIndex < 0 && menu.acceptsText();
    if (stage.window.textInputEnabled != editing)
      stage.window.textInputEnabled = editing;
  }

  function mouseUp(event: MouseEvent): Void {
    if (waitingForClick) {
      replayIntro();
      return;
    }
    if (introIndex >= 0) {
      finishIntro();
      return;
    }
    if (level == null) {
      menu.mouseUp((event.stageX - canvas.x) / canvas.scaleX, (event.stageY - canvas.y) / canvas.scaleY, Timer.stamp());
      syncTextInput();
    }
  }

  function keyUp(event: KeyboardEvent): Void {
    var key: GameKey = switch (event.keyCode) {
      case Keyboard.F3: F3;
      case Keyboard.ESCAPE: Escape;
      case Keyboard.ENTER: Enter;
      case Keyboard.BACKSPACE: Backspace;
      case Keyboard.UP: Up;
      case Keyboard.LEFT: Left;
      case Keyboard.DOWN: Down;
      case Keyboard.SPACE: Space;
      case Keyboard.P: P;
      case Keyboard.S: S;
      case Keyboard.Y: Y;
      case Keyboard.N: N;
      default: return;
    };
    if (key == F3) {
      showTrace = !showTrace;
    } else if (waitingForClick) {
      if (key == Enter)
        replayIntro();
    } else if (confirmExit) {
      if (key == Escape || key == N) {
        confirmExit = false;
        cutscene.resume();
      } else if (key == Enter || key == Y) {
        confirmExit = false;
        cutscene.stop();
        level.abort();
      }
    } else if (introIndex >= 0) {
      if (key == Escape || key == Enter)
        finishIntro();
    } else if (level == null) {
      menu.keyUp(key);
      syncTextInput();
    } else if (key == Escape) {
      cutscene.pause();
      confirmExit = true;
    } else {
      level.keyUp(key);
    }
  }
}
