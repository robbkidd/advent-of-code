require_relative 'day'
require 'set'

class Day06 < Day # >

  # @example
  #   day.part1 #=> "6"
  def part1
    LightingSystem
      .new(input)
      .parse
      .find_center_light
  end

  def part2
  end

  class LightingSystem
    attr_reader :light_map

    def initialize(input)
      @input = input
      @light_map = Hash.new{ |h, k| h[k] = Set.new }
    end

    # @example
    #    sys = new(::Day06::EXAMPLE_INPUT)
    #    sys.parse
    #    sys.light_map.keys.sort #=> ["1", "2", "3", "4", "5", "6", "7", "8", "9"]
    def parse
      @input
        .split("\n")
        .each do |line|
          light, connects = line.split("-")
          connects
            .split(",")
            .each do |other_light|
              @light_map[light].add(other_light)
              @light_map[other_light].add(light)
            end
        end

      self
    end

    # @example
    #   sys = new(::Day06::EXAMPLE_INPUT).parse
    #   sys.find_center_light #=> "6"
    def find_center_light
      light_map
        .keys
        .map { |light|
          [light, farthest_distance_from(light)]
        }
        .min_by { |_, distance| distance }
        .first
    end

    # @example
    #   sys = new(::Day06::EXAMPLE_INPUT).parse
    #   sys.farthest_distance_from("6") #=> 2
    def farthest_distance_from(light)
      # the distance to another light is considered infinite when it hasn't been seen yet
      distance_to = Hash.new(Float::INFINITY)
      distance_to[light] = 0

      tracing_queue = [light]
      while candidate = tracing_queue.shift do
        light_map[candidate].each do |neighbor|
          neighbor_cost = distance_to[candidate] + 1
          if neighbor_cost < distance_to[neighbor]
            distance_to[neighbor] = neighbor_cost
            tracing_queue.push(neighbor)
          end
        end
      end

      distance_to.max_by {|_, distance| distance}.last
    end
  end

  EXAMPLE_INPUT = File.read("../inputs/day06-example-input.txt")
end
