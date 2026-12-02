let
  pkgs = import <nixpkgs> { };
  lib = pkgs.lib;
  input = lib.readFile ./inputs/day02.txt;

  mod =
    a: b:
    let
      r = a - (b * (a / b));
    in
    if r <= 0 then r + b else r;

  parseWaypoint =
    w:
    {
      r = 0;
      o = 1;
      y = 2;
      g = 3;
      b = 4;
      v = 5;
    }
    .${w};

  calcDistance = prevPos: nextPos: mod (nextPos - prevPos) 6;
  step =
    acc: w:
    let
      w' = parseWaypoint w;
    in
    {
      distance = acc.distance + calcDistance acc.pos w';
      pos = w';
    };

  mkPart1 = lib.flip lib.pipe [
    lib.trim
    lib.stringToCharacters
    (lib.foldl step {
      distance = 0;
      pos = 0;
    })
    (x: x.distance)
  ];

  countInstructions = lib.foldl (acc: n: acc // { ${n} = (acc.${n} or 0) + 1; }) { };
  maxDistance =
    counts:
    lib.pipe "rvbgyo" [
      lib.stringToCharacters
      (lib.filter (w: lib.hasAttr w counts))
      (lib.map (w: {
        count = counts.${w};
        id = parseWaypoint w;
      }))
      (lib.foldl (
        {
          pos ? 0,
          dist ? 0,
        }:
        { count, id }: {
          pos = id;
          dist = dist + (count - 1) * 6 + (calcDistance pos id);
        }
      ) { })
      (x: x.dist)
    ];

  mkPart2 = lib.flip lib.pipe [
    lib.trim
    lib.stringToCharacters
    countInstructions
    maxDistance
  ];
in
assert calcDistance 0 1 == 1;
assert calcDistance 5 0 == 1;
assert calcDistance 0 0 == 6;
assert mkPart1 "roygbv" == 11;
assert mkPart1 "vbgyor" == 30;
assert mkPart1 "vvvvvv" == 35;
assert mkPart2 "rybryb" == 32;
assert mkPart2 "vrvbvg" == 33;
assert mkPart2 "groovyyoyo" == 55;
assert mkPart2 "roygbvroygbvroygbv" == 103;
{
  part1 = mkPart1 input;
  part2 = mkPart2 input;
}
