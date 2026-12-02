require "day"
require WhichDay.klass_name.downcase

def day
  @day ||= WhichDay.klass.new(WhichDay.klass::EXAMPLE_INPUT)
end

# yard-doctest wraps each example in an anonymous Minitest::Spec subclass, and
# Minitest 6 prefixes test names with it ("#<Class:0x...>::Day01#part1").
# Give the wrapper a name.
module NameDoctestWrapper
  def inherited(sub)
    super
    sub.set_temporary_name("aoc2026") unless sub.name
  end
end
YARD::Doctest::Example.singleton_class.prepend(NameDoctestWrapper)
# Also update any Examples that were created before the prepend took effect.
ObjectSpace.each_object(Class).select { |c| c < YARD::Doctest::Example && !c.name }
           .each { |c| c.set_temporary_name("aoc2026") }
