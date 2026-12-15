ChariotQueMgr = tableEx("ChariotQueMgr",ChariotQueMgr)

function ChariotQueMgr.Init( )
	ChariotQueMgr.dataMgr = nil
	ChariotQueMgr.view = nil
	ChariotQueMgr.queMgr = require "src.app.chariotQue.model.ChariotQueNetWorkQue"
end

function ChariotQueMgr.Free( )
	ChariotQueMgr.dataMgr = nil
	if ChariotQueMgr.view then
		ChariotQueMgr.view:Destory()
	end
	ChariotQueMgr.view = nil
	ChariotQueMgr.queMgr.Clear()
	ChariotQueMgr.queMgr = nil
end

function ChariotQueMgr.Start( )
	ChariotQueMgr.dataMgr = require("src.app.chariotQue.model.ChariotQueData").new()
	ChariotQueMgr.view = require("src.app.chariotQue.view.ChariotQueView").new()
	ChariotQueMgr.networkQueue,ChariotQueMgr.netId = ChariotQueMgr.queMgr.GetNetWorkQue()
	UITitle.SetTitle("ChariotQueMgr","chariot_queue.layout",0,"chariot")
	ChariotQueMgr.LoadView()
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
end

function ChariotQueMgr.Over( )
	if ChariotQueMgr.view then
		ChariotQueMgr.view:Destory()
	end
	ChariotQueMgr.view = nil
	ChariotQueMgr.dataMgr = nil
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
    ChariotQueMgr.networkQueue = ChariotQueMgr.queMgr.ClearNetWorkQue()
    ChariotQueMgr.netId = -1
end

function ChariotQueMgr.LoadView( )
	ChariotQueMgr.networkQueue[#ChariotQueMgr.networkQueue + 1] = ChariotQueMgr.TryToShowView
	ChariotQueMgr.dataMgr:LoadListDatas(ChariotQueMgr.netId)
end

function ChariotQueMgr.TryToShowView( )
	local viewDatas = ChariotQueMgr.dataMgr:GetListDatas()
	if viewDatas then

		ChariotQueMgr.view:RefreshView(viewDatas)
		GuideMgr.CheckShow()
	end
end

function ChariotQueMgr.GetDataByIdx( idx )
	return ChariotQueMgr.dataMgr:GetListDataByIndex(idx)
end

function ChariotQueMgr.TryToRecruit( id )
	local requestData = {name = "chariotRecruit", chariotId = id}
	ChariotQueMgr.dataMgr:SetRequestParams(requestData)
	ChariotQueMgr.networkQueue[#ChariotQueMgr.networkQueue + 1] = ChariotQueMgr.Recruit
	ChariotQueMgr.dataMgr:RequestChariotRecruit(ChariotQueMgr.netId)
end

function ChariotQueMgr.Recruit( )
	local succ = ChariotQueMgr.dataMgr:IsRecruitSucc()
	if succ then
		PageMgr.OpenView("src.app.chariotDevelop.view.ChariotTipView",{succ},{"recruit"})
		ChariotQueMgr.LoadView()
	end
end

function ChariotQueMgr.EneterDevelopByVid( vid )
	PageMgr.OpenMgr("ChariotDevelopMgr",{vid})
end

function ChariotQueMgr.NetWorkDidEnd( net_id )
	if net_id ~= ChariotQueMgr.netId then
		return
	end
	if ChariotQueMgr.networkQueue[1] then
        local operate = ChariotQueMgr.networkQueue[1]
        table.remove(ChariotQueMgr.networkQueue,1)
        operate()
    end
end
