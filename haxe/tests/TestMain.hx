import utest.UTest;

class TestMain {
  static function main() {
    UTest.run([new Level1Test(), new CoursesTest(), new MenuTest()]);
  }
}
