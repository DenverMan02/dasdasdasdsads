#===============================================================================
# Sandstorm                                                   [VANILLA OVERRIDE]
# Replaces the particles of Essentials' :Sandstorm with a scrolling haze plus
# fast sand grains. Its tone and battle weather are unchanged.
#===============================================================================
module CustomWeather
  class SandstormLayer < ParticleLayer
    COUNT     = 120
    TILE_SIZE = 200

    HAZE_COLOURS = [
      Color.new(248, 224, 136,  30),
      Color.new(184, 128,  72,  60),
      Color.new(232, 192, 120,  80),
      Color.new(208, 160,  96, 110),
      Color.new(160, 104,  48,  95),
      Color.new(248, 240, 160, 125),
      Color.new(216, 200, 160,  45)
    ]
    GRAINS = [   # [colour, width, height]
      [Color.new(208, 160,  96, 180), 4, 1],
      [Color.new(232, 192, 120, 160), 6, 1],
      [Color.new(248, 224, 136, 140), 3, 1],
      [Color.new(184, 128,  72, 200), 2, 2],
      [Color.new(216, 200, 160, 150), 5, 1]
    ]

    def self.build_bitmaps
      tiles = Array.new(2) do
        bm = Bitmap.new(TILE_SIZE, TILE_SIZE)
        540.times do
          bm.fill_rect(rand(TILE_SIZE / 2) * 2, rand(TILE_SIZE / 2) * 2, 2, 2,
                       HAZE_COLOURS[rand(HAZE_COLOURS.size)])
        end
        bm
      end
      grains = GRAINS.map do |c, w, h|   # Faded first/last pixel on the top row
        bm = Bitmap.new(w, h)
        dim = Paint.fade(c, 0.4)
        bm.set_pixel(0, 0, dim)
        bm.fill_rect(1, 0, [w - 2, 1].max, h, c) if w > 2
        bm.set_pixel(w - 1, 0, dim) if w > 1
        bm
      end
      return { tiles: tiles, grains: grains }
    end

    # Two stretched haze tiles scrolling left, fixed to the screen.
    def setup
      @bitmaps[:tiles].each_with_index do |bm, n|
        s = Sprite.new(@viewport)
        s.z      = 999
        s.bitmap = bm
        s.x      = n * TILE_SIZE
        s.zoom_x = (Graphics.width / TILE_SIZE.to_f) + 1.0
        s.zoom_y = (Graphics.height / TILE_SIZE.to_f) + 1.0
        @extras.push(s)
      end
    end

    def before_update
      @extras.each do |s|
        s.x -= 12
        s.x += TILE_SIZE * 2 if s.x < -TILE_SIZE
        s.opacity = (160 * @fade).round
      end
    end

    def spawn(p)
      p.bitmap  = random_bitmap(@bitmaps[:grains])
      p.opacity = rand(160) + 60
      p.x       = random_x
      p.y       = random_y
      p.phase   = rand(60)   # Bobs down for 30 frames, then up for 30
    end

    def update_particle(p)
      p.x -= 12
      p.y += (p.phase < 30) ? 4 : -4
      p.phase = (p.phase + 1) % 60
      p.opacity -= 1
      p.opacity += rand(4) if rand(10) == 0
      if sx(p) < -p.width || p.opacity <= 0 || off_top?(p) || off_bottom?(p)
        spawn(p)   # Restart off the right edge
        p.x = @cam_x + Graphics.width + rand(60)
      end
    end
  end

  override_weather(:Sandstorm, layer: SandstormLayer)
end
