ChariotDevelopMgr = tableEx("ChariotDevelopMgr",ChariotDevelopMgr)
ChariotDevelopMgr.TYPES = {IMPROVE = 1, UPSTAR = 2, INFO = 3}
function ChariotDevelopMgr.Init( )
	ChariotDevelopMgr.dataMgr = nil
	ChariotDevelopMgr.view = nil
	ChariotDevelopMgr.queMgr = require "src.app.chariotDevelop.model.ChariotDevelopNetWorkQue"
end

function ChariotDevelopMgr.Free( )
	ChariotDevelopMgr.dataMgr = nil
	if ChariotDevelopMgr.view then
		ChariotDevelopMgr.view:Destory()
	end
	ChariotDevelopMgr.view = nil
	ChariotDevelopMgr.queMgr.Clear()
	ChariotDevelopMgr.queMgr = nil
end

function ChariotDevelopMgr.Start( vid,type )
	vid = ChariotDevelopMgr.chariotVid or vid
	type = ChariotDevelopMgr.tab_index or type
	ChariotDevelopMgr.dataMgr = require("src.app.chariotDevelop.model.ChariotDevelopData").new()
	ChariotDevelopMgr.view = require("src.app.chariotDevelop.view.ChariotDevelopView").new(vid)
	ChariotDevelopMgr.networkQueue,ChariotDevelopMgr.netId = ChariotDevelopMgr.queMgr.GetNetWorkQue()
	ChariotDevelopMgr.defaultType = type or ChariotDevelopMgr.TYPES.IMPROVE
	ChariotDevelopMgr.LoadView()
	ChariotDevelopMgr.change = 0
	ChariotDevelopMgr.lister_id = ValueModify.AddEventListen(ValueModify.type.player_fight, ChariotDevelopMgr.AddFight)
	ChariotDevelopMgr.fight = ValueModify.GetValue(ValueModify.type.player_fight)
	ChariotDevelopMgr.ClearViewStatue()
end

function ChariotDevelopMgr.Over( )
	if ChariotDevelopMgr.view then
		ChariotDevelopMgr.view:Destory()
	end

	if ChariotDevelopMgr.lister_id then
		ValueModify.RemoveEventListen(ValueModify.type.player_fight, ChariotDevelopMgr.lister_id)
	end
	ChariotDevelopMgr.lister_id = nil
	ChariotDevelopMgr.view = nil
	ChariotDevelopMgr.dataMgr = nil
    --背景音乐
    AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
    ChariotDevelopMgr.networkQueue = ChariotDevelopMgr.queMgr.ClearNetWorkQue()
    ChariotDevelopMgr.netId = -1
end

function ChariotDevelopMgr.LoadView( )
	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = ChariotDevelopMgr.TryToShowView
	ChariotDevelopMgr.dataMgr:LoadListDatas(ChariotDevelopMgr.netId)
end

function ChariotDevelopMgr.TryToShowView( )
	local viewDatas = ChariotDevelopMgr.dataMgr:GetListDatas()
	if viewDatas then
		if #viewDatas < 1 then
			PageMgr.CloseMgr()
			MessageInfo.ShowMsgError("chariot_que_none_limit_tip")
			return
		end
		ChariotDevelopMgr.view:RefreshView(viewDatas,ChariotDevelopMgr.defaultType)
		ChariotDevelopMgr.defaultType = nil
		GuideMgr.CheckShow()
	end
end

function ChariotDevelopMgr.GetListDataByIndex( index )
	return ChariotDevelopMgr.dataMgr:GetListDataByIndex(index)
end


function ChariotDevelopMgr.TryToLoadSubViewInfo( vid,idx  )
	local types = {"lv","star","basic"}
	local requestData = {name = "getPlayerChariotInfo",["vid"] = vid , type = types[idx]}
	ChariotDevelopMgr.dataMgr:SetRequestParams(requestData)

	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = ChariotDevelopMgr.ShowSubView
	ChariotDevelopMgr.dataMgr:LoadPlayerChariotInfo(ChariotDevelopMgr.netId)
end

function ChariotDevelopMgr.ShowSubView(  )
	local datas = ChariotDevelopMgr.dataMgr:GetPlayerChariotInfo()
	if datas then
		local viewDatas = ChariotDevelopMgr.dataMgr:GetListDatas()
		ChariotDevelopMgr.view:RefreshSubView(datas)
		ChariotDevelopMgr.view:RefreshView(viewDatas,nil,true)
	end
end

function ChariotDevelopMgr.TryToReLoadSubViewInfo( )
	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = ChariotDevelopMgr.ShowSubView
	ChariotDevelopMgr.dataMgr:LoadPlayerChariotInfo(ChariotDevelopMgr.netId)
end

function ChariotDevelopMgr.GetCastIdx(  )
	return ChariotDevelopMgr.cast_idx
end

function ChariotDevelopMgr.TryToImprove( vid ,cb )
	local types = {"lv","star"}
	local requestData = {name = "improve",["vid"] = vid}
	local calback = function ( ... )
		ChariotDevelopMgr.LoadView()
		ChariotDevelopMgr.ShowImprove()
		if cb then
			local datas = ChariotDevelopMgr.dataMgr:GetImproveInfo()
			cb(datas)
		end

	end
	ChariotDevelopMgr.dataMgr:SetRequestParams(requestData)
	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = calback
	ChariotDevelopMgr.dataMgr:RequestImprove(ChariotDevelopMgr.netId)
	ChariotDevelopMgr.isWaiting = true
end

function ChariotDevelopMgr.ShowImprove( )
	local datas = ChariotDevelopMgr.dataMgr:GetImproveInfo()
	if datas then
		local _datas = {cur = {att = 0,def = 0,maxHp = 0}, next = {att = 0,def = 0,maxHp = 0}}
	    local attrs = string.split(datas.cur.attribute,";") or {}
	    for i=1,#attrs do
	        if attrs[i]:len() < 1 then
	            break
	        end
	        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
	        attribute_def:SetData(attrs[i])
	        _datas.cur[attribute_def.attribute_type] = tonumber(attribute_def:GetValueString())
	    end

	    local attrs = string.split(datas.next.attribute,";") or {}

	    for i=1,#attrs do
	        if attrs[i]:len() < 1 then
	            break
	        end
	        local attribute_def = (require "src.app.hero.model.AttributeRewardDef").new()
	        attribute_def:SetData(attrs[i])
	        _datas.next[attribute_def.attribute_type] = tonumber(attribute_def:GetValueString())
	    end
	    local magics = datas.magicWeapon
	    local name = nil
	    for i=1,#magics do
	    	local magic = magics[i]
	    	if magic.lv == datas.lv then
	    		name = magic.name
	    		break
	    	end
	    end
		local data = {}
		data.title =  nil
		data.sub_title = Utils.GenerateHtmlStr({datas.name, "new_common", 30}, {"+"..datas.lv, "new_ts2", 30})
		if name then
			data.title = "equip_refine_weapon_activity"
			data.sub_title = Utils.GenerateHtmlStr({string.format(wolf.TranslateMgr:GetInstance():GetText("equip_refine_weapon_activity_name"),name),"new_common",30})
		end
		
		data.att = _datas.next.att - _datas.cur.att
		data.def = _datas.next.def - _datas.cur.def
		data.change = ChariotDevelopMgr.change
		data.maxHp = _datas.next.maxHp - _datas.cur.maxHp
		data.back = function ( ... )
			ChariotDevelopMgr.isWaiting = false
		end
		ChariotDevelopMgr.view:ShowTip(data)
		-- PageMgr.OpenView("src.app.chariotDevelop.view.ChariotTipView",{datas},{"improve"})
		ChariotDevelopMgr.TryToReLoadSubViewInfo()
	end
end

function ChariotDevelopMgr.ShowMasterTipView( info,lv )
	if info then
		PageMgr.OpenView("src.app.chariotDevelop.view.ChariotMasterTipView",{info,lv},{ChariotDevelopMgr.view.panel_master_tip})
		ChariotDevelopMgr.TryToReLoadSubViewInfo()
	end
end

function ChariotDevelopMgr.TryToGetCostChariot( calback )
	local requestData = {name = "getCostChariot",["vid"] = ChariotDevelopMgr.view.chariotVid}
	ChariotDevelopMgr.dataMgr:SetRequestParams(requestData)
	ChariotDevelopMgr.getCostChariotCab = calback
	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = ChariotDevelopMgr.ShowCost
	ChariotDevelopMgr.dataMgr:RequestCostChariot(ChariotDevelopMgr.netId)
end

function ChariotDevelopMgr.ShowCost( )
	local datas = ChariotDevelopMgr.dataMgr:GetCostChariots()
	if datas and #datas > 0 then
		if ChariotDevelopMgr.getCostChariotCab then
			ChariotDevelopMgr.getCostChariotCab(datas)
		end
	else
		ChariotDevelopMgr.getCostChariotCab = nil
		MessageInfo.ShowMsgError("chariot_develop_upstar_cost_limit_tip")
	end
end

function ChariotDevelopMgr.TryToUpStar( vid,bagvids,cb )
	local requestData = {name = "upStar",["vid"] = vid,["bagVids"] = bagvids}
	ChariotDevelopMgr.dataMgr:SetRequestParams(requestData)
	ChariotDevelopMgr.isWaiting = false
	local calback = function ( ... )
		ChariotDevelopMgr.ShowUpStar()
		if cb then
			local datas = ChariotDevelopMgr.dataMgr:GetUpStarInfo()
			cb(datas)
		end
	end
	ChariotDevelopMgr.networkQueue[#ChariotDevelopMgr.networkQueue + 1] = calback
	ChariotDevelopMgr.dataMgr:RequestUpStar(ChariotDevelopMgr.netId)
end

function ChariotDevelopMgr.ShowUpStar( )
	local datas = ChariotDevelopMgr.dataMgr:GetUpStarInfo()
	if datas then
		PageMgr.OpenView("src.app.chariotDevelop.view.ChariotTipView",{datas},{"up_star"})
		ChariotDevelopMgr.LoadView()
		ChariotDevelopMgr.TryToReLoadSubViewInfo()
	end
end

function ChariotDevelopMgr.AddFight( )
	local add = ValueModify.GetValue(ValueModify.type.player_fight) - ChariotDevelopMgr.fight
	if not ChariotDevelopMgr.isWaiting and add > 0 then
		ChariotDevelopMgr.view:ShowFightChange(add)
	else
		ChariotDevelopMgr.change = add
		ChariotDevelopMgr.ShowImprove()
	end
	
	ChariotDevelopMgr.fight = ValueModify.GetValue(ValueModify.type.player_fight)
end

local prayBuyStatue = {free = 0,needCost = 1,unPay = 2,unBuy = 3}
function ChariotDevelopMgr.SetDefaultBuyType( type )
	ChariotDevelopMgr.buyType = type
end

function ChariotDevelopMgr.OpenAccessView( item_datas )
	PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, item_datas,nil,function ( ... )
		ChariotDevelopMgr.SaveViewStatue()
	end))
end

function ChariotDevelopMgr.SaveViewStatue( )
	ChariotDevelopMgr.jump = true
	ChariotDevelopMgr.tab_index = ChariotDevelopMgr.view.tab_index + 1
	ChariotDevelopMgr.chariotVid = ChariotDevelopMgr.view.chariotVid
end

function ChariotDevelopMgr.ClearViewStatue()
	ChariotDevelopMgr.jump = false
	ChariotDevelopMgr.tab_index = nil
	ChariotDevelopMgr.chariotVid = nil
end

function ChariotDevelopMgr.NetWorkDidEnd( net_id )
	print("ChariotDevelopMgr.NetWorkDidEnd")
	print(ChariotDevelopMgr.netId)
	print(net_id)
	if net_id ~= ChariotDevelopMgr.netId then
		return
	end

	if ChariotDevelopMgr.networkQueue[1] then
        local operate = ChariotDevelopMgr.networkQueue[1]
        table.remove(ChariotDevelopMgr.networkQueue,1)
        operate()
    end
end
