import "data/02.txt" as input : Str

Option(a) : [Some(a), None]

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

defaultw : () -> Waypoint
defaultw = || Red

value : Waypoint -> U64
value = |waypoint| match waypoint {
  Red => 1
  Orange => 2
  Yellow => 3
  Green => 4
  Blue => 5
  Violet => 6
}

vrev : Waypoint -> U64
vrev = |waypoint| match waypoint {
  Red => 1
  Violet => 2
  Blue => 3
  Green => 4
  Yellow => 5
  Orange => 6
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
  .fold(Dict.empty(), |acc, w| {
      acc.insert(w, (acc.get(w) ?? 0) + 1)
  })
  .to_list()
  .keep_if(|(_w, n)| n > 0) # Shouldn't be an issue?
  .sort_by(|(w, _n)| vrev(w))
  .map(|(w, n)| (w, U64.max(n-1, 0) * 6)) # Get the internal distances
  .fold({ prev: defaultw(), total: 0 }, |{ prev, total }, (w, d)| ({
    prev: w,
    total: total + dist(prev, w) + d
  }))
  .total

expect solve("vrvbvg") == 33
expect solve("groovyyoyo") == 55
expect solve("roygbvroygbvroygbv") == 103

main! = |_args| {
    echo!("Answer: ${solve(input).to_str()}\n")
    Ok({})
}
