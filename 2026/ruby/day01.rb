require_relative 'day'

class Day01 < Day # >

  def tally
    @tally ||=
      input
        .split("\n")
        .tally
        .sort_by { |_id, count| count }
  end

  # @example
  #   day.part1 #=> 186276
  def part1
    tally[-3..-1]
      .map { |id, _| id.to_i }
      .reduce(&:*)
  end

  # @example
  #   day.part2 #=> 193050
  def part2
    tally[0..2]
      .map { |id, _| id.to_i }
      .reduce(&:*)
  end

  EXAMPLE_INPUT = File.read("../inputs/day01-example-input.txt")
end
