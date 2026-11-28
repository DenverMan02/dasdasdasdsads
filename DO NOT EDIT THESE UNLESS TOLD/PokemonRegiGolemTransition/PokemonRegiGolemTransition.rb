#===============================================================================
# Pokémon Emerald Regi Golem Battle Transition & BGM (Pokémon Essentials v22)
#===============================================================================
module RegiTransition
  REGI_BGM = "battle_regi_golems"   #change this with your battle theme

  # Dot coordinates relative to screen center (x_offset, y_offset)
  PATTERNS = {
    :REGIROCK => [
      [-48,-48], [ 48,-48],
      [-48,  0], [  0,  0], [ 48,  0],
      [-48, 48], [ 48, 48]
    ],
    :REGICE => [
      [  0,-48],
      [-96,  0], [-48,  0], [  0,  0], [ 48,  0], [ 96,  0],
      [  0, 48]
    ],
    :REGISTEEL => [
      [-48,-48], [ 48,-48],
      [-96,  0], [  0,  0], [ 96,  0],
      [-48, 48], [ 48, 48]
    ],
    :REGIELEKI => [
      [-96,-48], [ 96,-48],
      [-48,  0], [  0,  0], [ 48,  0],
      [-96, 48], [ 96, 48]
    ],
    :REGIDRAGO => [
      [-64, -96], [ 64, -96],
      [ 0, -48],
      [-48,   0], [ 48,   0],
      [  0,  48],
      [  0,  96]
    ],
    :REGIGIGAS => [
      [  0,-96],
      [-48,-64], [ 48,-64],
      [  0,-32],
      [  0,  0],
      [  0, 32],
      [  0, 64]
    ]
  }

  # Color themes per Regi: [outer_glow, main_core, inner_hot_center]
  COLORS = {
    :REGIROCK => [
      Color.new(180, 70, 10,140),   # Dark orange glow
      Color.new(255,130, 20),       # Bright orange core
      Color.new(255,225,160)        # Warm light-orange center
    ],
    :REGICE => [
      Color.new(180,160, 10,140),   # Deep gold glow
      Color.new(255,230, 30),       # Bright yellow core
      Color.new(255,255,200)        # Pale yellow-white center
    ],
    :REGISTEEL => [
      Color.new(180, 20, 20,140),   # Dark red glow
      Color.new(255, 45, 35),       # Bright crimson core
      Color.new(255,195,195)        # Light red-pink center
    ],
    :REGIELEKI => [
      Color.new(150, 15, 50,140),   # Deep magenta-red glow
      Color.new(230, 35, 80),       # Crimson-magenta core
      Color.new(255,180,200)        # Soft pink center
    ],
    :REGIDRAGO => [
      Color.new( 30,140,200,140),   # Electric blue glow
      Color.new( 80,210,255),       # Cyan-blue core
      Color.new(210,245,255)        # Bright ice-blue center
    ],
    :REGIGIGAS => [
      Color.new( 25, 25, 25,255),   # Dark gay glow
      Color.new( 50, 50, 50),       # Black core
      Color.new( 75, 75, 75)        # Gray center
    ]
  }

  def self.regi?(species)
    return PATTERNS.key?(species)
  end

  # Draws a glowing Regi eye dot using the species' color palette
  def self.create_dot_bitmap(species, radius = 10)
    palette = COLORS[species]
    outer_color, core_color, inner_color = palette

    size = radius * 2 + 8
    bmp = Bitmap.new(size, size)
    cx = size / 2
    cy = size / 2

    # Outer glow
    bmp.fill_rect(cx - radius - 2, cy - radius + 2, (radius + 2) * 2, (radius - 2) * 2, outer_color)
    bmp.fill_rect(cx - radius + 2, cy - radius - 2, (radius - 2) * 2, (radius + 2) * 2, outer_color)
    # Main core
    bmp.fill_rect(cx - radius, cy - radius + 2, radius * 2, (radius - 2) * 2, core_color)
    bmp.fill_rect(cx - radius + 2, cy - radius, (radius - 2) * 2, radius * 2, core_color)
    # Inner hot center
    inner = radius / 2
    bmp.fill_rect(cx - inner, cy - inner, inner * 2, inner * 2, inner_color)
    return bmp
  end

  def self.play(viewport, species)
    pattern = PATTERNS[species]
    cx = Graphics.width / 2
    cy = Graphics.height / 2

    # 1. Initial white screen flash
    flash = Sprite.new(viewport)
    flash.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    flash.bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(255, 255, 255))
    flash.z = 99999
    6.times do
      flash.opacity -= 42
      Graphics.update
    end

    # 2. Fade quickly to pitch black
    bg = Sprite.new(viewport)
    bg.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    bg.bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(0, 0, 0))
    bg.z = 99998
    bg.opacity = 0
    10.times do
      bg.opacity += 26
      Graphics.update
    end
    flash.dispose

    # 3. Illuminate each Braille dot sequentially with a beep
    dot_bmp = create_dot_bitmap(species, 10)
    dots = []
    pattern.each do |dx, dy|
      dot = Sprite.new(viewport)
      dot.bitmap = dot_bmp
      dot.ox = dot_bmp.width / 2
      dot.oy = dot_bmp.height / 2
      dot.x = cx + dx
      dot.y = cy + dy
      dot.z = 99999
      dots.push(dot)

      pbSEPlay("Battle recall", 100, 150)

      8.times do
        Graphics.update
      end
    end

    # 4. Pulse all dots together before entering battle
    2.times do
      10.times do |i|
        dots.each { |d| d.zoom_x = d.zoom_y = 1.0 + (i * 0.03) }
        Graphics.update
      end
      10.times do |i|
        dots.each { |d| d.zoom_x = d.zoom_y = 1.3 - (i * 0.03) }
        Graphics.update
      end
    end

    # 5. Final white flash into the battle scene
    end_flash = Sprite.new(viewport)
    end_flash.bitmap = Bitmap.new(Graphics.width, Graphics.height)
    end_flash.bitmap.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(255, 255, 255))
    end_flash.z = 100000
    end_flash.opacity = 0
    8.times do
      end_flash.opacity += 32
      Graphics.update
    end

    # Cleanup sprites
    dots.each(&:dispose)
    dot_bmp.dispose
    bg.dispose
    end_flash.dispose
  end
end

# Automatically assign "battle_regi_golems" BGM for wild Regi battles
alias regi_pbGetWildBattleBGM pbGetWildBattleBGM
def pbGetWildBattleBGM(wildParty)
  if wildParty.any? { |pkmn| RegiTransition.regi?(pkmn.species) }
    return RPG::AudioFile.new(RegiTransition::REGI_BGM, 100, 100)
  end
  return regi_pbGetWildBattleBGM(wildParty)
end

# Register the custom dot-pattern transition
SpecialBattleIntroAnimations.register("regi_transition", 100,
  proc { |battle_type, foe, location|
    next false if battle_type != 0   # Wild battles only
    next false if !foe || foe.empty?
    next RegiTransition.regi?(foe[0].species)
  },
  proc { |viewport, battle_type, foe, location|
    RegiTransition.play(viewport, foe[0].species)
  }
)