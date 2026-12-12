//
//  Day12.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 12/12/2026.
//

import Algorithms

struct Day12: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var rooms: [Room] {
    let chunks = data
      .split(separator: "\n\n")
      .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
    
    return stride(from: 0, to: chunks.count - 2, by: 3).map { i in
      // Label
      let label = String(chunks[i])
        .split(separator: "\"")[1]
      
      // Recursive grid
      let rec = chunks[i + 1].split(separator: "\n")
        .map { row in
          row.map { String($0) }
        }
      
      // Mundane grid
      let mun = chunks[i + 2].split(separator: "\n")
        .enumerated()
        .map { r, row in
          row
            .enumerated()
            .map { c, char in
              Cell(
                type: CellType(rawValue: String(char)) ?? .wall,
                row: r,
                column: c
              )
            }
        }
      
      return Room(ID: String(label), recursiveGrid: rec, mundaneGrid: mun)
    }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    return solve(passes: 9)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: - Structs & Enums
  
  /// A search node in `levelCosts`: which child room we are in, and the side
  /// we entered it from (that side determines the cost of leaving it)
  private struct State: Hashable {
    let row, column: Int
    let enteredFrom: Direction
  }

  /// One direction in which we can move from room to room
  private enum Direction: Hashable {
    case up, down
    case left, right
  }

  /// One direction of traversal
  private struct TraversalDirection: Hashable {
    let from: Direction
    let to: Direction
  }

  /// A single cell type in mundane mode
  private enum CellType: String {
    case wall = "#"
    case empty = "."
  }
  
  /// A single cell in mundane mode
  private struct Cell: Hashable {
    /// The type of cell
    let type: CellType
    
    /// The row it is located in
    let row: Int
    /// The column it is located in
    let column: Int
  }

  /// A room in this challenge
  private struct Room {
    /// The unique String ID for the room
    let ID: String
    
    /// The recursive template
    let recursiveGrid: [[String]]
    /// The mundane template
    let mundaneGrid: [[Cell]]
    
    /// The cost of traversing the room in MUNDANE layout,
    /// from any direction to any other direction.
    let traversalCosts: [TraversalDirection: Int]
    
    init(ID: String, recursiveGrid: [[String]], mundaneGrid: [[Cell]]) {
      self.ID = ID
      self.recursiveGrid = recursiveGrid
      self.mundaneGrid = mundaneGrid
      
      let entryPoints = getEntryPoints(from: mundaneGrid)
      
      /// A function that returns the immediate neighbours of a given cell
      let neighbors: (Cell) -> [Cell] = { cell in
        [(-1, 0), (1, 0), (0, -1), (0, 1)].compactMap { dr, dc -> Cell? in
          let r = cell.row + dr
          let c = cell.column + dc
          guard mundaneGrid.indices.contains(r), mundaneGrid[r].indices.contains(c) else { return nil }
          return mundaneGrid[r][c]
        }
      }
      
      // For every ordered pair of sides, keep the cheapest path between their openings.
      // Pairs that aren't connected get no entry.
      var costs: [TraversalDirection: Int] = [:]
      
      for (from, starts) in entryPoints {
        for (to, ends) in entryPoints where from != to {
          let pathCosts = starts.flatMap { start in
            ends.compactMap { end in
              aStar(
                from: start,
                to: end, neighbors: neighbors,
                isWalkable: { $0.type == .empty },
                stepCost: { _, _ in 1 },
                heuristic: { abs($0.row - end.row) + abs($0.column - end.column) }
              )
            }
          }
          
          if let cheapest = pathCosts.min() {
            costs[TraversalDirection(from: from, to: to)] = cheapest
          }
        }
      }
      
      self.traversalCosts = costs
    }
    
  }
  
  /// A priority queue entry for A*, ordered by `priority` only
  private struct QueueEntry<Node>: Comparable {
    let node: Node
    let cost: Int      // cost so far
    let priority: Int  // cost so far + heuristic

    static func < (a: Self, b: Self) -> Bool { a.priority < b.priority }
    static func == (a: Self, b: Self) -> Bool { a.priority == b.priority }
  }


  // MARK: - Functions
  
  /// Computes the crossing costs of a room one level up.
  private static func levelCosts(
    of grid: [[String]],
    using child: [String: [TraversalDirection: Int]]
  ) -> [TraversalDirection: Int] {
    let h = grid.count, w = grid[0].count
    
    // Leaving a child through `exit` enters the neighbor from `entry`
    let moves: [(exit: Direction, entry: Direction, dr: Int, dc: Int)] = [
      (.up, .down, -1, 0), (.down, .up, 1, 0),
      (.left, .right, 0, -1), (.right, .left, 0, 1)
    ]
    
    // The only children whose outer door leads anywhere
    let edgeCenter: [Direction: (Int, Int)] = [
      .up: (0, w / 2), .down: (h - 1, w / 2),
      .left: (h / 2, 0), .right: (h / 2, w - 1)
    ]
    var result: [TraversalDirection: Int] = [:]

    for from in moves {
      for to in moves where from.exit != to.exit {
        let (startRow, startCol) = edgeCenter[from.exit]!
        let (endRow, endCol) = edgeCenter[to.exit]!
        
        // From the current child, try every exit its entry side connects to
        let goal = State(row: -1, column: -1, enteredFrom: to.entry)

        let cost = aStar(
          from: State(row: startRow, column: startCol, enteredFrom: from.exit),
          to: goal,
          neighbors: { s -> [State] in
            moves.compactMap { m -> State? in
              let pair = TraversalDirection(from: s.enteredFrom, to: m.exit)
              guard child[grid[s.row][s.column]]?[pair] != nil else { return nil }

              // Leaving the whole room through the target door
              if m.exit == to.exit, s.row == endRow, s.column == endCol {
                return goal
              }
              let r = s.row + m.dr, c = s.column + m.dc
              guard r >= 0, r < h, c >= 0, c < w else { return nil }
              return State(row: r, column: c, enteredFrom: m.entry)
            }
          },
          // Unconnected moves are already filtered out by 'neighbors'
          isWalkable: { _ in true },
          // Cost of crossing child 'a', plus 1 to step into the next child.
          // No extra step when leaving the room.
          stepCost: { a, b in
            let exit = moves.first { $0.entry == b.enteredFrom }!.exit
            let pair = TraversalDirection(from: a.enteredFrom, to: exit)
            return child[grid[a.row][a.column]]![pair]! + (b == goal ? 0 : 1)
          }
        )

        if let cost {
          result[TraversalDirection(from: from.exit, to: to.exit)] = cost
        }
      }
    }
    return result
  }

  /// Returns the fewest steps to cross room T from left to right.
  /// Takes the number of total passes to do, which are R + 1.
  /// R is the number of recursive passes to do, 1 is the last step on the mundane pass.
  /// To do 8 recursive passes, set 'passes' to 9.
  private func solve(passes: Int) -> Int {
    let allRooms = rooms
    let tiles = Dictionary(uniqueKeysWithValues: allRooms.map { ($0.ID, $0.traversalCosts) })
    var costs = tiles

    for pass in 1...passes {
      let previous = costs
      costs = Dictionary(uniqueKeysWithValues: allRooms.map {
        ($0.ID, Self.levelCosts(of: $0.recursiveGrid, using: previous))
      })

      // The mismatch check, done once on the first pass
      if pass == 1 {
        for room in allRooms where Set(costs[room.ID]!.keys) != Set(tiles[room.ID]!.keys) {
          print("Mismatch:", room.ID)
        }
      }
    }

    return costs["T"]![TraversalDirection(from: .left, to: .right)]!
  }
  
  /// The .empty cells on each edge of the mundane grid
  private static func getEntryPoints(from grid: [[Cell]]) -> [Direction: [Cell]] {
    [
      .up: grid.first ?? [],
      .down: grid.last ?? [],
      .left: grid.compactMap(\.first),
      .right: grid.compactMap(\.last)
    ].mapValues { cells in cells.filter { $0.type == .empty } }
  }

  /// Returns the cheapest cost from `start` to `goal`, or nil if unreachable.
  private static func aStar<Node: Hashable>(
    from start: Node,
    to goal: Node,
    neighbors: (Node) -> [Node],
    isWalkable: (Node) -> Bool,
    stepCost: (Node, Node) -> Int,
    heuristic: (Node) -> Int = { _ in 0 }  // zero = plain Dijkstra
  ) -> Int? {
    guard isWalkable(start) else { return nil }

    var best: [Node: Int] = [start: 0]
    var queue: Heap<QueueEntry<Node>> = [
      QueueEntry(node: start, cost: 0, priority: heuristic(start))
    ]

    while let current = queue.popMin() {
      if current.node == goal { return current.cost }
      // Note: `current.cost` is the real cost, without the heuristic
      // Skip outdated entries
      if current.cost > best[current.node, default: .max] { continue }

      for next in neighbors(current.node) where isWalkable(next) {
        let newCost = current.cost + stepCost(current.node, next)
        if newCost < best[next, default: .max] {
          best[next] = newCost
          queue.insert(QueueEntry(node: next, cost: newCost,
                                  priority: newCost + heuristic(next)))
        }
      }
    }
    return nil
  }
  
}
