let
  pkgs = import <nixpkgs> { };
  lib = pkgs.lib;
  input = lib.readFile ./inputs/day01.txt;

  ids = lib.pipe input [
    (lib.splitString "\n")
    (lib.filter (x: x != ""))
  ];

  counts = lib.foldl (acc: n: acc // { ${n} = (acc.${n} or 0) + 1; }) { } ids;

  sortedCounts = lib.pipe counts [
    lib.attrsToList
    (lib.sortOn (x: x.value))
  ];

  mkResult =
    sortedCounts:
    lib.pipe sortedCounts [
      (lib.sublist 0 3)
      (lib.map (x: lib.toInt x.name))
      (lib.foldl (acc: n: acc * n) 1)
    ];
in
{
  part1 = mkResult (lib.reverseList sortedCounts);
  part2 = mkResult sortedCounts;
}
