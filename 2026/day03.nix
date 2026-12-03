let
  pkgs = import <nixpkgs> { };
  lib = pkgs.lib;
  input = lib.readFile ./inputs/day03.txt;

  parseInput = lib.flip lib.pipe [
    lib.trim
    (lib.splitString "\n")
    (lib.map lib.stringToCharacters)
  ];

  elemAtSafe =
    list: i: if list == null || i < 0 || i >= lib.length list then null else lib.elemAt list i;
  cellAt =
    grid: x: y:
    elemAtSafe (elemAtSafe grid y) x;
  mapGrid = fn: lib.imap0 (y: lib.imap0 (x: fn x y));
  sumList = lib.foldl lib.add 0;
  # avoid exceeding max call depth by folding over one row at a time
  sumGrid = grid: sumList (lib.map sumList grid);

  countSquares' =
    useRot: grid:
    let
      sizeX = lib.length (lib.head grid);
      sizeY = lib.length grid;

      cellAt' = cellAt grid;
      isSquare =
        # rot is zero in part 1
        x: y: rot: side:
        cellAt' x y == "#"
        && cellAt' (x + side) (y + rot) == "#"
        && cellAt' (x - rot) (y + side) == "#"
        && cellAt' (x + side - rot) (y + side + rot) == "#";

      mkTransformationList =
        x: y:
        let
          rangeLength = sizeX - x - 1;
          rotLength = sizeY - y - 1;
        in
        if useRot then
          lib.flatten (
            lib.map (
              side:

              lib.map (rot: {
                inherit side rot;
              }) (lib.range 0 rotLength)
            ) (lib.range 1 rangeLength)
          )
        else
          lib.map (side: {
            inherit side;
            rot = 0;
          }) (lib.range 1 rangeLength);

      countSquare =
        x: y:
        lib.pipe (mkTransformationList x y) [
          (lib.filter ({ rot, side }: isSquare x y rot side))
          lib.length
        ];

      mapGrid' = mapGrid (
        x: y: cell:
        if cell == "#" then countSquare x y else 0
      );
    in
    sumGrid (mapGrid' grid);

  mkPart1 = lib.flip lib.pipe [
    parseInput
    (countSquares' false)
  ];

  mkPart2 = lib.flip lib.pipe [
    parseInput
    (countSquares' true)
  ];
in
assert
  mkPart1 ''
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
  '' == 1;
assert
  mkPart1 ''
    .##..
    .##.#
    .....
    #.##.
    ..##.
  '' == 2;
assert
  mkPart1 ''
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
  '' == 5;
assert
  mkPart1 ''
    #####
    #####
    #####
    #####
    #####
  '' == 30;
assert
  mkPart2 ''
    #.###
    .##.#
    ##.##
    .#.#.
    .##.#
  '' == 5;
assert
  mkPart2 ''
    #######
    #######
    #######
    #######
    #######
    #######
    #######
  '' == 196;
{
  part1 = mkPart1 input;
  part2 = mkPart2 input;
}
