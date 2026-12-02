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
    distance_robot_traveled(rearrange_program_for_max_distance(input))
  end

  # @example roygbv
  #   day.distance_robot_traveled('roygbv') #=> 11
  # @example vbgyor
  #   day.distance_robot_traveled('vbgyor') #=> 30
  # @example vvvvvv
  #   day.distance_robot_traveled('vvvvvv') #=> 35
  # @example rrbbyy
  #   day.distance_robot_traveled('rrbbyy') #=> 32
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

  # @example rybryb
  #   day.rearrange_program_for_max_distance('rybryb') #=> 'rrbbyy'
  # @example vrvbvg
  #   day.rearrange_program_for_max_distance('vrvbvg') #=> 'rvvvbg'
  def rearrange_program_for_max_distance(program)
    tally = program.chars.tally

    rearranged = []
    rearranged << [ "r", tally.delete("r") ]
    while !tally.empty? do
      next_farthest_waypoint = tally.keys.max_by { |other| distance_robot_traveled("#{rearranged.last.first}#{other}") }
      rearranged << [ next_farthest_waypoint, tally.delete(next_farthest_waypoint) ]
    end
    rearranged.map{|wp,count| wp*count}.join
  end

  EXAMPLE_INPUT = File.read("../inputs/day02-example-input.txt")
end
