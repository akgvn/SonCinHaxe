import game.MenuModel;
import utest.Assert;

class MenuTest extends utest.Test {
  public function testProfileAndLevelOneBoundary(): Void {
    var saved: Null<String> = null;
    var store: Store = {read: _ -> saved, write: (_, value) -> saved = value};
    var launches = 0;
    var intros = 0;
    var menu = new MenuModel(store, _ -> launches++, () -> intros++, () -> {});
    menu.hover = menu.hit(580, 255);
    Assert.equals(49, menu.scoreFrame());
    menu.mouseUp(580, 255, 0);
    Assert.equals(1, intros);
    menu.mouseUp(600, 110, 1);
    Assert.equals("players", menu.screen);
    menu.mouseUp(400, 100, 2);
    menu.mouseUp(400, 100, 2.2);
    Assert.equals(2, menu.selected);
    Assert.isTrue(menu.editing);
    menu.textInput("Çınar%Ş");
    menu.keyUp("backspace");
    menu.keyUp("return");
    menu.mouseUp(72, 40, 3);
    menu.keyUp("return");
    menu.mouseUp(405, 80, 4);
    Assert.equals("uzman", menu.player().mode);
    menu.keyUp("return");
    Assert.equals(1, launches);
    menu.complete({
      number: 1,
      result: "clear",
      bonus: 0,
      canlar: 2,
      flawlessBonus: 3000
    });
    Assert.equals("result", menu.screen);
    menu.update(2.99);
    Assert.equals("result", menu.screen);
    menu.update(0.02);
    Assert.equals("start", menu.screen);
    Assert.isFalse(menu.canPlay());
    menu.keyUp("return");
    Assert.equals(1, launches);
    Assert.stringContains("Çınar%25", saved);
    menu = new MenuModel(store, _ -> launches++, () -> {}, () -> {});
    Assert.equals(2, menu.selected);
    Assert.equals("Çınar%", menu.player().name);
    Assert.equals(2, menu.player().nextLevel);
    Assert.equals(2, menu.player().lives);
    Assert.isTrue(menu.player().scores.exists(1));
    menu.keyUp("return");
    menu.mouseUp(22, 440, 5);
    Assert.equals("Çınar%", menu.player().name);
    Assert.equals("uzman", menu.player().mode);
    Assert.equals(5, menu.player().lives);
    Assert.isTrue(menu.canPlay());
    menu.complete({
      number: 1,
      result: "gameOver",
      bonus: -99,
      canlar: 0,
      flawlessBonus: 0
    });
    menu.update(3);
    Assert.equals("start", menu.screen);
    Assert.isFalse(menu.canPlay());
  }
}
