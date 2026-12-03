import Algorithms

struct Day03: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var map: [[CellType]] {
    data.split(separator: "\n").map { row in
      // Rows
      row.compactMap { cell in
        // Cell
        CellType(rawValue: cell)
      }
    }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    return countSquares(map)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: - Structs & Enums

  /// All the states a Cell can contain
  enum CellType: Character {
    case tree = "#"
    case ground = "."
  }
  
  // MARK: - Functions
  
  /// Returns the number of squares of trees found in the map
  private func countSquares(_ map: [[CellType]]) -> Int {
    var count = 0
    
    /// Scan the whole map starting from the top-left corner and looking towards
    /// the bottom-right corner, looking for squares of trees.
    /// A square is found if, from any cell containing a Tree of coordinates (x1, y1), there are
    /// trees in the coordinates (x1, y2), (x2, y1) and (x2, y2) AND x2-x1 = y2-y1.
    /// We can find all the squares by scanning every row, every column and using each tree found
    /// as a potential top-left corner, looking at its other 3 potential matching coordinates.
    /// By only looking top-left to bottom-right, we avoid counting the same square multiple times.
    
    for x in 0..<map.count {
      for y in 0..<map[x].count {
        if map[x][y] == .tree {
          count += checkCell(x: x, y: y, in: map)
        }
      }
    }
    
    return count
  }
  
  /// Returns the number of squares of trees the specified Cell is the top-left corner of
  func checkCell(x: Int, y: Int, in map: [[CellType]]) -> Int {
    var count = 0
    
    guard x < map.count, y < map[x].count, map[x][y] == .tree else { return count }
    
    /// To check if a tree is part of a square , scan from x to the end of the row and from y to the end of the column,
    /// looking for pairs of trees in coordinates (x1, y2) and (x2, y1). Only then we can look at (x2, y2) to check for the final square.
    /// Since we need SQUARES, so equal length on all sides, we need to check if the increments are the same
    var row = x+1
    var column = y+1
    while (row < map.count && column < map[x].count) {
      if map[x][column] == .tree, map[row][y] == .tree, map[row][column] == .tree {
        count += 1
      }
      
      row += 1
      column += 1
    }
    
    return count
  }
}
