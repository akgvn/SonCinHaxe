package game;

typedef Post = {
  var height: Int;
  var weak: Bool;
}

class Courses {
  public static inline var count = 1;
  public static inline var introSeconds = 1.0;

  public static function newPosts(): OneBasedArray<Post> {
    // levshr/181.ls: setBabaSirasi (Adalar). 4 is a gap; negative is weak.
    var heights = [
      2, 2, 2, 2, 2, 2, 2, 4, 2, 2, 2, 2, 1, 2, 3, 2, -3, 4, 3, 4, -3, 2, 4, -2, 2, 2, -2, 1, 4, -1, 2, 3, 3, 4, -3, 2, 1, 1, -1, 2, -2, 3, -3, 4, -3,
      2, -1, 1, 1, 1
    ];
    var posts = new OneBasedArray<Post>();
    for (height in heights)
      posts.push({height: height < 0 ? -height : height, weak: height < 0});
    return posts;
  }
}
