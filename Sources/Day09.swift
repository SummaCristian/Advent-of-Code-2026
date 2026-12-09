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
    let mainboard = mainboard
    
    let solved = solveMainboard(mainboard)
    
    return getPrintingCost(for: solved)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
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
  
  // MARK: Functions
  
  /// Attempts to solve the mainboard and returns it after it can't add any more tiles
  private func solveMainboard(_ board: [[TileType]]) -> [[TileType]] {
    var result = board
    
    /// Returns true if the given tile is damaged
    func isDamaged(x: Int, y: Int) -> Bool {
      guard x >= 0, x < board.endIndex, y >= 0, y < board.first?.endIndex ?? 0 else { return false }
      
      return result[x][y] == .damaged
    }
    
    func getPossibleTiles(x: Int, y: Int) -> [TileType] {
      var tiles: [TileType] = []
      
      var top: TileType? = nil
      var bottom: TileType? = nil
      var left: TileType? = nil
      var right: TileType? = nil
      
      if x > 0 { top = result[x-1][y] }
      if x < board.endIndex - 1 { bottom = result[x+1][y] }
      if y > 0 { left = result[x][y-1] }
      if y < (board.first?.endIndex ?? 1) - 1 { right = result[x][y+1] }
      
      for type in TileType.allCases {
        if type.canFitWithNeighbors(top: top, bottom: bottom, left: left, right: right) {
          tiles.append(type)
        }
      }
      
      return tiles
    }
    
    var changed = false
    repeat {
      changed = false
      for row in 0..<board.endIndex {
        for column in 0..<board[row].endIndex {
          if !isDamaged(x: row, y: column) { continue }
          let possibleTiles = getPossibleTiles(x: row, y: column)
          if possibleTiles.count == 1 {
            result[row][column] = possibleTiles.first!
            changed = true
          }
        }
      }
      
      
    } while changed
    
    return result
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
