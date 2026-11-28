# Maths functions
module Math
  def self.lerp(a, b, t)
    return (1 - t) * a + t * b
  end
end