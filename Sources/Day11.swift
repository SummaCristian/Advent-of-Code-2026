//
//  Day11.swift
//  AdventOfCode
//
//  Created by Cristian Summa on 11/12/2026.
//

import Algorithms

struct Day11: AdventDay {
  // Save your data in a corresponding text file in the `Data` directory.
  var data: String

  // Returns the program as a list of instructions
  private var program: [Instruction] {
    data.split(separator: "\n").map { Instruction(from: String($0)) }
  }

  // Replace this with your solution for the first part of the day's challenge.
  func part1() -> Any {
    let program = program
    
    /// The ID we need to locate
    let target = 2026
    
    return run(program: program, initialValue: target)
  }

  // Replace this with your solution for the second part of the day's challenge.
  func part2() -> Any {
    return 0
  }
  
  // MARK: Structs & Enums
  
  /// The type of operation performed by an instruction
  private enum InstructionType: String {
    case addition = "+"
    case subtraction = "-"
    
    /// Returns a function that executes the instruction
    var function: (Int, Int) -> Int {
      switch self {
      case .addition: return (+)
      case .subtraction: return (-)
      }
    }
  }
  
  /// The type of a conditional clause associated to an instruction
  private enum ConditionalType: String {
    case greaterThan = ">"
    case lessThan = "<"
    
    /// Returns a function that executes the conditional check
    var function: (Int, Int) -> Bool {
      switch self {
      case .greaterThan: (>)
      case .lessThan: (<)
      }
    }
  }
  
  /// The operand's type
  private enum OperandType {
    case accumulator
    case immediate(value: Int)
    
    /// Returns the correct value to use in the operation
    func getValue(_ register: Int) -> Int {
      switch self {
      case .accumulator: return register
      case .immediate(value: let value): return value
      }
    }
  }
  
  /// A single instruction of the program
  private struct Instruction {
    /// The type of the instruction
    let type: InstructionType
    /// The left operand
    let left: OperandType
    /// The right operand
    let right: OperandType
    
    /// The optional conditional expression associated to the instruction
    let conditionalExpression: ConditionalType?
    let conditionalValue: Int?
    
    init(from string: String) {
      let array = string.split(whereSeparator: \.isWhitespace)
      
      let leftStr = String(array[2])
      let typeStr = String(array[3])
      let rightStr = String(array[4])
      
      var condStr: String? = nil
      var condValueStr: String? = nil
      
      // Initialize the instruction
      self.left = leftStr == "acc" ? .accumulator : .immediate(value: Int(leftStr) ?? 0)
      self.right = rightStr == "acc" ? .accumulator : .immediate(value: Int(rightStr) ?? 0)
      
      self.type = InstructionType(rawValue: typeStr) ?? .addition
      
      // Initialize the optional conditional expression
      if array.count == 9, array[5] == "if" {
        condStr = String(array[7])
        condValueStr = String(array[8])
        
        self.conditionalExpression = ConditionalType(rawValue: condStr ?? "")
        self.conditionalValue = Int(condValueStr ?? "0")
      } else {
        self.conditionalExpression = nil
        self.conditionalValue = nil
      }
    }
    
    /// Executes the instruction and writes in the acc register given as parameter
    func execute(register: inout Int) -> Void {
      // If there is a conditional expression, check if it's true
      if let condExp = conditionalExpression, let condValue = conditionalValue {
        if !condExp.function(register, condValue) {
          // False, don't execute the instruction
          return
        }
      }
      
      // True or missing, execute
      register = type.function(left.getValue(register), right.getValue(register))
    }
  }
  
  // MARK: Functions
  
  /// Runs a program using the given value as the register's initial value,
  /// and returns the register's final value after execution
  private func run(program: [Instruction], initialValue: Int) -> Int {
    var acc = initialValue
    
    for instruction in program {
      instruction.execute(register: &acc)
    }
    
    return acc
  }
}
