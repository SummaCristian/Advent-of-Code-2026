//
//  Day01.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 01/12/2026.
//

import Algorithms

struct Day01: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String
  
  // Splits input data into its component parts and convert from string.
  var entities: [Int] {
    // Split into an array of Int
    data.split(separator: "\n").compactMap { Int($0) }
  }
  
  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    // Find the top 3 most common values and return their product
    
    // Dictionary of [Value: Count]
    let counts = countValues(entities)
    // Sort by number of occurrences
    let sortedValues = sortCounts(counts)
    // Multiply the 3 most frequent values
    let result = sortedValues
      .prefix(upTo: 3) // First 3 values
      .reduce(1, *)
    
    return result
  }
  
  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    // Find the top 3 least common values and return their product
    
    // Dictionary of [Value: Count]
    let counts = countValues(entities)
    // Sort by number of occurrences
    let sortedValues = sortCounts(counts)
    // Multiply the 3 least frequent values
    let result = sortedValues
      .suffix(3) // Last 3 values
      .reduce(1, *)
    
    return result
  }
  
  // MARK: - Functions
  
  /// Returns a Dictionary containing, for each value in the original array, the number of occurrences of that value
  private func countValues(_ values: [Int]) -> [Int: Int] {
    var counts: [Int: Int] = [:]
    
    // Fill the dictionary
    for value in values {
      // Set 1 if it's the first time this value is found, else increase it
      counts[value] = (counts[value] ?? 0) + 1
    }
    
    return counts
  }
  
  /// Returns a sorted set of each value in the Dictionary, sorted on their count
  private func sortCounts(_ counts: [Int: Int]) -> [Int] {
    counts
      .sorted(by: { $0.value >= $1.value })
      .compactMap { $0.key }
  }
}
