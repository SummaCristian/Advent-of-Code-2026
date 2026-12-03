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
    return countSquares(map, allowRotation: true)
  }
  
  // MARK: - Structs & Enums

  /// All the states a Cell can contain
  enum CellType: Character {
    case tree = "#"
    case ground = "."
  }
  
  // MARK: - Functions
  
  /// Returns the number of squares of trees found in the map
  private func countSquares(_ map: [[CellType]], allowRotation: Bool = false) -> Int {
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
          count += checkCell(x: x, y: y, in: map, allowRotation: allowRotation)
        }
      }
    }
    
    return count
  }
  
  /// Returns the number of squares of trees the specified Cell is the top-left corner of
  func checkCell(x: Int, y: Int, in map: [[CellType]], allowRotation: Bool = false) -> Int {
    var count = 0
    
    guard x < map.count, y < map[x].count, map[x][y] == .tree else { return count }
    
    /// We can consider the side of the square as a vector, with two components x and y representing the
    /// amount of travel in each axis.
    /// We can then look for matching trees once we have a pair by rotating the vector.
    /// For PART 1 we can simply rotate it in 90 degrees steps, while for the PART 2 case we rotate it freely.
    
    // rotX == 0 is the non-rotated case, the only one allowed in part 1
    let maxRotX = allowRotation ? y : 0

    for rotX in 0...maxRotX {
      let maxRotY = min(map[x].count - 1 - y, map.count - 1 - x - rotX)
      guard maxRotY >= 1 else { continue }

      for rotY in 1...maxRotY {
        if map[x + rotX][y + rotY] == .tree,
           map[x + rotY][y - rotX] == .tree,
           map[x + rotX + rotY][y + rotY - rotX] == .tree {
          count += 1
        }
      }
    }
    
    return count
  }
}
