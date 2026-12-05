require_relative 'day'
require 'set'

class Day05 < Day # >

  # @example
  #   day.part1 #=> 4268
  def part1
    microwave = FancyMicrowave.new(input)
    reachable_numbers = Set.new

    (0..3)
      .each do |presses|
        microwave
          .buttons
          .to_a
          .repeated_permutation(presses)
          .each do |combo|
            microwave.reset
            combo.each do microwave.push_button(_1) end
            reachable_numbers.add(microwave.display)
          end
      end

    reachable_numbers.reduce(&:+)
  end

  # @example
  #   day.part2 #=> 35332647
  def part2
    microwave = FancyMicrowave.new(input)
    reachable_numbers = Set.new.add(0)
    frontier = [0]

    while a_number_previously_seen = frontier.pop do
      microwave
        .buttons
        .each do |button|
          microwave.set_display(a_number_previously_seen)
          microwave.push_button(button)
          frontier << microwave.display if reachable_numbers.add?(microwave.display)
        end
      end

    reachable_numbers.reduce(&:+)
  end

  class FancyMicrowave
    attr_reader :display

    # @example
    #   new.display #=> 0
    def initialize(input="")
      @display = 0
      @input = input
    end

    def reset
      @display = 0
    end

    # @example
    #   mw = example
    #   mw.buttons.is_a?(Set) #=> true
    #   mw.buttons.to_a       #=> ["9", "*9", "/2", "1->9", "oct", "bksp"]
    def buttons
      @buttons ||=
        Set.new(@input.delete("[]").split(" "))
    end

    # @example [A]
    #   mw = new
    #   mw.display          #=> 0
    #   mw.push_button("3") #=> 3
    #   mw.push_button("3") #=> 33
    #
    # @example [*A]
    #   mw = new
    #   mw.display            #=> 0
    #   mw.push_button("*11") #=> 0
    #   mw.set_display(123)
    #   mw.push_button("*11") #=> 1353
    #
    # @example [/A]
    #   mw = new
    #   mw.set_display(118)
    #   mw.push_button("/7") #=> 16
    #   mw.push_button("/7") #=> 2
    #
    # @example [A->B]
    #   mw = new
    #   mw.push_button("0->8") #=> 8
    #   mw.set_display(101)
    #   mw.push_button("1->8") #=> 808
    #
    # @example [oct]
    #   mw = new
    #   mw.set_display(123)
    #   mw.push_button("oct") #=> 173
    #   mw.push_button("oct") #=> 255
    #
    # @example [bksp]
    #   mw = new
    #   mw.set_display(26)
    #   mw.push_button("bksp") #=> 2
    #   mw.push_button("bksp") #=> 0
    #
    # @example ignore pushes that cause display to go over 4 digits
    #   mw = new
    #   mw.set_display(4096)
    #   mw.push_button("*2") #=> 8192
    #   mw.push_button("*2") #=> 8192
    def push_button(button)
      # raise ArgumentError, "#{button} isn't a button on this microwave" unless buttons.include?(button)

      result =
        case button
        when %r{\A\d+\z}
          @display == 0 ? Integer(button) : Integer(@display.to_s + button)

        when %r{\A\*(\d+)\z}
          @display * Integer($1)

        when %r{\A\/(\d+)\z}
          @display / Integer($1) # given ints, / truncates result to an int (i.e. rounds down)

        when %r{\A(\d)->(\d)\z} # assuming only ever single digits are given to swap
          Integer(@display.to_s.tr($1, $2))

        when "oct"
          Integer(@display.to_s(8))

        when "bksp"
          @display < 10 ? 0 : Integer(@display.to_s.chop)

        else
          raise ArgumentError, "I don't know how to do #{button} yet."
        end

      @display = result < 10_000 ? result : @display
    end

    def self.example
      new('[9] [*9] [/2] [1->9] [oct] [bksp]')
    end

    # really only for test setup
    # turns out - not only for test setup
    def set_display(number)
      @display = Integer(number)
    end
  end

  EXAMPLE_INPUT = File.read("../inputs/day05-example-input.txt")
end
