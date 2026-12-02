require_relative 'day'

class Day08 < Day # >

  class JunctionBox
    attr_reader :x, :y, :z

    def initialize(x, y, z)
      @x = x
      @y = y
      @z = z
    end

    # Skipping the square root, because the square of the distance is sufficient for relative comparisons.
    #
    # @example
    #   box1 = new(10,10,10)
    #   box2 = new(20,20,20)
    #   box1.distance(box2) #=> 300
    def distance(other)
      (other.x - self.x)**2 + (other.y - self.y)**2 + (other.z - self.z)**2
    end

    def to_s
      "<#{x},#{y},#{z}>"
    end
  end

    # @example
    #   circuits = new([:a, :b, :c, :d])
    #   circuits.reps #=> [:a, :b, :c, :d]
    #   circuits.connect!(:a, :c) #=> 1
    #   circuits.sizes #=> [[2,1], [1,2]]
  class DisjointedCircuitConnections
    attr_reader :connections

    def initialize(junction_boxes=[])
      @parent = {}
      @rank = {}
      @connections = 0
      junction_boxes.each { add(_1) }
    end

    def load_input(input)
      input
        .split("\n")
        .each { |line| add( JunctionBox.new(*(line.split(",").map(&:to_i))) ) }

      self
    end

    def closest_box_pairs
      @parent
        .keys
        .combination(2)
        .sort_by { |a,b| a.distance(b) }
    end

    # @example 1
    #   new
    #     .load_input(Day08::EXAMPLE_INPUT)
    #     .make_connections(1)
    #     .sizes #=> [[2,1], [1,18]]
    # @example 2
    #   new
    #     .load_input(Day08::EXAMPLE_INPUT)
    #     .make_connections(2)
    #     .sizes #=> [[3,1], [1,17]]
    # @example 3
    #   new
    #     .load_input(Day08::EXAMPLE_INPUT)
    #     .make_connections(3)
    #     .sizes #=> [[3,1], [2,1], [1,15]]
    # @example 4
    #   new
    #     .load_input(Day08::EXAMPLE_INPUT)
    #     .make_connections(4)
    #     .sizes #=> [[3,1], [2,1], [1,15]]
    # @example 10
    #   new
    #     .load_input(Day08::EXAMPLE_INPUT)
    #     .make_connections(10)
    #     .sizes #=> [[5,1], [4,1], [2,2], [1,7]]
    def make_connections(count)
      closest_box_pairs
        .take(count)
        .each { |pair|
          connect!(*pair).tap { puts "\n #{connections} : #{pair.map(&:to_s)} : #{sizes}" if ENV['DEBUG']}
        }

      self
    end

    def reps
      @parent.values
    end

    def add(box)
      @parent[box] = box
      @rank[box] = 0
    end

    def find(box)
      if @parent[box] != box
        @parent[box] = find(@parent[box])
      end
      @parent[box]
    end

    # connect two junction boxes
    #
    # Returns total number of connections made across circuits.
    def connect!(a,b)
      a_root = find(a)
      b_root = find(b)

      return @connections +=1 if a_root == b_root # already members of the same circuit

      if @rank[a_root] == @rank[b_root]
        @parent[b_root] = @parent[a_root]
        @rank[a_root] += 1
      elsif @rank[a_root] > @rank[b_root]
        @parent[b_root] = @parent[a_root]
      else
        @parent[a_root] = @parent[b_root]
        @rank[b_root] += 1
      end

      @connections += 1
    end

    def sizes
      @parent
        .values # circuit ids ("rep" or "root") for all boxes
        .tally  # count unique ids to get size of each circuit
        .values # consider only the sizes
        .tally  # count unique sizes of circuits
        .sort_by { |size, _count| -size } # order size-count by circuit size, largest size first
    end
  end

  # @example
  #   day.part1(10) #=> 40
  def part1(connection_limit=1000)
    circuits = DisjointedCircuitConnections.new()
    circuits.load_input(input())
    circuits.make_connections(connection_limit)
    circuits
      .sizes
      .take(3)
      # .keys
      # .reduce(&:*)
  end

  # @example
  #   day.part2
  def part2
  end

  EXAMPLE_INPUT = File.read("../inputs/day08-example-input.txt")
end
