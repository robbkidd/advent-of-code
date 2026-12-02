require_relative 'day'

class Day02 < Day # >

  WAYPOINTS = "roygbv".chars.map.with_index {|c, i| [c, i]}.to_h

  # @example
  #   day.part1 #=> 16

  def part1
    distance_robot_traveled(input)
  end

  # @example
  #   day = new('rybryb')
  #   day.part2 #=> 32
  def part2
  end

  # @example roygbv
  #   day.distance_robot_traveled('roygbv') #=> 11
  # @example vbgyor
  #   day.distance_robot_traveled('vbgyor') #=> 30
  # @example vvvvvv
  #   day.distance_robot_traveled('vvvvvv') #=> 35
  def distance_robot_traveled(program)
    program = program.chars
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

  EXAMPLE_INPUT = File.read("../inputs/day02-example-input.txt")
end
