#===============================================================================
# *** FERAL TAMER - CONVERT SCREEN - UNDERLYING CODE ***
# Remove this file if you don't want to use Conversion, or it is incompatible with another plugin! Notes on making it compatible are below:
#===============================================================================

#THIS CODE CAN BE VERY INCOMPATIBLE WITH OTHER CODE. It just inserts simple calls into the defaults, so please take the below as a replicable thing (i.e. if you install a plugin that also impacts these items, you just need to make sure the same things happen at the same time).

#START OF INCOMPATIBLE CODE - TWO SECTIONS IN pbStartBattleSendOut, ONE SECTION IN pbSendOut
class Battle
  def pbStartBattleFirstMessage
	@convertscanned = [] 		#NEW FERAL TAMER LINE OF CODE
    if wildBattle?
      foeParty = pbParty(1)
      case foeParty.length
      when 1
        pbDisplayPaused(_INTL("Oh! A wild {1} appeared!", foeParty[0].name))
      when 2
        pbDisplayPaused(_INTL("Oh! A wild {1} and {2} appeared!", foeParty[0].name,
                              foeParty[1].name))
      when 3
        pbDisplayPaused(_INTL("Oh! A wild {1}, {2} and {3} appeared!", foeParty[0].name,
                              foeParty[1].name, foeParty[2].name))
      end
	ftConvertWildGet(foeParty) if (FeralTamerConfig::CONVERT_STYLE == 0 || FeralTamerConfig::CONVERT_STYLE == 2) 		#NEW FERAL TAMER LINE OF CODE
    else   
      case @opponent.length
      when 1
        pbDisplayPaused(_INTL("You are challenged by {1}!", @opponent[0].full_name))
      when 2
        pbDisplayPaused(_INTL("You are challenged by {1} and {2}!", @opponent[0].full_name,
                              @opponent[1].full_name))
      when 3
        pbDisplayPaused(_INTL("You are challenged by {1}, {2} and {3}!",
                              @opponent[0].full_name, @opponent[1].full_name, @opponent[2].full_name))
      end
    end
  end
  
  def pbSendOut(sendOuts, startBattle = false)
    sendOuts.each { |b| @peer.pbOnEnteringBattle(self, @battlers[b[0]], b[1]) }
    @visuals.pbSendOutBattlers(sendOuts, startBattle)
    sendOuts.each do |b|
      @visuals.pbResetCommandsIndex(b[0])
	  ftConvertCheck(@battlers[b[0]],1) 		#NEW FERAL TAMER LINE OF CODE
      pbSetSeen(@battlers[b[0]])
      @usedInBattle[b[0] & 1][b[0] / 2] = true
    end
  end

##END OF INCOMPATIBLE CODE
end