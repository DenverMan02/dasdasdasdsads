#===============================================================================
# Title display in battle messages.
#===============================================================================

class Battle
  def pbMementoJoinNames(names)
    return "" if names.empty?
    return names[0] if names.length == 1
    return _INTL("{1} and {2}", names[0], names[1]) if names.length == 2
    return _INTL("{1}, and {2}", names[0...-1].join(", "), names[-1])
  end

  # Show titled wild Pokémon when the encounter begins.
  def pbStartBattleFirstMessage
    if wildBattle?
      names = pbParty(1).map { |pkmn| pkmn.name_title }
      pbDisplayPaused(_INTL("Oh! A wild {1} appeared!", pbMementoJoinNames(names))) if !names.empty?
    else
      names = @opponent.map { |trainer| trainer.full_name }
      case names.length
      when 1
        pbDisplayPaused(_INTL("You are challenged by {1}!", names[0]))
      when 2
        pbDisplayPaused(_INTL("You are challenged by {1} and {2}!", names[0], names[1]))
      when 3
        pbDisplayPaused(_INTL("You are challenged by {1}, {2} and {3}!", names[0], names[1], names[2]))
      end
    end
  end

  # Show titles in the normal send-out message without replacing v22's send-out flow.
  def pbStartBattleSendOutMessageSingle(sendOuts, side, trainer_index)
    trainers = (side == 0) ? @player : @opponent
    trainer = trainers[trainer_index]
    sent_out_indices = sendOuts[side][trainer_index]
    return "" if sent_out_indices.empty?
    names = sent_out_indices.map { |index| @battlers[index].name_title }
    if side == 0 && trainer_index == 0
      return _INTL("Go! {1}!", pbMementoJoinNames(names))
    end
    return _INTL("{1} sent out {2}!", trainer.full_name, pbMementoJoinNames(names))
  end

  # Show a title when a Pokémon is switched in during battle.
  def pbMessagesOnReplace(idxBattler, idxParty)
    party = pbParty(idxBattler)
    new_pkmn_name = party[idxParty].name_title
    if party[idxParty].ability == :ILLUSION && !pbCheckGlobalAbility(:NEUTRALIZINGGAS)
      new_index = pbLastInTeam(idxBattler)
      new_pkmn_name = party[new_index].name_title if new_index >= 0 && new_index != idxParty
    end
    if pbOwnedByPlayer?(idxBattler)
      opposing = @battlers[idxBattler].pbDirectOpposing
      if opposing.fainted? || opposing.hp == opposing.totalhp
        pbDisplayBrief(_INTL("You're in charge, {1}!", new_pkmn_name))
      elsif opposing.hp >= opposing.totalhp / 2
        pbDisplayBrief(_INTL("Go for it, {1}!", new_pkmn_name))
      elsif opposing.hp >= opposing.totalhp / 4
        pbDisplayBrief(_INTL("Just a little more! Hang in there, {1}!", new_pkmn_name))
      else
        pbDisplayBrief(_INTL("Your opponent's weak! Get 'em, {1}!", new_pkmn_name))
      end
    else
      owner = pbGetOwnerFromBattlerIndex(idxBattler)
      pbDisplayBrief(_INTL("{1} sent out {2}!", owner.full_name, new_pkmn_name))
    end
  end
end

# Titles account for Illusion by using the Pokémon currently being displayed.
class Battle::Battler
  def name_title(withColor = true)
    return displayPokemon.name_title(withColor)
  end
end

#===============================================================================
# Memento emblem animation using Essentials v22's Battle::Visuals animation API.
#===============================================================================

class Battle::Visuals::Animation::BattlerMemento < Battle::Visuals::Animation
  ICON_SIZE = 78

  def initialize(sprites, viewport, battler_index)
    @battler_index = battler_index
    super(sprites, viewport)
  end

  def createProcesses
    battler_sprite = @sprites["pokemon_#{@battler_index}"]
    return if !battler_sprite || !battler_sprite.pkmn
    memento = GameData::Ribbon.try_get(battler_sprite.pkmn.memento)
    return if !memento

    x, y = Battle::Visuals.pbBattlerPosition(@battler_index, battler_sprite.sideSize)
    picture = addNewSprite(x, y, Settings::MEMENTOS_GRAPHICS_PATH + "mementos",
                           PictureOrigin::CENTER)
    sprite = @pictureSprites.last
    src_x = ICON_SIZE * (memento.icon_position % 8)
    src_y = ICON_SIZE * (memento.icon_position / 8).floor
    sprite.src_rect.x = src_x
    sprite.src_rect.y = src_y
    sprite.src_rect.width = ICON_SIZE
    sprite.src_rect.height = ICON_SIZE
    picture.setSrc(0, src_x, src_y)
    picture.setSrcSize(0, ICON_SIZE, ICON_SIZE)
    picture.setVisible(0, true)
    picture.setXY(0, x, y - 105)
    picture.setZ(0, battler_sprite.z + 1)
    picture.setOpacity(0, 0)
    picture.moveOpacity(0, 4, 255)
    picture.moveXY(0, 16, x, y - 165)
    picture.moveOpacity(12, 8, 0)
  end
end

# Preserve Essentials' complete send-out and shiny animation, then display
# the Memento emblem for each Pokémon that has a conferred title.
class Battle::Visuals
  alias improved_mementos_pbSendOutBattlers pbSendOutBattlers
  def pbSendOutBattlers(sendOuts, startBattle = false)
    result = improved_mementos_pbSendOutBattlers(sendOuts, startBattle)
    return result if sendOuts.empty?
    return result if @battle.rules && @battle.rules[:no_battle_animations]

    animations = []
    begin
      sendOuts.each do |entry|
        battler_index = entry[0]
        battler_sprite = @sprites["pokemon_#{battler_index}"]
        next if !battler_sprite || !battler_sprite.pkmn || !battler_sprite.pkmn.memento
        animation = Animation::BattlerMemento.new(@sprites, @viewport, battler_index)
        if animation.empty?
          animation.dispose
          next
        end
        animations.push(animation)
      end
      if !animations.empty?
        loop do
          animations.each { |animation| animation.update }
          pbUpdate
          break if animations.all? { |animation| animation.animDone? }
        end
      end
    ensure
      animations.each { |animation| animation.dispose }
    end
    return result
  end
end
