#===============================================================================
# *** EGGS PLUS ***
# Simple expansion of Egg visuals. 
# Will show in the following priority: Species_Form, Species, Flag, Type, Generic.
#===============================================================================

class EggsPlusSettings
	FLAGS = ["Legendary","UltraBeast"]
		#Will check species' flags for any of the above. If present, the first it finds will show the Pokemon's egg as the file FLAG_Name.
	USE_SECOND_TYPE = [:TAILOW,:SWELLOW,:SWABLU,:STARLY,:STARAVIA,:STARAPTOR]
		#Uses the second type of the above Pokemon, not the first - most useful for types like Flying where many are primary-type normal, for example. Obviously, don't put Pokemon with only one type in here!!
end

module GameData
  class Species
  
      def self.check_egg_graphic_file(path, species, form = 0, gender = 0, shiny = false, shadow = false, suffix = "")
      subfolder = "Eggs"
      try_subfolder = sprintf("%s/", subfolder)
      try_species = species
      try_form    = (form > 0) ? sprintf("_%d", form) : ""
      try_gender  = (gender == 1) ? "_female" : ""
      try_shadow  = (shadow) ? "_shadow" : ""
      factors = []
      factors.push([4, sprintf("%s shiny/", subfolder), try_subfolder]) if shiny
      factors.push([3, try_shadow, ""]) if shadow
      factors.push([2, try_gender, ""]) if gender == 1
      factors.push([1, try_form, ""]) if form > 0
      factors.push([0, try_species, "000"])
      # Go through each combination of parameters in turn to find an existing sprite
      (2**factors.length).times do |i|
        # Set try_ parameters for this combination
        factors.each_with_index do |factor, index|
          value = ((i / (2**index)).even?) ? factor[1] : factor[2]
          case factor[0]
          when 0 then try_species   = value
          when 1 then try_form      = value
          when 2 then try_gender    = value
          when 3 then try_shadow    = value
          when 4 then try_subfolder = value   # Shininess
          end
        end
        # Look for a graphic matching this combination's parameters
        try_species_text = try_species
        ret = pbResolveBitmap(sprintf("%s%s%s%s%s%s%s", path, try_subfolder,
                                      try_species_text, try_form, try_gender, try_shadow, suffix))
        return ret if ret
		species_data = self.get_species_form(species, form)
		return nil if species_data.nil?
		path = _INTL(path + "Eggs/")
		ret = nil
		flag = nil
		EggsPlusSettings::FLAGS.each do |i|
			flag = i if species_data.has_flag?(i)
			break if flag
		end
		type = species_data.types[0]
		EggsPlusSettings::USE_SECOND_TYPE.each do |i|
			type = species_data.types[1] if species_data.id == i
		end
		if ret == nil && form > 0
			ret = pbResolveBitmap(sprintf("%s%s_%d%s", path, species_data.species, form, suffix)) if pbResolveBitmap(sprintf("%s%s_%d%s", path, species_data.species, form, suffix))
		end
		if ret == nil
			ret = pbResolveBitmap(sprintf("%s%s%s", path, species_data.species, suffix)) if pbResolveBitmap(sprintf("%s%s%s", path, species_data.species, suffix))
		end
		if ret == nil && flag != nil
			ret = pbResolveBitmap(_INTL(path+"FLAG_"+flag+suffix)) if pbResolveBitmap(_INTL(path+"FLAG_"+flag+suffix))
		end
		if ret == nil 
			ret = pbResolveBitmap(_INTL(path+"TYPE_"+type.to_s.upcase+suffix)) if pbResolveBitmap(_INTL(path+"TYPE_"+type.to_s.upcase+suffix))
		end
		if ret == nil 
			ret = pbResolveBitmap(_INTL(path+"000"+suffix)) if pbResolveBitmap(_INTL(path+"000"+suffix))
		end
		return ret if ret
      end
      return nil
    end
  end
end