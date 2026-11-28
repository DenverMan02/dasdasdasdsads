###===========================================================================###
## ASSORTED CODE
## Scripts - ported to be standalone from Feral Terminal; these are renamed snapshots of bits from that plugin so they won't be in conflict and won't run into fresh errors as that file updates.
###===========================================================================###

def ftTamerGetHighestLevel
	party = $player.pokemon_party
	@lvl = 0
	@index = 0
	@searchindex = 0
	party.each { |i| 
		if i.level >= @lvl
			@lvl = i.level
			@searchindex = @index
		end
		@index +=1
	}
	return @lvl
end

def pbTamerAddPokemonNoFanfare(pkmn,see_form = true)
  return false if !pkmn
  if pbBoxesFull?
    pbMessage(_INTL("There's no more room for Pokémon!") + "\1")
    pbMessage(_INTL("The Pokémon Boxes are full and can't accept any more!"))
    return false
  end
  species_name = pkmn.speciesName
  was_owned = $player.owned?(pkmn.species)
  $player.pokedex.set_seen(pkmn.species)
  $player.pokedex.set_owned(pkmn.species)
  $player.pokedex.register(pkmn) if see_form
  # Show Pokédex entry for new species if it hasn't been owned before
  if Settings::SHOW_NEW_SPECIES_POKEDEX_ENTRY_MORE_OFTEN && see_form && !was_owned &&
     $player.has_pokedex && $player.pokedex.species_in_unlocked_dex?(pkmn.species)
    pbMessage(_INTL("{1}'s data was added to the Pokédex.", species_name))
    $player.pokedex.register_last_seen(pkmn)
    pbFadeOutIn do
      scene = PokemonPokedexInfo_Scene.new
      screen = PokemonPokedexInfoScreen.new(scene)
      screen.pbDexEntry(pkmn.species)
    end
  end
  # Nickname and add the Pokémon
  pbNicknameAndStore(pkmn)
  return true
end

def ftTamerPokeballSelect
  ret = nil
  pbFadeOutIn do
    old_last_pocket       = $bag.last_viewed_pocket
    old_pocket_selections = $bag.last_pocket_selections.clone
    $bag.reset_last_selections
    bag_screen = UI::Bag.new($bag, mode: :choose_item)
    bag_screen.set_filter_proc(proc { |item| GameData::Item.get(item).has_flag?("PokeBall") })
    ret = bag_screen.choose_item
    $bag.last_viewed_pocket     = old_last_pocket
    $bag.last_pocket_selections = old_pocket_selections
  end
  if ret != nil
	return ret
  end
end

def ftConfirmMessageTamer(message,texta,textb, &block)
  return (pbMessage(message, [_INTL(texta), _INTL(textb)], 1, &block) == 1)
end

def pbTamerPosChoiceWindow(cmdwindow, side = 0)
	return if !cmdwindow
	cmdwindow.y = 0
	if side ==  1
		cmdwindow.x = 0
	else
		cmdwindow.x = (Graphics.width - cmdwindow.width)
	end
end

def pbTamerFadeOutInUglyHack(z = 999999, nofadeout = false)
  duration = 0.4   # In seconds
  col = Color.new(0, 0, 0, 0)
  viewport = Viewport.new(0, 0, Graphics.width, Graphics.height)
  viewport.z = z
  timer_start = System.uptime
  loop do
    col.set(0, 0, 0, lerp(0, 255, duration, timer_start, System.uptime))
    viewport.color = col
    Graphics.update
    Input.update
    break if col.alpha == 255
  end
  pbPushFade
  begin
    val = 0
    val = yield if block_given?
  ensure
    pbPopFade
    if !nofadeout
      timer_start = System.uptime
      loop do
        col.set(0, 0, 0, lerp(255, 0, duration, timer_start, System.uptime))
        viewport.color = col
        Graphics.update
        Input.update
        break if col.alpha == 0
      end
    end
    viewport.dispose
  end
end
 
 class Window_DrawableCommand_Tamer < SpriteWindow_SelectableEx
  attr_reader :baseColor
  attr_reader :shadowColor

  def initialize(x, y, width, height, viewport = nil)
    super(x, y, width, height)
    self.viewport = viewport if viewport
    if isDarkWindowskin(self.windowskin)
      @selarrow = AnimatedBitmap.new("Graphics/UI/sel_arrow_white")
      RPG::Cache.retain("Graphics/UI/sel_arrow_white")
    else
      @selarrow = AnimatedBitmap.new("Graphics/UI/sel_arrow")
      RPG::Cache.retain("Graphics/UI/sel_arrow")
    end
    @index = 0
    colors = getDefaultTextColors(self.windowskin)
    @baseColor   = colors[0]
    @shadowColor = colors[1]
    refresh
  end

  def dispose
    @selarrow.dispose
    super
  end

  def baseColor=(value)
    @baseColor = value
    refresh
  end

  def shadowColor=(value)
    @shadowColor = value
    refresh
  end

  def textWidth(bitmap, text)
    return bitmap.text_size(text).width
  end

  def getAutoDims(commands, dims, width = nil)
    rowMax = ((commands.length + self.columns - 1) / self.columns).to_i
    windowheight = (rowMax * self.rowHeight)
    windowheight += self.borderY
    if !width || width < 0
      width = 0
      tmpbitmap = Bitmap.new(1, 1)
      pbSetSystemFont(tmpbitmap)
      commands.each do |i|
        width = [width, tmpbitmap.text_size(i).width].max
      end
      # one 16 to allow cursor
      width += 16 + 16 + SpriteWindow_Base::TEXT_PADDING
      tmpbitmap.dispose
    end
    # Store suggested width and height of window
    dims[0] = [self.borderX + 1,
               (width * self.columns) + self.borderX + ((self.columns - 1) * self.columnSpacing)].max
    dims[1] = [self.borderY + 1, windowheight].max
    dims[1] = [dims[1], Graphics.height].min
  end

  def setSkin(skin)
    super(skin)
    privRefresh(true)
    colors = getDefaultTextColors(self.windowskin)
    @baseColor   = colors[0]
    @shadowColor = colors[1]
  end

  def drawCursor(index, rect)
    if self.index == index
      pbCopyBitmap(self.contents, @selarrow.bitmap, rect.x, rect.y + 2)   # TEXT OFFSET (counters the offset above)
    end
    return Rect.new(rect.x + 16, rect.y, rect.width - 16, rect.height)
  end

  # To be implemented by derived classes.
  def itemCount
    return 0
  end

  # To be implemented by derived classes.
  def drawItem(index, count, rect); end

  def refresh
    @item_max = itemCount
    dwidth  = self.width - self.borderX
    dheight = self.height - self.borderY
    self.contents = pbDoEnsureBitmap(self.contents, dwidth, dheight)
    self.contents.clear
    @item_max.times do |i|
      next if i < self.top_item || i > self.top_item + self.page_item_max
      drawItem(i, @item_max, itemRect(i))
    end
  end

  def update
    oldindex = self.index
    super
    refresh if self.index != oldindex
  end
end

class Window_CommandPokemon_Tamer < Window_DrawableCommand_Tamer
  attr_reader :commands

  def initialize(commands, width = nil)
    @starting = true
    @commands = []
    dims = []
    super(0, 0, 32, 32)
    getAutoDims(commands, dims, width)
    self.width = dims[0]
    self.height = dims[1]
    @commands = commands
    self.active = true
    colors = getDefaultTextColors(self.windowskin)
    self.baseColor = colors[0]
    self.shadowColor = colors[1]
    refresh
    @starting = false
  end

  def self.newWithSize(commands, x, y, width, height, viewport = nil)
    ret = self.new(commands, width)
    ret.x = x
    ret.y = y
    ret.width = width
    ret.height = height
    ret.viewport = viewport
    return ret
  end

  def self.newEmpty(x, y, width, height, viewport = nil)
    ret = self.new([], width)
    ret.x = x
    ret.y = y
    ret.width = width
    ret.height = height
    ret.viewport = viewport
    return ret
  end

  def index=(value)
    super
    refresh if !@starting
  end

  def commands=(value)
    @commands = value
    @item_max = commands.length
    self.update_cursor_rect
    self.refresh
  end

  def width=(value)
    super
    if !@starting
      self.index = self.index
      self.update_cursor_rect
    end
  end

  def height=(value)
    super
    if !@starting
      self.index = self.index
      self.update_cursor_rect
    end
  end

  def resizeToFit(commands, width = nil)
    dims = []
    getAutoDims(commands, dims, width)
    self.width = dims[0]
    self.height = dims[1]
  end

  def itemCount
    return @commands ? @commands.length : 0
  end

  def drawItem(index, _count, rect)
    pbSetSystemFont(self.contents) if @starting
    rect = drawCursor(index, rect)
    pbDrawShadowText(self.contents, rect.x, rect.y + (self.contents.text_offset_y || 0),
                     rect.width, rect.height, @commands[index], self.baseColor, self.shadowColor)
  end
end

class Window_AdvancedCommandPokemon_Tamer < Window_DrawableCommand_Tamer
  attr_reader :commands

  def textWidth(bitmap, text)
    dims = [nil, 0]
    chars = getFormattedText(bitmap, 0, 0,
                             Graphics.width - self.borderX - SpriteWindow_Base::TEXT_PADDING - 16,
                             -1, text, self.rowHeight, true, true)
    chars.each do |ch|
      dims[0] = dims[0] ? [dims[0], ch[1]].min : ch[1]
      dims[1] = [dims[1], ch[1] + ch[3]].max
    end
    dims[0] = 0 if !dims[0]
    return dims[1] - dims[0]
  end

  def initialize(commands, width = nil)
    @starting = true
    @commands = []
    dims = []
    super(0, 0, 32, 32)
    getAutoDims(commands, dims, width)
    self.width = dims[0]
    self.height = dims[1]
    @commands = commands
    self.active = true
    colors = getDefaultTextColors(self.windowskin)
    self.baseColor = colors[0]
    self.shadowColor = colors[1]
    refresh
    @starting = false
  end

  def self.newWithSize(commands, x, y, width, height, viewport = nil)
    ret = self.new(commands, width)
    ret.x = x
    ret.y = y
    ret.width = width
    ret.height = height
    ret.viewport = viewport
    return ret
  end

  def self.newEmpty(x, y, width, height, viewport = nil)
    ret = self.new([], width)
    ret.x = x
    ret.y = y
    ret.width = width
    ret.height = height
    ret.viewport = viewport
    return ret
  end

  def index=(value)
    super
    refresh if !@starting
  end

  def commands=(value)
    @commands = value
    @item_max = commands.length
    self.update_cursor_rect
    self.refresh
  end

  def width=(value)
    oldvalue = self.width
    super
    if !@starting && oldvalue != value
      self.index = self.index
      self.update_cursor_rect
    end
  end

  def height=(value)
    oldvalue = self.height
    super
    if !@starting && oldvalue != value
      self.index = self.index
      self.update_cursor_rect
    end
  end

  def resizeToFit(commands, width = nil)
    dims = []
    getTamerAutoDims(commands, dims, width)
    self.width = dims[0]
    self.height = dims[1] 
  end
  
  def getTamerAutoDims(commands, dims, width = nil)
    rowMax = ((commands.length + self.columns - 1) / self.columns).to_i
    windowheight = (rowMax * self.rowHeight)
    windowheight += self.borderY
    if !width || width < 0
      width = 0
      tmpbitmap = Bitmap.new(1, 1)
      pbSetSystemFont(tmpbitmap)
      commands.each do |i|
		t = i.gsub(/<icon=convOK>/, "")
		t = t.gsub(/<icon=evoOK_menu>/, "")
		t = t.gsub(/<icon=evoOK_form>/, "")
		t = t.gsub(/<icon=evoNO_form>/, "")
		width = [width, tmpbitmap.text_size(t).width].max
      end
      # one 16 to allow cursor
      width += 16 + 16 + SpriteWindow_Base::TEXT_PADDING
      tmpbitmap.dispose
    end
    # Store suggested width and height of window
    dims[0] = [self.borderX + 1,
               (width * self.columns) + self.borderX + ((self.columns - 1) * self.columnSpacing)].max
    dims[1] = [self.borderY + 1, windowheight].max
    dims[1] = [dims[1], Graphics.height].min
  end

  def itemCount
    return @commands ? @commands.length : 0
  end

  def drawItem(index, _count, rect)
    pbSetSystemFont(self.contents)
    rect = drawCursor(index, rect)
    if toUnformattedText(@commands[index]).gsub(/\n/, "") == @commands[index]
      # Use faster alternative for unformatted text without line breaks
      pbDrawShadowText(self.contents, rect.x, rect.y + (self.contents.text_offset_y || 0),
                       rect.width, rect.height, @commands[index], self.baseColor, self.shadowColor)
    else
		com = @commands[index]
		icon = false
		icon = true if @commands[index].gsub(/<icon=convOK>/, " ").gsub(/<icon=evoOK_menu>/, " ").gsub(/<icon=evoOK_form>/, " ").gsub(/<icon=evoNO_form>/, " ").length < @commands[index].length
		if icon
			com = _INTL(@commands[index][0..26] + "...") if @commands[index].gsub(/<icon=convOK>/, " ").gsub(/<icon=evoOK_menu>/, " ").gsub(/<icon=evoOK_form>/, " ").gsub(/<icon=evoNO_form>/, " ").length > 12
		else
			com = _INTL(@commands[index][0..9] + "...") if @commands[index].gsub(/<icon=convOK>/, " ").gsub(/<icon=evoOK_menu>/, " ").gsub(/<icon=evoOK_form>/, " ").gsub(/<icon=evoNO_form>/, " ").length > 12
		end
		drawFormattedTextEx(self.contents, rect.x, rect.y + (self.contents.text_offset_y || 0),rect.width,com,self.baseColor, self.shadowColor,32)
#		drawFormattedTextEx(self.contents, rect.x, rect.y + (self.contents.text_offset_y || 0), rect.width,@commands[index],self.baseColor, self.shadowColor,32)
    end
	self.width = 206 if self.width > 206
  end
end

class PokemonSprite
  def setPokemonBitmapToneTamer(r,g,b,a)
		self.tone = Tone.new(r, g,b, a)
  end
end