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
    
    // Find the coordinates of the 3 given lights and the target
    let wanted: Set<Int> = [1, 2, 3, 2026]
    var found: [Int: (Int, Int)] = [:]
    for i in 0..<grid.endIndex {
      for j in 0..<grid[i].endIndex {
        if let id = grid[i][j], wanted.contains(id) {
          found[id] = (i, j)
        }
      }
    }
    
    guard let point1 = found[1], let point2 = found[2], let point3 = found[3],
          let target = found[2026]
            else { return "Not found" }
    
    // Compute the offsets of the given point from point1
    func offset(_ p: (Int, Int)) -> (Int, Int) {
      (p.0 - point1.0, p.1 - point1.1)
    }
    
    /// Idea: we already have the proper placement in the grid. What we don't have is the correct orientation.
    /// We know the position of 3 lights (1, 2, 3), that's enough to triangulate the correct orientation and displacement of the grid.
    ///
    /// We can start from the current orientation, find the relative coordinate for the 3 given points, and compare them with the offsets from the real coordinates. If they match, we now know the correct rotation; if they
    /// don't, we rotate the whole grid system by 90 degrees and retry.
    ///
    /// Once we know the rotation and the translation that comes for free, we can convert the coordinates of the target to the real system and return it.
    
    let offset2 = offset(point2)
    let offset3 = offset(point3)
    let offsetTarget = offset(target)
    
    let real1 = (47, 30)
    let real2 = (29, 59)
    let real3 = (56, 35)
    
    let desiredOffset2 = (real2.0 - real1.0, real2.1 - real1.1)
    let desiredOffset3 = (real3.0 - real1.0, real3.1 - real1.1)
    
    // Rotation lookup: all 8 ways to rotate/flip an offset
    let orientations: [((Int, Int)) -> (Int, Int)] = [
      { ( $0.0,  $0.1) }, { (-$0.0,  $0.1) }, { ( $0.0, -$0.1) }, { (-$0.0, -$0.1) },
      { ( $0.1,  $0.0) }, { (-$0.1,  $0.0) }, { ( $0.1, -$0.0) }, { (-$0.1, -$0.0) },
    ]
    
    // The right orientation maps both u and v onto their required offsets
    // Returned as a function that can be applied to any coordinates
    guard let orient = orientations.first(where: {
      $0(offset2) == desiredOffset2 && $0(offset3) == desiredOffset3
    }) else { return "No orientation matches" }
    
    // Now that we have the orientation we can convert the known target coordinates
    let (targetX, targetY) = orient(offsetTarget)
    
    // Convert from offset relative to point1 into real coordinates
    let (finalX, finalY) = (targetX + real1.0, targetY + real1.1)
    
    return "\(finalX),\(finalY)"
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
