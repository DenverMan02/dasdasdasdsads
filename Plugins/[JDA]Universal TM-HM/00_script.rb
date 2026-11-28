#===============================================================================
# *** UNIVERSAL TMs/HMs ***
# This is a simple script that modifies Moves so that Move Learning Methods can be set universally - any code that checks compatible_with_move? in the Pokemon class will be affected. To my knowledge, this is TMs/HMs and Move Tutors, as well as inheriting TM/HM moves from parents in breeding when Settings::BREEDING_CAN_INHERIT_MACHINE_MOVES is enabled.
#To enable this, in the move, add the flag Universal - e.g. Flags = CanProtect,CanMirrorMove,Universal
#===============================================================================

class Pokemon
  def compatible_with_move?(move_id)
    move_data = GameData::Move.try_get(move_id)
    return false if !move_data
	return true if move_data.has_flag?("Universal")
    return true if species_data.tutor_moves.include?(move_data.id)
    return true if getMoveList.any? { |m| m[1] == move_data.id }
    return true if species_data.get_egg_moves.include?(move_data.id)
    return false
  end
end