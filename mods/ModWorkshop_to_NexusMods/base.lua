local ThisModPath = ModPath

local __Name = function(__id)
	return "T_"..Idstring(tostring(__id).."::"..ThisModPath):key()
end

Hooks:Add("MenuManagerOnOpenMenu", __Name(1), function()
	if io.file_is_readable(ThisModPath.."/Nexus_Mods_Logo.dds") then
		pcall(DB.create_entry, DB, 
			Idstring("texture"), 
			Idstring("guis/textures/pd2/mws/no_preview"), 
			ThisModPath.."/Nexus_Mods_Logo.dds"
		)
	end
	if managers.localization then
		pcall(managers.localization.add_localized_strings, managers.localization, {
			["menu_mws"] = "Nexus Mods",
			["menu_mws_title"] = "Nexus Mods"
		})
	end
end)

Hooks:OverrideFunction(ModWorkshopModItem, "visit_page", function(self)
	pcall(managers.network.account.overlay_activate, managers.network.account, "url", "https://google.com/search?q=site%3Anexusmods.com+%22payday2%22+%22"..tostring(self._data.name).."%22")
end)