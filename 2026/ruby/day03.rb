require_relative 'day'
require 'set'

class Day03 < Day # >

  def part1
    count_squares(input)
  end

  def part2
    count_squares(input, include_rotated: true)
  end

  # @example
  #   day.count_squares(Day03::MAPS_WITH_ONE_SQUARE.first) #=> 1
  #
  # @example one square
  #   Day03::MAPS_WITH_ONE_SQUARE.map { |map| day.count_squares(map) } #=> [1, 1, 1, 1]
  #
  # @example two squares
  #   Day03::MAPS_WITH_TWO_SQUARES.map { |map| day.count_squares(map) } #=> [2, 2, 2, 2]
  #
  # @example five squares
  #   day.count_squares(Day03::MAP_WITH_FIVE_SQUARES) #=> 5
  #
  # @example thirty squares
  #   day.count_squares(Day03::MAP_WITH_THIRTY_SQUARES) #=> 30
  #
  # @example one rotated square
  #   Day03::ROTATED_MAPS_WITH_ONE_SQUARE.map { |map| day.count_squares(map, include_rotated: true) } #=> [1, 1, 1, 1]
  def count_squares(input, include_rotated: false)
    trees = find_trees(input)
    trees
      .to_a
      .permutation(2)
      .count { |(r1, c1), (r2, c2)| # tree pairs, candidates for being sides
        dr, dc = r2 - r1, c2 - c1  # vector from 1 to 2
        horizontal_or_vertical = dr == 0 || dc == 0
        next false unless include_rotated || horizontal_or_vertical

        # rotate vector, add to 1 and 2, check if there's a tree at those other corners
        trees.include?([r1 - dc, c1 + dr]) && trees.include?([r2 - dc, c2 + dr])
      } / 4 # each side gets counted, so quarter the result
  end

  def find_trees(input)
    trees = Set.new
    input
      .split("\n")
      .each_with_index { |line, row|
        line
          .chars
          .each_with_index {|char, col|
            trees.add([row, col]) if char == "#"
          }
      }
      trees
  end

  EXAMPLE_INPUT = File.read("../inputs/day03-example-input.txt")

  MAPS_WITH_ONE_SQUARE = [
    <<~MAP,
      #...#
      .....
      .....
      .....
      #...#
    MAP
    <<~MAP,
      .#..#
      .....
      .....
      .#..#
      .....
    MAP
    <<~MAP,
      .....
      .....
      .##..
      .##..
      .....
    MAP
    <<~MAP,
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
    MAP
  ]

  MAPS_WITH_TWO_SQUARES = [
    <<~MAP,
      #..#
      .##.
      .##.
      #..#
    MAP
    <<~MAP,
      #...#
      .....
      ..#.#
      .....
      #.#.#
    MAP
    <<~MAP,
      #...#..
      .......
      ..#...#
      .......
      #...#..
      .......
      ..#...#
    MAP
    <<~MAP,
      .##..
      .##.#
      .....
      #.##.
      ..##.
    MAP
  ]

  MAP_WITH_FIVE_SQUARES = <<~MAP
    #.#.#
    .....
    #.#.#
    .....
    #.#.#
  MAP

  MAP_WITH_THIRTY_SQUARES = <<~MAP
    #####
    #####
    #####
    #####
    #####
  MAP

  ROTATED_MAPS_WITH_ONE_SQUARE = [
    <<~MAP,
      #...#
      .....
      .....
      .....
      #...#
    MAP
    <<~MAP,
      .#...
      ....#
      .....
      #....
      ...#.
    MAP
    <<~MAP,
      ..#..
      .....
      #...#
      .....
      ..#..
    MAP
    <<~MAP,
      ....#..
      .......
      #......
      .......
      ......#
      .......
      ..#....
    MAP
  ]
end
