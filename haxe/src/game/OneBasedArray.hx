package game;

class OneBasedArray<T> {
  final values: Array<T> = [];

  public function new() {}

  public var length(get, never): Int;

  function get_length(): Int
    return values.length;

  public function get(index: Int): Null<T>
    return index >= 1 && index <= values.length ? values[index - 1] : null;

  public function push(value: T): Void
    values.push(value);
}
