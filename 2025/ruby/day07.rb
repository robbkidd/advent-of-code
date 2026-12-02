require_relative 'day'
require_relative 'grid'
require_relative 'ugly_sweater'

class Day07 < Day # >

  # @example
  #   day.part1 #=> 21
  def part1
    @tachy = TachyonManifold.new(input).parse

    @tachy.beam_splits    .tap { puts "\n" + @tachy.to_s if ENV['VIZ']  }
  end

  # @example
  #   day.part1
  #   day.part2 #=> 40
  def part2
    @tachy.timeline_splits
  end

  EXAMPLE_INPUT = File.read("../inputs/day07-example-input.txt")
end

class TachyonManifold < Grid
  include UglySweater

  attr_reader :entrance, :splitter_coords

  def initialize(input=nil)
    super
    @entrance = nil
    @splitter_coords = Set.new
    @beam_density = Hash.new { 0 }
  end

  # @example
  #   tachmani = new(Day07::EXAMPLE_INPUT)
  #   tachmani.parse
  #   tachmani.entrance #=> [0,7]
  #   tachmani.splitter_coords #=> Set[[2, 7], [4, 6], [4, 8], [6, 5], [6, 7], [6, 9], [8, 4], [8, 6], [8, 10], [10, 3], [10, 5], [10, 9], [10, 11], [12, 2], [12, 6], [12, 12], [14, 1], [14, 3], [14, 5], [14, 7], [14, 9], [14, 13]]
  def parse
    super { |coord, char|
      case char
      when "S" ; @entrance = coord
      when "^" ; @splitter_coords << coord
      else ; # keep calm and parse on
      end
    }
  end

  def beam_density
    return @beam_density if @beam_density.count > 0

    @beam_density[@entrance] += 1

    @row_bounds
      .each do |row|
        next if row == @row_bounds.min # skip first row, that's where the beam enters

        @beam_density
          .select {|(beam_row, _), _| beam_row == row-1 } # beams from above
          .each do |(_, beam_col), density|
            if @splitter_coords.include?([row, beam_col])
              @beam_density[[row,beam_col-1]] += density
              @beam_density[[row,beam_col+1]] += density
            else
              @beam_density[[row,beam_col]] += density
            end
          end
      end

    @beam_density
  end

  def beam_splits
    @splitter_coords
      .select { |(r,c)|
        beam_density[[r-1,c]] > 0 # look above every splitter for beaminess
      }
      .count
  end

  def timeline_splits
    beam_density
      .filter_map {|(r,c), density|
        density if r == @row_bounds.max # beam densities on manifold exit
      }
      .reduce(&:+)
  end

  # @example
  #   tachmani = new(Day07::EXAMPLE_INPUT).parse
  #   tachmani.density_range_by_row.fetch(15) #=> [1,11]
  def density_range_by_row
    @density_range_by_ow ||=
      @row_bounds
        .map { |row|
          [ row,
            beam_density
              .filter_map { |(r,_), density| density if r == row }
              .minmax
          ]
        }
        .to_h
  end

  #density: 439344634089 range: [1, 2401144395606]
# ratio: 0.0

  # @example
  #   tachmani = new(Day07::EXAMPLE_INPUT).parse
  def beam_heat(density, row)
    minimum, maximum = density_range_by_row.fetch(row)#.tap {|it| puts "density: #{density} range: #{it.inspect}"}
    # ratio = (2 * ((density-minimum) / [(maximum-minimum),1].max).to_f).tap {|it| puts "ratio: #{it.inspect}"}
    ratio = maximum == minimum ? 1 : 2 * (Math.log10(density)-Math.log10(minimum)) / (Math.log10(maximum) - Math.log10(minimum).to_f)#.tap {|it| puts "ratio: #{it.inspect}"}
    b = ([0, 255*(1 - ratio).to_i].max)
    # b = 0
    r = ([0, 255*(ratio - 1).to_i].max)
    # r = 0
    g = 255 - b - r
    # g = (255 * (Math.log10(density)-Math.log10(minimum)) / (Math.log10(maximum) - Math.log10(minimum))).to_i
    # g = (255 * (density-minimum) / (maximum - minimum)).to_i
    bgfg = r > 0 ? 48 : 38
    bgfg = 48
    return "\e[#{bgfg};5;#{rgb_256(r, g, b)}m|\e[0m"
  end

  # Given red, green and blue values between 0 and 255, this method
  # returns the closest XTerm 256 color value.
  #
  def rgb_256(r, g, b)
    r, g, b = [r, g, b].map{ |c| (6 * (c.to_f / 256.0)).to_i }#.tap{ puts "rgb: #{_1}" }
    v = (r * 36 + g * 6 + b + 16).abs
    raise ArgumentError, "RGB value is outside 0-255 range -- #{v}" if v > 255
    v
  end

  def to_s
    super { |(r,c), char|
      case
      when char == "S" ; "\e[33m\e[1m#{char}\e[0m"
      when @splitter_coords.include?([r,c]) ; "\e[33m\e[1m#{char}\e[0m"
      when beam_density[[r,c]] > 0 ; beam_heat(beam_density[[r,c]], r)
      else ; " "
      end
    }
  end
end
