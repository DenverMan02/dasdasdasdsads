#===============================================================================
# *** Move Reminder Plus ***
# A simple change to Move Relearning that makes consumables be consumed in-screen rather than relying on the NPC being passed Success/Fail.
#===============================================================================

#	call with the following:
#	pbRelearnMoveScreen(pkmn)
	#default essentials call, where pkmn is a defined pokemon.
#	pbRelearnMoveScreen(pkmn,state) 
	#where state is true or false
#	pbRelearnMoveScreen(pkmn,state,:mode) 
	#where state is true or false and :mode is either :normal or :single. 
		#This is a v22 feature - when :normal, you can keep reminding moves infinitely. When :single, you can only do one before the menu exits. 

# HOW TO USE #
# By default, you can the move relearning screen by calling pbRelearnMoveScreen(pkmn). This is still true here, but a second setting is optionally added. pbRelearnMoveScreen(pkmn,state).
	# State can be true or false, or an :ITEM. 
	#By default, and when not included, it is false. When it is false, it will work the same way as normal. Consumables are handled in the NPC event (if at all).
	#When it is true, the consumable will be needed to complete relearning the move. This bypasses the need to have the NPC handle it. 
	#If it is set to an item, e.g. :HEARTSCALE or :RELICCOPPER, it will proceed as if a consumable is required and will use it rather than the one defined below.

module MoveRelearnerPlus

	CONSUMABLE = :HEARTSCALE
		#This is the item consumed by the menu. You can override by passing a different :ITEM as the state value.
	FLIP_STATE = false
		#By default, the consumable will only be used when (pkmn,state) has state set to 'true' or an item. If this is set to true, this behaviour flips. 
			#Items will still work the same way, but now false will require the consumable and true will bypass the need for it. 
			#This can be used to quickly convert your existing NPCs or other plugins that call the default essentials relearner method, without editing that code. 
				#For example: The Gen 9 pack implements 'learn moves from the summary screen' to match the Legends games. Setting FLIP_STATE to true will make that menu require a consumable without editing the plugin.
	SKIP_MESSAGE = true
		#If true, when no consumable is required, the 'Teach x?' message will be skipped.

end

#===============================================================================
# Screen class for handling game logic
#===============================================================================
class Player
	attr_accessor :mr_method
	attr_accessor :mr_item
end


class UI::MoveReminder < UI::BaseScreen
	def initialize(pokemon,state = false, mode = :normal)
		@pokemon = pokemon
		@mode = mode
		$player.mr_method = nil
		$player.mr_item = nil
		$player.mr_item = MoveRelearnerPlus::CONSUMABLE
		$player.mr_method = state
		if state == false
			$player.mr_method = true if MoveRelearnerPlus::FLIP_STATE
		elsif state == true
			$player.mr_method = false if MoveRelearnerPlus::FLIP_STATE
		else
			$player.mr_method = true
			$player.mr_item = state
		end
		generate_move_list
		super()
	end
	
	ACTIONS.add(:learn, {
		:effect => proc { |screen|
		if $player.mr_method == true
			if !$bag.has?($player.mr_item)
				pbMessage(_INTL("You have no {1} to spend!",GameData::Item.get($player.mr_item).name_plural)) if !$bag.has?($player.mr_item) 
				next
			else
				next if !screen.show_confirm_message(_INTL("Teach {1} for 1 {2}?", GameData::Move.get(screen.move).name,GameData::Item.get($player.mr_item).name))
			end
		else
			if !MoveRelearnerPlus::SKIP_MESSAGE
				next if !screen.show_confirm_message(_INTL("Teach {1}?", GameData::Move.get(screen.move).name))
			end
		end
		next if !pbLearnMove(screen.pokemon, screen.move, false, false, screen)
		$stats.moves_taught_by_reminder += 1
		$bag.remove($player.mr_item) if $player.mr_method == true
		if screen.mode == :normal
			screen.refresh_move_list
		else
			screen.end_screen
		end
		}
	})
end

#===============================================================================
#
#===============================================================================
def pbRelearnMoveScreen(pkmn,state = false,mode = :single)
  ret = true
  pbFadeOutIn do
    ret = UI::MoveReminder.new(pkmn,state,mode).main
  end
  return ret
end
