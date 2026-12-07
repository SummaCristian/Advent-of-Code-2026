import Algorithms

struct Day07: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var instructions: [Instruction] {
    data.split(separator: "\n").compactMap { instruction -> Instruction? in
      let words = instruction.split(whereSeparator: \.isWhitespace)
      
      // Structure: 'NAME is at X,Y' or 'NAME is X,Y from NAME' or 'NAME is between NAME and NAME'
      // Either 4, 5 or 6 words long
      guard [4,5, 6].contains(words.count) else { return nil }
      
      let locName = String(words[0])
      
      if String(words[2]) == "at" {
        // Absolute instruction
        let coords = words[3].split(separator: ",", maxSplits: 2)
        let (x,y) = (coords[0], coords[1])
        
        guard let intX = Int(String(x)), let intY = Int(String(y)) else { return nil }
        
        return AbsoluteInstruction(location: locName, x: intX, y: intY)
      } else if String(words[3]) == "from" {
        // Relative instruction
        let coords = words[2].split(separator: ",", maxSplits: 2)
        let (x,y) = (coords[0], coords[1])
        
        guard let intX = Int(String(x)), let intY = Int(String(y)) else { return nil }
        
        let otherLocName = words[4]
        
        return RelativeInstruction(location: locName, offsetX: intX, offsetY: intY, otherLocation: String(otherLocName))
        
      } else if String(words[2]) == "between" {
        // MiddleRelative instruction
        let otherLocNames = (a: String(words[3]), b: String(words[5]))
        
        return MiddleRelativeInstruction(location: locName, otherLocations: otherLocNames)
      } else { return nil }
    }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    let instructions = self.instructions
    let target = "SHOVEL"
    
    let convertedInstructions = getAbsoluteInstructions(from: instructions)
    let shovelInstruction = convertedInstructions.first(where: { $0.location == target })
    
    if let shovel = shovelInstruction {
      // Found
      return "\(shovel.x),\(shovel.y)"
    } else {
      return "Shovel not found"
    }
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    let instructions = self.instructions
    let target = "X"
    
    let convertedInstructions = getAbsoluteInstructions(from: instructions)
    let shovelInstruction = convertedInstructions.first(where: { $0.location == target })
    
    if let shovel = shovelInstruction {
      // Found
      return "\(shovel.x),\(shovel.y)"
    } else {
      return "X not found"
    }
  }
  
  // MARK: Structs & Enums
  
  /// Shared protocol for the common behavior of all Instructions
  private protocol Instruction {
    /// The location the instruction refers to
    var location: String { get }
  }
  
  /// An instruction referring to the absolute coordinates of a location
  private struct AbsoluteInstruction: Instruction {
    // Location protocol
    let location: String
    
    /// The x component of the distance (first term)
    let x: Int
    /// The y component of the distane (second term)
    let y: Int
  }
  
  /// An instruction referring to the coordinates of a location relative to another location
  private struct RelativeInstruction: Instruction {
    // Location protocol
    let location: String
    
    /// The offset on the x coordinate
    let offsetX: Int
    /// The offset on the y coordinate
    let offsetY: Int
    
    /// The location the x and y coordinates are relative to
    let otherLocation: String
  }
  
  /// An instruction referring to the coordinates of a location as 'in between' two other locations
  private struct MiddleRelativeInstruction: Instruction {
    // Location protocol
    let location: String
    
    /// The other two locations this one is in the middle of
    let otherLocations: (a: String, b: String)
  }
  
  // MARK: - Functions
  
  /// Converts a list of Instruction into a list of strictly AbsoluteInstruction.
  /// If the original list contains any RelativeInstruction or MiddleRelativeInstruction, they are
  /// converted into AbsoluteInstruction by looking up the absolute coordinates of the other location they refer to.
  private func getAbsoluteInstructions(from instructions: [Instruction]) -> [AbsoluteInstruction] {
    // Gaussian Elimination algorithm
    
    // sum of (coefficient * location) = (x, y)
    struct Equation {
      var terms: [String: Double] = [:]
      var x = 0.0, y = 0.0

      mutating func add(_ other: Equation, times f: Double) {
        for (name, c) in other.terms {
          let v = terms[name, default: 0] + f * c
          terms[name] = abs(v) < 1e-9 ? nil : v
        }
        x += f * other.x
        y += f * other.y
      }
    }

    var solved: [String: Equation] = [:]  // one equation "for" each name

    for instruction in instructions {
      var eq = Equation()

      switch instruction {
      case let a as AbsoluteInstruction:
        eq.terms[a.location] = 1
        (eq.x, eq.y) = (Double(a.x), Double(a.y))
      case let r as RelativeInstruction:
        eq.terms[r.location, default: 0] += 1
        eq.terms[r.otherLocation, default: 0] -= 1
        (eq.x, eq.y) = (Double(r.offsetX), Double(r.offsetY))
      case let m as MiddleRelativeInstruction:  // 2M - A - B = 0
        eq.terms[m.location, default: 0] += 2
        eq.terms[m.otherLocations.a, default: 0] -= 1
        eq.terms[m.otherLocations.b, default: 0] -= 1
      default: continue
      }

      // Substitute what we already have
      for name in Array(eq.terms.keys) {
        if let known = solved[name], let c = eq.terms[name] {
          eq.add(known, times: -c)
        }
      }

      // Solve for one of the remaining names
      guard let (name, c) = eq.terms.max(by: { abs($0.value) < abs($1.value) }) else { continue }
      var normalized = Equation()
      normalized.add(eq, times: 1 / c)

      // Substitute it into the earlier equations
      for (other, var previous) in solved {
        if let k = previous.terms[name] {
          previous.add(normalized, times: -k)
          solved[other] = previous
        }
      }
      solved[name] = normalized
    }

    // A name is determined when its equation contains nothing else
    return solved.compactMap { name, eq in
      guard eq.terms.count == 1 else { return nil }
      return AbsoluteInstruction(location: name, x: Int(eq.x.rounded()), y: Int(eq.y.rounded()))
    }
  }
}
