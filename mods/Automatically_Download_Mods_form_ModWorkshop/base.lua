local Mod_Package_List = {
	"58069",	--NIKKE Battle Announcer Pack 1
	"58842",	--NIKKE Battle Announcer Pack 2
	"59782",	--NIKKE Battle Announcer Pack 3
}

local ThisModIds = Idstring(tostring(ModPath)):key()

local __Name = function(__id)
	return "T_"..Idstring(tostring(__id).."::"..ThisModIds):key()
end

if _G[__Name(1)] then
	return
end
_G[__Name(1)] = true

DelayedCalls:Add(__Name("delay run"), 3, function()
	pcall(function()
		if not managers.modworkshop then
			return
		end
		local is_running = false
		local download_this_mod = function(this_mod_id)
			local has_mod = managers.modworkshop:is_mod_installed(this_mod_id)
			if not has_mod then
				pcall(ModWorkshop.download_mod, ModWorkshop, this_mod_id, function() end, function()
					local this_mods_path = Application:nice_path(os.getenv("LOCALAPPDATA")..'/PAYDAY 2/modworkshop_mods/', true)..this_mod_id
					this_mods_path = Application:nice_path(this_mods_path.."/", true)
					if file.DirectoryExists(this_mods_path) then
						local this_txt = Application:nice_path(this_mods_path, true).."battle_announcers_identity_card.txt"
						local s_res, s_ans = pcall(io.open, this_txt, "w+")
						if s_res and s_ans then
							s_ans:write(os.date('%Y-%m-%d %H:%M:%S'))
							s_ans:close()
						end
						ModWorkshop:get_mod(this_mod_id, function(mws_res, mws_mod_data)
							if tostring(mws_res) == "success" and type(mws_mod_data) == "table" then
								local this_mod_txt = Application:nice_path(this_mods_path, true).."mod.txt"
								local this_mod_txt_data = {
									["name"] = tostring(mws_mod_data.name or " "),
									["author"] = tostring(mws_mod_data.user_name or " "),
									["description"] = tostring(mws_mod_data.short_desc or " "),
									["contact"] = tostring("https://modworkshop.net/mod/"..mws_mod_data.id or " "),
									["version"] = tostring(mws_mod_data.bumped_at or " "),
									["priority"] = 100,
									["dependencies"] = {
										["Battle Announcers"] = "https://drnewbie.github.io/Mess/Update/BattleAnnouncersGitHubUpdate.zip"
									}
								}
								pcall(os.remove, this_mod_txt)
								pcall(io.save_as_json, this_mod_txt_data, this_mod_txt)
								managers.modworkshop:reload_installed_mods_map()
							end
						end, function()
							--??
						end)
					end
				end)
				return true
			end
			return false
		end
		local those_mod_ids = Mod_Package_List
		local run_main_function = __Name(2)
		_G[run_main_function] = function()
			local is_run = false
			if not is_running then
				for _, this_mod_id in pairs(those_mod_ids) do
					is_running = true
					is_run = download_this_mod(this_mod_id)
					is_running = false
					if is_run then
						break
					end
				end
			end
			if is_run then
				DelayedCalls:Add(__Name("delay run again"), 3, function()
					_G[run_main_function]()
				end)
			else
				managers.modworkshop:_check_start_download()
			end
			return
		end
		_G[run_main_function]()
	end)
end)