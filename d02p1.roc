import "data/02.txt" as input : Str

Waypoint : [Red, Orange, Yellow, Green, Blue, Violet]
parsew : U8 -> Waypoint
parsew = |b| match b {
  'r' => Red
  'o' => Orange
  'y' => Yellow
  'g' => Green
  'b' => Blue
  'v' => Violet
  _ => crash "Unexpected waypoint byte ${b.to_str()}"
}

value : Waypoint -> U64
value = |waypoint| match waypoint {
  Red => 1
  Orange => 2
  Yellow => 3
  Green => 4
  Blue => 5
  Violet => 6
}

dist = |from, to| {
  start = value(from)
  end = value(to)
  if end > start { end - start } else { (6-start) + end }
}

solve : Str -> U64
solve = |text| text
  .trim()
  .to_utf8()
  .map(parsew)
  .fold({ d: 0, p: Red }, |state, w| ({
    d: state.d + dist(state.p, w),
    p: w,
  })).d

expect solve("roygbv") == 11
expect solve("vbgyor") == 30
expect solve("vvvvvv") == 35

main! = |_args| {
    echo!("Answer: ${solve(input).to_str()}\n")
    Ok({})
}
