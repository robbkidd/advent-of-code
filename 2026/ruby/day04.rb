require_relative 'day'

class Day04 < Day # >

  # @example
  #   day.part1 #=> 16
  def part1
    input
      .split("\n")
      .map { |barcode| shortest_instruction_sequence_for(barcode) }
      .reduce(&:+)
  end

  def part2
    shortest_instruction_sequence_for(input.delete("\n"))
  end

  # @example rgbrgbrgbr
  #   day.shortest_instruction_sequence_for('rgbrgbrgbr') #=> 3
  # @example ?rv
  #   day.shortest_instruction_sequence_for('?rv') #=> 2
  # @example o??v???y
  #   day.shortest_instruction_sequence_for('o??v???y') #=> 5
  # @example ??bg?v??
  #   day.shortest_instruction_sequence_for('??bg?v??') #=> 4
  # @example ??b?????
  #   day.shortest_instruction_sequence_for('??b?????') #=> 1
  # @example ???
  #   day.shortest_instruction_sequence_for('???') #=> 1
  #
  # @example part 2
  #   day.shortest_instruction_sequence_for('rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r') #=> 16
  def shortest_instruction_sequence_for(barcode)
    instructions = barcode.chars
    (1..barcode.length).each do |period|
      groups = []
      (0..period).each do |i|
        groups <<
          (i...barcode.length)
            .step(period)
            .map { |j| instructions[j] }
      end
      # puts groups.inspect
      return period if groups.all? { |group| group.uniq.reject {_1 == "?"}.size <= 1 }
    end
  end

  EXAMPLE_INPUT = File.read("../inputs/day04-example-input.txt")
end
