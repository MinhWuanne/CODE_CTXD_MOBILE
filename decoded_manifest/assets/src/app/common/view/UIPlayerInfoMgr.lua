--[[
	相关的请求的协议信息
]]
local requestInfos = {}
requestInfos.getLineUpInfo = {sign = "player@getLineUpInfo",params = {playerId  = 0}}
requestInfos.getCrossLineUpInfo = {sign = "player@getCrossLineUpInfo",params = {uniqueId = 0, serverId = 0}}

local function TimeOut( )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local function OpenPlayerInfoView( datas )
    PageMgr.OpenView("src.app.common.view.UIPlayerInfoView", Common.Pack(datas))
end

local UIPlayerInfoViewMgr = UIPlayerInfoViewMgr or {}

function UIPlayerInfoViewMgr.TryToGetPlayerInfo( playerId )

	if not playerId or playerId == 0 then
		MessageInfo.ShowMsgNormal("player_error_tip")
		return
	end


	local recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		-- Utils.DebugLog("PlayerRank",recv_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			OpenPlayerInfoView(recv_data.data)
		else
			-- Utils.DebugLog("PlayerRank",recv_data.data.msg)
		end
	end
	requestInfos.getLineUpInfo.params.playerId = tonumber(playerId)
	local ret = Network.Send_A_2(requestInfos.getLineUpInfo.sign,requestInfos.getLineUpInfo.params,recv,TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

function UIPlayerInfoViewMgr.GetCrossPlayerInfo(uniqueId, serverId)
	local Recv = function ( evt_data )
		local recv_data = Network.RecvEvt(evt_data)
		if UserDefine.MsgRecvOK == recv_data.state then
			OpenPlayerInfoView(recv_data.data)
		else
		end
	end
	requestInfos.getCrossLineUpInfo.params.uniqueId = uniqueId
	requestInfos.getCrossLineUpInfo.params.serverId = serverId
	local ret = Network.Send_A_2(requestInfos.getCrossLineUpInfo.sign, requestInfos.getCrossLineUpInfo.params, Recv, TimeOut)
	if ret == -1 then
		TimeOut()
	end
end

return UIPlayerInfoViewMgr