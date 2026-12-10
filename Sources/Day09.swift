//
//  Day09.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 09/12/2026.
//

import Algorithms

struct Day09: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var mainboard: [[TileType]] {
    data.split(separator: "\n").map {
      $0.compactMap { TileType(rawValue: $0) }
    }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    var board = mainboard
    _ = propagate(&board)
    return getPrintingCost(for: board)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    let mainboard = mainboard
    let total = mainboard.joined().filter { $0 != .obstruction }.count

    guard let solved = solve(mainboard, total: total) else { return "no solution" }
    return getPrintingCost(for: solved)
  }
  
  // MARK: Structs & Enums
  
  /// All the possible states of a Tile in the mainboard
  private enum TileType: Character, CaseIterable {
    case obstruction = "#"
    case damaged = "."
    case vertical = "|"
    case horizontal = "-"
    case topLeftCorner = "F"
    case topRightCorner = "7"
    case bottomLeftCorner = "L"
    case bottomRightCorner = "J"
    
    /// The tile's base printing cost
    var baseCost: Int {
      switch self {
      case .obstruction: 0
      case .damaged: 0
      case .vertical: 2
      case .horizontal: 3
      case .topLeftCorner: 5
      case .topRightCorner: 7
      case .bottomLeftCorner: 11
      case .bottomRightCorner: 13
      }
    }
    
    /// The sides this tile connects to
    var openings: Set<Direction> {
      switch self {
      case .vertical: [.up, .down]
      case .horizontal: [.left, .right]
      case .topLeftCorner: [.down, .right]
      case .topRightCorner: [.down, .left]
      case .bottomLeftCorner: [.up, .right]
      case .bottomRightCorner: [.up, .left]
      case .obstruction, .damaged: []
      }
    }
    
    /// Returns true if the specific TileType can be put in the slot by looking at the 4 beighbor tiles
    func canFitWithNeighbors(top: TileType?, bottom: TileType?, left: TileType?, right: TileType?) -> Bool {
      let allowedTop: [TileType] = [.damaged, .vertical, .topLeftCorner, .topRightCorner]
      let allowedBottom: [TileType] = [.damaged, .vertical, .bottomLeftCorner, .bottomRightCorner]
      let allowedLeft: [TileType] = [.damaged, .horizontal, .topLeftCorner, .bottomLeftCorner]
      let allowedRight: [TileType] = [.damaged, .horizontal, .topRightCorner, .bottomRightCorner]
      
      let disallowedTop: [TileType] = [.vertical, .topLeftCorner, .topRightCorner]
      let disallowedBottom: [TileType] = [.vertical, .bottomLeftCorner, .bottomRightCorner]
      let disallowedLeft: [TileType] = [.horizontal, .topLeftCorner, .bottomLeftCorner]
      let disallowedRight: [TileType] = [.horizontal, .topRightCorner, .bottomRightCorner]
      
      let topTile = top ?? .obstruction
      let bottomTile = bottom ?? .obstruction
      let leftTile = left ?? .obstruction
      let rightTile = right ?? .obstruction
      
      switch self {
      case .obstruction, .damaged: return false
      case .vertical:
        return allowedTop.contains(topTile) && allowedBottom.contains(bottomTile) && !disallowedLeft.contains(leftTile) && !disallowedRight.contains(rightTile)
      case .horizontal:
        return allowedLeft.contains(leftTile) && allowedRight.contains(rightTile) && !disallowedTop.contains(topTile) && !disallowedBottom.contains(bottomTile)
      case .topLeftCorner:
        return allowedBottom.contains(bottomTile) && allowedRight.contains(rightTile) && !disallowedTop.contains(topTile) && !disallowedLeft.contains(leftTile)
      case .topRightCorner:
        return allowedBottom.contains(bottomTile) && allowedLeft.contains(leftTile) && !disallowedTop.contains(topTile) && !disallowedRight.contains(rightTile)
      case .bottomLeftCorner:
        return allowedTop.contains(topTile) && allowedRight.contains(rightTile) && !disallowedBottom.contains(bottomTile) && !disallowedLeft.contains(leftTile)
      case .bottomRightCorner:
        return allowedTop.contains(topTile) && allowedLeft.contains(leftTile) && !disallowedBottom.contains(bottomTile) && !disallowedRight.contains(rightTile)
      }
    }
  }
  
  /// The four sides of a tile
  private enum Direction {
    case up, down, left, right

    /// The side facing back at this one
    var opposite: Direction {
      switch self {
      case .up: .down
      case .down: .up
      case .left: .right
      case .right: .left
      }
    }

    /// How a row and column change when moving one tile in this direction
    var delta: (row: Int, column: Int) {
      switch self {
      case .up: (row: -1, column: 0)
      case .down: (row: 1, column: 0)
      case .left: (row: 0, column: -1)
      case .right: (row: 0, column: 1)
      }
    }
  }
  
  // MARK: Functions
  
  /// Part 1 logic: fills every cell that has exactly one candidate.
  /// Returns false if a damaged cell has no candidate left (dead end).
  private func propagate(_ board: inout [[TileType]]) -> Bool {
    var changed: Bool
    repeat {
      changed = false
      for row in board.indices {
        for column in board[row].indices where board[row][column] == .damaged {
          let options = possibleTiles(in: board, x: row, y: column)
          if options.isEmpty { return false }
          if options.count == 1 {
            board[row][column] = options[0]
            changed = true
          }
        }
      }
    } while changed
    return true
  }
  
  /// Returns all the tiles that can fit in the given slot, based on its neighbors
  private func possibleTiles(in board: [[TileType]], x: Int, y: Int) -> [TileType] {
    
    /// Returns the tile at the given offset from the slot, or nil if it's outside the board
    func tile(_ dx: Int, _ dy: Int) -> TileType? {
      let r = x + dx, c = y + dy
      guard board.indices.contains(r), board[r].indices.contains(c) else { return nil }
      return board[r][c]
    }

    return TileType.allCases.filter {
      $0.canFitWithNeighbors(top: tile(-1, 0), bottom: tile(1, 0), left: tile(0, -1), right: tile(0, 1))
    }
  }
  
  /// True if the placed traces already close a loop that doesn't cover all `total` tiles
  private func hasPrematureLoop(_ board: [[TileType]], total: Int) -> Bool {
    let width = board.first?.count ?? 0
    /// Tiles already walked, stored as `row * width + column`
    var visited = Set<Int>()

    for row in board.indices {
      for column in board[row].indices {
        // Walk each trace once, starting along its first opening
        guard !visited.contains(row * width + column),
              var direction = board[row][column].openings.first else { continue }

        var r = row, c = column
        var length = 0

        while true {
          visited.insert(r * width + c)
          length += 1

          let nr = r + direction.delta.row
          let nc = c + direction.delta.column
          guard board.indices.contains(nr), board[nr].indices.contains(nc) else { break }

          let next = board[nr][nc]
          // Open end: the neighbor doesn't connect back to us
          guard next.openings.contains(direction.opposite) else { break }

          if nr == row && nc == column {
            // Back at the start: closed loop, it's only valid if it goes through every tile
            if length != total { return true }
            break
          }

          // Keep going out of the side we didn't come from
          direction = next.openings.first { $0 != direction.opposite }!
          r = nr
          c = nc
        }
      }
    }
    return false
  }

  /// Propagates, prunes, then guesses the most constrained damaged tile and recurses.
  /// Returns nil if the board can't be completed (the caller backtracks).
  private func solve(_ start: [[TileType]], total: Int) -> [[TileType]]? {
    var board = start
    guard propagate(&board), !hasPrematureLoop(board, total: total) else { return nil }

    /// The damaged tile with the fewest candidates
    var bestCell: (row: Int, column: Int, options: [TileType])? = nil
    for row in board.indices {
      for column in board[row].indices where board[row][column] == .damaged {
        let options = possibleTiles(in: board, x: row, y: column)
        if bestCell == nil || options.count < bestCell!.options.count {
          bestCell = (row, column, options)
        }
      }
    }

    // Nothing damaged left: it's a single loop
    guard let best = bestCell else { return board }

    for tile in best.options {
      // Try the guess on a copy, so a failed attempt is simply discarded
      var attempt = board
      attempt[best.row][best.column] = tile
      if let solved = solve(attempt, total: total) { return solved }
    }
    return nil
  }
  
  /// Returns the total printing cost of the given board
  private func getPrintingCost(for board: [[TileType]]) -> Int {
    /// The cost of moving down
    let ROW_COST = 1
    /// The cost of moving right
    let COLUMN_COST = 1000
    
    var total = 0
    
    for row in 0..<board.endIndex {
      for column in 0..<board[row].endIndex {
        let rowCost = row * ROW_COST
        let columnCost = column * COLUMN_COST
        
        let positionFactor = 1 + rowCost + columnCost
        
        total += board[row][column].baseCost * positionFactor
      }
    }
    
    return total
  }
}
