import Algorithms

struct Day04: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var barCodes: [[Color?]] {
    data.split(separator: "\n").map { barCode in
      barCode.map { Color(rawValue: $0) }
    }
  }
  
  /// All the Barcodes merged into one
  private var barCode: [Color?] {
    let strings = data.split(separator: "\n")
    
    var singleCode = ""
    for string in strings {
      singleCode += string
    }
    
    return singleCode.map { Color(rawValue: $0) }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    var instructionCount = 0
    let codes = barCodes
    
    for barCode in codes {
      instructionCount += getMinNumberOfInstructions(for: barCode)
    }
    
    return instructionCount
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    let code = barCode
    
    return getMinNumberOfInstructions(for: code)
  }
  
  // MARK: - Structs & Enums
  
  /// The list of all possible color labels inside a BarCode
  private enum Color: Character {
    case red = "r"
    case orange = "o"
    case yellow = "y"
    case green = "g"
    case blue = "b"
    case violet = "v"
  }
  
  // MARK: - Functions
  
  /// Returns the minimum number of instructions needed to print the given BarCode
  private func getMinNumberOfInstructions(for barCode: [Color?]) -> Int {
    /// Start from barCode.count and divide the sequence into subsequences, then check if the elements
    /// match position-by-position in each.
    /// Matching means either the same element, or nil on one side.
    /// Early exit at the first mismatch.
    /// Continue until the first combination that matches all elements.
    /// Since we start from barCode.count and go down, the subsequences become bigger at each turn (start from 1 element), so the first valid one is the smallest as well.
    var minLength = barCode.count
    
    for length in (1...barCode.count).reversed() {
      var skip = false
      
      for i in 0..<length {
        var knownColor: Color? = nil
        
        for j in stride(from: i, to: barCode.count, by: length) {
          if knownColor == nil, barCode[j] != nil {
            // Store the color as the known base
            knownColor = barCode[j]
          } else {
            if !compareColors(knownColor, barCode[j]) {
              skip = true
              break
            }
          }
        }
        
        if skip {
          break
        }
      }
      
      if !skip {
        minLength = length
      }
    }
    
    return minLength
  }
  
  /// Compares two Colors accounting for the potential nil value.
  /// Returns true if they match (loose), false if they don't
  private func compareColors(_ a: Color?, _ b: Color?) -> Bool {
    guard let colorA = a, let colorB = b else { return true } // At least one is nil
    return colorA == colorB // Compare both
  }
  
  /// Checks if a subsequence is valid
  /// A subsequence is valid if it contains at least one readable element, aka one non-nil
  private func isValidSubsequence(_ sequence: [Color?]) -> Bool {
    return !sequence.filter { $0 != nil }.isEmpty
  }
}
