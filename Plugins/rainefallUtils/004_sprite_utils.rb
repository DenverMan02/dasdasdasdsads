class FloatPlane < Plane
  def ox; return @float_x || 0.0; end
  def oy; return @float_y || 0.0; end

  def ox=(value)
    @float_x = value
    super
  end

  def oy=(value)
    @float_y = value
    super
  end
end

class MultiSprite < Sprite
  def self.subsprite_properties(*args)
    args.each do |arg|
      define_method(:"#{arg}=") do |value|
        return if self.send(arg) == value
        super(value)
        @subsprites.each_value do |spr|
          spr.send(:"#{arg}=", value)
        end
      end
    end
  end

  subsprite_properties :viewport

  def initialize(viewport = nil)
    super(viewport)
    @subsprites = {}
  end

  def add_sprite(id, klass: nil, args: [])
    if klass
      klass = self.class.const_get(klass) if klass.is_a?(Symbol)
      @subsprites[id] = klass.new(*args)
      @subsprites[id].viewport = self.viewport
    else
      @subsprites[id] = Sprite.new(self.viewport)
    end
    yield @subsprites[id] if block_given?
  end

  def update
    super
    @subsprites.each_value do |s|
      s.update
    end
  end

  def dispose
    super
    @subsprites.each_value do |s|
      s.dispose
    end
  end
end

class Sprite
  def create_outline_bitmap(outline_width = 2)
    return if !self.bitmap
    bmp = Bitmap.new(self.bitmap.width + outline_width * 2, self.bitmap.height + outline_width * 2)
    3.times do |y|
      3.times do |x|
        next if y == 1 && y == x
        bmp.blt(x * outline_width, y * outline_width, self.bitmap, self.bitmap.rect)
      end
    end
    return bmp
  end

  def create_outline_sprite(outline_width = 2)
    return if !self.bitmap
    s = Sprite.new(self.viewport)
    s.x = self.x - outline_width
    s.y = self.y - outline_width
    s.z = self.z
    self.z += 1
    s.ox = self.ox
    s.oy = self.oy
    s.tone.set(255,255,255)
    s.bitmap = Bitmap.new(self.bitmap.width + outline_width * 2, self.bitmap.height + outline_width * 2)
    3.times do |y|
      3.times do |x|
        next if y == 1 && y == x
        s.bitmap.blt(x * outline_width, y * outline_width, self.bitmap, self.bitmap.rect)
      end
    end
    return s
  end
end

module BlendModes
  NORMAL = 0
  ADDITIVE = 1
  SUBTRACTIVE = 2
end