require_relative 'day'

class Day02 < Day # >

  WAYPOINTS = "roygbv".chars.map.with_index {|c, i| [c, i]}.to_h

  # @example
  #   day.part1 #=> 16
  # @example roygbv
  #   day = new('roygbv')
  #   day.part1 #=> 11
  # @example vbgyor
  #   day = new('vbgyor')
  #   day.part1 #=> 30
  # @example vvvvvv
  #   day = new('vvvvvv')
  #   day.part1 #=> 35
  def part1
    program = input.chars
    current_pos = 0

    distance = 0
    program.each do |next_waypoint|
      next_pos = WAYPOINTS[next_waypoint]

      case
      when current_pos < next_pos
        distance += next_pos - current_pos
      when current_pos == next_pos
        distance += WAYPOINTS.length
      when current_pos > next_pos
        distance += (WAYPOINTS.length - current_pos) + next_pos
      else
        raise "lolwut?"
      end
      current_pos = next_pos
    end
    distance
  end

  # @example
  #   day.part2 #=> 'how are you'
  def part2
  end

  EXAMPLE_INPUT = File.read("../inputs/day02-example-input.txt")
end
