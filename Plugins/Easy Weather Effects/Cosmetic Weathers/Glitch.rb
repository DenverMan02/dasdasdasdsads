#===============================================================================
# Glitch                                                      [COSMETIC WEATHER]
# Bursts of coloured scanlines that jump around the screen, then go quiet.
#===============================================================================
module CustomWeather
  class GlitchLayer < ParticleLayer
    COUNT        = 55
    VIEWPORT_Z   = 210
    SCREEN_SPACE = true

    # Burst cycle, in frames
    FADE_IN  = 30
    ACTIVE   = 150
    FADE_OUT = 30
    SILENT   = 90
    CYCLE    = FADE_IN + ACTIVE + FADE_OUT + SILENT

    COLOURS = [
      Color.new(  0, 230, 255), Color.new(  0, 200, 255),   # Cyan
      Color.new( 20,  80, 255), Color.new(  0,  40, 220),   # Blue
      Color.new(230,   0,  60), Color.new(200,  10,  30),   # Red
      Color.new(255,  20, 180), Color.new(220,   0, 200)    # Magenta
    ]
    WIDTHS  = [18, 28, 40, 55, 75, 100, 130, 160, 200, 240, 280, 320]
    HEIGHTS = [1, 1, 1, 2, 2, 3, 4]   # Repeats make thin lines more common

    def self.build_bitmaps
      ret = []
      COLOURS.each do |c|
        WIDTHS.each do |w|
          HEIGHTS.each { |h| ret.push(Paint.tapered_line(w, h, c, [w / 6, 12].min)) }
        end
      end
      return ret
    end

    def setup
      @phase  = 0
      @master = 0   # Overall opacity of the burst
    end

    def spawn(p)
      p.bitmap  = random_bitmap
      p.x       = rand(Graphics.width)
      p.y       = rand(Graphics.height)
      p.opacity = 0
      p.timer   = rand(20) + 5    # Frames until it jumps
      p.base    = rand(180) + 60  # Opacity at full burst
    end

    def before_update
      @phase = (@phase + 1) % CYCLE
      @master = if @phase < FADE_IN
                  (@phase.to_f / FADE_IN) * 255
                elsif @phase < FADE_IN + ACTIVE
                  220 + rand(35)
                elsif @phase < FADE_IN + ACTIVE + FADE_OUT
                  (1.0 - ((@phase - FADE_IN - ACTIVE).to_f / FADE_OUT)) * 255
                else
                  0
                end
      @master = @master.round.clamp(0, 255)
      @bursting = @phase >= FADE_IN && @phase < FADE_IN + ACTIVE
    end

    def update_particle(p)
      if @master == 0
        p.opacity = 0
        return
      end
      if @bursting
        p.timer -= 1
        if p.timer <= 0   # Jump somewhere else
          p.bitmap = random_bitmap
          p.x      = rand(Graphics.width + 40) - 20
          p.y      = rand(Graphics.height)
          p.base   = rand(180) + 60
          p.timer  = rand(25) + 4
          p.x     += rand(30) - 5 if rand(8) == 0
        end
      end
      p.opacity = ((p.base / 255.0) * @master).round
    end
  end

  cosmetic_weather(:Glitch,
    layer: GlitchLayer,
    tone:  proc { |s| Tone.new(-s / 14, -s / 10, s / 8, s / 12) }
  )
end
