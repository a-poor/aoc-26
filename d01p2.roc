import "data/01.txt" as input : Str

solve : Str -> U64
solve = |text| text
  .split_on("\n")
  .map(Str.trim)
  .keep_if(|s| s != "")
  .map(|s| U64.from_str(s) ?? crash "Invalid number: ${Str.inspect(s)}")
  .fold(Dict.empty(), |acc, n| {
    prev = acc.get(n) ?? 0
    acc.insert(n, prev + 1)
  })
  .to_list()
  .sort_by(|(_key, val)| val) # Swapped `.sort_by_reversed(...)` with `.sort_by(...)`
  .take_first(3) # Magic number
  .map(|(key, _val)| key)
  .fold(1, |acc, n| acc * n)

sample =
  \\57
  \\57
  \\55
  \\57
  \\76
  \\78
  \\57
  \\45
  \\43
  \\78
  \\43
  \\76
  \\43
  \\78
  \\57
  \\45
  \\57
  \\76
  \\43
  \\43
  \\76
expect solve(sample) == 193050

main! = |_args| {
    echo!("${solve(input).to_str()}\n")
    Ok({})
}
