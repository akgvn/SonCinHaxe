package game;

typedef Post = {
  var height: Int;
  var weak: Bool;
}

typedef CourseData = {
  var posts: OneBasedArray<Post>;
  var sodaSpawns: Map<Int, Bool>;
  var introSeconds: Null<Float>;
}

private typedef AuthoredCourse = {
  var blocks: Array<Array<Int>>;
  var soda: Array<Int>;
  var introSeconds: Null<Float>;
}

class Courses {
  public static var count(get, never): Int;

  static function get_count(): Int
    return authored.length;

  // levshr/181.ls–187.ls. Keep the authored lbs blocks in order.
  // Height 4 is a gap; negative values mark weak posts.
  static final authored: Array<AuthoredCourse> = [
    { // Adalar
      blocks: [
        [
          2, 2, 2, 2, 2, 2, 2, 4, 2, 2, 2, 2, 1, 2, 3, 2, -3, 4, 3, 4, -3, 2, 4, -2, 2, 2, -2, 1, 4, -1, 2, 3, 3, 4, -3, 2, 1, 1, -1, 2, -2, 3, -3,
          4, -3,
          2, -1, 1, 1, 1
        ]
      ],
      soda: [],
      introSeconds: 1
    },
    { // Sarayburnu
      blocks: [
        [2, 2, 1, 4, -1, 2, -3, 2, 2, -1, 4, 1, 2, 3, 3],
        [4, 3, 2, -1, 2, 2, 1, 4, -1, 2, 2, 2, -2, 2, 2],
        [3, 4, 3, 4, -3, 2, 2, 2, 1, -1, 4, 1, 2, 3, 3],
        [-3, 2, 1, 2, -2, 4, 2, 2, 3, 4, 3, 2, -3, 2, 3]
      ],
      soda: [6, 14, 20, 30, 40],
      introSeconds: null
    },
    { // Surlar
      blocks: [
        [2, 2, -3, 4, 3, 2, 2, -1, 1, 4, 1, 2, 3, 4, 3, 2, 1, -1],
        [-2, 3, 4, 3, 4, 3, -2, 1, 4, -1, 2, 2, -1, 2, 1, -2, 1, 1],
        [4, 1, 2, 3, -3, 2, 1, 4, -1, 2, 4, -2, 2, 4, -2, 2, -3, 3],
        [2, 1, 1, 2, 1, -1, 4, 1, 2, -3, -3, 4, 3, 2, 4, -2, -1, 1]
      ],
      soda: [4, 10, 15, 25, 45],
      introSeconds: 3
    },
    { // Galata
      blocks: [
        [2, 1, -1, -2, 3, 2, 4, 2, 1, 4, -1, 2, 2, 3, 2, 3, 4, -3, -3, -2, 2],
        [3, 3, 2, 4, -2, 3, -2, -1, 1, 2, -1, 2, 4, 2, 3, -3, 2, 1, 1, 2, -2],
        [3, 2, 1, 2, 3, -2, 1, 4, 1, -1, -1, 2, 2, -3, 4, -3, -2, 1, 2, 3, 3],
        [3, 3, 3, 4, 3, 3, 2, 1, 1, -2, -1, 4, -1, 4, -1, 2, -2, -3, 4, 3, 3]
      ],
      soda: [4, 25, 30, 35, 60],
      introSeconds: 2
    },
    { // Çamlıca
      blocks: [
        [1, 1, 4, 1, -1, -2, -1, 2, 3, 2, 4, -2, 1, 2, 3, 3, 4, 3, -2, 4, -2, 1, 2, -3, 3],
        [2, 2, -3, 2, 1, 1, 2, 1, -2, 4, -2, 2, 1, 4, 1, 1, -2, -3, 3, 4, -3, -2, 1, 1, 1],
        [2, 4, 2, 2, 2, 2, 1, 4, 1, -2, -3, -3, -3, 2, 1, 4, -1, 2, 3, 2, 3, -2, 2, -1, 1],
        [2, 3, -2, 3, 4, 3, 4, -3, 2, 2, 1, -1, -2, 1, 4, 1, 4, -1, 2, 2, 1, -2, -3, 2, 2]
      ],
      soda: [20, 25, 50, 55, 60],
      introSeconds: 2
    },
    { // Levent
      blocks: [
        [
          2, 1, 4, 1, 2, -3, 3, -2, 1, -2, 1, -2, 4, -2, -3, 2, -1, 1, 2, 1, 4, 1, 2, 2, -2, 3, 2, 2
        ],
        [
          3, 3, 2, 1, 2, 4, -2, 1, -2, -3, 2, 1, 1, 2, 3, 3, 4, 3, 2, 3, 4, 3, -2, -2, -2, 1, -1, -1
        ],
        [
          2, 1, 2, -2, 3, 4, -3, 2, -1, 1, 4, 1, 2, 3, 3, 2, 4, 2, 2, 2, -2, -3, 4, -3, 4, -3, -2, 2
        ],
        [
          1, 1, 4, 1, -2, 3, 4, -3, -2, 2, 3, 4, 3, 2, 1, 1, 1, 2, 1, 1, -1, -2, 4, -2, -3, 4, -3, 3
        ]
      ],
      soda: [30, 35, 40, 60, 80],
      introSeconds: 2
    },
    { // Taksim
      blocks: [
        [
          1, 2, -1, 2, -1, -2, 1, 4, -1, -2, 3, 2, 2, -3, 3, 2, -1, 1, 4, -1, 1, 2, 2, 2, -3, 3, 4, 3, -2, 1, 1
        ],
        [
          2, 2, 1, -2, 4, -2, 4, -2, 3, 4, 3, 2, 2, -1, -1, 2, 1, -2, -3, 3, 4, -3, 2, 4, 2, -1, 2, -2, 4, 2, 2
        ],
        [
          1, 4, -1, 4, -1, -2, 1, 2, -3, 3, -2, 4, 2, -1, -1, 2, 4, 2, 1, 1, 4, 1, -2, 1, 2, -3, 2, -1, 4, 1, 1
        ],
        [
          2, 2, 3, -2, 3, 3, -3, 4, -3, 2, -1, 1, -2, 1, 2, 1, 4, 1, -2, -2, 3, 2, 2, -1, 4, -1, -2, 4, 2, 2, 2
        ]
      ],
      soda: [3, 25, 45, 65, 95, 100],
      introSeconds: 2
    }
  ];

  public static function create(number: Int): CourseData {
    var course = authored[number - 1];
    if (course == null)
      throw 'No such course: $number';
    var posts = new OneBasedArray<Post>();
    for (block in course.blocks)
      for (height in block)
        posts.push({height: height < 0 ? -height : height, weak: height < 0});
    if (number > 1) {
      // levshr/170.ls: LevelSonunuDuzenle aligns and reinforces the finish.
      var penultimate = posts.get(posts.length - 1);
      var finish = posts.get(posts.length);
      finish.height = penultimate.height;
      penultimate.weak = finish.weak = false;
    }
    return {posts: posts, sodaSpawns: [for (position in course.soda) position => true], introSeconds: course.introSeconds};
  }
}
