#===============================================================================
# "Caruban's Dynamic Darkness" v 1.3.0
# By Caruban
#-------------------------------------------------------------------------------
# I made this plugin after seeing NuriYuri's DynamicLight (PSDK). 
# With this plugin, you can make dark maps more lively with a light source that you can control freely.
# One example of this kind of darkness is Ecruteak's Gym in HGSS.
#
# SETTINGS
# In the plugin Settings section, you may edit several variables.
# Below is a list of the settings.
# - INITIAL_DARKNESS_CIRCLE
# The initial radius of the darkness circle on dark maps
# - FLASH_CIRCLE_RADIUS
# Radius of darkness circle while using Flash
# - VARIABLE_RADIUS_DARK_MAP
# Variable ID of initial radius based on Map ID
# Any radius changes on these map IDs will be reset after the player gets 
# out of the dark map and saved to this variable.
# - INITIAL_DARKNESS_OPACITY
# Initial opacity of darkness on dark maps
# - INITIAL_DARKNESS_OPACITY_BY_MAP
# Value of initial opacity based on Map ID
# This will give a different opacity for every map IDs listed here.
# - FLASH_PROHIBITED_MAPS
# List of maps that prohibit the player from using flash.
# - FLASHLIGHT_ONLY_MAPS
# List of maps where the player will automatically use a flashlight and also prohibit player to use Flash.
# - INITIAL_FLASHLIGHT_DIST
# Initial value of distance for a flashlight.
# - FLASHLIGHT_MAX_DIST
# The initial value of the maximum distance for a flashlight.
# - FLASHLIGHT_X_OFFSET and FLASHLIGHT_Y_OFFSET
# The value of a flashlight's light sources X and Y offset
# from the centre of the character sprites.
# - CUSTOM_IMAGE_DARKNESS
# Custom darkness images based on Map ID.
# Images are located in "Graphics/Fogs/".
#
# SCRIPT COMMANDS
# There are several script commands that you can use to control the darkness.
# Below is a list of script commands.
# - pbGetDarknessOpacity
# This script command is used to get the darkness opacity on the current map.
# - pbGetDarknessRadius
# This script command is used to get the darkness radius on the current map.
# - pbSetDarknessRadius(value)
# This script command is used to set the darkness radius on the current map.
# - pbMoveDarknessRadius(value)
# This script command is used to change the darkness radius gradually on the current map.
# - pbMoveDarknessRadiusMax
# This script command is used to change the darkness radius gradually to the max on the current map. 
# It will fully brighten the map.
# - pbMoveDarknessRadiusMin
# This script command is used to change the darkness radius gradually to the min on the current map.
# The player will be lost its light source.
#
# EVENT BEHAVIOURS
# These are several pieces of text that can be put into the event's name,
# which will cause those events to have particular behaviours.
# Below is a list of those texts and behaviours.
# - "glowlight"
# Any event with this text in its name will automatically become a light source.
# You don't need to include this text if any of the following tags are already in its name: 
# "glowswitch(X)", "glowswitchoff(X)", "glowsize(X)", or "glowstatic" in its name.
# - "glowswitch(X)"
# Any event with this text in its name will become a light source if the switch is ON.
# "X" can be a game switch ID number (1-xxx) or an event self-switch letter (A, B, C, or D).
# - "glowswitchoff(X)"
# Any event with this text in its name will become a light source if the switch is OFF.
# "X" can be a game switch ID number (1-xxx) or an event self-switch letter (A, B, C, or D).
# - "glowsize(X)"
# Any event with this text in its name will become a light source with a radius of "X" pixels.
# - "glowstatic"
# Any event with this text in its name will become a static light source with no flicker effect.
# - "flashlight" or "flashlight(X)"
# Any event with this text in its name will use a flashlight.
# The "X" is the distance of the flashlight (max. FLASHLIGHT_MAX_DIST).
#
#===============================================================================
# Configuration
#===============================================================================
module Settings
  # The initial radius of the darkness circle on dark maps
  INITIAL_DARKNESS_CIRCLE = 64

  # Radius of darkness circle while using Flash
  FLASH_CIRCLE_RADIUS = 176

  # Variable ID of initial radius based on Map ID
  # Any radius changes on these map IDs will be reset after the player gets 
  # out of the dark map and saved to this variable.
  VARIABLE_RADIUS_DARK_MAP = {
    # Map ID => Variable ID
    # 50 => 26,
  }

  # Initial opacity of darkness on dark maps
  INITIAL_DARKNESS_OPACITY = 230#255

  # Value of initial opacity based on Map ID
  # This will give a different opacity for every map IDs listed here.
  INITIAL_DARKNESS_OPACITY_BY_MAP = {
    # Map ID => Opacity value
    # 52 => 200,
  }

  # List of maps that prohibit the player from using flash
  FLASH_PROHIBITED_MAPS = [
    # 50,
  ]

  # List of maps where the player will automatically use a flashlight
  # and also prohibit player to use Flash.
  FLASHLIGHT_ONLY_MAPS = [
    # 50,
  ]

  # Initial value of distance for a flashlight
  INITIAL_FLASHLIGHT_DIST = 3

  # The initial value of the maximum distance for a flashlight
  FLASHLIGHT_MAX_DIST = 4

  # The value of a flashlight's light sources X and Y offset
  # from the centre of the character sprites
  FLASHLIGHT_X_OFFSET = 0
  FLASHLIGHT_Y_OFFSET = 12

  # Custom darkness images based on Map ID
  # Images are located in "Graphics/Fogs/"
  CUSTOM_IMAGE_DARKNESS = {
    # Map ID => "Custom Darkness Image file"
    50 => "DarkMap_50",
  }
end

#===============================================================================
# Global Variable
#===============================================================================
class PokemonGlobalMetadata
  # @return [Integer] global darkness radius
  attr_accessor   :darknessRadius
  # attr_accessor   :flashUsed
end

#===============================================================================
# Global Function
#===============================================================================
# @return [Integer] Opacity of darkness on dark map in this map
def pbGetDarknessOpacity
  opacity = Settings::INITIAL_DARKNESS_OPACITY_BY_MAP[$game_map.map_id]
  opacity = Settings::INITIAL_DARKNESS_OPACITY if !opacity
  return opacity
end

# @return [Integer] Radius of darkness on dark map in this map
def pbGetDarknessRadius
  map_id = $game_map.map_id
  var = Settings::VARIABLE_RADIUS_DARK_MAP[map_id]
  if Settings::FLASHLIGHT_ONLY_MAPS.include?(map_id)
    radius = 0
  elsif var && $game_variables[var]
    radius = $game_variables[var]
  elsif $PokemonGlobal.darknessRadius
    radius = $PokemonGlobal.darknessRadius
  else
    radius = Settings::INITIAL_DARKNESS_CIRCLE
  end
  return radius
end

# Set Radius of darkness on dark map in this map
def pbSetDarknessRadius(value)
  return if value < 0
  return if Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
  return if !$game_temp.darkness_sprite
  darkness = $game_temp.darkness_sprite
  darkness.radius = value
end

# Change darkness circle radius with animation
def pbMoveDarknessRadius(value)
  return if !$game_temp.darkness_sprite
  return if Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
  darkness = $game_temp.darkness_sprite
  value = [darkness.radiusMax, [darkness.radiusMin, value].max].min
  darkness.moveRadius(value)
end

def pbMoveDarknessRadiusMax
  return if !$game_temp.darkness_sprite
  return if Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
  darkness = $game_temp.darkness_sprite
  darkness.moveRadius(darkness.radiusMax)
end

def pbMoveDarknessRadiusMin
  return if !$game_temp.darkness_sprite
  return if Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
  darkness = $game_temp.darkness_sprite
  darkness.moveRadius(darkness.radiusMin)
end

#===============================================================================
# Event Handlers
#===============================================================================
# Display darkness circle on dark maps.
EventHandlers.add(:on_map_or_spriteset_change, :show_darkness,
  proc { |scene, _map_changed|
    next if !scene || !scene.spriteset
    map_metadata = $game_map.metadata
    if map_metadata&.dark_map
      $game_temp.darkness_sprite = DarknessSprite.new
      scene.spriteset.addUserSprite($game_temp.darkness_sprite)
      if $PokemonGlobal.flashUsed
        $game_temp.darkness_sprite.radius = Settings::FLASH_CIRCLE_RADIUS
      end
      $PokemonGlobal.darknessRadius = $game_temp.darkness_sprite.radius
    else
      $PokemonGlobal.flashUsed = false
      $game_temp.darkness_sprite&.dispose
      $game_temp.darkness_sprite = nil
      $PokemonGlobal.darknessRadius = nil
    end
  }
)

#===============================================================================
# Flash Handlers
#===============================================================================
HiddenMoveHandlers::CanUseMove.add(:FLASH, proc { |move, pkmn, showmsg|
  next false if !pbCheckHiddenMoveBadge(Settings::BADGE_FOR_FLASH, showmsg)
  if !$game_map.metadata&.dark_map || Settings::FLASH_PROHIBITED_MAPS.include?($game_map.map_id) || 
     Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
    pbMessage(_INTL("You can't use that here.")) if showmsg
    next false
  end
  if $PokemonGlobal.flashUsed
    pbMessage(_INTL("Flash is already being used.")) if showmsg
    next false
  end
  if $game_temp.darkness_sprite && pbGetDarknessRadius >= Settings::FLASH_CIRCLE_RADIUS
    pbMessage(_INTL("It is already bright here.")) if showmsg
    next false
  end
  next true
})

HiddenMoveHandlers::UseMove.add(:FLASH, proc { |move, pokemon|
  darkness = $game_temp.darkness_sprite
  next false if !darkness || darkness.disposed?
  if !pbHiddenMoveAnimation(pokemon)
    pbMessage(_INTL("{1} used {2}!", pokemon.name, GameData::Move.get(move).name))
  end
  $PokemonGlobal.flashUsed = true
  $stats.flash_count += 1
  duration = 0.7
  old_rad = darkness.radius
  pbWait(duration) do |delta_t|
    darkness.radius = lerp(old_rad, Settings::FLASH_CIRCLE_RADIUS, duration, delta_t)
  end
  darkness.radius = Settings::FLASH_CIRCLE_RADIUS
  next true
})

#===============================================================================
# Darkness Sprites
#===============================================================================
class DarknessSprite < Sprite
  attr_reader :radius

  def initialize(viewport = nil)
    super(viewport)
    bitmap_size = [Graphics.width, Graphics.height]
    bitmap_size = [Graphics.width / 2, Graphics.height / 2] if PIXELLATE_CIRCLE
    @darkness = Bitmap.new(*bitmap_size)
    @radius = pbGetDarknessRadius
    @light_modifier = 0
    @light_starttime = System.uptime
    self.bitmap = @darkness
    self.z      = 99_998
    self.zoom_x = 2.0 if PIXELLATE_CIRCLE
    self.zoom_y = 2.0 if PIXELLATE_CIRCLE
    refresh
  end
  
  def radiusMin; return 0;  end
  def radiusMax; return 320; end
  #   ret = 320
  #   return (PIXELLATE_CIRCLE) ? ret / 2 : ret
  # end

  def radius=(value)
    @radius = value.round
    var = Settings::VARIABLE_RADIUS_DARK_MAP[$game_map.map_id]
    if var
      $game_variables[var] = @radius
    elsif $PokemonGlobal.darknessRadius
      $PokemonGlobal.darknessRadius = @radius
    end
    refresh
  end

  def moveRadius(value)
    return if value < 0 || value == @radius
    duration = 0.7
    old_rad = @radius
    pbWait(duration) do |delta_t|
      self.radius = lerp(old_rad, value, duration, delta_t)
    end
    self.radius = value
  end

  def refresh
    @darkness.clear
    return if @radius >= radiusMax
    # Initial dark screen
    darkness_image = Settings::CUSTOM_IMAGE_DARKNESS[$game_map.map_id]
    if darkness_image && pbResolveBitmap("Graphics/Fogs/#{darkness_image}")
      darknessbitmap = AnimatedBitmap.new("Graphics/Fogs/#{darkness_image}")
      tmox = ($game_map.display_x / Game_Map::X_SUBPIXELS).round
      tmoy = ($game_map.display_y / Game_Map::Y_SUBPIXELS).round
      if PIXELLATE_CIRCLE
        target_rect = Rect.new(-tmox/2, -tmoy/2, darknessbitmap.width/2, darknessbitmap.height/2)
        bitmap_rect = Rect.new(0, 0, darknessbitmap.width, darknessbitmap.height)
        @darkness.stretch_blt(target_rect, darknessbitmap.bitmap, bitmap_rect)
      else
        @darkness.blt(-tmox, -tmoy, darknessbitmap.bitmap, Rect.new(0, 0, darknessbitmap.width, darknessbitmap.height))
      end
      darknessbitmap.dispose
    else
      @darkness.fill_rect(0, 0, Graphics.width, Graphics.height, Color.new(0,0,0, pbGetDarknessOpacity))
    end
    numfades = 3
    fade_trans = 0.9
    cradius = @radius + @light_modifier
    events_pos = []
    flashlights = []
    # Get player position on screen
    cx = $game_player.screen_x                                  # Graphics.width / 2
    cy = $game_player.screen_y - $game_player.sprite_size[1]/2  # Graphics.height / 2
    flashlight_radius = 40
    # flashlight_radius += @light_modifier
    # Only use flashlight in specific maps
    if Settings::FLASHLIGHT_ONLY_MAPS.include?($game_map.map_id)
      flashlights.push([cx, cy, $game_player.direction, 
                        getFlashlightDistance($game_player, Settings::INITIAL_FLASHLIGHT_DIST), flashlight_radius])
    end
    # Get events position on screen and its behaviours
    $game_map.events.each_value { |event|
      cradius_e = (event.name[/glowsize\((\d+)\)/i] rescue false) ? $~[1].to_i : Settings::INITIAL_DARKNESS_CIRCLE
      cradius_e += @light_modifier if !(event.name[/glowstatic/i] rescue false)
      event_x = event.screen_x
      event_y = event.screen_y-event.sprite_size[1]/2
      if (event.name[/glowswitch\((\w+)\)/i] rescue false)
        switchid = $1
        if (switchid.to_i.to_s == switchid && $game_switches[switchid.to_i]) || # Variable Switch
           (switchid.to_i.to_s != switchid && !event.isOff?(switchid))          # Self Switch
           events_pos.push([event_x,event_y, cradius_e])
        end
      elsif (event.name[/glowswitchoff\((\w+)\)/i] rescue false)
        switchid = $1
        if (switchid.to_i.to_s == switchid && !$game_switches[switchid.to_i]) || # Variable Switch
           (switchid.to_i.to_s != switchid && event.isOff?(switchid))            # Self Switch
           events_pos.push([event_x,event_y, cradius_e])
        end
      elsif (event.name[/glowlight/i] || event.name[/glowsize\((\d+)\)/i] || event.name[/glowstatic/i] rescue false)
        events_pos.push([event_x, event_y, cradius_e])
      end
      if (event.name[/flashlight/i] rescue false)
        max_dist = Settings::INITIAL_FLASHLIGHT_DIST
        max_dist = [[$~[1].to_i, 1].max, Settings::FLASHLIGHT_MAX_DIST].min if (event.name[/flashlight\((\d+)\)/i] rescue false)
        flashlights.push([event_x, event_y, event.direction, getFlashlightDistance(event,max_dist), 24])
      end
    }
    # Draw circle
    (1..numfades).each do |i|
      # Player
      drawCircle(cx, cy, numfades, i, cradius) if @radius > 0
      cradius = (cradius * fade_trans).floor
      # Events
      events_pos.each do |ev|
        # next if !ev[3] # switch
        drawCircle(ev[0],ev[1],numfades,i,ev[2])
        ev[2] = (ev[2] * fade_trans).floor
      end
      # Draw Flashlight
      next if i > 2 # Only use 2 shade
      flashlights.each do |ev|
        drawFlashlight(ev[0], ev[1], ev[2], ev[3], ev[4] , i, 2)
        ev[4] = (ev[4] * fade_trans).floor
      end
    end
  end

  #-------------------------------------------------------------------------------

  def drawCircle(cx, cy, numfades, i, cradius, dir = 0) # Added dir to draw half circle
    alpha = pbGetDarknessOpacity.to_f * (numfades - i) / numfades
    ((cx - cradius).to_i..(cx + cradius).to_i).each do |j|
      next if j.odd?
      next if j > cx && dir == 4
      next if j < cx && dir == 6
      diff2 = (cradius * cradius) - ((j - cx) * (j - cx))
      diff = Math.sqrt(diff2).round
      diff += 1 if diff.odd?
      j2    = PIXELLATE_CIRCLE ? j / 2 : j
      cy2   = PIXELLATE_CIRCLE ? cy / 2 : cy
      cx2   = PIXELLATE_CIRCLE ? cx / 2 : cx
      diff2 = PIXELLATE_CIRCLE ? diff / 2 : diff
      if dir == 8 # up
        @darkness.fill_rect(j2, cy2 - diff2, 2, diff2, Color.new(0, 0, 0, alpha))
      elsif dir == 2 # down
        @darkness.fill_rect(j2, cy2, 2, diff2, Color.new(0, 0, 0, alpha))
      else
        @darkness.fill_rect(j2, cy2 - diff2, 2, diff2 * 2, Color.new(0, 0, 0, alpha))
      end
    end
  end

  def drawFlashlight(cx, cy, dir, distance, cradius, fade, numfades)
    width = cradius
    barwidth = cradius/2
    xOffset = 0
    yOffset = 0
    cx += Settings::FLASHLIGHT_X_OFFSET
    cy += Settings::FLASHLIGHT_Y_OFFSET
    alpha = pbGetDarknessOpacity.to_f * (numfades - fade) / numfades
    # pixellate_circle
    cx2       = PIXELLATE_CIRCLE ? cx / 2 : cx
    cy2       = PIXELLATE_CIRCLE ? cy / 2 : cy
    barwidth2 = PIXELLATE_CIRCLE ? barwidth / 2 : barwidth
    distance2 = PIXELLATE_CIRCLE ? distance / 2 : distance
    cradius2  = PIXELLATE_CIRCLE ? cradius / 2 : cradius
    size = PIXELLATE_CIRCLE ? 1 : 2
    # Light bar
    case dir
    when 2 
      yOffset += distance
      @darkness.fill_rect(cx2 - barwidth2/2, cy2, barwidth2, distance2 + size, Color.new(0, 0, 0, alpha))
    when 4
      xOffset -= distance
      @darkness.fill_rect(cx2 - distance2 - size, cy2 - barwidth2/2, distance2 + size, barwidth2, Color.new(0, 0, 0, alpha))
    when 6 
      xOffset += distance
      @darkness.fill_rect(cx2, cy2 - barwidth2/2, distance2 + size, barwidth2, Color.new(0, 0, 0, alpha))
    when 8
      yOffset -= distance
      @darkness.fill_rect(cx2 - barwidth2/2, cy2 - distance2 - size, barwidth2, distance2 + size, Color.new(0, 0, 0, alpha))
    end
    # Circle around the event
    radius = barwidth
    drawCircle(cx, cy, numfades, fade, radius)
    # Half circle
    drawCircle(cx + xOffset, cy + yOffset, numfades, fade, cradius, dir)
    # Triangle
    w = width / 2
    w.times do |i|
      diff = ((i + 1) * distance / w)
      diff += 1 if diff.odd?
      diff = PIXELLATE_CIRCLE ? diff / 2 : diff
      case dir
      when 2
        @darkness.fill_rect(cx2 + (i + 1)*size - cradius2, cy2 - diff + distance2, size, diff, Color.new(0, 0, 0, alpha)) # left
        @darkness.fill_rect(cx2 - (i + 1)*size + cradius2, cy2 - diff + distance2, size, diff, Color.new(0, 0, 0, alpha)) # right
      when 4
        @darkness.fill_rect(cx2 - distance2, cy2 - cradius2 + (i*size)    , diff, size, Color.new(0, 0, 0, alpha)) # up
        @darkness.fill_rect(cx2 - distance2, cy2 + cradius2 - (i*size) - size, diff, size, Color.new(0, 0, 0, alpha)) # down
      when 6 
        @darkness.fill_rect(cx2 + distance2 - diff, cy2- cradius2 + (i*size)     , diff + size, size, Color.new(0, 0, 0, alpha)) # up
        @darkness.fill_rect(cx2 + distance2 - diff, cy2 + cradius2 - (i*size) - size, diff + size, size, Color.new(0, 0, 0, alpha)) # down
      when 8
        @darkness.fill_rect(cx2 + (i + 1)*size - cradius2, cy2 - distance2, size, diff, Color.new(0, 0, 0, alpha)) # left
        @darkness.fill_rect(cx2 - (i + 1)*size + cradius2, cy2 - distance2, size, diff, Color.new(0, 0, 0, alpha)) # right
      end
    end
  end

  def getFlashlightDistance(event, maximum_d = Settings::FLASHLIGHT_MAX_DIST)
    dir = event.direction
    xOffset = 0 ; yOffset = 0
    # Event XY Offset
    case dir
    when 2 then yOffset += 1
    when 4 then xOffset -= 1
    when 6 then xOffset += 1
    when 8 then yOffset -= 1
    end
    # Get passable max distance
    max_dist = 1
    maximum_d.times do |i|
      x = event.x + xOffset * i
      y = event.y + yOffset * i
      break if !event.passable?(x, y, dir)
      max_dist += 1
    end
    if max_dist > maximum_d
      distance = maximum_d * 32 # The farthest distance of flashlight
    else                        # Get real distance in pixel
      case dir
      when 2
        distance = (event.real_y - (event.y + max_dist) * Game_Map::REAL_RES_Y).abs / Game_Map::Y_SUBPIXELS
      when 8
        distance = (event.real_y - (event.y - max_dist) * Game_Map::REAL_RES_Y).abs / Game_Map::Y_SUBPIXELS
      when 4
        distance = (event.real_x - (event.x - max_dist) * Game_Map::REAL_RES_X).abs / Game_Map::X_SUBPIXELS
      when 6
        distance = (event.real_x - (event.x + max_dist) * Game_Map::REAL_RES_X).abs / Game_Map::X_SUBPIXELS
      end
      distance = distance.to_i.abs
    end
    return distance
  end

  def update
    duration = 2  # Seconds
    size = 6      # Max light modifier in pixel
    @light_starttime = System.uptime if System.uptime - @light_starttime > duration
    if System.uptime - @light_starttime < duration / 2
      @light_modifier = lerp(0, -size, duration / 2, @light_starttime, System.uptime).to_i
    else
      @light_modifier = lerp(-size, 0, duration / 2, @light_starttime + duration / 2, System.uptime).to_i
    end
    super
    refresh
  end
end
