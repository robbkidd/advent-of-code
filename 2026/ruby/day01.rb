require_relative 'day'

class Day01 < Day # >

  # What do you get if you multiply together the three IDs which appear most often?
  #
  # @example
  #   day.part1 #=> 186276
  def part1
    input
      .split("\n")
      .tally
      .sort_by { |_, count| count }
      .reverse
      .take(3)
      .map { |id, _| id.to_i }
      .reduce(&:*)
  end

  # @example
  #   day.part2 #=> 'how are you'
  def part2
  end

  EXAMPLE_INPUT = File.read("../inputs/day01-example-input.txt")
end
