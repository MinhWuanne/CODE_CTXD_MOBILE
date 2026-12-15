--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getSimplePlayerInfo = {sign = "player@getSimplePlayerInfo",params = nil}--玩家信息
requestInfos.revertArmies = {sign = "player@revertArmies",params = nil}--修改昵称
requestInfos.changePlayerName = {sign = "changePlayerName",params = {playerName = ""}}--修改昵称
requestInfos.getRandomName = {sign = "getRandomName",params = nil}--随机名字
requestInfos.getAllHerosPic = {sign = "hero@getAllHerosPic",params = nil}--获得所有玩家头像
requestInfos.changePlayerPic = {sign = "changePlayerPic",params = {pic = ""}}--修改玩家头像
requestInfos.getBlackList = {sign = "player@getBlackList",params = nil}--获得黑名单
requestInfos.removeBlackList = {sign = "player@removeBlackList",params = {playerId_black = 0}}--从黑名单中删除
requestInfos.addBlackList = {sign = "player@addBlackList",params = {playerId_black = 0}}--添加到黑名单中
-- requestInfos.getArmyChain = {sign = "changePlayerName",params = {type = 0}}--
requestInfos.getGameAnnouncement = {sign = "gm@getGameAnnouncement",params = nil}--获取公告
requestInfos.useGiftCode = {sign = "useGiftCode",params = {productId = LoginFileServer.product_id, giftCode = ""}}--获取礼品码

--头像框
requestInfos.getAllHeadframes = {sign = "getHeadframes",params = nil}--获得所有玩家头像框
requestInfos.changeHeadframe = {sign = "changeHeadframe",params = {id = 0}}--修改玩家头像框

local RoleInfoDatas = class("RoleInfoDatas")

function RoleInfoDatas:ctor()
	self.ListDatas = nil

	self.prayData = {isFree = false,diamond = 0,pray = {}}

	self.rewardDatas = nil
	self.pics = nil
	self.headframes = nil
end

function RoleInfoDatas:SetRequestParams( params )

	if type(params) == "table" then

		local target = requestInfos[params.name]
		local param = target.params
		params.name = nil
		for k,v in pairs(params) do
			param[k] = v
		end
	end
end

function RoleInfoDatas:GetLoadPlayerInfo( )
	
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetPlayerInfo(recv_data.data)
		else
			self.info_player = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end
	print("getSimplePlayerInfo")
	Network.Send_A(requestInfos.getSimplePlayerInfo.sign,requestInfos.getSimplePlayerInfo.params,recv)
end

function RoleInfoDatas:SetPlayerInfo( info )
	self.info_player = info
end

function RoleInfoDatas:RevertArmies( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.revertArmies = true
		else
			print(recv_data.data.msg)
		end
		RoleInfoMgr.NetWorkDidOver()
	end
	self.revertArmies = false
	Network.Send_A(requestInfos.revertArmies.sign,requestInfos.revertArmies.params,recv)
end

function RoleInfoDatas:GetRevertArmies( )
	return self.revertArmies
end

function RoleInfoDatas:ChangePlayerName( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetPlayerName(RoleInfoMgr.nickName)
		else
			self.is_change_succ = false
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.changePlayerName.sign,requestInfos.changePlayerName.params,recv)
end

function RoleInfoDatas:SetPlayerName( name )
	ValueModify.ModifyValue(ValueModify.type.player_name,name)
	self.is_change_succ = true
end

function RoleInfoDatas:LoadRandomName(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetTempName(recv_data.data.name)
		else
			self.ListDatas = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getRandomName.sign,requestInfos.getRandomName.params,recv)
end

function RoleInfoDatas:SetTempName( name )
	self.temp_name = name
end

function RoleInfoDatas:UseCodes(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetCodeRewards(recv_data.data.rewardList)
		else
			self.rewards = nil
		end

		RoleInfoMgr.NetWorkDidOver()
	end
	print("RoleInfoDatas:useGiftCode")
	print(requestInfos.useGiftCode.params)
	Network.Send_A(requestInfos.useGiftCode.sign,requestInfos.useGiftCode.params,recv)
end

function RoleInfoDatas:SetCodeRewards( rewards )
	self.rewards = rewards
end

function RoleInfoDatas:GetCodeRewards( )
	return self.rewards
end

function RoleInfoDatas:GetAllRolePic(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then

			self.pics = recv_data.data.list
            -- 加入第三方的头像，并排序
            if SdkMgr.LoginMsg ~= nil and SdkMgr.LoginMsg.headimgurl ~= nil and SdkMgr.LoginMsg.headimgurl ~= "" then
                local pic   = {}
                pic.armyId  = 99
                pic.pic     = SdkMgr.LoginMsg.headimgurl
                pic.name    = "第三方头像"
                pic.recruit = true
                table.insert(self.pics, pic)
                table.sort(self.pics,  function(a, b) return a.armyId > b.armyId end)
            end
		else
			self.pics = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getAllHerosPic.sign,requestInfos.getAllHerosPic.params,recv)
end

function RoleInfoDatas:ChangeHeroPic( pic )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			ValueModify.ModifyValue(ValueModify.type.player_pic, pic)
		else
			self.is_change_succ = false
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end
	print("RoleInfoDatas:ChangeHeroPic")
	print(requestInfos.changePlayerPic.params)
	Network.Send_A(requestInfos.changePlayerPic.sign,requestInfos.changePlayerPic.params,recv)
end

function RoleInfoDatas:LoadBlackList(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetBlackList(recv_data.data)
		else
			self.list_black = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getBlackList.sign,requestInfos.getBlackList.params,recv)
end

function RoleInfoDatas:SetBlackList( list )
	self.list_black = list
end

function RoleInfoDatas:RemoveBlackList(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.remove = true
		else
			
		end

		RoleInfoMgr.NetWorkDidOver()
	end
	self.remove = false
	Network.Send_A(requestInfos.removeBlackList.sign,requestInfos.removeBlackList.params,recv)
end

function RoleInfoDatas:DeleteBlackListMember(  )
	-- body
end

function RoleInfoDatas:AddBlackList(  )
	-- body 
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetPlayerInfo(recv_data.data)
		else
			self.ListDatas = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.addBlackList.sign,requestInfos.addBlackList.params,recv)
end

function RoleInfoDatas:InsertBlackListMember( )
	-- body
end

function RoleInfoDatas:LoadAnnoucement( )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self:SetAnnouncement(recv_data.data)
		else
			self.announcement = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getGameAnnouncement.sign,requestInfos.getGameAnnouncement.params,recv)
end

function RoleInfoDatas:SetAnnouncement( announcement )
	self.announcement = announcement
end

function RoleInfoDatas:GetAnnouncement( )
	return self.announcement
end

function RoleInfoDatas:GetAllRoleHeadframe(  )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			self.headframes = recv_data.data.headframeList
			local default = {
				id = 0,
				headframe = "hf_default",
				recruit = true,
			}
			table.insert(self.headframes, 1, default)
		else
			self.pics = nil
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end

	Network.Send_A(requestInfos.getAllHeadframes.sign, requestInfos.getAllHeadframes.params, recv)
end

function RoleInfoDatas:ChangeHeadframe( headframe )
	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		print(recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			ValueModify.ModifyValue(ValueModify.type.headframe, headframe)
			self.is_change_succ = true
		else
			self.is_change_succ = false
			print(recv_data.data.msg)
		end

		RoleInfoMgr.NetWorkDidOver()
	end
	Network.Send_A(requestInfos.changeHeadframe.sign, requestInfos.changeHeadframe.params, recv)
end

return RoleInfoDatas
