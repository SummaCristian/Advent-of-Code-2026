import Algorithms

struct Day02: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  fileprivate var instructions: [WayPoint] {
    data.lowercased()
      .compactMap { WayPoint(rawValue: $0) }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    // Start from RED
    let start = WayPoint.red
    
    // Count the total cost to run the instructions
    return getTotalCost(from: start, instructions: instructions)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    // Start from RED
    let start = WayPoint.red
    
    // Rearrange the instructions
    let newInstructions = optimizeInstructions(instructions: instructions)
    
    // Return the total cost computed on these new instructions
    return getTotalCost(from: start, instructions: newInstructions)
  }
}

// MARK: - Structs & Enums
private enum WayPoint: Character, Identifiable, CaseIterable {
  var id: Self { self }
  
  case red = "r"
  case orange = "o"
  case yellow = "y"
  case green = "g"
  case blue = "b"
  case violet = "v"
  
  /// Returns the next element in the sequence, following the rule
  var next: WayPoint {
    switch self {
    case .red: .orange
    case .orange: .yellow
    case .yellow: .green
    case .green: .blue
    case .blue: .violet
    case .violet: .red  // wrap-around
    }
  }
  
  /// Returns the previous element in the sequence, following the rule
  var previous: WayPoint {
    switch self {
    case .red: .violet  // wrap-around
    case .orange: .red
    case .yellow: .orange
    case .green: .yellow
    case .blue: .green
    case .violet: .blue
    }
  }
  
  /// Returns the number of steps from the current WayPoint to the specified one
  func getCost(
    until destination: WayPoint,
    backwards: Bool = false
  ) -> Int {
    // Skip itself
    var cost = 1
    var cursor = backwards ? self.previous : self.next
    
    while cursor != destination {
      cursor = backwards ? cursor.previous : cursor.next
      cost += 1
    }
    
    return cost
  }
}

// MARK: - Functions

/// Returns the cost (total number of steps) of following the given instructions
fileprivate func getTotalCost(
  from start: WayPoint,
  instructions: [WayPoint]
) -> Int {
  
  var cost = 0
  var cursor = start
  
  for next in instructions {
    cost += cursor.getCost(until: next)
    cursor = next
  }
  
  return cost
}

/// Returns an optimized version of the instructions list that maximises the total step cost
fileprivate func optimizeInstructions(instructions old: [WayPoint]) -> [WayPoint] {
  var new: [WayPoint] = []
  // Map all the WayPoints
  var counts = Dictionary(
    grouping: old, by: { $0 })
    .mapValues(\.count)
  
  // The most optimal way to maximize the cost is to jump
  // to the same color (cost 6), then when not possible,
  // to jump to the 'previous' color in the sequence (cost 5) or
  // the previous one etc until not possible anymore.
  
  var cursor = WayPoint.red
  
  // Walk backwards through the sequence, and add as many of each WayPoint as there are inside the instructions.
  // The final instructions, starting from R, should look something like 'R*V*B*G*Y*O*'
  for _ in WayPoint.allCases {
    new += Array(repeating: cursor, count: counts[cursor, default: 0])
    cursor = cursor.previous
  }
  
  return new
}
