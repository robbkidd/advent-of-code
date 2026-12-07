require_relative 'day'
require 'set'

class Day06 < Day # >

  def lighting_system
    @lighting_system ||= LightingSystem.new(input).parse
  end

  # @example
  #   day.part1 #=> "6"
  def part1
    lighting_system.find_center_light
  end

  EXAMPLE_COORDS =
    { "1" => [11,20],
      "2" => [10,22],
      "3" => [12,20],
      :find => "7" }

  REAL_COORDS =
    { "1" => [47,30],
      "2" => [29,59],
      "3" => [56,35],
      :find => "2026" }

  # @example
  #   day.part2 #=> [[12, 22]]
  def part2
    orient = (input == EXAMPLE_INPUT) ? EXAMPLE_COORDS : REAL_COORDS
    target = orient.delete(:find)

    coords = lighting_system.triangulate(target, orient)
    (1 == coords.length) ? coords.first : :gonna_need_to_do_more_work
  end

  class LightingSystem
    attr_reader :light_map

    def initialize(input)
      @input = input
      @light_map = Hash.new{ |h, k| h[k] = Light.new(k) }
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
              @light_map[light].neighbors.add(other_light)
              @light_map[other_light].neighbors.add(light)
            end
        end

      calculate_distances

      self
    end

    class Light
      attr_reader :neighbors
      attr_accessor :distances

      def initialize(id)
        @id = id
        @neighbors = Set.new
        @distances = :not_calculated_yet
      end

      def farthest_distance_to_other_light
        @distances
          .max_by { |_other, distance|
            distance
          }
          .last # return distance
      end
    end

    def triangulate(target, orient_on)
      orient_on
        .map { |id, coord|
          distance = light_map[id].distances[target]
          (-distance..distance).to_a
            .permutation(2).to_a
            .keep_if { |x,y| (x).abs + (y).abs == distance }
            .map { |offset|
              coord.zip(offset).map { |p| p.reduce(&:+) }
            }
        }
        .reduce(&:intersection)
    end

    # @example
    #   sys = new(::Day06::EXAMPLE_INPUT).parse
    #   sys.find_center_light #=> "6"
    def find_center_light
      light_map
        .min_by { |id, light|
          light.farthest_distance_to_other_light
        }
        .first # return the id
    end

    def calculate_distances
      light_map
        .each do |id, light|
          light.distances = minimum_distances_from(id)
        end
    end

    def minimum_distances_from(light)
      # the distance to another light is considered infinite when it hasn't been seen yet
      distance_to = Hash.new(Float::INFINITY)
      distance_to[light] = 0

      tracing_queue = [light]
      while candidate = tracing_queue.shift do
        light_map[candidate]
          .neighbors
          .each do |neighbor|
            neighbor_cost = distance_to[candidate] + 1
            if neighbor_cost < distance_to[neighbor]
              distance_to[neighbor] = neighbor_cost
              tracing_queue.push(neighbor)
            end
          end
      end

      distance_to
    end
  end

  EXAMPLE_INPUT = File.read("../inputs/day06-example-input.txt")
end
