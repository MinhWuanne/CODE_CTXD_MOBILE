GemMgr = tableEx("GemMgr", GemMgr)

GemMgr.GemItemStatus = {
	NONE = 0,
	HAVE = 1,
	DRESS = 2,
}

GemMgr.TAB_INDEX = {
	ATTR  = 0,
	MERGE = 1,
}

GemMgr.STONE_LV_ATTRS = {}

function GemMgr.Init()
end

function GemMgr.Free()
end

function GemMgr.Alloc()
	GemMgr.layout 	= nil
	GemMgr.ui_root = nil
	GemMgr.ui_expGem = nil
	GemMgr.gemView = nil
	--
	GemMgr.gemEquipListCtrl = nil
	GemMgr.gemListCtrl 		= nil
	GemMgr.gemInfoCtrl 		= nil
end

function GemMgr.Start(heroVid, bagVid, equipPos, gemPos)
	GemMgr.Alloc()
	GemMgr.layout = Utils.GetUI("Data/Art/Layout/gem.layout")
	GemMgr.ui_root = wolf.UnitUIMgr:GetUINode(GemMgr.layout, "layout/root")
    GemMgr.ui_expGem = wolf.UnitUIMgr:GetUINode(GemMgr.layout, "layout_exp_gem/root")
	--
	GemMgr.gemEquipListCtrl = require("src.app.gem.ctrl.GemEquipListCtrl").new()
	GemMgr.gemEquipListCtrl:Start()
	GemMgr.gemListCtrl = require("src.app.gem.ctrl.GemListCtrl").new()
	GemMgr.gemListCtrl:Start()
	GemMgr.gemInfoCtrl = require("src.app.gem.ctrl.GemInfoCtrl").new()
	GemMgr.gemInfoCtrl:Start()
	--
	GemMgr.ShowGemView(heroVid, bagVid, equipPos, gemPos)
end

function GemMgr.Over()
	GemMgr.gemEquipListCtrl:Over()
	GemMgr.gemListCtrl:Over()
	GemMgr.gemInfoCtrl:Over()
	--
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/gem.layout")
    GemMgr.Alloc()
end

function GemMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/gem.layout")
    GemMgr.Alloc()
end

function GemMgr.ShowGemView(heroVid, bagVid, equipPos, gemPos)
    GemMgr.gemView = require("src.app.gem.view.GemView").new(GemMgr.ui_root)
    GemMgr.gemView:Start(heroVid, bagVid, equipPos, gemPos)
    UITitle.SetTitle("GemMgr", "gem.layout", 0, "title_gem")
end



-------------------------------------------------------------

-- 获得可穿戴的宝石列表
function GemMgr.GemCanLoadStones(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local gemTypeList = recv_data.data.typeInfo
        	local gemList = {}
        	for _, info in ipairs(recv_data.data.gemstones) do
        		local gemInfoDef = require("src.app.gem.data.GemInfo").new()
        		gemInfoDef:SetData(info)
        		if not gemList[gemInfoDef.stoneId] then
        			gemList[gemInfoDef.stoneId] = {}
        			for _, typeInfo in ipairs(gemTypeList) do
        				if typeInfo.stoneId == gemInfoDef.stoneId then
        					typeInfo.quality = gemInfoDef.itemInfo.quality
        					typeInfo.type = gemInfoDef.itemInfo.type
        					break
        				end
        			end
        		end
        		table.insert(gemList[gemInfoDef.stoneId], gemInfoDef)
        	end
        	--
        	if callback then
        		callback(gemTypeList, gemList)
        	end
        end
    end
    Network.Send_A("gem@getCanLoadStones", {}, Recv)
end

-- 穿宝石
function GemMgr.DressStone(heroVid, equipVid, stoneVid, pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	--
        	if callback then
        		callback()
        	end
        end
    end
    Network.Send_A("gem@loadStone", {heroVid = heroVid, equipVid = equipVid, stoneVid = stoneVid, pos = pos}, Recv)
end

function GemMgr.UnLoadGem(heroVid, equipVid, pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	--
        	if callback then
        		callback()
        	end
        end
    end
    Network.Send_A("gem@unloadStone", {heroVid = heroVid, equipVid = equipVid, pos = pos}, Recv)	
end

function GemMgr.UpgradeGem(heroVid, stoneVid, selectVids, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	--
        	if callback then
        		callback(recv_data.data)
        	end
        end
    end
    Network.Send_A("gem@upLvStone", {heroVid = heroVid, stoneVid = stoneVid, bagVids = table.concat(selectVids, ",")}, Recv)	
end

-- 获得升级的宝石列表
function GemMgr.GemUpgradeStonesList(stoneId, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            if not recv_data.data.gemstones[1] then
                MessageInfo.ShowMsgError("gem_info_11")
                return
            end

        	local gemList = {}
        	for _, info in ipairs(recv_data.data.gemstones) do
        		local gemInfoDef = require("src.app.gem.data.GemInfo").new()
        		gemInfoDef:SetData(info)
        		table.insert(gemList, gemInfoDef)
        	end
        	--
        	if callback then
        		callback(gemList)
        	end
        end
    end
    Network.Send_A("gem@getSameTypeStones", {stoneId = stoneId}, Recv)
end

-- 获得升级的宝石列表
function GemMgr.GetStoneLvInfo(stoneId, callback)
    if GemMgr.STONE_LV_ATTRS[stoneId] then
        if callback then
            callback(GemMgr.STONE_LV_ATTRS[stoneId])
        end
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local stoneAttrs = {}
                for _, info in ipairs(recv_data.data.attrs) do
                    local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                    attrDef:SetData(info.delta)
                    stoneAttrs[info.lv] = attrDef
                end
                GemMgr.STONE_LV_ATTRS[stoneId] = stoneAttrs
                --
                if callback then
                    callback(GemMgr.STONE_LV_ATTRS[stoneId])
                end
            end
        end
        Network.Send_A("gem@getStoneLvInfo", {stoneId = stoneId}, Recv)
    end
end

-- 获得宝石信息
function GemMgr.GetStoneInfo(bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            --
            if callback then
                callback(recv_data.data)
            end
        end
    end
    Network.Send_A("gem@getStoneInfo", {bagVid = bagVid}, Recv)
end