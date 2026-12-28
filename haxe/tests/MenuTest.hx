import game.MenuModel;
import game.Difficulty;
import game.MenuScreen;
import utest.Assert;

class MenuTest extends utest.Test {
  public function testProfileAndProgression(): Void {
    var saved: Null<String> = null;
    var store: Store = {read: _ -> saved, write: (_, value) -> saved = value};
    var launches = 0;
    var intros = 0;
    var menu = new MenuModel(store, (_, _) -> launches++, () -> intros++, () -> {});
    menu.hover = menu.hit(580, 255);
    Assert.equals(49, menu.scoreFrame());
    menu.mouseUp(580, 255, 0);
    Assert.equals(1, intros);
    menu.mouseUp(600, 110, 1);
    Assert.equals(MenuScreen.Players, menu.screen);
    menu.mouseUp(400, 100, 2);
    menu.mouseUp(400, 100, 2.2);
    Assert.equals(2, menu.selected);
    Assert.isTrue(menu.editing);
    menu.textInput("Çınar%Ş");
    menu.keyUp(Backspace);
    menu.keyUp(Enter);
    menu.mouseUp(72, 40, 3);
    menu.keyUp(Enter);
    menu.mouseUp(405, 80, 4);
    Assert.equals(Difficulty.Expert, menu.player().mode);
    menu.keyUp(Enter);
    Assert.equals(1, launches);
    menu.complete({
      number: 1,
      result: Clear,
      bonus: 0,
      canlar: 2,
      flawlessBonus: 3000
    });
    Assert.equals(MenuScreen.Result, menu.screen);
    menu.update(2.99);
    Assert.equals(MenuScreen.Result, menu.screen);
    menu.update(0.02);
    Assert.equals(MenuScreen.Start, menu.screen);
    Assert.isTrue(menu.canPlay());
    menu.keyUp(Enter);
    Assert.equals(2, launches);
    Assert.stringContains("Çınar%25\tuzman\t2\t2\t0\t", saved);
    menu = new MenuModel(store, (_, _) -> launches++, () -> {}, () -> {});
    Assert.equals(2, menu.selected);
    Assert.equals("Çınar%", menu.player().name);
    Assert.equals(2, menu.player().nextLevel);
    Assert.equals(2, menu.player().lives);
    Assert.isTrue(menu.player().scores.exists(1));
    menu.keyUp(Enter);
    menu.mouseUp(22, 440, 5);
    Assert.equals("Çınar%", menu.player().name);
    Assert.equals(Difficulty.Expert, menu.player().mode);
    Assert.equals(5, menu.player().lives);
    Assert.isTrue(menu.canPlay());
    menu.complete({
      number: 1,
      result: GameOver,
      bonus: -99,
      canlar: 0,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.equals(MenuScreen.Start, menu.screen);
    Assert.isFalse(menu.canPlay());
  }

  public function testCampaignTransitionsAndRanking(): Void {
    var saved = "selected\t1\nplayer\t1\tÇınar\tuzman\t2\t3\t8510\t\t\t\t\t\t";
    var store: Store = {read: _ -> saved, write: (_, value) -> saved = value};
    var launched = 0;
    var skipped = false;
    var lives = 0;
    var menu = new MenuModel(store, (player, skip) -> {
      launched = player.nextLevel;
      lives = player.lives;
      skipped = skip;
    }, () -> {}, () -> {});
    menu.keyUp(Enter);
    Assert.isTrue(menu.canPlay());
    Assert.isFalse(menu.canSkipLaugh());
    menu.mouseUp(300, 90, 1);
    Assert.equals(Difficulty.Expert, menu.player().mode);
    menu.keyUp(Enter);
    Assert.equals(2, launched);
    Assert.equals(3, lives);
    Assert.isFalse(skipped);
    menu.complete({
      number: 2,
      result: Clear,
      bonus: 0,
      canlar: 3,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.equals(MenuScreen.Start, menu.screen);
    menu.keyUp(Enter);
    Assert.equals(3, launched);
    menu.complete({
      number: 3,
      result: Clear,
      bonus: 7800,
      canlar: 2,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.equals(MenuScreen.News, menu.screen);
    Assert.equals(249, menu.scoreFrame());
    menu.keyUp(Escape);
    Assert.equals(MenuScreen.News, menu.screen);
    menu.update(3);
    Assert.equals(MenuScreen.Start, menu.screen);
    Assert.isTrue(menu.canSkipLaugh());
    menu.mouseUp(680, 326, 2);
    Assert.isTrue(menu.skipLaugh);
    menu.keyUp(Enter);
    Assert.equals(4, launched);
    Assert.equals(2, lives);
    Assert.isTrue(skipped);
    menu.complete({
      number: 4,
      result: Clear,
      bonus: 0,
      canlar: 2,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.isFalse(menu.skipLaugh);
    for (i in 0...10)
      menu.ranking.push({name: "Oyuncu", points: 1000 - i});
    menu.complete({
      number: 7,
      result: Clear,
      bonus: 6500,
      canlar: 2,
      flawlessBonus: 3000
    });
    menu.update(3);
    Assert.equals(MenuScreen.ScoreName, menu.screen);
    Assert.isTrue(menu.acceptsText());
    Assert.equals("Çınar", menu.input);
    menu.textInput(" Ş");
    menu.textInput("X");
    menu.keyUp(Backspace);
    menu.mouseUp(50, 530, 3);
    Assert.equals(MenuScreen.Start, menu.screen);
    Assert.isFalse(menu.canPlay());
    Assert.equals(10, menu.ranking.length);
    Assert.equals("Çınar Ş", menu.ranking[0].name);
    Assert.equals(22810, menu.ranking[0].points);
    var loaded = new MenuModel(store, (_, _) -> {}, () -> {}, () -> {});
    Assert.equals(22810, loaded.ranking[0].points);
    Assert.equals("Çınar Ş", loaded.ranking[0].name);
    Assert.equals(8, loaded.player().nextLevel);
    Assert.equals(0, loaded.player().scores.get(2));
  }

  public function testCampaignScoreMustBeatTenthPlace(): Void {
    var menu = new MenuModel({read: _ -> null, write: (_, _) -> {}}, (_, _) -> {}, () -> {}, () -> {});
    for (i in 0...10)
      menu.ranking.push({name: "Oyuncu", points: 1000 - i});
    menu.complete({
      number: 7,
      result: Clear,
      bonus: 991,
      canlar: 5,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.equals(MenuScreen.Start, menu.screen);
    Assert.isFalse(menu.canPlay());
    Assert.equals(10, menu.ranking.length);
  }
}
