local __Name = function(__id)
	return "K_"..Idstring(tostring(__id).."::".."Sandbox Dependency Friends Lobby Only"):key()
end

if _G[__Name(1)] then return end

_G[__Name(1)] = true

local AABlock_set_attributes = NetworkMatchMakingSTEAM.set_attributes
function NetworkMatchMakingSTEAM:set_attributes(settings, ...)
	if settings.numbers[3] == 1 then
		settings.numbers[3] = 2
	end
	AABlock_set_attributes(self, settings, ...)
end

local AABlock_search_lobby = NetworkMatchMakingSTEAM.search_lobby
function NetworkMatchMakingSTEAM:search_lobby(friends_only, ...)
	AABlock_search_lobby(self, true, ...)
end

local AABlock_is_server_ok = NetworkMatchMakingSTEAM.is_server_ok
function NetworkMatchMakingSTEAM:is_server_ok(friends_only, ...)
	return AABlock_is_server_ok(self, true, ...)
end

Hooks:PostHook(NetworkMatchMakingSTEAM, "load_user_filters", __Name("NetworkMatchMakingSTEAM::load_user_filters"), function()
	Global.game_settings.search_friends_only = true
end)

Hooks:OverrideFunction(NetworkMatchMakingSTEAM, "search_friends_only", function()
	return true
end)