//
//  Day08.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 08/12/2026.
//

import Algorithms

struct Day08: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var passwordGenerator: PasswordGenerator {
    let lines = data.split(separator: "\n")
    
    let seed = lines.first?.split(maxSplits: 2, whereSeparator: \.isWhitespace)[1]
    let start = Int(lines[1].split(maxSplits: 3, whereSeparator: \.isWhitespace)[2])
    let length = Int(lines[2].split(maxSplits: 3, whereSeparator: \.isWhitespace)[2])
    
    return PasswordGenerator(seed: String(seed ?? ""), start: start ?? 0, length: length ?? 0)
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    let generator = passwordGenerator
    
    return generator.generatePassword()
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: - Structs and Enums
  
  /// A wrapper around the pass password word system
  private struct PasswordGenerator {
    /// The seed used to start the generation algorithm
    let seed: String
    /// The initial character of the password
    let start: Int
    /// The number of characters in the password
    let length: Int
    
    /// Generate and returns the password
    func generatePassword() -> String {
      // Compute the minimum length in order to retrieve the password
      let minLength = start + length
      let startIndex = start - 1
      
      var password = seed
      
      var step = 0
      while password.count < minLength {
        step += 1
        
        // Read the N letters from the Nth position, accounting for the index-from-0
        let sequence = password.dropFirst(step - 1).prefix(step)
        // Reverse it and attach it at the end of the password
        password += sequence.reversed()
      }
      
      return String(password.dropFirst(startIndex).prefix(length))
    }
  }
}
