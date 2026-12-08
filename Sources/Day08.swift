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
    let generator = passwordGenerator
    
    let constant = 100000000000000
    
    let actualGenerator = PasswordGenerator(seed: generator.seed, start: generator.start + constant, length: generator.length)
    
    return actualGenerator.generatePassword()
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
      
      /// Returns which of the characters from the seed is found in the given position
      func getCharacter(at position: Int) -> Character {
        guard position >= 0 else { return seed.first ?? "?" }
        // Exit condition
        if position <= seed.count { return seed.dropFirst(position - 1).first ?? "?" }
        
        // Find which step produced that character
        let d = position - seed.count
        var step = Int((Double(2 * d)).squareRoot())
        // Fix rounding issues
        while step * (step + 1) / 2 < d { step += 1 }
        while step * (step - 1) / 2 >= d { step -= 1 }
        
        let k = d - step * (step - 1) / 2
        
        // Since the current position is outside of seed, run the function
        // recursively to find that character.
        // Continue until the index lands inside the seed.
        return getCharacter(at: 2 * step - k)
      }
      
      var password = ""
      
      // Find out each character individually
      for i in 0..<length {
        let index = start + i
        
        password += String(getCharacter(at: index))
      }
      
      return password
    }
  }
}
