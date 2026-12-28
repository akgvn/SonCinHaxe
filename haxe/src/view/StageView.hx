package view;

import game.Level;

class StageView extends ScoreView {
  static final characterAnchors = [
    [-39, 7],
    [-39, 7],
    [-58, 13],
    [-58, 13],
    [-63, 86],
    [-63, 86],
    [-63, 135],
    [-64, 146],
    [-64, 146],
    [-65, 173],
    [-65, 173],
    [-64, 201],
    [-64, 201],
    [-62, 199],
    [-62, 199],
    [-55, 193],
    [-49, 101]
  ];
  static final shieldAnchors = [
    [-26, 20],
    [-26, 20],
    [-45, 26],
    [-45, 26],
    [-50, 99],
    [-50, 99],
    [-50, 148],
    [-51, 159],
    [-51, 159],
    [-52, 186],
    [-52, 186],
    [-51, 218],
    [-51, 218],
    [-49, 213],
    [-49, 213],
    [-42, 206],
    [-36, 114]
  ];

  public function draw(level: Level): Void {
    begin();
    if (level.frame <= 6)
      bitmap("lev1", 161, 400, 300, 400, 300);
    else if (level.frame < 67)
      playfield(level);
    end();
  }

  public static function drawOverlay(level: Level, overlay: ScoreView): Void {
    if ((level.frame >= 35 && level.frame <= 44) || (level.frame >= 60 && level.frame <= 63)) {
      overlay.box(0, 0, 800, 520, 0x000000, 0.4);
      overlay.text("-" + level.dusmebonusu, 629, 6, 117, 35, CENTER);
    }
    if (level.paused)
      overlay.text("Duraklatıldı", 0, 280, 800, 35, CENTER);
  }

  function playfield(level: Level): Void {
    bitmap("levshr", 1, 400, 300, 400, 300);
    var far = level.backdrops[0];
    var near = level.backdrops[1];
    bitmap("lev1", 7, far.x, 523, 0, 326);
    bitmap("lev1", 7, far.secondX, 523, 0, 326);
    bitmap("lev1", 3, near.x, 521, 0, 216);
    bitmap("lev1", 3, near.secondX, 521, 0, 216);

    var falling = level.falling;
    if (falling != null) {
      if (level.frame <= 26 || (level.frame >= 47 && level.frame <= 51))
        bitmap("levshr", 39, falling.x, falling.y, -55, 193);
    } else {
      var anchor = characterAnchors[level.cel - 21];
      if (level.shieldAt != null) {
        var shield = shieldAnchors[level.cel - 21];
        bitmap("levshr", level.cel + 70, level.cinX, level.cinY, shield[0], shield[1]);
      }
      bitmap("levshr", level.cel, level.cinX, level.cinY, anchor[0], anchor[1]);
    }

    for (slot in 1...level.platforms.length + 1) {
      var platform = level.platforms.get(slot);
      if (platform.finish)
        bitmap("levshr", 41, platform.x, platform.y, 63, 366);
      else if (platform.weak)
        bitmap("lev1", 42, platform.x, platform.y, 44, 136);
      else
        bitmap("lev1", 41, platform.x, platform.y, 39, 138);
    }

    bitmap("lev1", 112, 400, 300, 399, -218);
    bitmap("lev1", 117, 92, 559, 63, 24);
    var percent = level.currentBaba / level.posts.length * 100;
    var visibleWidth = 126 * (percent + 1) / 100;
    box(155 - visibleWidth, 535, visibleWidth, 48, 0x000000, 0.75);
    text(Std.string(level.bonus), 167, 546, 130);
    text(level.playerName, 626, 541, 150, 22, CENTER);
    text('${level.currentBaba} / ${level.posts.length}', 31, 545, 114, 16, CENTER);

    var moves = level.idlex();
    bitmap("lev1", 113, 402, 430, 385, 283, moves.indexOf("U") >= 0 || moves.indexOf("J") >= 0 ? 1 : 0.4);
    bitmap("lev1", 114, 398, 430, 326, 283, moves.indexOf("L") >= 0 ? 1 : 0.4);
    bitmap("lev1", 115, 396, 431, 264, 283, moves.indexOf("D") >= 0 ? 1 : 0.4);
    for (i in 0...level.kackalkan)
      bitmap("levshr", 78, 401 + i * 55, 318, 387, 224);
    if (level.expert)
      for (i in 0...level.canlar)
        bitmap("levshr", 48, 36 + i * 55, 38, 23, 23);
  }
}
