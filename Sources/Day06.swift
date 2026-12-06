import Algorithms
import Foundation

struct Day06: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  var lights: [Int: Set<Int>] {
    var graph: [Int: Set<Int>] = [:]
    
    for line in data.split(separator: "\n") {
      // Format: left-right1,right2,...
      let parts = line.split(separator: "-", maxSplits: 1)
      guard parts.count == 2, let left = Int(parts[0]) else { continue }
      
      for right in parts[1].split(separator: ",").compactMap({ Int($0) }) {
        graph[left, default: []].insert(right)
        graph[right, default: []].insert(left)
      }
    }
    return graph
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    let lights = self.lights
    let side = Int(Double(lights.count).squareRoot().rounded())
    guard side * side == lights.count else { return -1 }
    
    // Corners are the only elements with 2 connections
    let corners = lights.filter { $0.value.count == 2 }.keys
    // Take a random corner
    guard let a = corners.first else { return -1 }
    
    // Compute the distance of each light from the corner A
    let distancesFromA = distances(from: a, in: lights)
    
    // A corner adjacent to `a` is exactly (side - 1) steps away
    // (the opposite corner is 2 * (side - 1))
    guard let b = corners.first(where: { distancesFromA[$0] == side - 1 }) else { return -1 }
    // Compute the distance of each light from the corner B, opposite of A
    let distB = distances(from: b, in: lights)
    
    /// With A at (0, 0) and B at (0, side - 1):
    /// dA = r + c
    /// dB = r + (side - 1 - c)
    /// so c = (dA - dB + side - 1) / 2 and r = dA - c
    /// where c is the center coordinates
    
    // Generate the empty grid
    var grid = [[Int?]](
      repeating: [Int?](repeating: nil, count: side),
      count: side
    )
    
    // Fill the grid. Each light has a unique combination of distances
    // from the two opposite corners A and B
    for (light, dA) in distancesFromA {
      guard let dB = distB[light] else { continue }
      let c = (dA - dB + side - 1) / 2
      let r = dA - c
      grid[r][c] = light
    }
    
    // Return the center's value
    let center = side / 2
    return grid[center][center] ?? -1
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: - Functions
  
  /// BFS from `start`: the number of steps needed to reach every other node.
  private func distances(from start: Int, in graph: [Int: Set<Int>]) -> [Int: Int] {
    var dist: [Int: Int] = [start: 0]
    var queue = [start]
    var head = 0

    while head < queue.count {
      let node = queue[head]
      head += 1
      for next in graph[node] ?? [] where dist[next] == nil {
        dist[next] = dist[node]! + 1
        queue.append(next)
      }
    }
    return dist
  }
}
