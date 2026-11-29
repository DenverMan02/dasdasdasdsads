#===============================================================================
# Databox Styles - Essentials v22 compatibility layer.
#
# Uses the original DBK Basic/Long artwork. A style only replaces the normal
# Essentials/NPB databox when a databoxStyle battle rule is explicitly selected.
#===============================================================================

#===============================================================================
# Databox style data.
#===============================================================================
module GameData
  class DataboxStyle
    attr_reader :id, :real_name
    attr_reader :sprite_x, :sprite_y, :sprite_base_x
    attr_reader :offset_x, :offset_y
    attr_reader :hp_offset, :exp_offset, :name_pos
    attr_reader :owned_icon, :shiny_icon, :status_icon, :special_icon
    attr_reader :vertical_anim, :max_side_size

    DATA = {}
    extend ClassMethodsSymbols
    include InstanceMethods

    def self.load; end
    def self.save; end

    def initialize(hash)
      @id            = hash[:id]
      @real_name     = hash[:name]          || "Unnamed"
      @sprite_x      = hash[:sprite_x]      || [0, 0]
      @sprite_y      = hash[:sprite_y]      || [0, 0]
      @sprite_base_x = hash[:sprite_base_x] || [0, 0]
      @offset_x      = hash[:offset_x]      || [[0, 0, 0, 0], [0, 0, 0, 0, 0, 0]]
      @offset_y      = hash[:offset_y]      || [[0, 0, 0, 0], [0, 0, 0, 0, 0, 0]]
      @hp_offset     = hash[:hp_offset]     || [[0, 0], [0, 0]]
      @exp_offset    = hash[:exp_offset]    || [0, 0]
      @name_pos      = hash[:name_pos]      || [[0, 0], [0, 0]]
      @owned_icon    = hash[:owned_icon]    || [0, 0]
      @shiny_icon    = hash[:shiny_icon]    || [[0, 0], [0, 0]]
      @status_icon   = hash[:status_icon]   || [[0, 0], [0, 0]]
      @special_icon  = hash[:special_icon]  || [[0, 0], [0, 0]]
      @vertical_anim = hash[:vertical_anim] || false
      @max_side_size = hash[:max_side_size] || 3
    end

    def name
      return _INTL(@real_name)
    end
  end
end

GameData::DataboxStyle.register({
  :id            => :Basic,
  :name          => _INTL("Basic"),
  :sprite_x      => [262, -16],
  :sprite_y      => [154, 12],
  :sprite_base_x => [34, 16],
  :offset_x      => [[0, 8, -8, 0], [0, 16, -8, 8, -16, 0]],
  :offset_y      => [[-38, -8, 8, 38], [-80, -10, -34, 36, 12, 82]],
  :hp_offset     => [[46, 30], [90, 26]],
  :exp_offset    => [114, 40],
  :name_pos      => [[138, 6, :right], [22, 2, :left]],
  :owned_icon    => [2, 3],
  :shiny_icon    => [[154, 5], [2, 23]],
  :status_icon   => [[182, 28], [18, 24]],
  :special_icon  => [[-34, 12], [276, 20]]
})

GameData::DataboxStyle.register({
  :id            => :Long,
  :name          => _INTL("Long"),
  :hp_offset     => [[0, 0], [50, 30]],
  :name_pos      => [[0, 0], [256, 4, :center]],
  :owned_icon    => [10, 27],
  :shiny_icon    => [[0, 0], [10, 25]],
  :status_icon   => [[0, 0], [4, 4]],
  :special_icon  => [[0, 0], [478, 16]],
  :vertical_anim => true,
  :max_side_size => 1
})

#===============================================================================
# Battle databox rendering.
#===============================================================================
class Battle::Visuals::PokemonDataBox
  attr_reader :style, :spriteX, :spriteY

  STYLE_BASE_COLOR     = Color.new(248, 248, 248)
  STYLE_SHADOW_COLOR   = Color.new(32, 32, 32)
  DYNAMAX_SHADOW_COLOR = Color.new(248, 32, 32)

  alias dbk_v22_initializeBitmaps initializeBitmaps
  alias dbk_v22_initializeDataBoxBitmap initializeDataBoxBitmap
  alias dbk_v22_initializeSprites initializeSprites
  alias dbk_v22_refresh refresh
  alias dbk_v22_update_positions update_positions
  alias dbk_v22_refresh_hp refresh_hp
  alias dbk_v22_refresh_exp refresh_exp
  # Keep the native v22 setters intact. Calling super from a replacement setter
  # would jump straight to Sprite and skip Essentials' HP/EXP overlay positioning.
  alias dbk_v22_x_set x=
  alias dbk_v22_y_set y=
  alias dbk_v22_z_set z=
  alias dbk_v22_opacity_set opacity=
  alias dbk_v22_visible_set visible=
  alias dbk_v22_color_set color=

  def dbk_select_requested_style
    rule = (@battler && @battler.battle.respond_to?(:databoxStyle)) ? @battler.battle.databoxStyle : nil
    @title = nil
    if rule.is_a?(Array)
      requested = rule[0]
      if @battler&.wild?
        @title = rule[1] if @battler.index == 1
        @title = rule[2] if @battler.index == 3
        @title = rule[3] if @battler.index == 5
      end
    else
      requested = rule
    end
    @style = GameData::DataboxStyle.try_get(requested)
    @path = Settings::DELUXE_GRAPHICS_PATH + "Databoxes" if @style
    if @style
      suffix = (@battler.index.even?) ? "" : "_foe"
      box_path = sprintf("%s/%s/databox%s", @path, @style.id, suffix)
      if @sideSize > @style.max_side_size || !pbResolveBitmap(box_path)
        @style = GameData::DataboxStyle.get(:Basic)
      end
    end
    return @style
  end

  def initializeBitmaps
    dbk_select_requested_style
    return dbk_v22_initializeBitmaps if !@style
    @numbersBitmap = AnimatedBitmap.new("Graphics/UI/Battle/numbers")
    initializeDataBoxBitmap
    suffix = (@battler.index.even?) ? "" : "_foe"
    @hpBarBitmap = AnimatedBitmap.new(sprintf("%s/%s/overlay_hp%s", @path, @style.id, suffix))
    exp_path = sprintf("%s/%s/overlay_exp", @path, @style.id)
    exp_path = sprintf("%s/Basic/overlay_exp", @path) if !pbResolveBitmap(exp_path)
    @expBarBitmap = AnimatedBitmap.new(exp_path)
    initializeSelfBitmap
    set_style_properties(@sideSize)
  end

  def initializeDataBoxBitmap
    return dbk_v22_initializeDataBoxBitmap if !@style
    suffix = (@battler.index.even?) ? "" : "_foe"
    filename = sprintf("%s/%s/databox%s", @path, @style.id, suffix)
    @databoxBitmap&.dispose
    @databoxBitmap = AnimatedBitmap.new(filename)
  end

  def initializeSprites(viewport)
    return dbk_v22_initializeSprites(viewport) if !@style
    @hpNumbers = BitmapSprite.new(124, 16, viewport)
    @sprites["hpNumbers"] = @hpNumbers
    @hpBar = Sprite.new(viewport)
    @hpBar.bitmap = @hpBarBitmap.bitmap
    @hpBar.src_rect.height = @hpBarBitmap.height / 3
    @sprites["hpBar"] = @hpBar
    @expBar = Sprite.new(viewport)
    @expBar.bitmap = @expBarBitmap.bitmap
    @sprites["expBar"] = @expBar
    pbSetSmallFont(self.bitmap)
    # The native update loop normally positions these on its next frame.
    # Intro animations can touch the databox before that first update, so
    # position the overlay sprites immediately instead of leaving them at (0, 0).
    self.x = @spriteX
    self.y = @spriteY
  end

  def style
    return @style&.id
  end

  def set_style_properties(sideSize)
    shadow = (@battler.respond_to?(:dynamax?) && @battler.dynamax?) ?
               DYNAMAX_SHADOW_COLOR : STYLE_SHADOW_COLOR
    @nameColors = [STYLE_BASE_COLOR, shadow, :outline]
    side = (@battler.index.even?) ? 0 : 1
    if side == 0
      @spriteX = Graphics.width - @style.sprite_x[0]
      @spriteY = Graphics.height - @style.sprite_y[0]
    else
      @spriteX = @style.sprite_x[1].clone
      @spriteY = @style.sprite_y[1].clone
    end
    if sideSize > 1
      @spriteX += (@style.offset_x[sideSize - 2] || [])[ @battler.index ] || 0
      @spriteY += (@style.offset_y[sideSize - 2] || [])[ @battler.index ] || 0
    end
    @spriteBaseX     = @style.sprite_base_x[side].clone
    @hpOffsetXY      = @style.hp_offset[side].clone
    @expOffsetXY     = @style.exp_offset.clone
    @show_exp_bar    = (side == 0)
    @show_hp_numbers = false
    @displayPos = {
      :name    => @style.name_pos[side].clone,
      :owned   => @style.owned_icon.clone,
      :shiny   => @style.shiny_icon[side].clone,
      :status  => @style.status_icon[side].clone,
      :special => @style.special_icon[side].clone
    }
    if @style.id == :Long
      @displayPos[:owned][0] = 2 if @battler.shiny?
      @displayPos[:shiny][0] = 18 if @battler.owned? && @battler.opposes?(0)
    end
    @displayPos.each_key { |key| @displayPos[key][0] += @spriteBaseX }
  end

  def x=(value)
    return dbk_v22_x_set(value) if !@style
    super
    @hpBar.x = value + @hpOffsetXY[0]
    @expBar.x = value + @expOffsetXY[0]
    @hpNumbers.x = value + 102
  end

  def y=(value)
    return dbk_v22_y_set(value) if !@style
    super
    @hpBar.y = value + @hpOffsetXY[1]
    @expBar.y = value + @expOffsetXY[1]
    @hpNumbers.y = value + 52
  end

  def z=(value)
    return dbk_v22_z_set(value) if !@style
    super
    @hpBar.z = value + 1
    @expBar.z = value + 1
    @hpNumbers.z = value + 2
  end

  def opacity=(value)
    return dbk_v22_opacity_set(value) if !@style
    super
    @sprites.each { |entry| entry[1].opacity = value if entry[1] && !entry[1].disposed? }
  end

  def visible=(value)
    return dbk_v22_visible_set(value) if !@style
    super
    @sprites.each { |entry| entry[1].visible = value if entry[1] && !entry[1].disposed? }
    @expBar.visible = (value && @show_exp_bar)
  end

  def color=(value)
    return dbk_v22_color_set(value) if !@style
    super
    @sprites.each { |entry| entry[1].color = value if entry[1] && !entry[1].disposed? }
  end

  def refresh
    return dbk_v22_refresh if !@style
    self.bitmap.clear
    return if !@battler.pokemon
    update_style
    draw_background
    draw_style_text
    draw_style_icons
    draw_plugin_elements
    refresh_hp
    refresh_exp
  end

  # A style may not support a side-size change, e.g. Long in a double battle.
  def update_style
    return if !@style || @battler.battle.pbSideSize(@battler.index) <= @style.max_side_size
    @style = GameData::DataboxStyle.get(:Basic)
    dbk_reload_style_graphics
    set_style_properties(@battler.battle.pbSideSize(@battler.index))
  end

  def dbk_reload_style_graphics
    suffix = (@battler.index.even?) ? "" : "_foe"
    @databoxBitmap&.dispose
    @hpBarBitmap&.dispose
    @expBarBitmap&.dispose
    @databoxBitmap = AnimatedBitmap.new(sprintf("%s/%s/databox%s", @path, @style.id, suffix))
    @hpBarBitmap = AnimatedBitmap.new(sprintf("%s/%s/overlay_hp%s", @path, @style.id, suffix))
    exp_path = sprintf("%s/%s/overlay_exp", @path, @style.id)
    exp_path = sprintf("%s/Basic/overlay_exp", @path) if !pbResolveBitmap(exp_path)
    @expBarBitmap = AnimatedBitmap.new(exp_path)
    @hpBar.bitmap = @hpBarBitmap.bitmap
    @hpBar.src_rect.height = @hpBarBitmap.height / 3
    @expBar.bitmap = @expBarBitmap.bitmap
    @contents.dispose if @contents && !@contents.disposed?
    @contents = Bitmap.new(@databoxBitmap.width, @databoxBitmap.height)
    self.bitmap = @contents
    pbSetSmallFont(self.bitmap)
  end

  # Utility for changing a style during a battle.
  def refresh_style
    old_style = @style&.id
    dbk_select_requested_style
    new_style = @style&.id
    return if old_style == new_style
    if @style
      dbk_reload_style_graphics
      set_style_properties(@battler.battle.pbSideSize(@battler.index))
    else
      # Restore the native v22 graphics and text rendering.
      @databoxBitmap&.dispose
      @hpBarBitmap&.dispose
      @expBarBitmap&.dispose
      @numbersBitmap&.dispose
      @contents.dispose if @contents && !@contents.disposed?
      dbk_v22_initializeBitmaps
      @hpBar.bitmap = @hpBarBitmap.bitmap
      @hpBar.src_rect.height = @hpBarBitmap.height / 3
      @expBar.bitmap = @expBarBitmap.bitmap
      # Restore the native v22 databox layout and its normal HP/EXP options.
      @show_hp_numbers = (@sideSize == 1 && @battler.index.even?)
      @show_exp_bar = (@sideSize == 1 && @battler.index.even?)
      @hpOffsetXY = nil
      @expOffsetXY = nil
      calculateDataBoxPosition
      update_positions
    end
    refresh
  end

  def draw_style_text
    text_pos = []
    name_pos = @displayPos[:name]
    if @battler.index.even?
      case @battler.displayGender
      when 0
        text_pos.push(["♂", *name_pos, MALE_COLOR[0], STYLE_SHADOW_COLOR, @nameColors[2]])
      when 1
        text_pos.push(["♀", *name_pos, FEMALE_COLOR[0], STYLE_SHADOW_COLOR, @nameColors[2]])
      end
      text_pos.push([@battler.name, name_pos[0] - 16, name_pos[1], name_pos[2], *@nameColors])
      text_pos.push([@battler.level.to_s, name_pos[0] + 58, name_pos[1], :left,
                     STYLE_BASE_COLOR, STYLE_SHADOW_COLOR])
    else
      if !@battler.wild?
        display_name = @battler.name
      elsif @title
        display_name = _INTL(@title, @battler.name)
      elsif @battler.pokemon.respond_to?(:memento) && @battler.pokemon.memento
        display_name = @battler.name
      else
        display_name = @battler.name
      end
      text_pos.push([display_name, *name_pos, *@nameColors])
    end
    pbDrawTextPositions(self.bitmap, text_pos)
  end

  def draw_style_icons
    image_pos = []
    name_pos = @displayPos[:name]
    image_pos.push([@path + "/overlay_lv", name_pos[0] + 34, name_pos[1] + 2]) if @battler.index.even?
    image_pos.push([@path + "/icon_own", *@displayPos[:owned]]) if @battler.owned? && @battler.opposes?(0)
    image_pos.push([@path + "/shiny", *@displayPos[:shiny]]) if @battler.shiny?
    if @battler.status != :NONE
      status_index = if @battler.status == :POISON && @battler.statusCount > 0
                       GameData::Status.count - 1
                     else
                       GameData::Status.get(@battler.status).icon_position
                     end
      if status_index >= 0
        image_pos.push(["Graphics/UI/Battle/statuses", *@displayPos[:status],
                        0, status_index * STATUS_ICON_HEIGHT,
                        GameData::Status::ICON_SIZE[0], STATUS_ICON_HEIGHT])
      end
    end

    special_pos = @displayPos[:special]
    if @battler.respond_to?(:shadowPokemon?) && @battler.shadowPokemon? &&
       @battler.respond_to?(:inHyperMode?) && @battler.inHyperMode?
      image_pos.push(["Graphics/UI/Battle/icon_hyper_mode", special_pos[0] + 4, special_pos[1] + 4])
    elsif @battler.respond_to?(:mega?) && @battler.mega?
      base_file = "Graphics/UI/Battle/icon_mega"
      image_pos.push([base_file, special_pos[0] + 4, special_pos[1] + 4]) if pbResolveBitmap(base_file)
    elsif @battler.respond_to?(:primal?) && @battler.primal?
      species_name = @battler.pokemon.speciesName
      base_file = "Graphics/UI/Battle/icon_primal_" + species_name
      base_file = "Graphics/UI/Battle/icon_primal" if !pbResolveBitmap(base_file)
      image_pos.push([base_file, *special_pos]) if pbResolveBitmap(base_file)
    elsif @battler.respond_to?(:ultra?) && @battler.ultra? &&
          Settings.const_defined?(:ZMOVE_GRAPHICS_PATH)
      filename = Settings::ZMOVE_GRAPHICS_PATH + "icon_ultra"
      image_pos.push([filename, special_pos[0], special_pos[1] + 2]) if pbResolveBitmap(filename)
    elsif @battler.respond_to?(:dynamax?) && @battler.dynamax? &&
          Settings.const_defined?(:DYNAMAX_GRAPHICS_PATH)
      filename = Settings::DYNAMAX_GRAPHICS_PATH + "icon_dynamax"
      image_pos.push([filename, *special_pos]) if pbResolveBitmap(filename)
    elsif @battler.respond_to?(:tera?) && @battler.tera? &&
          Settings.const_defined?(:TERASTAL_GRAPHICS_PATH)
      filename = Settings::TERASTAL_GRAPHICS_PATH + "tera_types"
      if pbResolveBitmap(filename)
        type_number = GameData::Type.get(@battler.tera_type).icon_position
        image_pos.push([filename, special_pos[0], special_pos[1] + 2,
                        0, type_number * 32, 32, 32])
      end
    end
    pbDrawImagePositions(self.bitmap, image_pos)
  end

  # Extension point for other plugins to draw extra databox elements.
  def draw_plugin_elements; end

  def update_positions
    return dbk_v22_update_positions if !@style
    self.x = @spriteX
    self.y = @spriteY
    if Settings::BOB_BATTLE_DATA_BOX_IF_SELECTED && BOBBING_DURATION &&
       (@selected == 1 || @selected == 2)
      bob_delta = System.uptime % BOBBING_DURATION
      bob_frame = (4 * bob_delta / BOBBING_DURATION).floor
      self.y = @spriteY - 2 if bob_frame == 1
      self.y = @spriteY + 2 if bob_frame == 3
    end
  end
end

#===============================================================================
# Public utility for changing databox styles during a battle.
#===============================================================================
class Battle::Visuals
  def pbRefreshStyle(style = nil, *titles)
    if style && GameData::DataboxStyle.exists?(style)
      @battle.databoxStyle = titles.empty? ? style : [style, *titles]
    else
      @battle.databoxStyle = nil
    end
    @battle.battlers.each do |battler|
      next if !battler
      box = @sprites["dataBox_#{battler.index}"]
      next if !box
      box.refresh_style
    end
    pbRefresh
  end
end

#===============================================================================
# Vertical animation support for styles that request it (e.g. Long).
#===============================================================================
class Battle::Visuals::Animation::DataBoxAppear
  alias dbk_v22_createProcesses_appear createProcesses
  def createProcesses
    sprite = @sprites["dataBox_#{@idxBox}"]
    style_data = (sprite && sprite.style) ? GameData::DataboxStyle.try_get(sprite.style) : nil
    if style_data && style_data.vertical_anim
      box = addSprite(sprite)
      box.setVisible(0, true)
      box.setDelta(0, 0, -sprite.height)
      box.moveDelta(0, 8, 0, sprite.height)
    else
      dbk_v22_createProcesses_appear
    end
  end
end

class Battle::Visuals::Animation::DataBoxDisappear
  alias dbk_v22_createProcesses_disappear createProcesses
  def createProcesses
    sprite = @sprites["dataBox_#{@idxBox}"]
    style_data = (sprite && sprite.style) ? GameData::DataboxStyle.try_get(sprite.style) : nil
    if style_data && style_data.vertical_anim
      box = addSprite(sprite)
      box.moveDelta(0, 8, 0, -sprite.height)
      box.setVisible(8, false)
    else
      dbk_v22_createProcesses_disappear
    end
  end
end
