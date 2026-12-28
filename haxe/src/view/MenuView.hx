package view;

import game.MenuModel;

class MenuView extends ScoreView {
  static final mainArrowY = [37, 108, 177, 244, 316];

  public function draw(menu: MenuModel): Void {
    begin();
    var player = menu.player();
    var hover = menu.hover != null ? menu.hover.action : null;
    switch (menu.screen) {
      case MainMenu, Surprise:
        art(221, 0, 0);
        for (i in 0...mainArrowY.length) {
          var button = MenuModel.mainButtons[i];
          art(223 + i, button.x, button.y);
          if (menu.hover == button)
            art(222, 750, mainArrowY[i]);
        }
        if (hover == null)
          art(222, 750, mainArrowY[0]);
        art(61, 17, 501, 1, 150, 94);
        art(195, 744, 410);
        art(196, 744, 477);
        art(331, 743, 542);
        text(player.name, 18, 149, 300);
        if (hover == Help)
          art(341, 65, 41);
        if (menu.screen == Surprise) {
          box(175, 240, 450, 116, 0x0A0F24, 0.96);
          text("Eski Son Cin web sayfası açılmıyor.\nGeri dönmek için tıklayın.", 185, 265, 430, 22, CENTER, 0xFFFFFF, true);
        }
      case Players:
        art(231, 0, 0);
        art(hover == Back ? 235 : 234, 70, 38);
        art(hover == Erase ? 233 : 232, 70, 115);
        var hoveredProfile = switch (hover) {
          case SelectProfile(index): index;
          default: 0;
        };
        for (i in 1...7) {
          var entry = menu.players.get(i);
          var selected = i == menu.selected;
          var color = selected ? 0xFFFF00 : 0xFFFFFF;
          var y = 52 + (i - 1) * 47;
          text(menu.editing && selected ? menu.input + "_" : entry.name, 383, y, 190, 22, LEFT, color);
          text(Std.string(MenuModel.total(entry)), 576, y + 8, 98, 22, CENTER, color);
          text(entry.nextLevel == 8 ? "-" : Std.string(entry.nextLevel), 685, y + 8, 65, 22, LEFT, color);
          if (hoveredProfile == i)
            art(222, 749, y + 1);
        }
        art(237, 10, 538);
        art(331, 737, 542);
        if (hover == Back)
          art(222, 178, 46);
        else if (hover == Erase)
          art(222, 178, 125);
        if (hover == Help)
          art(342, 148, 61);
      case Start:
        art(21, -12, 0);
        for (i in 0...MenuModel.levelRows.length) {
          var number = i + 1;
          var y = MenuModel.levelRows[i];
          art(21 + number, 588, y, number == player.nextLevel ? 1 : 0.4);
          if (player.scores.exists(number))
            text(Std.string(player.scores.get(number)), 591, y + 13, 141, 22, CENTER);
        }
        if (menu.canPlay())
          art(hover == Play ? 30 : 29, 6, 376);
        art(hover == Back ? 40 : 39, 103, 376);
        art(hover == Restart ? 187 : 186, 21, 433);
        if (player.nextLevel == 1 || player.mode == Novice)
          art(player.mode == Novice ? 181 : 182, 288, 73);
        if (player.nextLevel == 1 || player.mode == Expert)
          art(player.mode == Expert ? 183 : 184, 391, 73);
        if (player.mode == Expert)
          for (i in 0...player.lives)
            art(140, 698 - i * 60, 16);
        if (menu.canSkipLaugh())
          art(menu.skipLaugh ? 192 : 191, 652, MenuModel.levelRows[player.nextLevel - 1]);
        art(331, 746, 107);
        if (hover == Help)
          art(343, 15, 138);
      case Rules:
        art(207, 0, 0);
        art(hover != null ? 40 : 39, 683, 11);
      case Credits:
        art(371, 0, 0);
        art(372, 23, 599 - (menu.elapsed * 70) % 1800);
        art(373, 0, 0);
        art(hover != null ? 40 : 39, 674, 542);
      case Scores:
        art(86, 0, 0);
        for (i in 0...Std.int(Math.min(10, menu.ranking.length))) {
          var score = menu.ranking[i];
          text(score.name, 452, 60 + i * 25, 170);
          text(Std.string(score.points), 623, 60 + i * 25, 88, 22, RIGHT);
        }
        art(hover != null ? 40 : 39, 20, 442);
      case Result:
        art(46, 0, 0);
        for (i in 0...menu.result.number)
          art(211, 242 - i * 37, 480);
        if (menu.result.flawlessBonus > 0) {
          art(301, 407, 191);
          if (player.mode == Expert)
            art(303, 475, 262);
          else
            art(302, 476, 259);
        }
      case ScoreName:
        art(46, 0, 0);
        text(Std.string(MenuModel.total(player)), 396, 165, 324, 22, CENTER);
        text(menu.input + "_", 397, 246, 320);
        art(hover != null ? 235 : 234, 42, 521);
      case GameOver:
        art(89, 0, 0);
      case News:
        art(241, 0, 0);
        art(245, 0, 21);
        art(244, 401, 268);
        art(246, 225, 14);
    }
    end();
  }

  function art(member: Int, x: Float, y: Float, alpha = 1.0, width: Null<Int> = null, height: Null<Int> = null): Void {
    bitmap("menu", member, x, y, 0, 0, alpha, width, height);
  }
}
