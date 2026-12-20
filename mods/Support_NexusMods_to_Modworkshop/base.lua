local ThisModPath = ModPath

local ThisModIds = Idstring(tostring(ThisModPath)):key()

local __Name = function(__id)
	return "T_"..Idstring(tostring(__id).."::"..ThisModIds):key()
end

DelayedCalls:Add(__Name("delay run"), 0.15, function()
	local run_each_one = function(them, this_d)
		local game_scoped_id = tostring(string.match(this_d.mod_page_url, 'https://www.nexusmods.com/payday2/mods/(%d+)'))
		local this_mod = {
			id = -1,
			name = this_d.name,
			user_name = this_d.author,
			category_name = "unknown",
			tags = nil,
			views = 0,
			downloads = 0,
			likes = 0,
			bumped_at = nil,
			texture = nil
		}
		
		local basepath = Application:base_path().."//"
		local this_mod_texture = __Name(this_d.picture_url)
		local this_texture_file_path = ThisModPath.."/"..this_mod_texture
		local img2dds = Application:nice_path(ThisModPath..'img2dds/', true) .. "img2dds.exe"
		local picpath = Application:nice_path(basepath .. this_texture_file_path, false)
		local ddspath = Application:nice_path(basepath .. this_texture_file_path..".dds", false)
		
		local this_dds = io.open(this_texture_file_path..".dds", "rb")
		if this_dds then
			this_mod.texture = this_dds:read("*all")
			this_dds:close()
			DB:create_entry(
				Idstring("texture"), 
				Idstring(this_mod_texture), 
				this_texture_file_path..".dds"
			)
		else
			local this_picture_url = string.gsub(this_d.picture_url, 'images', 'images/thumbnails')
			pcall(dohttpreq, this_picture_url, function(this_data)
				if this_data then
					local this_texture = io.open(this_texture_file_path, "wb+")
					if this_texture then
						this_texture:write(this_data)
						this_texture:close()								
						os.execute(tostring(string.format('DEL "%s" & %s -c "%s" "%s" & DEL "%s"', ddspath, img2dds, picpath, ddspath, picpath)))
					end
				end
			end)
		end
		
		local canvas = them._mods_grid:canvas()
		
		local item = them._mods_grid:add_item(ModWorkshopModItem:new(canvas, this_mod, them), true)
		
		item.visit_page = function()
			managers.network.account:overlay_activate("url", tostring(this_d.mod_page_url))
		end
		them.install_current_mod = function()
			managers.network.account:overlay_activate("url", tostring(this_d.mod_page_url))
		end
		
		item:set_thumbnail(this_mod_texture)
		them._mod_items[this_d.name] = item
		them._pagination_holder:set_options(table.collect(table.range(1, them.MODS_LIMIT), function(val)
			return {
				text = val .. " / " .. them.MODS_LIMIT,
				value = val
			}
		end))
		them._pagination_holder:set_index(them._page, true)
	end
	local main_function = function(them, this_data_json)
		local get_mods_success = false
		for this_i, this_d in pairs(this_data_json) do
			if type(this_d.name) == "string" and type(this_d.mod_page_url) == "string" then
				get_mods_success = true
				pcall(run_each_one, them, this_d)
				--pcall(log, 'pcall(run_each_one, them, this_d)')
			end
		end
		if not get_mods_success then
			--pcall(log, 'if not get_mods_success then')
			them:_on_mods_error()
		end
		return
	end
	Hooks:OverrideFunction(ModWorkshopBrowseModsPage, "search_mods", function(self, keep_page)
		if keep_page ~= true then
			self._page = 1
		end
		self._mods_grid:clear()
		self._loading:show()
		
		pcall(dohttpreq, "https://api.nexusmods.com/v3/games/payday2/trending-mods", function(this_data)
			if type(this_data) ~= "string" then
				--pcall(log, 'if type(this_data) ~= "string" then')
				self:_on_mods_error()
				return
			end
			if not self._panel or not alive(self._panel) then
				--pcall(log, 'if not self._panel or not alive(self._panel) then')
				self:_on_mods_error()
				return
			end
			self._mods_grid:clear()
			self._loading:hide()			
			self._mod_items = {}
			
			local this_res, this_data_json = pcall(json.decode, this_data)
			
			if not this_res or type(this_data_json) ~= "table" or type(this_data_json.data) ~= "table" or type(this_data_json.data.mods) ~= "table" then
				--pcall(log, 'if not this_res or type(this_data_json) ~= "table" or type(this_data_json.data) ~= "table" or type(this_data_json.data.mods) ~= "table" then')
				self:_on_mods_error()
				return
			end
			
			this_data_json = this_data_json.data.mods
			
			pcall(main_function, self, this_data_json)
		end)
	end)
end)