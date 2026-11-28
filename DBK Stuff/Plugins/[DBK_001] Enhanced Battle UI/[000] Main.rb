#===============================================================================
# Settings.
#===============================================================================
module Settings
  #-----------------------------------------------------------------------------
  # Stores the path name for the graphics utilized by this plugin.
  #-----------------------------------------------------------------------------
  BATTLE_UI_GRAPHICS_PATH = "Graphics/Plugins/Enhanced Battle UI/"
  
  #-----------------------------------------------------------------------------
  # The display style for button prompts used to open UI menus that appear when selecting commands.
  # 0 => No prompts shown
  # 1 => Always show prompt
  # 2 => Show prompt, but hide after 2 seconds.
  #-----------------------------------------------------------------------------
  UI_PROMPT_DISPLAY = 2
  
  #-----------------------------------------------------------------------------
  # When true, Move UI background will reflect the color of the move type.
  #-----------------------------------------------------------------------------
  USE_MOVE_TYPE_BACKGROUNDS = true
  
  #-----------------------------------------------------------------------------
  # When false, type effectiveness display of moves will not be shown vs new 
  # species you are encountering for the first time. When true, type effectiveness 
  # will always be displayed, even for new species.
  #-----------------------------------------------------------------------------
  SHOW_TYPE_EFFECTIVENESS_FOR_NEW_SPECIES = false
end


#===============================================================================
# Initializes Battle UI elements.
#===============================================================================
class Battle::Visuals
  # Draw EBUI's overlays above Essentials v22's native battle menus and battlers.
  EBUI_FOREGROUND_Z = 20_300 unless const_defined?(:EBUI_FOREGROUND_Z)
  #-----------------------------------------------------------------------------
  # White text.
  #-----------------------------------------------------------------------------
  BASE_LIGHT     = Color.new(248, 248, 248)
  SHADOW_LIGHT   = Color.new(32, 32, 32)
  #-----------------------------------------------------------------------------
  # Black text.
  #-----------------------------------------------------------------------------
  BASE_DARK      = Color.new(56, 56, 56)
  SHADOW_DARK    = Color.new(184, 184, 184)
  #-----------------------------------------------------------------------------
  # Green text. Used to display bonuses.
  #-----------------------------------------------------------------------------
  BASE_RAISED    = Color.new(50, 205, 50)
  SHADOW_RAISED  = Color.new(9, 121, 105)
  #-----------------------------------------------------------------------------
  # Red text. Used to display penalties.
  #-----------------------------------------------------------------------------
  BASE_LOWERED   = Color.new(248, 72, 72)
  SHADOW_LOWERED = Color.new(136, 48, 48)

  #-----------------------------------------------------------------------------
  # Optional DBK/third-party mechanics displayed by the UI. These helpers keep
  # the core UI usable without installing unrelated battle-mechanic plugins.
  #-----------------------------------------------------------------------------
  def pbEBUIRealTotalHP(battler)
    return battler.respond_to?(:real_totalhp) ? battler.real_totalhp : battler.totalhp
  end

  def pbEBUIRaidBoss?(battler)
    return battler.respond_to?(:isRaidBoss?) && battler.isRaidBoss?
  end

  #-----------------------------------------------------------------------------
  # Aliased to initilize UI elements.
  #-----------------------------------------------------------------------------
  alias enhanced_pbInitSprites pbInitSprites
  def pbInitSprites
    enhanced_pbInitSprites
    if !pbInSafari?
      @path = Settings::BATTLE_UI_GRAPHICS_PATH
      @enhancedUIToggle = nil
      @enhancedCurrentBattler = nil
      @enhancedBallSelected = false
      @sprites["enhancedUIPrompts"] = EnhancedUIPrompt.new(nil, @battle, COMMAND_BOX, @viewport)
      @sprites["enhancedUI"] = BitmapSprite.new(Graphics.width, Graphics.height, @viewport)
      @sprites["enhancedUI"].z = EBUI_FOREGROUND_Z
      @sprites["enhancedUI"].visible = false
      pbSetSmallFont(@sprites["enhancedUI"].bitmap)
      @enhancedUIOverlay = @sprites["enhancedUI"].bitmap
      @sprites["leftarrow"] = AnimatedSprite.new("Graphics/UI/left_arrow", 8, 40, 28, 2, @viewport)
      @sprites["leftarrow"].x = -2
      @sprites["leftarrow"].y = 71
      @sprites["leftarrow"].z = EBUI_FOREGROUND_Z
      @sprites["leftarrow"].play
      @sprites["leftarrow"].visible = false
      @sprites["rightarrow"] = AnimatedSprite.new("Graphics/UI/right_arrow", 8, 40, 28, 2, @viewport)
      @sprites["rightarrow"].x = Graphics.width - 38
      @sprites["rightarrow"].y = 71
      @sprites["rightarrow"].z = EBUI_FOREGROUND_Z
      @sprites["rightarrow"].play
      @sprites["rightarrow"].visible = false
      @battle.allBattlers.each do |b|
        @sprites["info_icon#{b.index}"] = PokemonIconSprite.new(b.pokemon, @viewport)
        @sprites["info_icon#{b.index}"].setOffset(PictureOrigin::CENTER)
        @sprites["info_icon#{b.index}"].visible = false
        @sprites["info_icon#{b.index}"].z = EBUI_FOREGROUND_Z
        pbAddSpriteOutline(["info_icon#{b.index}", @viewport, b.pokemon, PictureOrigin::CENTER])
      end
      ballY = @sprites["messageBox"].y - 56
      5.times do |i|
        case i
        when 0 then ballX = 64
        when 1 then ballX = 146
        when 2 then ballX = 256
        when 3 then ballX = 366
        when 4 then ballX = 448
        end
        @sprites["ball_icon#{i}"] = ItemIconSprite.new(ballX, ballY, nil, @viewport)
        @sprites["ball_icon#{i}"].visible = false
        @sprites["ball_icon#{i}"].z = EBUI_FOREGROUND_Z
        pbAddSpriteOutline(["ball_icon#{i}", @viewport, nil, PictureOrigin::CENTER])
      end
    end
  end
  
  #-----------------------------------------------------------------------------
  # Utility for updating UI elements.
  #-----------------------------------------------------------------------------
  def pbUpdateInfoSprites
    @sprites["leftarrow"].update
    @sprites["rightarrow"].update
    @sprites.each_key do |key|
      next if !key.include?("info_icon")
      next if @sprites[key].disposed?
      @sprites[key].update
    end
  end
  
  #-----------------------------------------------------------------------------
  # Utilities for displaying UI elements.
  #-----------------------------------------------------------------------------
  def pbHideInfoUI
    return if pbInSafari?
    @enhancedUIToggle = nil
    @sprites["enhancedUI"].visible = false
    @enhancedUIOverlay.clear
    @battle.allBattlers.each do |b|
      @sprites["info_icon#{b.index}"].visible = false
    end
    5.times { |i| pbUpdateBallIcon(i, nil, true) }
  end
  
  def pbRefreshUIPrompt(idxBattler = nil, window = nil)
    return if Settings::UI_PROMPT_DISPLAY == 0
    return if !@sprites["enhancedUIPrompts"]
    return if idxBattler && !@battle.pbOwnedByPlayer?(idxBattler)
    @sprites["enhancedUIPrompts"].window = window if window
    @sprites["enhancedUIPrompts"].battler = idxBattler if idxBattler
    if @sprites["enhancedUIPrompts"].round >= @battle.turnCount
      @sprites["enhancedUIPrompts"].x = 0
      @sprites["enhancedUIPrompts"].visible = true
    else
      @sprites["enhancedUIPrompts"].round = @battle.turnCount
      promptAnim = Animation::EnhancedUIPromptAppear.new(@sprites, @viewport)
      loop do
        promptAnim.update
        pbUpdate
        break if promptAnim.animDone?
      end
      promptAnim.dispose
    end
  end
  
  def pbToggleUIPrompt(toggle = false)
    return if pbInSafari?
    if toggle
      return if !@sprites["commandWindow"].visible
      pbRefreshUIPrompt
    else
      return if !@sprites["enhancedUIPrompts"].visible
      promptAnim = Animation::EnhancedUIPromptDisappear.new(@sprites, @viewport)
      loop do
        promptAnim.update
        pbUpdate
        break if promptAnim.animDone?
      end
      promptAnim.dispose
    end
  end
  
  def pbShowingPrompt?
    return false if pbInSafari?
    return @sprites["enhancedUIPrompts"] && @sprites["enhancedUIPrompts"].visible
  end
  
  def pbHideUIPrompt
    return if !@sprites["enhancedUIPrompts"] || !@sprites["enhancedUIPrompts"].visible
    @sprites["enhancedUIPrompts"].visible = false
    @sprites["enhancedUIPrompts"].x = -164
  end
  
  #-----------------------------------------------------------------------------
  # Aliased for displaying UI prompts.
  #-----------------------------------------------------------------------------
  alias enhanced_pbShowWindow pbShowWindow
  def pbShowWindow(windowType)
    enhanced_pbShowWindow(windowType)
    case windowType
    when MESSAGE_BOX, TARGET_BOX
      pbHideUIPrompt
    when FIGHT_BOX, COMMAND_BOX
      return if @sprites["fightWindow"].visible && @sprites["enhancedUI"].visible
      pbRefreshUIPrompt(nil, windowType)
    end
  end
  
  #-----------------------------------------------------------------------------
  # Essentials v22 input hooks for the Battle Info and Move Info overlays.
  #-----------------------------------------------------------------------------
  alias enhanced_pbInputUpdate pbInputUpdate
  def pbInputUpdate
    enhanced_pbInputUpdate
    return if pbInSafari? || !@sprites || !@enhancedCurrentBattler
    cw = @sprites["fightWindow"]
    return if !cw || !cw.visible
    return if @enhancedUIToggle == :battler
    battler = @battle.battlers[@enhancedCurrentBattler]
    return if !battler
    if Input.trigger?(Input::JUMPUP)
      pbToggleBattleInfo
    elsif Input.trigger?(Input::JUMPDOWN)
      pbToggleMoveInfo(battler, nil, cw)
    end
  end

  # Refresh the Move Info panel after the native v22 fight window has updated.
  alias enhanced_pbFrameUpdate pbFrameUpdate
  def pbFrameUpdate(cw = nil)
    enhanced_pbFrameUpdate(cw)
    return if @enhancedUIToggle != :move || !@enhancedCurrentBattler
    fightWindow = @sprites["fightWindow"]
    return if !fightWindow || !fightWindow.visible
    battler = @battle.battlers[@enhancedCurrentBattler]
    pbUpdateMoveInfoWindow(battler, nil, fightWindow) if battler
  end

  # Track which battler owns the native v22 Fight Menu while it is active.
  alias enhanced_pbFightMenu pbFightMenu
  def pbFightMenu(idxBattler, special_actions, &block)
    oldBattler = @enhancedCurrentBattler
    @enhancedCurrentBattler = idxBattler
    enhanced_pbFightMenu(idxBattler, special_actions, &block)
  ensure
    pbHideInfoUI
    @enhancedCurrentBattler = oldBattler
  end
end

#===============================================================================
# Animations for sliding the UI prompts on screen.
#===============================================================================
class Battle::Visuals::Animation::EnhancedUIPromptAppear < Battle::Visuals::Animation
  def createProcesses
    return if !@sprites["enhancedUIPrompts"] || @sprites["enhancedUIPrompts"].visible
    prompt = addSprite(@sprites["enhancedUIPrompts"])
    prompt.setVisible(0, true)
    prompt.moveDelta(0, 6, 164, 0)
  end
end

class Battle::Visuals::Animation::EnhancedUIPromptDisappear < Battle::Visuals::Animation
  def createProcesses
    return if !@sprites["enhancedUIPrompts"] || !@sprites["enhancedUIPrompts"].visible
    prompt = addSprite(@sprites["enhancedUIPrompts"])
    prompt.moveDelta(0, 6, -164, 0)
    prompt.setVisible(6, false)
  end
end

#===============================================================================
# UI prompt object.
#===============================================================================
class Battle::Visuals::EnhancedUIPrompt < Sprite
  attr_reader :round, :window, :battler
  
  TEXT_BASE_COLOR   = Color.new(248, 248, 248)
  TEXT_SHADOW_COLOR = Color.new(0, 0, 0)
  
  def initialize(battler, battle, window, viewport = nil)
    super(viewport) 
    offset    = 0
    @round    = -1
    @window   = window
    @battle   = battle
    @battler  = battler
    @bgBitmap = AnimatedBitmap.new(Settings::BATTLE_UI_GRAPHICS_PATH + "menu_prompts")
    @bgSprite = Sprite.new(viewport)
    @bgSprite.bitmap = @bgBitmap.bitmap
    case @window
    when Battle::Visuals::FIGHT_BOX
      @bgSprite.src_rect.y = @bgBitmap.height / 2
      @bgSprite.src_rect.height = @bgBitmap.height / 2
      offset = -46 if @battler && @battle.pbCanShift?(@battler)
    else
      @bgSprite.src_rect.y = 0
      if @battle.pbCanUsePokeBall?(@battler)
        @bgSprite.src_rect.height = @bgBitmap.height / 2
      else
        @bgSprite.src_rect.height = 28
        offset = 24
      end
    end
    @contents = Bitmap.new(@bgBitmap.width, @bgBitmap.height / 2)
    self.bitmap = @contents
    pbSetSmallFont(self.bitmap)
    self.x       = -164
    self.y       = 236 + offset
    self.z       = Battle::Visuals::EBUI_FOREGROUND_Z
    self.visible = false
  end

  def dispose
    @bgSprite.dispose
    @bgBitmap.dispose
    super
  end

  def x=(value)
    super
    @bgSprite.x = value
  end

  def y=(value)
    super
    @bgSprite.y = value
  end

  def z=(value)
    super
    @bgSprite.z = value - 1
  end

  def opacity=(value)
    super
    @bgSprite.opacity = value
  end

  def visible=(value)
    super
    @bgSprite.visible = value
  end

  def color=(value)
    super
    @bgSprite.color = value
  end
  
  def round=(value)
    @round = value
  end

  def window=(value)
    @window = value
    refresh
  end
  
  def battler=(value)
    @battler = value
    refresh
  end

  def refresh
    return if !@battler
    offset = 0
    textPos = [
      [_INTL(": A"), 68, 7,  :left, TEXT_BASE_COLOR, TEXT_SHADOW_COLOR, :outline],
      [_INTL(": S"), 68, 31, :left, TEXT_BASE_COLOR, TEXT_SHADOW_COLOR, :outline]
    ]
    case @window
    when Battle::Visuals::FIGHT_BOX
      @bgSprite.src_rect.y = @bgBitmap.height / 2
      @bgSprite.src_rect.height = @bgBitmap.height / 2
      offset = -46 if @battle.pbCanShift?(@battler)
    else
      @bgSprite.src_rect.y = 0
      if @battle.pbCanUsePokeBall?(@battler)
        @bgSprite.src_rect.height = @bgBitmap.height / 2
      else
        @bgSprite.src_rect.height = 28
        textPos.delete_at(1)
        offset = 24
      end
    end
    self.y = 236 + offset
    self.bitmap.clear
    pbDrawTextPositions(self.bitmap, textPos)
  end

  def update
    super
    @bgSprite.update
  end
end

#===============================================================================
# Allows the display of correct move category for moves that change their category.
#===============================================================================
class Battle::Move
  attr_accessor :calcCategory
end