TreasureHallMgr = tableEx("TreasureHallMgr", TreasureHallMgr)

function TreasureHallMgr.Init()
end

function TreasureHallMgr.Free()
end

function TreasureHallMgr.Alloc()
	TreasureHallMgr.layout_root = nil
	TreasureHallMgr.ui_root = nil
	TreasureHallMgr.hallView = nil
	TreasureHallMgr.hallInfoCtrl = nil
	--
	TreasureHallMgr.attrActivateList = {}
end

function TreasureHallMgr.Start()
	TreasureHallMgr.Alloc()
	--
	TreasureHallMgr.layout_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/treasure_hall.layout")
	TreasureHallMgr.ui_root = wolf.UnitUIMgr:GetUINode(TreasureHallMgr.layout_root, "layout/root")
	--
    TreasureHallMgr.hallInfoCtrl = require("src.app.treasureHall.ctrl.TreasureHallCtrl").new()
    TreasureHallMgr.hallInfoCtrl:Start()
    --
    TreasureHallMgr.ShowHallView()
end

function TreasureHallMgr.Over()
	TreasureHallMgr.hallView:Over()
	TreasureHallMgr.hallInfoCtrl:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/treasure_hall.layout")
	TreasureHallMgr.Alloc()
end

function TreasureHallMgr.ShowHallView()
	TreasureHallMgr.hallView = require("src.app.treasureHall.view.TreasureHallView").new(TreasureHallMgr.ui_root)
	TreasureHallMgr.hallView:Start()
    UITitle.SetTitle("TreasureHallMgr", "treasure_hall.layout", 0, "title_treasureHall")
end

------------------------------------------------------------------------------------------

-- 激活珍宝
function TreasureHallMgr.ActivateTreaure(group, id, callback)
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	TreasureHallMgr.hallInfoCtrl:SetHallInfoActivated(group, id)
        	if callback then
        		callback()
        	end
        end
	end
	Network.Send_A("precious@activate", {preciousId = id}, Recv)
end

function TreasureHallMgr.GetAttrRewards(reset, callback)
	if not reset and 0 ~= #TreasureHallMgr.attrActivateList then
    	if callback then
    		callback(TreasureHallMgr.attrActivateList)
    	end
	else
		local function Recv(evt_data)
	        local recv_data = Network.RecvEvt(evt_data)
	        if UserDefine.MsgRecvOK == recv_data.state then
	        	TreasureHallMgr.attrActivateList = TreasureHallMgr.GetRewards(recv_data.data)
	        	if callback then
	        		callback(TreasureHallMgr.attrActivateList)
	        	end
	        end
		end
		Network.Send_A("precious@getDeltaRewards", {}, Recv)
	end
end

function TreasureHallMgr.GetRewards(rewards)
	local _t1 = TreasureHallMgr.DisposeRewards(rewards.runtimeAttr) -- .."runtime,phantom,att,0,80;;".."runtime,terrain2,extraDamage,1,150;;".."runtime,phantom,att,0,80;;"
	local _t2 = TreasureHallMgr.DisposeRewards(rewards.dynamicAttr) -- ..rewards.dynamicAttr
	local _t3 = TreasureHallMgr.DisposeRewards(rewards.reward) 		-- .."extraDamage,1,150;;".."att,1,20;;".."extraDamage,1,150;;"

	return table.mergeArray(_t1, table.mergeArray(_t2, _t3))
end

function TreasureHallMgr.DisposeRewards(reward)
	local _tKey, _tAttrStr = {}, {}
	for _, attr in ipairs(string.split(reward, ";")) do
		local _t = string.split(attr, ",")
		local val = tonumber(_t[#_t])
		_t[#_t] = nil
		if not _tKey[table.concat(_t, ",")] then
			_tKey[table.concat(_t, ",")] = val
		else
			_tKey[table.concat(_t, ",")] = _tKey[table.concat(_t, ",")] + val
		end
	end
	--
	for key, val in pairs(_tKey) do
		local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(key .. "," .. val)
		table.insert(_tAttrStr, attrDef:GetNameString()..attrDef:GetValueString())
	end
	return _tAttrStr
end