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

  # @example
  #   day.part2 #=> "12,22"
  def part2
    if input == EXAMPLE_INPUT
      lighting_system.place_light("1", [11,20])
      lighting_system.place_light("2", [10,22])
      lighting_system.place_light("3", [12,20])
    else
      lighting_system.place_light("1", [47,30])
      lighting_system.place_light("2", [29,59])
      lighting_system.place_light("3", [56,35])
    end

    lighting_system
      .find_light((input == EXAMPLE_INPUT) ? "7" : "2026")
      .join(",")
  end

  class LightingSystem
    attr_reader :light_map

    def initialize(input)
      @input = input
      @light_map = Hash.new{ |h, k| h[k] = Light.new(k) }
      @grid = Hash.new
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
      attr_accessor :distances, :coord

      def initialize(id)
        @id = id
        @neighbors = Set.new
        @distances = :not_calculated_yet
        @coord = :unknown
      end

      def farthest_distance_to_other_light
        @distances
          .max_by { |_other, distance|
            distance
          }
          .last # return distance
      end
    end

    def place_light(id, coord)
      if @grid[coord] && @grid[coord] != id
        raise "Hmm. #{coord} has #{@grid[coord]} already, not #{id}."
      end

      @grid[coord] = id
      light_map[id].tap { _1.coord = coord }
    end

    def manhattan(a, b) = a.zip(b).sum { |p, q| (p - q).abs }

    NEIGHBOR_OFFSETS = [[-1, 0], [1, 0], [0, -1], [0, 1]]

    def find_light(target)
      return light_map[target].coord unless light_map[target].coord == :unknown

      candidates = triangulate(target)
      queue = @grid.values

      # skip all this if triangulate gave us one point
      # otherwise start placing neighbors of placed lights on the grid
      while candidates.length > 1 && (id = queue.shift)
        light_map[id]
          .neighbors
          .each do |neighbor_id|
            # skip already placed lights
            next unless light_map[neighbor_id].coord == :unknown
            # skip if this neighbor's location is indeterminate from the known grid so far
            next unless neighbor_coord = maybe_determine_neighbor_location(id, neighbor_id)

            neighboring_light = place_light(neighbor_id, neighbor_coord)
            queue << neighbor_id

            # only keep possible target locations for which the newly placed light agrees on distance
            candidates.select! { |c|
              manhattan(c, neighbor_coord) == neighboring_light.distances[target]
            }
          end
      end

      (candidates.length == 1) ? candidates.first : raise("I couldn't narrow it down to fewer than #{candidates}.")
    end

    def maybe_determine_neighbor_location(id, neighbor_id)
      location =
        NEIGHBOR_OFFSETS
          .map { |offset| light_map[id].coord.zip(offset).map { |p| p.reduce(&:+) } }
          .keep_if { |neighbor_coord|
            # all the placed lights agree with the distance to this neighbor light's possible location?
            @grid.all? { |coord, some_other_light|
              manhattan(neighbor_coord, coord) == light_map[some_other_light].distances[neighbor_id]
            }
          }
      # it's a *known* location if only one neighbor coord matched the distances expected by placed lights
      (location.length) == 1 ? location.first : nil
    end

    def triangulate(target)
      raise "Not enough placed lights" if @grid.length < 3
      survey_queue = @grid.values

      result =
        survey_queue.shift(3)
          .map { |id|
            located_light = light_map[id]
            coord = located_light.coord
            distance = located_light.distances[target]
            (-distance..distance).to_a
              .repeated_permutation(2).to_a
              .keep_if { |x,y| (x).abs + (y).abs == distance }
              .map { |offset|
                coord.zip(offset).map { |p| p.reduce(&:+) }
              }
          }
          .reduce(&:intersection)

      return result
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
