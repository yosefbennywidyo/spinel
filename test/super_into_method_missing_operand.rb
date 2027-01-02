# A `super` that ends in method_missing calls the hook where its value is a
# puts or print argument, and where nothing reads it. Every hook is defined
# ahead of the first call (test/reject has the order that is refused).
class Base
  def w = super
end

class ByPuts < Base
  def w
    puts(super)
    7
  end
  def method_missing(name, *args) = 9
end

class ByPrint < Base
  def w
    print(super)
    puts
    7
  end
  def method_missing(name, *args) = 8
end

class Bare < Base
  def w
    super
    7
  end
  def method_missing(name, *args)
    puts "hook #{name}"
  end
end

class Middle < Base
  def w
    puts(super)
    7
  end
end

class Leaf < Middle
  def method_missing(name, *args) = "leaf"
end

p ByPuts.new.w
p ByPrint.new.w
p Bare.new.w
p Leaf.new.w
