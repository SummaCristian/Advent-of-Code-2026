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
    let program = program
    let target = 2026
    
    return runReversed(program: program, target: target)
      .reduce(0) { $0 + $1.count }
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
  
  typealias Interval = ClosedRange<Int>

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
  
  /// Runs the program backwards and returns every initial value (as disjoint intervals)
  /// that leads the program to output `target`
  private func runReversed(program: [Instruction], target: Int) -> [Interval] {
    
    /// Returns the overlap of two intervals, or nil if they don't overlap
    func intersect(_ a: Interval, _ b: Interval) -> Interval? {
      let low = max(a.lowerBound, b.lowerBound)
      let high = min(a.upperBound, b.upperBound)
      
      return low <= high ? low...high : nil
    }
    
    /// Sorts the intervals and joins the ones that overlap or touch
    func merge(_ intervals: [Interval]) -> [Interval] {
      var merged: [Interval] = []
      
      for interval in intervals.sorted(by: { $0.lowerBound < $1.lowerBound }) {
        if let last = merged.last, interval.lowerBound <= last.upperBound + 1 {
          merged[merged.count - 1] = last.lowerBound...max(last.upperBound, interval.upperBound)
        } else {
          merged.append(interval)
        }
      }
      
      return merged
    }
    
    /// Undoes one instruction: returns the values acc could have had before it,
    /// given the values it can have after it
    func runBackward(_ after: [Interval], through instruction: Instruction) -> [Interval] {
      // Values of acc for which the instruction runs / gets skipped
      let runsWhen: Interval
      let skippedWhen: Interval?
      
      if let cond = instruction.conditionalExpression, let y = instruction.conditionalValue {
        switch cond {
        case .lessThan:
          runsWhen = Int.min...(y - 1)
          skippedWhen = y...Int.max
        case .greaterThan:
          runsWhen = (y + 1)...Int.max
          skippedWhen = Int.min...y
        }
      } else {
        runsWhen = Int.min...Int.max
        skippedWhen = nil
      }
      
      var result: [Interval] = []
      for r in after {
        // Branch 1: it ran, so undo the arithmetic
        let undone: Interval
        switch (instruction.left, instruction.type, instruction.right) {
        case (.accumulator, .addition, .immediate(let x)):
          undone = (r.lowerBound - x)...(r.upperBound - x)
        case (.immediate(let x), .subtraction, .accumulator):
          undone = (x - r.upperBound)...(x - r.lowerBound)
        default:
          fatalError("unexpected instruction")
        }
        if let i = intersect(undone, runsWhen) { result.append(i) }
        
        // Branch 2: it was skipped, so acc is unchanged
        if let skippedWhen, let i = intersect(r, skippedWhen) { result.append(i) }
      }
      
      return merge(result)
    }
    
    var current: [Interval] = [target...target]
    
    for instruction in program.reversed() {
      current = runBackward(current, through: instruction)
    }
    
    return current
  }
}
