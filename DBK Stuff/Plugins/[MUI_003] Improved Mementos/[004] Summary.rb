#===============================================================================
# Improved Mementos - Essentials v22 Summary integration.
#===============================================================================
# Renovates the native :ribbons page. The page key, label, ordering, icon and
# bg_ribbons background remain owned by Essentials v22.
#-------------------------------------------------------------------------------

# Keep the native Ribbons page and replace only its drawing methods.
UI::PokemonSummaryVisuals::PAGE_HANDLERS[:ribbons][:draw] = [
  :draw_common_page_contents,
  :draw_memento_summary,
  :draw_input_helpers
]


class UI::PokemonSummaryVisuals
  MEMENTO_GRAPHICS_PATH = Settings::MEMENTOS_GRAPHICS_PATH
  MEMENTO_ICON_SIZE     = 78
  MEMENTO_PAGE_SIZE     = 12
  MEMENTO_COLUMNS       = 6
  MEMENTO_ICON_GAP      = 82
  MEMENTO_GRID_X        = 12
  MEMENTO_GRID_Y        = 50

  #---------------------------------------------------------------------------
  # Additional visuals used by the Memento selection overlay.
  #---------------------------------------------------------------------------

  alias improved_mementos_initialize_sprites initialize_sprites
  def initialize_sprites
    improved_mementos_initialize_sprites
    add_overlay(:memento_overlay)
    @sprites[:memento_overlay].z = 2500
    @sprites[:memento_overlay].visible = false
  end

  #---------------------------------------------------------------------------
  # Main Summary page.
  #---------------------------------------------------------------------------

  def draw_memento_summary
    x = 218
    y = 74
    id_number = "---"
    memento_type = "---"
    memento_name = "---"
    conferred_title = "---"
    memento_data = GameData::Ribbon.try_get(@pokemon.memento)
    image_path = MEMENTO_GRAPHICS_PATH

    if memento_data
      icon = memento_data.icon_position
      rank = @pokemon.getMementoRank(memento_data.id)
      id_number = (icon + 1).to_s
      memento_name = memento_data.name
      memento_type = (memento_data.is_mark?) ? _INTL("Mark") : _INTL("Ribbon")
      title = memento_data.title_upcase(@pokemon)
      conferred_title = _INTL("'{1}'", title) if !nil_or_empty?(title)

      draw_image(image_path + "mementos", x + 12, y + 14,
                 MEMENTO_ICON_SIZE * (icon % 8),
                 MEMENTO_ICON_SIZE * (icon / 8).floor,
                 MEMENTO_ICON_SIZE, MEMENTO_ICON_SIZE)
      draw_image(image_path + "memento_icon", x + ((memento_data.is_mark?) ? 194 : 184), y + 7,
                 (memento_data.is_mark?) ? 28 : 0, 0, 28, 28)

      if rank < 5
        offset = (rank == 1) ? 44 : (rank == 2) ? 35 : (rank == 3) ? 26 : 17
        rank.times do |i|
          draw_image(image_path + "memento_rank", x + 182 + offset + (18 * i), y + 77)
        end
      else
        draw_image(image_path + "memento_rank", x + 246, y + 77)
        draw_text(rank.to_s, x + 240, y + 76, align: :center, theme: :black)
      end
    end

    # Main card labels and values.
    draw_text(_INTL("Type:"),            x + 104, y + 12, theme: :white)
    draw_text(memento_type,              x + 213, y + 12, theme: :black)
    draw_text(_INTL("ID No.:"),           x + 104, y + 44, theme: :white)
    draw_text(id_number,                 x + 234, y + 44, align: :right, theme: :black)
    draw_text(_INTL("Rank:"),             x + 104, y + 76, theme: :white)
    draw_text(_INTL("Name:"),             x + 145, y + 116, align: :center, theme: :white)
    draw_text(memento_name,               x + 145, y + 148, align: :center, theme: :black)
    draw_text(_INTL("Title Conferred:"),  x + 145, y + 190, align: :center, theme: :white)
    draw_text(conferred_title,            x + 145, y + 222, align: :center, theme: :black)
    draw_text(_INTL("View mementos:"),    x + 212, y + 268, align: :center, theme: :white)

    if memento_data
      rank = @pokemon.getMementoRank(memento_data.id)
      draw_text(rank.to_s, x + 240, y + 76, align: :center, theme: :black) if rank > 4
    end
  end

  #---------------------------------------------------------------------------
  # Memento selection overlay drawing.
  #---------------------------------------------------------------------------

  def draw_memento_selection(filter, page, index, switch_index = nil)
    overlay = :memento_overlay
    @sprites[overlay].bitmap.clear
    style = (PluginManager.installed?("BW Summary Screen")) ? 1 : 0
    draw_image(MEMENTO_GRAPHICS_PATH + "overlay", 0, 0,
               512 * style, 0, 512, 384, overlay: overlay)

    page_start = page * MEMENTO_PAGE_SIZE
    page_end = [page_start + MEMENTO_PAGE_SIZE, filter.length].min
    (page_start...page_end).each do |global_index|
      memento_data = GameData::Ribbon.try_get(filter[global_index])
      next if !memento_data
      slot = global_index - page_start
      x = MEMENTO_GRID_X + (MEMENTO_ICON_GAP * (slot % MEMENTO_COLUMNS))
      y = MEMENTO_GRID_Y + (MEMENTO_ICON_GAP * (slot / MEMENTO_COLUMNS))
      icon = memento_data.icon_position
      draw_image(MEMENTO_GRAPHICS_PATH + "mementos", x, y,
                 MEMENTO_ICON_SIZE * (icon % 8),
                 MEMENTO_ICON_SIZE * (icon / 8).floor,
                 MEMENTO_ICON_SIZE, MEMENTO_ICON_SIZE, overlay: overlay)
    end

    active_index = filter.index(@pokemon.memento) if @pokemon.memento
    if active_index && active_index >= page_start && active_index < page_end
      slot = active_index - page_start
      x = MEMENTO_GRID_X + (MEMENTO_ICON_GAP * (slot % MEMENTO_COLUMNS))
      y = MEMENTO_GRID_Y + (MEMENTO_ICON_GAP * (slot / MEMENTO_COLUMNS))
      draw_image(MEMENTO_GRAPHICS_PATH + "cursor", x, y,
                 0, 0, MEMENTO_ICON_SIZE, MEMENTO_ICON_SIZE, overlay: overlay)
    end

    if index >= 0 && page_start + index < filter.length
      x = MEMENTO_GRID_X + (MEMENTO_ICON_GAP * (index % MEMENTO_COLUMNS))
      y = MEMENTO_GRID_Y + (MEMENTO_ICON_GAP * (index / MEMENTO_COLUMNS))
      draw_image(MEMENTO_GRAPHICS_PATH + "cursor", x, y,
                 MEMENTO_ICON_SIZE * style, MEMENTO_ICON_SIZE,
                 MEMENTO_ICON_SIZE, MEMENTO_ICON_SIZE, overlay: overlay)
    end

    if switch_index && switch_index >= page_start && switch_index < page_end
      slot = switch_index - page_start
      x = MEMENTO_GRID_X + (MEMENTO_ICON_GAP * (slot % MEMENTO_COLUMNS))
      y = MEMENTO_GRID_Y + (MEMENTO_ICON_GAP * (slot / MEMENTO_COLUMNS))
      draw_image(MEMENTO_GRAPHICS_PATH + "cursor", x, y,
                 MEMENTO_ICON_SIZE * style, MEMENTO_ICON_SIZE * 2,
                 MEMENTO_ICON_SIZE, MEMENTO_ICON_SIZE, overlay: overlay)
    end

    selected_id = filter[page_start + index]
    selected_data = GameData::Ribbon.try_get(selected_id)
    if selected_data
      draw_image(MEMENTO_GRAPHICS_PATH + "memento_icon", 8, 8,
                 (selected_data.is_mark?) ? 28 : 0, 0, 28, 28, overlay: overlay)
      draw_image(MEMENTO_GRAPHICS_PATH + "memento_active", 36, 226,
                 0, 0, -1, -1, overlay: overlay) if selected_id == @pokemon.memento
      rank = @pokemon.getMementoRank(selected_id)
      if rank < 5
        offset = (rank == 1) ? 44 : (rank == 2) ? 35 : (rank == 3) ? 26 : 17
        rank.times do |i|
          draw_image(MEMENTO_GRAPHICS_PATH + "memento_rank",
                     416 + offset + (18 * i), 226, overlay: overlay)
        end
      else
        draw_image(MEMENTO_GRAPHICS_PATH + "memento_rank", 480, 226, overlay: overlay)
        draw_text(rank.to_s, 476, 224, align: :right, theme: :white, overlay: overlay)
      end
    end

    count_text = (selected_data) ? "#{page_start + index + 1}/#{filter.length}" : ""
    name_text = (selected_data) ? selected_data.name : "---"
    description = (selected_data) ? selected_data.description : ""
    title_text = (selected_data) ? selected_data.title_upcase(@pokemon) : ""
    title_text = (nil_or_empty?(title_text)) ? "---" : _INTL("'{1}'", title_text)

    draw_text(count_text, 210, 12, align: :center, theme: :white, overlay: overlay)
    draw_text(name_text, 256, 224, align: :center, theme: :white, overlay: overlay)
    draw_text(_INTL("Title Conferred:"), 10, 260, theme: :black, overlay: overlay)
    draw_text(title_text, 346, 260, align: :right, theme: :black, overlay: overlay)

    if selected_data
      header = case @memento_filter
               when :ribbon   then _INTL("Ribbon")
               when :mark     then _INTL("Mark")
               when :contest  then _INTL("Contest")
               when :league   then _INTL("League")
               when :frontier then _INTL("Frontier")
               when :memorial then _INTL("Memorial")
               when :gift     then _INTL("Special")
               else                _INTL("Memento")
               end
      draw_text(header, 40, 12, theme: :white, overlay: overlay)
    end
    draw_paragraph_text(description, 10, 292, 494, 3, theme: :black, overlay: overlay)
    @sprites[overlay].visible = true
  end

  #---------------------------------------------------------------------------
  # Memento navigation.
  #---------------------------------------------------------------------------

  def memento_filter_list
    case @memento_filter
    when :rank
      return @pokemon.collapsed_mementos
    when :ribbon, :mark, :contest, :league, :frontier, :memorial, :gift
      return @pokemon.ribbons.select do |ribbon_id|
        data = GameData::Ribbon.try_get(ribbon_id)
        next false if !data
        case @memento_filter
        when :ribbon   then data.is_ribbon?
        when :mark     then data.is_mark?
        when :contest  then data.is_contest_ribbon?
        when :league   then data.is_league_ribbon?
        when :frontier then data.is_frontier_ribbon?
        when :memorial then data.is_memorial_ribbon?
        when :gift     then data.is_gift_ribbon?
        end
      end
    end
    return @pokemon.ribbons.clone
  end

  def navigate_ribbons
    @memento_filter = (Settings::COLLAPSE_RANKED_MEMENTOS) ? :rank : nil
    filter = memento_filter_list
    return if filter.empty?

    page = 0
    index = 0
    active_index = filter.index(@pokemon.memento) if @pokemon.memento
    if active_index
      page = active_index / MEMENTO_PAGE_SIZE
      index = active_index % MEMENTO_PAGE_SIZE
    end
    switch_index = nil

    @sprites[:memento_overlay].visible = true
    begin
      loop do
        draw_memento_selection(filter, page, index, switch_index)
        Graphics.update
        Input.update
        update_visuals

        old_page = page
        old_index = index
        old_switch_index = switch_index
        total = filter.length
        global_index = (page * MEMENTO_PAGE_SIZE) + index

        if Input.repeat?(Input::UP)
          global_index = (global_index - MEMENTO_COLUMNS) % total
        elsif Input.repeat?(Input::DOWN)
          global_index = (global_index + MEMENTO_COLUMNS) % total
        elsif Input.repeat?(Input::LEFT)
          global_index = (global_index - 1) % total
        elsif Input.repeat?(Input::RIGHT)
          global_index = (global_index + 1) % total
        elsif Input.trigger?(Input::JUMPUP)
          page = [page - 1, 0].max
          global_index = page * MEMENTO_PAGE_SIZE
        elsif Input.trigger?(Input::JUMPDOWN)
          max_page = (total - 1) / MEMENTO_PAGE_SIZE
          page = [page + 1, max_page].min
          global_index = page * MEMENTO_PAGE_SIZE
        elsif Input.trigger?(Input::ACTION)
          active_index = filter.index(@pokemon.memento) if @pokemon.memento
          global_index = active_index if active_index
        elsif Input.trigger?(Input::USE)
          if switch_index
            from_id = filter[switch_index]
            to_id = filter[global_index]
            from_position = @pokemon.ribbons.index(from_id)
            to_position = @pokemon.ribbons.index(to_id)
            if from_position && to_position
              @pokemon.ribbons[from_position], @pokemon.ribbons[to_position] =
                @pokemon.ribbons[to_position], @pokemon.ribbons[from_position]
            end
            switch_index = nil
            filter = memento_filter_list
          else
            selected_id = filter[global_index]
            result = show_memento_options(selected_id)
            case result
            when :exit
              break
            when :switch
              switch_index = @pokemon.ribbons.index(selected_id) if selected_id
            when :refresh
              filter = memento_filter_list
              page = 0
              global_index = 0
              switch_index = nil
            end
          end
        elsif Input.trigger?(Input::BACK)
          if switch_index
            pbPlayCancelSE
            switch_index = nil
          else
            pbPlayCloseMenuSE
            break
          end
        end

        if filter.empty?
          break
        end
        max_index = filter.length - 1
        global_index = [[global_index, 0].max, max_index].min
        page = global_index / MEMENTO_PAGE_SIZE
        index = global_index % MEMENTO_PAGE_SIZE

        if page != old_page || index != old_index || switch_index != old_switch_index
          pbPlayCursorSE if switch_index == old_switch_index
        end
      end
    ensure
      @sprites[:memento_overlay].visible = false
    end
  end

  #---------------------------------------------------------------------------
  # Selection menu, filtering and title conferment.
  #---------------------------------------------------------------------------

  def show_memento_options(memento_id)
    ids = []
    commands = []
    if memento_id
      if @memento_filter.nil? && @mode != :in_battle
        ids.push(:move)
        commands.push(_INTL("Move"))
      end
      if @mode != :in_battle
        ids.push(:confer) if !@pokemon.shadowPokemon?
        commands.push(_INTL("Confer title")) if !@pokemon.shadowPokemon?
        ids.push(:remove) if @pokemon.memento
        commands.push(_INTL("Remove title")) if @pokemon.memento
      end
    end
    ids.push(:sort, :cancel)
    commands.push(_INTL("Sort mementos"), _INTL("Cancel"))
    pbPlayDecisionSE
    command = pbShowCommands(commands, 0)
    return nil if command < 0 || command >= ids.length

    case ids[command]
    when :move
      return :switch
    when :confer
      return :exit if confer_memento_title(memento_id)
    when :remove
      if pbConfirmMessage(_INTL("Would you like to remove {1}'s attached memento and conferred title?",
                                @pokemon.name))
        @pokemon.memento = nil
        pbMessage(_INTL("{1}'s memento and any associated titles were removed.", @pokemon.name))
        return :exit
      end
    when :sort
      sort_options = []
      [:rank, :ribbon, :mark, :contest, :league, :frontier, :memorial, :gift].each do |filter_type|
        next if filter_type == @memento_filter
        next if !@pokemon.hasMementoType?(filter_type)
        label = case filter_type
                when :rank     then _INTL("Only highest rank")
                when :ribbon   then _INTL("Only ribbons")
                when :mark     then _INTL("Only marks")
                when :contest  then _INTL("Only contest ribbons")
                when :league   then _INTL("Only league ribbons")
                when :frontier then _INTL("Only frontier ribbons")
                when :memorial then _INTL("Only memorial ribbons")
                when :gift     then _INTL("Only special ribbons")
                end
        sort_options.push([filter_type, label])
      end
      sort_options.push([:all, _INTL("All mementos")])
      sort_options.push([:cancel, _INTL("Cancel")])
      sort_command = pbShowCommands(sort_options.map { |option| option[1] }, 0)
      if sort_command >= 0 && sort_command < sort_options.length - 1
        @memento_filter = (sort_options[sort_command][0] == :all) ? nil : sort_options[sort_command][0]
        return :refresh
      end
    end
    return nil
  end

  def confer_memento_title(memento_id)
    memento_data = GameData::Ribbon.try_get(memento_id)
    return false if !memento_data
    if nil_or_empty?(memento_data.title(@pokemon))
      pbMessage(_INTL("This memento doesn't have an associated title to confer..."))
      return false
    end

    title_choices = [[memento_data.id, memento_data.title(@pokemon)]]
    if @memento_filter == :rank && memento_data.max_rank > 1
      rank_ids = memento_data.prev_ranks.clone
      rank_ids.push(memento_data.id)
      title_choices = []
      seen_titles = []
      rank_ids.each do |rank_id|
        rank_data = GameData::Ribbon.try_get(rank_id)
        next if !rank_data
        title = rank_data.title(@pokemon)
        next if nil_or_empty?(title) || seen_titles.include?(title)
        seen_titles.push(title)
        title_choices.push([rank_data.id, title])
      end
    end

    if title_choices.length > 1
      pbMessage(_INTL("This memento has multiple ranks.\nWhich title should be conferred?"))
      commands = title_choices.map { |choice| GameData::Ribbon.get(choice[0]).title_upcase(@pokemon) }
      commands.push(_INTL("Cancel"))
      command = pbShowCommands(commands, 0)
      return false if command < 0 || command >= title_choices.length
      memento_id = title_choices[command][0]
    end

    if @pokemon.memento == memento_id
      pbMessage(_INTL("{1} has already been conferred with this title...", @pokemon.name))
      if pbConfirmMessage(_INTL("Would you like to remove this attached memento from {1}?", @pokemon.name))
        @pokemon.memento = nil
        pbMessage(_INTL("{1}'s memento and any associated titles were removed.", @pokemon.name))
        return true
      end
    elsif pbConfirmMessage(_INTL("Would you like to attach this memento and confer its title to {1}?",
                                 @pokemon.name))
      @pokemon.memento = memento_id
      pbMessage(_INTL("{1} will now be known as\n{2}!", @pokemon.name, @pokemon.name_title))
      return true
    end
    return false
  end
end
