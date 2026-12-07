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
    
    let convertedInstructions = getAbsoluteInstructions(from: instructions, earlyExit: target)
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
    return 0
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
  ///
  /// An earlyExit String can be passed to stop the computation as soon as that element's absolute coordinates are known.
  /// If an endless loop is detected, the function returns the absolute instructions found so far and stops.
  private func getAbsoluteInstructions(from instructions: [Instruction], earlyExit targetLocation: String? = nil) -> [AbsoluteInstruction] {
    var absoluteInstructions = instructions.compactMap { $0 as? AbsoluteInstruction }
    var relativeInstructions = instructions.filter { !($0 is AbsoluteInstruction) }
    
    // Remove all the useless instructions, aka the relative ones where
    // the target location is never defined elsewhere
    relativeInstructions.removeAll { rel in
      switch rel.self {
      case is RelativeInstruction: return !instructions.contains { $0.location == (rel as! RelativeInstruction).otherLocation }
      case is MiddleRelativeInstruction: return !instructions.contains { $0.location == (rel as! MiddleRelativeInstruction).otherLocations.a} &&
        !instructions.contains { $0.location == (rel as! MiddleRelativeInstruction).otherLocations.b }
      default: return false
      }
    }
    
    /// Converts a RelativeInstruction of some kind into an AbsoluteInstruction by looking up
    /// into the list to find the absolute coordinates of that name.
    /// Returns nil if the absolute coordinates can't be found in there (e.g. a RelativeCoordianate pointing at one or two
    /// locations with only RelativeCoordinate instructions themselves).
    func convert(_ instruction: Instruction) -> AbsoluteInstruction? {
      guard !(instruction is AbsoluteInstruction) else { return instruction as? AbsoluteInstruction}
      
      switch instruction {
      case let relative as RelativeInstruction: return convertRelativeInstruction(relative)
      case let middle as MiddleRelativeInstruction: return convertMiddleRelativeInstruction(middle)
      case let absolute as AbsoluteInstruction: return absolute   // Already AbsoluteInstruction
      default: return nil
      }
    }
    
    func convertRelativeInstruction(_ instruction: RelativeInstruction) -> AbsoluteInstruction? {
      if let targetInstruction = absoluteInstructions.first(where: { $0.location == instruction.otherLocation }) {
        // Found
        return AbsoluteInstruction(
          location: instruction.location,
          x: targetInstruction.x + instruction.offsetX,
          y: targetInstruction.y + instruction.offsetY
        )
      } else {
        // Not found
        return nil
      }
    }
    
    func convertMiddleRelativeInstruction(_ instruction: MiddleRelativeInstruction) -> AbsoluteInstruction? {
      if let targetInstructionA = absoluteInstructions.first(where: { $0.location == instruction.otherLocations.a }),
         let targetInstructionB = absoluteInstructions.first(where: { $0.location == instruction.otherLocations.b }) {
        // Found both
        let (x, y) = (
          targetInstructionB.x > targetInstructionA.x
          ? targetInstructionA.x + (targetInstructionB.x - targetInstructionA.x) / 2
          : targetInstructionB.x + (targetInstructionA.x - targetInstructionB.x) / 2,
          targetInstructionB.y > targetInstructionA.y
          ? targetInstructionA.y + (targetInstructionB.y - targetInstructionA.y) / 2
          : targetInstructionB.y + (targetInstructionA.y - targetInstructionB.y) / 2,
        )
        
        return AbsoluteInstruction(location: instruction.location, x: x, y: y)
      } else {
        // Not found at least one of them
        return nil
      }
    }
    
    /// Itererate over all the relative instructions and convert them into AbsoluteInstruction until all of them have been converted
    while !relativeInstructions.isEmpty {
      let countBefore = relativeInstructions.count
      let foundTarget = false
      
      for instruction in relativeInstructions {
        if let convertedInstruction = convert(instruction) {
          // Converted successfully
          // Add to the known Absolute Instructions
          absoluteInstructions.append(convertedInstruction)
          // Remove from the list of Relative Instructions
          relativeInstructions.removeAll(where: { $0.location == convertedInstruction.location })
          
          // Check the early exit condition
          if convertedInstruction.location == targetLocation {
            break
          }
        }
      }
      
      if relativeInstructions.count == countBefore || foundTarget {
        // Stuck in a loop or found the early exit target
        break
      }
    }
    
    return absoluteInstructions
  }
}
