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
    // Sum the maximum entries in each set of data
    0
  }
}

// MARK: - Structs & Enums
private enum WayPoint: Character, Identifiable {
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
  
  /// Returns the number of steps from the current WayPoint to the specified one
  func getCost(until destination: WayPoint) -> Int {
    // Skip itself
    var cost = 1
    var cursor = self.next
    
    while cursor != destination {
      cursor = cursor.next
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
