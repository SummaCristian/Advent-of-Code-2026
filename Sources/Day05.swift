import Algorithms

struct Day05: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Splits input data into its component parts and convert from string.
  private var buttons: [ButtonType] {
    data.split(whereSeparator: \.isWhitespace).compactMap { ButtonType( String($0)) }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    // Run the simulation for up to 3 steps
    let results = runSimulations(buttons, steps: 3)
    
    // Return the sum of all the unique results
    return results.reduce(0, +)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: - Structs & Enums
  
  /// Enum of all possible button types in the Microwave
  private enum ButtonType {
    case append(_ value: Int)
    case multiply(_ value: Int)
    case divide(_ value: Int)
    case replace(_ source: Int, _ destination: Int)
    case octal
    case backspace
    
    /// Returns a ButtonType enum instance if the String matches any of the Regex, nil otherwise
    init?(_ input: String) {
      for type in ButtonTypeString.allCases {
        if let buttonType = type.parse(input) {
          self = buttonType
          return
        }
      }
      
      // No match
      return nil
    }
    
    /// An enum containing the Regex definitions of each ButtonType in text,
    /// used to create the ButtonType instances at parsing time
    private enum ButtonTypeString: CaseIterable {
      case append
      case multiply
      case divide
      case replace
      case octal
      case backspace
      
      /// Tries to match the given string into any of the button types and
      /// returns the corresponding one if matched
      func parse(_ input: String) -> ButtonType? {
        switch self {
        case .append:     // [A]
          guard let match = input.wholeMatch(of: #/\[(?<v>\d+)\]/#),
                let value = Int(match.v)
                  else { return nil }
          return .append(value)
        case .multiply:   // [*A]
          guard let match = input.wholeMatch(of: #/\[\*(?<v>\d+)\]/#),
                let value = Int(match.v)
                  else { return nil }
          return .multiply(value)
        case .divide:     // [/A]
          guard let match = input.wholeMatch(of: #/\[\/(?<v>\d+)\]/#),
                let value = Int(match.v), value != 0
                  else { return nil }
          return .divide(value)
        case .replace:    // [A->B]
          guard let match = input.wholeMatch(of: #/\[(?<a>\d+)->(?<b>\d+)\]/#),
                let a = Int(match.a), let b = Int(match.b)
                  else { return nil }
          return .replace(a, b)
        case .octal:      // [oct]
          guard input.wholeMatch(of: #/\[oct\]/#) != nil else { return nil }
          return .octal
        case .backspace:  // [bksp]
          guard input.wholeMatch(of: #/\[bksp\]/#) != nil else { return nil }
          return .backspace
        }
      }
    }
    
    /// Runs the action associated to the button.
    /// Takes the current value in the microwave as parameter, and
    /// returns the value after pressing the button.
    func press(value: Int) -> Int {
      switch self {
      case .append(let valueToAppend):
        return Int(String(value) + String(valueToAppend)) ?? value
      case .multiply(let valueToMultiply):
        return value * valueToMultiply
      case .divide(let valueToDivide):
        return value / valueToDivide // Already rounded down
      case .replace(let fromValue, let toValue):
        var stringValue = String(value)
        stringValue.replace(String(fromValue), with: String(toValue))
        return Int(stringValue) ?? value
      case .octal:
        return Int(String(value, radix: 8)) ?? value
      case .backspace:
        // Simply dividing by 10 removes the right-most digit
        // Since it's Int it's automatically removed to round down
        return value / 10
      }
    }
  }
  
  // MARK: - Functions
  
  /// Returns the set of all results obtainable by running all
  /// combinations of button presses from 0 to the number of
  /// presses passed as parameter
  private func runSimulations(_ buttons: [ButtonType], steps: Int) -> Set<Int> {
    var results = Set<Int>()
    
    func runStep(value: Int, step: Int, stopsAtStep: Int) -> Void {
      // Exit condition
      if step > stopsAtStep { return }
      
      for button in buttons {
        let newValue = button.press(value: value)
        
        // Store the new value
        results.insert(newValue)
        
        runStep(
          value: newValue,
          step: step + 1,
          stopsAtStep: stopsAtStep
        )
      }
      
    }
    
    // Add the initial element 0
    results.insert(0)
    
    // Run the simulation starting from any of the buttons
    runStep(value: 0, step: 1, stopsAtStep: steps)
    
    return results
  }
}
