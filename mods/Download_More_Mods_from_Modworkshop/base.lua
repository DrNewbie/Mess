local ThisModPath = ModPath

local ThisModIds = Idstring(tostring(ThisModPath)):key()

local ToCreateFolderZip = ThisModPath.."/create_folder.zip"

local __Name = function(__id)
	return "T_"..Idstring(tostring(__id).."::"..ThisModIds):key()
end

if _G[__Name(1)] then
	return
end
_G[__Name(1)] = true

DelayedCalls:Add(__Name("delay run"), 1, function()
	pcall(function()
		if ModWorkshopBaseModsPage then
			table.insert(ModWorkshopBaseModsPage.MOD_TYPES, "blt")
		end
		
		if ModWorkshopManager then
			local install_main_function = function()
				local this_mods_path = Application:nice_path(os.getenv("LOCALAPPDATA")..'/PAYDAY 2/', true)..'modworkshop_mods'
				local move_folder_to = Application:nice_path(Application:base_path()..'/mods/', true)
				if not file.DirectoryExists(this_mods_path) then
					log("NO FOUND - OFFICAL PAYDAY 2 MODS FOLDER:", this_mods_path)
					return
				end
				if not file.DirectoryExists(move_folder_to) then
					log("NO FOUND - SUPERBLT PAYDAY 2 MODS FOLDER:", move_folder_to)
					return
				end
				local __sub_folder = file.GetDirectories(this_mods_path) or {}
				for _, folder_name in pairs(__sub_folder) do
					local this_sub_mod_path = this_mods_path.."/"..folder_name
					local this_sub_mod_move_to = move_folder_to.."/"..folder_name
					local mod_txt_path = this_sub_mod_path.."/mod.txt"
					local supermod_xml_path = this_sub_mod_path.."/supermod.xml"
					local beard_mod_path = this_sub_mod_path.."/main.xml"
					local is_check_okay = false
					if io.file_is_readable(mod_txt_path) then
						local __res, __data = pcall(io.load_as_json, mod_txt_path, mod_txt_path)
						if __res and type(__data) == "table" then
							log("FOUND MOD: ", utf8.to_upper(tostring(__data.name)))
							is_check_okay = true
						end
					end
					if io.file_is_readable(supermod_xml_path) then
						local this_node = SystemFS:parse_xml(supermod_xml_path)
						if this_node and type(this_node) == "userdata" then
							log("FOUND MOD: ", utf8.to_upper(tostring(this_node:parameter("name"))))
							is_check_okay = true
						end
					end
					if io.file_is_readable(beard_mod_path) then
						local this_node = SystemFS:parse_xml(beard_mod_path)
						if this_node and type(this_node) == "userdata" then
							log("FOUND MOD: ", utf8.to_upper(tostring(this_node:parameter("name"))))
							is_check_okay = true
						end
					end
					if is_check_okay then
						this_sub_mod_path = Application:nice_path(this_sub_mod_path)
						this_sub_mod_move_to = Application:nice_path(this_sub_mod_move_to)
						
						pcall(unzip, ToCreateFolderZip, this_sub_mod_move_to)
						
						local __res, __ans = file.MoveDirectory(this_sub_mod_path, this_sub_mod_move_to)
						if __res then
							log("INSTALL MOD COMPLETE:", this_sub_mod_move_to)
						end
					end
				end
				return
			end
			local uninstall_main_function = function(mod_id)
				local uninstall_move_folder_to = Application:nice_path(Application:base_path()..'/mods/'..mod_id)
				if not file.DirectoryExists(uninstall_move_folder_to) then
					log("NO FOUND - THIS PAYDAY 2 MOD FOLDER - MOD ID:", mod_id)
					return
				end
				local p_res, p_ans = pcall(io.remove_directory_and_files, uninstall_move_folder_to)
				if not p_res or not p_ans then
					os.execute('RD /S /Q "'.. uninstall_move_folder_to ..'"')
				end				
				log("REMOVE MOD COMPLETE:", uninstall_move_folder_to)
				return true
			end
			Hooks:PostHook(ModWorkshopManager, "_check_start_download", __Name("_check_start_download"), function(self)
				if not self or self._downloading or #self._downloads_queue ~= 0 then
					return
				end
				pcall(install_main_function)
			end)
			Hooks:PostHook(ModWorkshopManager, "remove_mod", __Name("remove_mod"), function(self, mod_id)
				pcall(uninstall_main_function, mod_id)
			end)
		end
	end)
end)