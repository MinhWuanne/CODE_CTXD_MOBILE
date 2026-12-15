RoleInfoMgr = tableEx("RoleInfoMgr",RoleInfoMgr)
RoleInfoMgr.viewTypes = {None = 0, Info = 1, Setting = 2}
RoleInfoMgr.others = require "src.app.roleInfo.model.RoleInfoOthers"
RoleInfoMgr.pushMgr = require "src.app.roleInfo.model.PushMgr"
function RoleInfoMgr.Init()
	RoleInfoMgr.pushMgr.Init()
	RoleInfoMgr.operationQueue = {}
	RoleInfoMgr.others.LoadInfos()
	RoleInfoMgr.SettingOthers()
end

function RoleInfoMgr.Free()
	RoleInfoMgr.operationQueue = nil
	RoleInfoMgr.pushMgr.Free()
end


function RoleInfoMgr.Transform( num )
	num = tonumber(num)

	if num == 1 then
		return true
	else
		return false
	end
end

function RoleInfoMgr.SettingOthers()
	local value = RoleInfoMgr.Transform(RoleInfoMgr.others.funcs.music)
	RoleInfoMgr.SetMusic(value)

	value = RoleInfoMgr.Transform(RoleInfoMgr.others.funcs.sounds)
	RoleInfoMgr.SetSounds(value)

	value = RoleInfoMgr.Transform(RoleInfoMgr.others.funcs.saving_mode)
	RoleInfoMgr.SetSavingMode(value)

	--推送相关
	for k,v in pairs(RoleInfoMgr.others.pushs) do
		RoleInfoMgr.SetPushValueByKey(k,v)
	end
	RoleInfoMgr.pushMgr.SetGeTuiEnable(true)
end


function RoleInfoMgr.SynchronizePush( time )
	print("RoleInfoMgr.SynchronizePush")
	RoleInfoMgr.pushMgr.config.SynchronizeTime(time)
	RoleInfoMgr.login_time = time
	RoleInfoMgr.login_clock = os.clock()
	--重置推送
	for k,v in pairs(RoleInfoMgr.others.pushs) do
		if v then
			RoleInfoMgr.SetPushValueByKey(k,false)
		end
		RoleInfoMgr.SetPushValueByKey(k,v)
	end
	RoleInfoMgr.pushMgr.config.SynchronizeTime(nil)
end

function RoleInfoMgr.Start( target_view )
    -- RoleInfoView.Start()
    target_view = target_view or "playerinfo"
    -- target_view = "playerinfo"
    RoleInfoMgr.view = require("src.app.roleInfo.view.RoleInfoView").new()
    RoleInfoMgr.view:Start()
    RoleInfoMgr.dataMgr = require("src.app.roleInfo.model.RoleInfoDatas").new()
    RoleInfoMgr.view.tab_index = -1
    MainUI.SetUIVisible(false)

    local func = nil

    if target_view == "playerinfo" then
    	
    elseif target_view == "changename" then
    	func = function ( ... )
    		RoleInfoMgr.ShowNickNamePanel()
    	end
    end
    RoleInfoMgr.LoadPlayInfo(func)
end

function RoleInfoMgr.Over()
	print("RoleInfoMgr.Over")
    
    -- RoleInfoView.Over()
    if RoleInfoMgr.view then
    	RoleInfoMgr.view:Over()
    	RoleInfoMgr.view = nil
    end
    if RoleInfoMgr.head_view then
    	RoleInfoMgr.head_view = nil
    end
    RoleInfoMgr.operationQueue = {}
    MainUI.SetUIVisible(true)
end

function RoleInfoMgr.LoadPlayInfo( callback )
	
	local cb = function ( ... )
		RoleInfoMgr.ShowRoleInfoView()
		if callback then
			local info_player = RoleInfoMgr.dataMgr.info_player
			if info_player then
				callback()
			end
		end
	end

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = cb
	RoleInfoMgr.dataMgr:GetLoadPlayerInfo() 
end

function RoleInfoMgr.ShowRoleInfoView()
	local info_player = RoleInfoMgr.dataMgr.info_player
	if info_player then
		RoleInfoMgr.view:Show()
	end
end

function RoleInfoMgr.TryToRevertArmiesTime()

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = RoleInfoMgr.RevertArmiesTime
	RoleInfoMgr.dataMgr:RevertArmies() 
end

function RoleInfoMgr.RevertArmiesTime()
	local is_suc = RoleInfoMgr.dataMgr:GetRevertArmies()
	if is_suc then
		MessageInfo.ShowMsgError("role_info_reset_suc_tip")
		RoleInfoMgr.LoadPlayInfo()
	end
end

function RoleInfoMgr.SwitchViewByType( type )
	RoleInfoMgr.viewType = type
end

function RoleInfoMgr.CloseMainView(  )
	if RoleInfoMgr.view and not RoleInfoMgr.view.isChange then
		RoleInfoMgr.view.layout_main = nil
		print("BackPage!")
		PageMgr.CloseMgr()
	end
end

--头像

function RoleInfoMgr.ShowHeadView()
	if not RoleInfoMgr.head_view then
    	RoleInfoMgr.head_view = require("src/app/roleInfo/view/ResetRoleHeadView").new()
	end
    RoleInfoMgr.head_view:Start(RoleInfoMgr.view.layout_headview)
end

function RoleInfoMgr.requestHeadViewData(type, callback)
	if type == 1 then
		RoleInfoMgr.TryToShowAvatarPanel(callback)
	elseif type == 2 then
		RoleInfoMgr.TryToShowHeadframePanel(callback)
	end
end

function RoleInfoMgr.TryToShowAvatarPanel(callback)
	if RoleInfoMgr.dataMgr.pics and #RoleInfoMgr.dataMgr.pics > 0 then
		callback()
	else
		local params = {}
		params.name = "changePlayerName"
		params.playerName = RoleInfoMgr.nickName
		RoleInfoMgr.dataMgr:SetRequestParams(params)

		RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = callback
		RoleInfoMgr.dataMgr:GetAllRolePic() 
	end
end

function RoleInfoMgr.TryToChangeAvatar( pic , callback)

	if pic == RoleInfoMgr.dataMgr.info_player.playerPic then
		return
	end

	local params = {}
	params.name = "changePlayerPic"
	params.pic = pic
	RoleInfoMgr.dataMgr:SetRequestParams(params)

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = callback
	RoleInfoMgr.dataMgr:ChangeHeroPic(pic) 
end


--头像框
function RoleInfoMgr.TryToShowHeadframePanel(callback)
	if RoleInfoMgr.dataMgr.headframes and #RoleInfoMgr.dataMgr.headframes > 0 then
		callback()
	else
		RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = callback
		RoleInfoMgr.dataMgr:GetAllRoleHeadframe() 
	end
end

function RoleInfoMgr.TryToChangeHeadframe(data, callback)
	if data.headframe == RoleInfoMgr.dataMgr.info_player.headframe then
		return
	end

	local params = {}
	params.name = "changeHeadframe"
	params.id = data.id
	RoleInfoMgr.dataMgr:SetRequestParams(params)

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = callback
	RoleInfoMgr.dataMgr:ChangeHeadframe(data.headframe) 
end

--昵称
function RoleInfoMgr.ShowNickNamePanel(  )
	RoleInfoMgr.view:ShowNickname()
end

function RoleInfoMgr.TryToChangeNickName(  ) 
	print("TryToChangeNickName")

	if not ProductLine.enableSendMsg then
		MessageInfo.ShowMsgError("SendMsgTips3")
		return
	end

	local params = {}
	params.name = "changePlayerName"
	params.playerName = RoleInfoMgr.nickName
	RoleInfoMgr.dataMgr:SetRequestParams(params)

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = RoleInfoMgr.ChangeNickName
	RoleInfoMgr.dataMgr:ChangePlayerName() 
end

function RoleInfoMgr.ChangeNickName(  )
	print("ChangeNickName")
	print(RoleInfoMgr.dataMgr.is_change_succ)
	if RoleInfoMgr.dataMgr.is_change_succ then
		RoleInfoMgr.view:HideNickname()
		RoleInfoMgr.view:ShowMainLayout( )
		RoleInfoMgr.dataMgr.is_change_succ = false
	end
end

function RoleInfoMgr.TryToGetRandomName( callback )
	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = function ( ... )
		RoleInfoMgr.GetRandomName(callback)
	end
	RoleInfoMgr.dataMgr:LoadRandomName()
end

function RoleInfoMgr.GetRandomName( callback )
	if RoleInfoMgr.dataMgr.temp_name then
		callback(RoleInfoMgr.dataMgr.temp_name)
	end
end

--爵位说明
function RoleInfoMgr.ShowKnighthoodView(  )
	
end

--礼品码
function RoleInfoMgr.TryToGetCodeRewards( )
	local params = {}
	params.name = "useGiftCode"
	params.giftCode = RoleInfoMgr.code or ""
	params.giftCode = string.upper(params.giftCode)
	RoleInfoMgr.dataMgr:SetRequestParams(params)

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = RoleInfoMgr.GetCodeRewards
	RoleInfoMgr.dataMgr:UseCodes() 
end

function RoleInfoMgr.GetCodeRewards( )
	local rewards = RoleInfoMgr.dataMgr:GetCodeRewards()
	if rewards then
		Utils.ShowRewards(rewards)
		RoleInfoMgr.giftCode = nil
	end
end


function RoleInfoMgr.ShowAddiction( )
	RoleInfoMgr.isJump = true
	RoleInfoMgr.view:ShowAddiction()
end

--bug
function RoleInfoMgr.ShowBugPanel(  )
	RoleInfoMgr.view:ShowBug()
end

function RoleInfoMgr.TryToReportBug( texts )
	RoleInfoMgr.ReportBug(texts)
end

function RoleInfoMgr.ReportBug( texts )
	RoleInfoMgr.view:AddBugMessage(texts)
end

--push
function RoleInfoMgr.ShowPushPanel( )
	-- body
end

--黑名单
function RoleInfoMgr.LoadBlackList( )
	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = RoleInfoMgr.ShowBlackList
	RoleInfoMgr.dataMgr:LoadBlackList() 
end

function RoleInfoMgr.ShowBlackList( )
	
	if RoleInfoMgr.dataMgr.list_black then
		RoleInfoMgr.view:ShowBlacklist(RoleInfoMgr.dataMgr.list_black.blackList)
	end

end

function RoleInfoMgr.DeleteMemberInBlackList( member,idx )
	local params = {}
	params.name = "removeBlackList"
	params.playerId_black = member
	RoleInfoMgr.dataMgr:SetRequestParams(params)

	RoleInfoMgr.operationQueue[#RoleInfoMgr.operationQueue + 1] = RoleInfoMgr.DeleteSucc
	RoleInfoMgr.dataMgr:RemoveBlackList() 
end

function RoleInfoMgr.DeleteSucc( )
	local removed = RoleInfoMgr.dataMgr.remove
	if removed then
		MessageInfo.ShowMsgError("role_black_list_remove_tip")
		RoleInfoMgr.dataMgr.remove = false
		RoleInfoMgr.LoadBlackList()
	end
end

function RoleInfoMgr.AddMemberInBlackList( member )
	-- body
end

function RoleInfoMgr.InsertSucc( )
	-- body
end

function RoleInfoMgr.SetPushValueByKey( key, value )
	local push_func = nil
	if value then
		value = 1
		push_func = RoleInfoMgr.pushMgr.BegainPush
	else
		value = 0
		push_func = RoleInfoMgr.pushMgr.StopPush
	end
	print("RoleInfoMgr.SetPushValueByKey")
	print(key)
	print(value)
	RoleInfoMgr.others.pushs[key] = value
	RoleInfoMgr.others.SaveInfo()
	push_func(key)
end

--setting
function RoleInfoMgr.SetMusic( valid )
	AudioMgr.MusicOn(valid)
	if valid then
		valid = 1
	else
		valid = 0
	end
	RoleInfoMgr.others.funcs.music = valid
	RoleInfoMgr.others.SaveInfo()
end

function RoleInfoMgr.SetSounds( valid )
	AudioMgr.SoundOn(valid)
	if valid then
		valid = 1
	else
		valid = 0
	end
	RoleInfoMgr.others.funcs.sounds = valid
	RoleInfoMgr.others.SaveInfo()
end

function RoleInfoMgr.SetSavingMode( valid )
	if valid then
		valid = 1
	else
		valid = 0
	end
	RoleInfoMgr.others.funcs.SavingMode = valid
	RoleInfoMgr.others.SaveInfo()
end

function RoleInfoMgr.ShowServer(  )
	
end

function RoleInfoMgr.TryToShowProclamation()
	if ProductLine.useEfun == true then
		SdkMgr.CallAddWall(true,function()end)
    else
    	PageMgr.OpenView("src.app.login.view.LoginAnnouncement", Common.Pack(RoleInfoMgr.proclamation.announcement, RoleInfoMgr.proclamation.title, nil))
    end
end

function RoleInfoMgr.ShowProclamation(  )
	local proclamation = RoleInfoMgr.dataMgr:GetAnnouncement()
	if proclamation then
		Utils.ShowProclamation( proclamation )
	end
end

--loginout
function RoleInfoMgr.LoginOut(  )
	SdkMgr.CallSubmitData("exitServer")
	--
	SdkMgr.CallLoginOut()	
end

function RoleInfoMgr.NetWorkDidOver()
	if RoleInfoMgr.operationQueue[1] then
		local cal = RoleInfoMgr.operationQueue[1]
		cal()
		table.remove(RoleInfoMgr.operationQueue,1)
	end 
end
