require_relative 'day'

class Day10 < Day # >

  class Machine
    def initialize(input_line)
      @input_line = input_line
      parse(@input_line)
      @display = 0
    end

    def display

    end

    def parse
      parts = @input_line.split(" ")

      @goal_display, @goal = parse_indicator_light_diagram(parts.shift)
      @joltage_requirements = parts.pop            # TODO: ignore ... for now
      @buttons = parts.map { parse_schematic(_1) }
    end

    # @example
    #   m = new("")
    #   m.parse_indicator_light_diagram("[...#.]") #=> ["...#.", 8]
    def parse_indicator_light_diagram(diagram)
      goal_display = diagram[1..-2]           # e.g. "[.##.]" -> ".##."
      goal = goal_display.reverse.tr(".#", "01").to_i(2) # ".##." -> "0110" -> 6
      [ goal_display, goal ]
    end

    # @example
    #   m = new("")
    #   m.parse_schematic("(1,3,5)") #=> 42
    def parse_schematic(schematic)
      idxs = schematic[1..-2] # trim parens
              .split(",")    # separate the numbers
              .map(&:to_i)   # turn them into actual numbers
      str = "0" * (idxs.max+1)
      idxs.each { |light_index| str[light_index] = "1" }
      str.reverse.to_i(2)
    end
  end

  # @example
  #   day.part1 #=> 7
  def part1
    input
      .split("\n")
      .map { |line| Machine.new(line) }
  end

  # @example
  #   day.part2 #=> 'how are you'
  def part2
  end

  EXAMPLE_INPUT = File.read("../inputs/day10-example-input.txt")
end
