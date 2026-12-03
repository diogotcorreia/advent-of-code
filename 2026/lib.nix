# Extra lib for advent of code
{ lib }:
let
  # Generate an attrset containing as keys the elements of a list
  # and as values how many times each element appears in the list.
  # countElems :: [a] -> {{ a :: Int }}
  countElems = lib.foldl (acc: n: acc // { ${n} = (acc.${n} or 0) + 1; }) { };

  # Filter elements in a grid according to a given predicate.
  # filterGrid :: (Int (x) -> Int (y) -> a) -> [[a]] -> [[a]]
  filterGrid = fn: lib.imap0 (y: lib.ifilter0 (x: fn x y));

  # Same as lib.elemAt, but returns null if out of bounds.
  # elemAtSafe :: [a] -> Int -> a
  elemAtSafe =
    list: i: if list == null || i < 0 || i >= lib.length list then null else lib.elemAt list i;

  # Get the element in a given position on a grid (nested list).
  # cellAt :: [[a]] -> Int (x) -> Int (y) -> a
  cellAt =
    grid: x: y:
    elemAtSafe (elemAtSafe grid y) x;

  # Map the values of a grid.
  # mapGrid :: (Int (x) -> Int (y) -> a) -> [[a]] -> [[a]]
  mapGrid = fn: lib.imap0 (y: lib.imap0 (x: fn x y));

  # Sum all numbers of a list.
  # sumList :: [a] -> a
  sumList = lib.foldl lib.add 0;
  # Sum all numbers in the cells of a grid.
  # sumGrid :: [[a]] -> a
  # avoid exceeding max call depth by folding over one row at a time
  sumGrid = grid: sumList (lib.map sumList grid);
in
{
  inherit
    countElems
    filterGrid
    elemAtSafe
    cellAt
    mapGrid
    sumList
    sumGrid
    ;
}
