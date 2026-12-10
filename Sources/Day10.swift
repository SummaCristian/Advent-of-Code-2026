//
//  Day10.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 10/12/2026.
//

import Algorithms

struct Day10: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var regions: [Region] {
    data.split(separator: "\n\n").map { region in
      let array = region.split(separator: "\n").map { String($0) }
      
      return Region(from: array)
    }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    let regions = regions
    
    let cost = regions.map { region in
      region
        .robotShelterAssignments.values
        .map { $0.cost }
        .reduce(0, +)   // Sum the cost of all the robots in the same region
    }.reduce(1, *)      // Multiply the total cost of the regions
    
    return cost
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    let regions = regions
    
    let cost = regions
      .compactMap { $0.robotShelterBCInstructions }
      .reduce(1, *)
    
    return cost
  }
  
  // MARK: Structs & Enums
  
  /// A tile's coordinates
  private struct Coordinates: Equatable, Hashable {
    let row: Int
    let column: Int
  }
  
  /// All the types available for tiles in the map
  private enum TileType: Character {
    case path = "."
    case crystal = "#"
    case robot = "@"
    case shelter = "S"
  }
  
  /// A region of the map
  private struct Region {
    /// The grid representing the map
    let grid: [[TileType]]
    /// A list of all coordinates corresponding to all robots
    let robotCoords: [Coordinates]
    /// A list of all coordinates corresponding to all shelters
    let shelterCoords: [Coordinates]
    
    /// A dictionary assigning to each robot the one shelter it can reach.
    /// Robots and Shelters are identified as their index in the respective array.
    /// The value is a tuple which includes the shelter's index and the minimum cost in
    /// terms of steps that it takes to the robot to reach it.
    /// Structure: [Robot: Shelter]
    /// Assumption: only one shelter is reachable from each robot
    var robotShelterAssignments: [Int: (shelterIdx: Int, cost: Int)] {
      var results: [Int: (shelterIdx: Int, cost: Int)] = [:]
      var availableShelters: [Coordinates] = shelterCoords
      
      for (i, robot) in robotCoords.enumerated() {
        for (j, shelter) in shelterCoords.enumerated() {
          // Skip shelters already assigned to other robots
          guard availableShelters.contains(where: { $0 == shelter }) else { continue }
          
          // If the shelter is reachable by the robot, store the assignment
          if let cost = getPathCost(from: robot, to: shelter) {
            results[i] = (shelterIdx: j, cost: cost)
            availableShelters.removeAll(where: { $0 == shelterCoords[j] })
          }
        }
      }
      
      return results
    }
    
    /// Returns the minimum number of instructions in BROADCAST mode needed
    /// to lead each robot to a shelter.
    /// Return nil if the task can't be completed.
    var robotShelterBCInstructions: Int? {
      let pairs = robotShelterAssignments
      
      var dict: [Coordinates: Coordinates] = [:]
      for p in pairs {
        dict[robotCoords[p.key]] = shelterCoords[pairs[p.key, default: (shelterIdx: 0, cost: 0)].shelterIdx]
      }
      
      return getBroadcastPathCost(pairs: dict)
    }
    
    init(from stringMap: [String]) {
      var grid: [[TileType]] = []
      var robots: [Coordinates] = []
      var shelters: [Coordinates] = []
      
      for (r, row) in stringMap.enumerated() {
        grid.append([])
        
        for (c, char) in row.enumerated() {
          guard let tile = TileType(rawValue: char) else { continue }
          
          // Add the tile to the grid
          grid[r].append(tile)
          
          // Store references of robots and shelters
          if tile == .robot {
            robots.append(Coordinates(row: r, column: c))
          } else if tile == .shelter {
            shelters.append(Coordinates(row: r, column: c))
          }
        }
      }
      
      self.grid = grid
      self.robotCoords = robots
      self.shelterCoords = shelters
    }
    
    /// Returns the cost in number of steps that it takes the robot to reach the shelter.
    /// Returns nil if no path can be found.
    private func getPathCost(from robot: Coordinates, to shelter: Coordinates) -> Int? {
      guard grid[robot.row][robot.column] == .robot, grid[shelter.row][shelter.column] == .shelter else { return nil }
      
      /// Returns true if the given coordinates are inside the region's grid bounds
      func isValidCoordinate(_ coord: Coordinates) -> Bool {
        return coord.row >= 0
          && coord.column >= 0
          && coord.row < grid.count
          && coord.column < grid.first?.count ?? 0
      }
      
      /// A* algorithm
      
      /// Heuristic function: Manhattan distance between robot and shelter
      func heuristic(_ a: Coordinates, _ b: Coordinates) -> Int {
        return abs(a.row - b.row) + abs(a.column - b.column)
      }
      
      /// Returns the total distance in number of steps between the two points
      func getDistance(from a: Coordinates, to b: Coordinates) -> Int? {
        
        struct Node: Comparable {
          let coords: Coordinates
          let cost: Int
          let predictedCost: Int    // cost + heuristic
          
          static func < (lhs: Node, rhs: Node) -> Bool { lhs.predictedCost < rhs.predictedCost }
        }
        
        let offsets = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        
        var frontier: Heap<Node> = Heap()
        var bestCosts: [Coordinates: Int] = [a: 0]
        frontier.insert(Node(coords: a, cost: 0, predictedCost: heuristic(a, b)))
        
        while let current = frontier.popMin() {
          // Check if it's the target
          if current.coords == b { return current.cost }
          
          // Check if this Node was already seen with a better cost, skip in that case
          if current.cost > bestCosts[current.coords, default: .max] { continue }
          
          for (dr, dc) in offsets {
            let next = Coordinates(row: current.coords.row + dr, column: current.coords.column + dc)
            
            if isValidCoordinate(next) {
              guard grid[next.row][next.column] == .path || grid[next.row][next.column] == .shelter else { continue }
              
              // Can walk on it, add to the frontier
              let cost = current.cost + 1
              if cost < bestCosts[next, default: .max] {
                // Better cost
                bestCosts[next] = cost
                frontier.insert(Node(coords: next, cost: cost, predictedCost: cost + heuristic(next, b)))
              }
            }
          }
        }
        
        // Frotienr empty and no cost -> No path
        return nil
      }

      return getDistance(from: robot, to: shelter)
    }
    
    /// Returns the cost in number of steps that it takes all the robots to reach the shelter in BROADCAST mode.
    /// Returns nil if no instructions can be found.
    private func getBroadcastPathCost(pairs: [Coordinates: Coordinates]) -> Int? {
      
      /// Returns true if the given coordinates are inside the region's grid bounds
      func isValidCoordinate(_ coord: Coordinates) -> Bool {
        return coord.row >= 0
          && coord.column >= 0
          && coord.row < grid.count
          && coord.column < grid.first?.count ?? 0
      }
      
      /// A* algorithm - broadcast variant
      ///
      /// The idea is that each step moves all the robots in the same way (if admissible).
      /// The goal is centralized: all robots must reach their own shelter.
      /// The cost function will be the number of instructions/steps.
      /// The heuristic will be the max of all the robot's manhattan distances. This way we don't overestimate
      /// the measurement and it remains admissible while also giving us a look at the worst case in any moment.
      
      
      /// Returns the total distance in number of steps between all the pairs
      func getDistance(pairs: [Coordinates: Coordinates]) -> Int? {
        
        struct Node: Comparable {
          let coords: [Coordinates]
          let cost: Int
          let predictedCost: Int    // cost + heuristic
          
          static func < (lhs: Node, rhs: Node) -> Bool { lhs.predictedCost < rhs.predictedCost }
        }
        
        // Array of all the robots' initial positions in pairs
        let start: [Coordinates] = Array(pairs.keys)
        // Array of all the shelters, in the same order as the robots above
        let targets: [Coordinates] = start.map { pairs[$0]! }
        
        /// Single Heuristic function: Manhattan distance between robot and shelter

        func singleHeuristic(_ a: Coordinates, _ b: Coordinates) -> Int {
          return abs(a.row - b.row) + abs(a.column - b.column)
        }
        
        /// Group Heuristic function
        func heuristic(_ positions: [Coordinates]) -> Int {
          return zip(positions, targets)
            .map { singleHeuristic($0, $1) }
            .max() ?? 0
        }
        
        let offsets = [(1, 0), (-1, 0), (0, 1), (0, -1)]
        
        var frontier: Heap<Node> = Heap()
        var bestCosts: [[Coordinates]: Int] = [start : 0]
        frontier.insert(Node(coords: start, cost: 0, predictedCost: heuristic(start)))
        
        while let current = frontier.popMin() {
          // Check if it's the target
          if current.coords == targets { return current.cost }
          
          // Check if this Node was already seen with a better cost, skip in that case
          if current.cost > bestCosts[current.coords, default: .max] { continue }
          
          for (dr, dc) in offsets {
            let next = current.coords.map {
              let nextCoord = Coordinates(row: $0.row + dr, column: $0.column + dc)
              
              // Check if that robot can take that step
              if isValidCoordinate(nextCoord) {
                // Check the tile
                guard grid[nextCoord.row][nextCoord.column] != .crystal else { return $0 }
                return nextCoord
              } else {
                // Outside of the grid
                return $0
              }
            }
            
            // Can walk on it, add to the frontier
            let cost = current.cost + 1
            if cost < bestCosts[next, default: .max] {
              // Better cost
              bestCosts[next] = cost
              frontier.insert(Node(coords: next, cost: cost, predictedCost: cost + heuristic(next)))
            }
          }
        }
        
        // Frotienr empty and no cost -> No path
        return nil
      }

      return getDistance(pairs: pairs)
    }
  }
}
