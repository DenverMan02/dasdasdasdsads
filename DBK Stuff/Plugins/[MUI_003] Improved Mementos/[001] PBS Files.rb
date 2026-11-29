#===============================================================================
# PBS compiler integration.
#===============================================================================
# Validates ranked ribbons and loads title strings for the Mementos UI.
# Trainer PBS size/memento attributes are intentionally excluded from this
# focused Essentials v22 Summary-page port.
#-------------------------------------------------------------------------------
module Compiler
  alias improved_mementos_validate_all_compiled_ribbons validate_all_compiled_ribbons
  def validate_all_compiled_ribbons
    improved_mementos_validate_all_compiled_ribbons
    titles = []
    GameData::Ribbon.each do |memento|
      memento.prev_ranks.each do |previous_id|
        next if GameData::Ribbon.exists?(previous_id)
        raise _INTL("'{1}' is not a defined memento ({2}, PreviousRanks).",
                    previous_id.to_s, memento.id) + "\n" + FileLineData.linereport
      end
      titles.push(memento.real_title)
    end
    MessageTypes.setMessagesAsHash(MessageTypes::MEMENTO_TITLES, titles)
  end
end
