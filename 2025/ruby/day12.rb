require_relative 'day'

class Day12 < Day # >

  class Shape
    attr_reader :area
    # @example area
    #   s = new("###\n##.\n##.")
    #   s.area #=> 7
    def initialize(input)
      @input = input
      @area = input.count("#")
    end

    # @example outer
    #   s = new("###\n##.\n##.")
    #   s.dimensions #=> [3, 3]
    def dimensions
      @dimensions ||=
        begin
          rows = @input.split("\n")
          [ rows.count , rows.first.length ]
        end
    end
  end

  class Region
    attr_reader :quantities
    # @example
    #   r = new("12x5: 1 0 1 0 2 2")
    #   r.dimensions #=> [12, 5]
    #   r.area       #=> 60
    #   r.quantities #=> [1,0,1,0,2,2]
    def initialize(input)
      @input = input
      parse
    end

    def dimensions
      [ @width, @length ]
    end

    def area
      @area ||= @width * @length
    end

    # All the present shapes appear to be 3x3.
    # ... What if we just put them next to each other, no tetris needed?
    def lazy_arrangement_area
      @lazy_arrangement_area ||= (@width / 3) * (@length / 3)
    end

    def parse
      numbers = @input.scan(/\d+/).map(&:to_i)
      @width, @length = numbers[0..1]
      @quantities = numbers[2..]
    end
  end

  # @example
  #   day.part1 #=> 2
  def part1
    @shapes = []
    @regions = []

    input
      .split("\n\n")
      .each do |entry|
        if entry.include?("x")
          entry
            .split("\n")
            .each do |r|
              @regions << Region.new(r)
            end
        else
          idx, shape = entry.split(":\n")
          @shapes[idx.to_i] = Shape.new(shape)
        end
      end

    @shapes.all? { |shape| shape.dimensions == [3, 3] } || raise("There's a shape that isn't 3x3.")

    @regions
      .map { |region|
        hypothetical_tightly_packed_presents_area =
          region
            .quantities
            .map.with_index { |quant, idx|
              @shapes[idx].area * quant
            }
            .reduce(&:+)
        case
        when region.quantities.reduce(&:+) < region.lazy_arrangement_area
          :lazy_fit
        when hypothetical_tightly_packed_presents_area > region.area
          :impossible_to_fit
        else
          :we_gon_need_tetris
        end
      }
      .tally
  end

  # @example
  #   day.part2 #=> 'how are you'
  def part2
  end

  EXAMPLE_INPUT = File.read("../inputs/day12-example-input.txt")
end
