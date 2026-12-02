require_relative 'day'

class Day02 < Day # >

  WAYPOINTS = "roygbv".chars.map.with_index.to_h

  # @example
  #   day.part1 #=> 16
  def part1
    Robot
      .new(input)
      .run
      .distance
  end

  # @example
  #   day = new('rybryb')
  #   day.part2 #=> 32
  def part2
    Robot
      .new(input)
      .optimize_for_distance
      .run
      .distance
  end

  class Robot
    attr_reader :distance, :program

    def initialize(program)
      @program = program
      @distance = 0
      @current_pos = 0
    end

    # @example roygbv
    #   new('roygbv').run.distance #=> 11
    # @example vbgyor
    #   new('vbgyor').run.distance #=> 30
    # @example vvvvvv
    #   new('vvvvvv').run.distance #=> 35
    # @example rrbbyy
    #   new('rrbbyy').run.distance #=> 32
    def run
      @program
        .chars
        .each do |next_waypoint|
          next_pos = WAYPOINTS[next_waypoint]
          @distance += distance_between(@current_pos, next_pos)
          @current_pos = next_pos
        end

      self
    end

    def distance_between(here, there)
      case
      when here <  there ; there - here
      when here == there ; WAYPOINTS.length
      when here >  there ; WAYPOINTS.length - here + there
      else
        raise "lolwut?"
      end
    end

    # @example rybryb
    #   new('rybryb').optimize_for_distance.program #=> 'rrbbyy'
    # @example vrvbvg
    #   new('vrvbvg').optimize_for_distance.program #=> 'rvvvbg'
    def optimize_for_distance
      wp_counts = @program.chars.tally

      rearranged = []
      rearranged << [ "r", wp_counts.delete("r") ]
      while !wp_counts.empty? do
        next_farthest_waypoint =
          wp_counts
            .keys
            .max_by { |other|
              distance_between(
                WAYPOINTS[rearranged.last.first],
                WAYPOINTS[other]
              )
            }
        rearranged << [ next_farthest_waypoint, wp_counts.delete(next_farthest_waypoint) ]
      end

      @program = rearranged.map{|instruction,count| instruction * count}.join

      self
    end
  end

  EXAMPLE_INPUT = File.read("../inputs/day02-example-input.txt")
end
