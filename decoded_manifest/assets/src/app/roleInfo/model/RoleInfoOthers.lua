local RoleInfoOthers = {}

RoleInfoOthers.pushs = {foods = 1,task = 1,team = 1}
RoleInfoOthers.funcs = {music = 1,sounds = 1, saving_mode = 1}

function RoleInfoOthers.LoadInfos( )
	local info_setting = ClientLocalData.UserInfo["push_foods"]

	if not info_setting then
		ClientLocalData.UserInfo.push_foods = RoleInfoOthers.pushs.foods
		ClientLocalData.UserInfo.push_task = RoleInfoOthers.pushs.task
		ClientLocalData.UserInfo.push_team = RoleInfoOthers.pushs.team
		ClientLocalData.UserInfo.setting_music = RoleInfoOthers.funcs.music
		ClientLocalData.UserInfo.setting_sounds = RoleInfoOthers.funcs.sounds
		ClientLocalData.UserInfo.setting_saving_mode = RoleInfoOthers.funcs.saving_mode
		return
	end

	RoleInfoOthers.pushs.foods = ClientLocalData.UserInfo.push_foods
	RoleInfoOthers.pushs.task = ClientLocalData.UserInfo.push_task
	RoleInfoOthers.pushs.team = ClientLocalData.UserInfo.push_team
	RoleInfoOthers.funcs.music = ClientLocalData.UserInfo.setting_music
	RoleInfoOthers.funcs.sounds = ClientLocalData.UserInfo.setting_sounds
	RoleInfoOthers.funcs.saving_mode = ClientLocalData.UserInfo.setting_saving_mode 
end

function RoleInfoOthers.SaveInfo(  )
	ClientLocalData.UserInfo.push_foods = RoleInfoOthers.pushs.foods
	ClientLocalData.UserInfo.push_task = RoleInfoOthers.pushs.task
	ClientLocalData.UserInfo.push_team = RoleInfoOthers.pushs.team
	ClientLocalData.UserInfo.setting_music = RoleInfoOthers.funcs.music
	ClientLocalData.UserInfo.setting_sounds = RoleInfoOthers.funcs.sounds
	ClientLocalData.UserInfo.setting_saving_mode = RoleInfoOthers.funcs.saving_mode

	ClientLocalData.SaveUserInfo()
end

return RoleInfoOthers
