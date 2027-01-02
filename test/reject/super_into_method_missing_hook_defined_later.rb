# spinel: reject-unsupported: unsupported puts argument
# Other's hook is defined after the first call, so Base#w's super is not
# dispatched to a method_missing and would raise NoMethodError where CRuby
# calls B's hook, printing 9. Refused, though the value is only a puts
# argument.
class Base
  def w = super
end
class B < Base
  def w
    puts(super)
    7
  end
  def method_missing(name, *args) = 9
end
p B.new.w
class Other < Base
  def w
    puts(super)
    7
  end
  def method_missing(name, *args) = 8
end
p Other.new.w
