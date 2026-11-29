#===============================================================================
# Base class for a weather's particle layer.
#
# A subclass defines:
#   COUNT, VIEWPORT_Z, SPRITE_Z   (optional constants)
#   self.build_bitmaps            -> Array/Hash of Bitmaps (built once, cached)
#   spawn(p)                      -> place a particle for the first time
#   update_particle(p)            -> move/recycle a particle each frame
#
# Particle positions (p.x, p.y) are in map pixels, so particles stay put on the
# map while the camera moves. sx(p)/sy(p) give the on-screen position. Set
# SCREEN_SPACE = true for layers that ignore the camera.
#===============================================================================
module CustomWeather
  class Particle
    attr_reader   :sprite, :index, :opacity
    attr_accessor :rank   # Particles with a rank below the visible count are shown
    attr_accessor :x, :y, :vx, :vy, :ax, :ay, :speed, :delay, :timer
    attr_accessor :phase, :phase2, :frame, :family, :angle, :spin, :base, :pool

    def initialize(sprite, index)
      @sprite  = sprite
      @index   = index
      @x       = 0
      @y       = 0
      @opacity = 255
    end

    def opacity=(value)
      @opacity = value.clamp(0, 255)
    end

    def bitmap;          return @sprite.bitmap; end
    def bitmap=(bitmap); @sprite.bitmap = bitmap; end
    def width;           return @sprite.bitmap&.width || 0; end
    def height;          return @sprite.bitmap&.height || 0; end
  end

  #=============================================================================
  #
  #=============================================================================
  class ParticleLayer
    COUNT        = 100
    VIEWPORT_Z   = 200
    SPRITE_Z     = 1000
    SCREEN_SPACE = false
    SPAWN_PAD    = 120   # Particles spawn this far beyond the left/right edges
    EDGE_MARGIN  = 20    # Particles this far off-screen count as panned away

    def self.bitmaps
      @bitmaps = nil if @bitmaps && bitmaps_disposed?(@bitmaps)
      @bitmaps ||= build_bitmaps
      return @bitmaps
    end

    def self.build_bitmaps
      raise NotImplementedError, "#{self} must define self.build_bitmaps"
    end

    def self.bitmaps_disposed?(obj)
      case obj
      when Bitmap then return obj.disposed?
      when Array  then return obj.any? { |o| bitmaps_disposed?(o) }
      when Hash   then return obj.values.any? { |o| bitmaps_disposed?(o) }
      end
      return false
    end

    #---------------------------------------------------------------------------

    def initialize
      @bitmaps  = self.class.bitmaps
      @viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
      @viewport.z = self.class::VIEWPORT_Z
      @extras   = []   # Extra sprites a subclass manages itself
      @fade     = 0.0
      @density  = target_density
      @visible_count = (@density * self.class::COUNT).ceil
      update_camera
      setup
      ranks = (0...self.class::COUNT).to_a.shuffle
      @particles = Array.new(self.class::COUNT) do |i|
        sprite = Sprite.new(@viewport)
        sprite.z = self.class::SPRITE_Z
        p = Particle.new(sprite, i)
        p.rank = ranks[i]
        spawn(p)
        sync(p)
        p
      end
    end

    def dispose
      @particles.each { |p| p.sprite.dispose }
      @extras.each { |s| s.dispose }
      @viewport.dispose
    end

    # Returns false once the layer has fully faded out and can be disposed.
    def update(wanted)
      step = 1.0 / CustomWeather::FADE_FRAMES
      @fade = (wanted) ? [@fade + step, 1.0].min : @fade - step
      return false if @fade <= 0
      @density += (target_density - @density).clamp(-step, step) if wanted
      @visible_count = (@density * self.class::COUNT).ceil
      update_camera
      @frame_count = Graphics.frame_count
      before_update
      @particles.each do |p|
        update_particle(p)
        sync(p)
      end
      return true
    end

    # The player moved onto a connected map; convert positions to its origin.
    def shift(dx, dy)
      return if self.class::SCREEN_SPACE
      @particles.each do |p|
        p.x -= dx
        p.y -= dy
      end
    end

    #---------------------------------------------------------------------------
    # Subclass hooks.
    #---------------------------------------------------------------------------

    def setup; end
    def before_update; end
    def spawn(p); end
    def update_particle(p); end

    #---------------------------------------------------------------------------
    # Helpers.
    #---------------------------------------------------------------------------

    def update_camera
      @cam_x = ($game_map) ? $game_map.display_x.to_f / Game_Map::X_SUBPIXELS : 0
      @cam_y = ($game_map) ? $game_map.display_y.to_f / Game_Map::Y_SUBPIXELS : 0
    end

    def sx(p); return p.x - @cam_x; end
    def sy(p); return p.y - @cam_y; end

    def screen_x(p); return (self.class::SCREEN_SPACE) ? p.x : sx(p); end
    def screen_y(p); return (self.class::SCREEN_SPACE) ? p.y : sy(p); end

    # Weather strength 0-9 shows 10%-100% of the particles.
    def target_density
      return 1.0 if !$game_screen
      return ($game_screen.weather_max.to_f / RPG::Weather::MAX_SPRITES).clamp(0.1, 1.0)
    end

    def sync(p)
      p.sprite.visible = p.rank < (@visible_count || self.class::COUNT)
      p.sprite.x = screen_x(p)
      p.sprite.y = screen_y(p)
      p.sprite.opacity = (p.opacity * @fade).round
    end

    # Every N frames, staggered per particle.
    def every?(p, n)
      return @frame_count % n == p.index % n
    end

    def random_bitmap(list = @bitmaps)
      return list[rand(list.size)]
    end

    # Random X across the screen plus SPAWN_PAD either side.
    def spawn_x(pad = self.class::SPAWN_PAD)
      return @cam_x + rand(Graphics.width + (pad * 2)) - pad
    end

    def random_x; return @cam_x + rand(Graphics.width);  end
    def random_y; return @cam_y + rand(Graphics.height); end

    def off_sides?(p)
      x = sx(p)
      return x < -(p.width + EDGE_MARGIN) || x > Graphics.width + EDGE_MARGIN
    end

    def off_top?(p);    return sy(p) < -(p.height + EDGE_MARGIN);   end
    def off_bottom?(p); return sy(p) > Graphics.height + EDGE_MARGIN; end

    # Camera panned away from a falling particle (it can't reach these edges itself).
    def panned_away_falling?(p); return off_top?(p) || off_sides?(p);    end
    # Camera panned away from a rising particle.
    def panned_away_rising?(p);  return off_bottom?(p) || off_sides?(p); end
    # Camera panned away from a drifting particle.
    def panned_away?(p); return off_sides?(p) || off_top?(p) || off_bottom?(p); end
  end

  #=============================================================================
  # Layer using Zer0 Advanced Weather's recycling: a particle that fades below
  # 64 opacity or strays a quarter-screen off any edge reappears at full
  # opacity somewhere in the area around the screen.
  # Subclasses define reset(p) (new look/state) and move(p).
  #=============================================================================
  class ClassicLayer < ParticleLayer
    def reset(p); end
    def move(p); end

    def spawn(p)
      reset(p)
      place(p)
    end

    def update_particle(p)
      move(p)
      return if p.opacity >= 64 && !outside_margin?(p)
      reset(p)
      place(p)
    end

    def place(p)
      w = Graphics.width
      h = Graphics.height
      p.x = @cam_x - (p.width / 2) + rand(w + (w / 2)) - (w / 4)
      p.y = @cam_y - (p.height / 2) + rand(h + (h / 2)) - (h / 4)
      p.opacity = 255
    end

    def outside_margin?(p)
      w = Graphics.width
      h = Graphics.height
      x = sx(p)
      y = sy(p)
      return x < -w / 4 || x > w + (w / 4) || y < -h / 4 || y > h + (h / 4)
    end
  end
end
