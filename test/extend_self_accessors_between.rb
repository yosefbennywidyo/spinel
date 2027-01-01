# Accessors an object's own method makes are there between two `extend`s of it, not only after the last one.
module Named
  def x = 11
end
module Tagged
  def z = 22
end
class Holder
  def open_y
    class << self; attr_accessor :y; end
    self
  end
end

def use(o)
  o.y = 5
  p o.y
end

o = Holder.new
o.extend(Named)
o.open_y
o.y = 7
p o.y
p o.send(:y)
p o.respond_to?(:y)
p o.respond_to?(:z)
p [o, Holder.new].map { |q| q.respond_to?(:y) }
use(o)
p o.x
o.extend(Tagged)
p o.z
p o.y
use(o)

early = Holder.new
early.open_y
early.y = "early"
p early.y
early.extend(Named)
p early.y
early.extend(Tagged)
p early.y
