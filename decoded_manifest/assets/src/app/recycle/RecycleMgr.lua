RecycleMgr = tableEx("RecycleMgr", RecycleMgr)

RecycleMgr.SHOW_TAB = {
    SOLIDER = 0,
    SOUL = 1,
    Item = 2,
    AWAKECHIP = 3,
    TREASURE = 4,
    TREASURECHIP = 5,
    TREASURECLEAR = 6, --宝物重生
    EQUIP = 7,
    CHARIOT = 8,
    CHARIOTCHIP = 9,
    HEROSTAR = 10,
    REIN    = 11,
    DecoChip = 12, -- 分解
    Deco = 13,     -- 重生
}

function RecycleMgr.Init()
end

function RecycleMgr.Free()
end

function RecycleMgr.Alloc()
	RecycleMgr.layout_root = nil
	RecycleMgr.recycleView = nil
	RecycleMgr.ui_sel_hero = nil

	RecycleMgr.heroCtrl  = nil
	RecycleMgr.equipCtrl = nil
	RecycleMgr.previewCtrl = nil
	RecycleMgr.treasureListCtrl = nil
    RecycleMgr.soulListCtrl = nil
    RecycleMgr.chariotCtrl = nil
    RecycleMgr.chariotListCtrl = nil
    RecycleMgr.heroStarCtrl = nil
    RecycleMgr.decosChipCtrl = nil
    RecycleMgr.decosRebornCtrl = nil
	RecycleMgr.ui_rule = nil
    RecycleMgr.ui_soul = nil
    RecycleMgr.ui_equip = nil
    RecycleMgr.ui_item = nil
    RecycleMgr.ui_chariot = nil
    --
    RecycleMgr.SHOW_TAB = {
    SOLIDER = 0,
    SOUL = 1,
    Item = 2,
    AWAKECHIP = 3,
    TREASURE = 4,
    TREASURECHIP = 5,
    EQUIP = 6,
    CHARIOT = 7,
    CHARIOTCHIP = 8,
    HEROSTAR = 9,
    REIN    = 10,
    DecoChip = 11, -- 分解
    Deco = 12,     -- 重生
    TREASURECLEAR = 13, --宝物重生
}
end

function RecycleMgr.Start(tab_idx)

    if type(tab_idx) == "string" then
        tab_idx = RecycleMgr.SHOW_TAB[tab_idx]
    end

    RecycleMgr.Alloc()
    RecycleMgr.layout_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/recycle.layout")

    RecycleMgr.ui_recycle = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "recycle_root/root")    
    RecycleMgr.ui_sel_hero = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_select_hero/root")
    RecycleMgr.ui_sel_treasure = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_select_treasure/root")
    RecycleMgr.ui_preview = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_preview/root")
    RecycleMgr.ui_rule = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_rule/root")
    RecycleMgr.ui_soul = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_sel_soul/root")
    RecycleMgr.ui_awake = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_sel_awake_chip/root")
    RecycleMgr.ui_equip = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_sel_equip/root")
    RecycleMgr.ui_chariot = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_sel_chariot_chip/root")
    RecycleMgr.ui_item = wolf.UnitUIMgr:GetUINode(RecycleMgr.layout_root, "layout_sel_item/root")
    --
    RecycleMgr.ui_recycle:Hide()
    RecycleMgr.ui_sel_hero:Hide()
    RecycleMgr.ui_preview:Hide()
    RecycleMgr.ui_sel_treasure:Hide()
    RecycleMgr.ui_rule:Hide()
    RecycleMgr.ui_soul:Hide()
    RecycleMgr.ui_equip:Hide()
    RecycleMgr.ui_item:Hide()
    --    
    RecycleMgr.heroCtrl = require("src.app.recycle.ctrl.HeroListCtrl").new()
    RecycleMgr.heroCtrl:Start()
    RecycleMgr.reinListCtrl = require("src.app.recycle.ctrl.ReinListCtrl").new()
    RecycleMgr.reinListCtrl:Start()
    RecycleMgr.equipCtrl = require("src.app.equipment.ctrl.EquipCtrl").new()
    RecycleMgr.equipCtrl:Start()
    RecycleMgr.previewCtrl = require("src.app.recycle.ctrl.RecyclePreviewCtrl").new()
    RecycleMgr.previewCtrl:Start()
    RecycleMgr.treasureListCtrl = require("src.app.recycle.ctrl.TreasureListCtrl").new()
    RecycleMgr.treasureListCtrl:Start()
    RecycleMgr.awakeListCtrl = require("src.app.recycle.ctrl.AwakeListCtrl").new()
    RecycleMgr.awakeListCtrl:Start()
    RecycleMgr.soulListCtrl = require("src.app.recycle.ctrl.SoulListCtrl").new()
    RecycleMgr.soulListCtrl:Start()
    RecycleMgr.equipmentListCtrl = require("src.app.recycle.ctrl.EquipmentListCtrl").new()
    RecycleMgr.equipmentListCtrl:Start()
    RecycleMgr.itemListCtrl = require("src.app.recycle.ctrl.ItemListCtrl").new()
    RecycleMgr.itemListCtrl:Start()
    RecycleMgr.treasureCtrl = require("src.app.recycle.ctrl.TreasureCtrl").new()
    RecycleMgr.treasureCtrl:Start()
    RecycleMgr.chariotCtrl = require("src.app.recycle.ctrl.ChariotCtrl").new()
    RecycleMgr.chariotCtrl:Start()
    RecycleMgr.chariotListCtrl = require("src.app.recycle.ctrl.ChariotListCtrl").new()
    RecycleMgr.chariotListCtrl:Start()
    RecycleMgr.heroStarCtrl = require("src.app.recycle.ctrl.HeroStarListCtrl").new()
    RecycleMgr.heroStarCtrl:Start()
    RecycleMgr.decosChipCtrl = require("src.app.recycle.ctrl.DecosChipCtrl").new()
    RecycleMgr.decosChipCtrl:Start()
    RecycleMgr.decosRebornCtrl = require("src.app.recycle.ctrl.DecoRebornCtrl").new()
    RecycleMgr.decosRebornCtrl:Start()

    --
    RecycleMgr.ShowRecycleView(tab_idx)
end

function RecycleMgr.Over()
    RecycleMgr.awakeListCtrl:Over()
    RecycleMgr.heroCtrl:Over()
    RecycleMgr.equipCtrl:Over()
    RecycleMgr.previewCtrl:Over()
    RecycleMgr.treasureListCtrl:Over()
    RecycleMgr.soulListCtrl:Over()
    RecycleMgr.equipmentListCtrl:Over()
    RecycleMgr.itemListCtrl:Over()
    RecycleMgr.treasureCtrl:Over()
    RecycleMgr.chariotCtrl:Over()
    RecycleMgr.chariotListCtrl:Over()
    RecycleMgr.heroStarCtrl:Over()
    RecycleMgr.reinListCtrl:Over()
    RecycleMgr.decosChipCtrl:Over()
    RecycleMgr.decosRebornCtrl:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/recycle.layout")
    RecycleMgr.recycleView:Over()
	RecycleMgr.Alloc()
end

function RecycleMgr.OverUI()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/recycle.layout")
end



-- 重生
function RecycleMgr.RecycleConfirm(vid, idx)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            local rewards = {}
            local datas = RecycleMgr.previewCtrl:GetPreviewByVid(vid, idx)
            for _, v in ipairs (datas) do
                table.insert(rewards, UIicon.RecycleItemInfo(v))                
            end 

            if RecycleMgr.SHOW_TAB.SOLIDER == idx then
                RecycleMgr.heroCtrl:RemoveHeroDefByVid(vid)
            elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
                RecycleMgr.treasureListCtrl:RemoveTreasureDefByVid(vid)
            elseif RecycleMgr.SHOW_TAB.TREASURECHIP == idx then
                RecycleMgr.treasureCtrl:RemoveTreasureDefByVid(vid)
            elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
                RecycleMgr.chariotCtrl:RemoveChariotDefByVid(vid)
                RecycleMgr.recycleView.tTabView[RecycleMgr.recycleView.tab_idx+1].bagVid = -1
            end
            PageMgr.CloseView()
            Utils.ShowRewards(datas,nil,false)
            RecycleMgr.previewCtrl:RemovePreviewByVid(vid, idx)
            RecycleMgr.recycleView:RecycleCallFunc(idx)
        end
    end
    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        Network.Send_A("hero@heroReborn", {vid = vid}, Recv)
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        Network.Send_A("treasure@reborn", {vid = vid}, Recv)
    elseif RecycleMgr.SHOW_TAB.CHARIOTCHIP == idx then
        local _bagVids = {}
        for i=1,#vid do
            local id = vid[i]
            if id ~= -1 then
                _bagVids[#_bagVids + 1] = id
            end
        end
        Network.Send_A("chariot@decompose", {bagVids = table.concat(_bagVids, ",")}, Recv)
    elseif RecycleMgr.SHOW_TAB.TREASURECHIP == idx then
        local _bagVids = {}
        for i=1,#vid do
            local id = vid[i]
            if id ~= -1 then
                _bagVids[#_bagVids + 1] = id
            end
        end
        Network.Send_A("treasure@treasureChipDecompose", {bagVids = table.concat(_bagVids, ",")}, Recv)
    elseif RecycleMgr.SHOW_TAB.AWAKECHIP == idx then
        local _bagVids = {}
        for i=1,#vid do
            local id = vid[i]
            if id ~= -1 then
                _bagVids[#_bagVids + 1] = id
            end
        end
        Network.Send_A("treasure@treasureChipDecompose", {bagVids = table.concat(_bagVids, ",")}, Recv)
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        Network.Send_A("chariot@reborn", {vid = vid}, Recv)
    elseif RecycleMgr.SHOW_TAB.DecoChip == idx then
        local _bagVids = {}
        for i=1,#vid do
            local id = vid[i]
            if id ~= -1 then
                _bagVids[#_bagVids + 1] = id
            end
        end
        Network.Send_A("set@decompose", {bagVids = table.concat(vid, ",")}, Recv)
    elseif RecycleMgr.SHOW_TAB.Deco == idx then
        Network.Send_A("set@reborn", {bagVid = vid}, Recv)

    end 
end

-------------------------------------------------

function RecycleMgr.ShowRecycleView(tab_idx)
    RecycleMgr.recycleView = require("src.app.recycle.view.RecycleView").new(RecycleMgr.ui_recycle)
    RecycleMgr.recycleView:Start(tab_idx)
    UITitle.SetTitle("RecycleMgr", "recycle.layout", 0, "title_recycle")
end

function RecycleMgr.ShowSelectSolider(hero_array, callback)
	PageMgr.OpenView("src.app.recycle.view.RecycleSelectSolider", Common.Pack(hero_array, callback), Common.Pack(RecycleMgr.ui_sel_hero))
end

function RecycleMgr.ShowSelectReinSolider(hero_array, callback,idx)
    PageMgr.OpenView("src.app.recycle.view.RecycleSelectReinSolider", Common.Pack(hero_array, callback,idx), Common.Pack(RecycleMgr.ui_sel_hero))
end

function RecycleMgr.ShowSelectTreasureView(callback)
    PageMgr.OpenView("src.app.recycle.view.RecycleSelectTreasure", Common.Pack(callback), Common.Pack(RecycleMgr.ui_sel_treasure))
end

function RecycleMgr.ShowSelectSoulView(sel_index, _tSelVid, tab_idx, callback)
    PageMgr.OpenView("src.app.recycle.view.RecycleSoulView", Common.Pack(sel_index, _tSelVid, tab_idx, callback), Common.Pack(RecycleMgr.ui_soul))
end

function RecycleMgr.ShowSelectAwakeView( sel_index, _tSelVid, tab_idx, callback )
    PageMgr.OpenView("src.app.recycle.view.RecycleAwakeView", Common.Pack(sel_index, _tSelVid, tab_idx, callback), Common.Pack(RecycleMgr.ui_awake))
end

function RecycleMgr.ShowSelectEquipView(sel_index, _tSelVid, callback)
    PageMgr.OpenView("src.app.recycle.view.RecycleSelectEquip", Common.Pack(sel_index, _tSelVid, callback), Common.Pack(RecycleMgr.ui_equip))
end

function RecycleMgr.ShowSelectItemView(sel_index, _tSelVid, callback)
    PageMgr.OpenView("src.app.recycle.view.RecycleSelectItem", Common.Pack(sel_index, _tSelVid, callback), Common.Pack(RecycleMgr.ui_item))
end


function RecycleMgr.ShowSelectTreasureChipViewView(sel_index, _tSelVid, callback)
    PageMgr.OpenView("src.app.recycle.view.RecycleSelectTreasureChip", Common.Pack(sel_index, _tSelVid, callback), Common.Pack(RecycleMgr.ui_sel_treasure))
end

function RecycleMgr.ShowSelectChariotView(sel_index, _tSelVid, tab_idx, callback,title,limit_num)
    PageMgr.OpenView("src.app.recycle.view.RecycleChairotView", Common.Pack(sel_index, _tSelVid, tab_idx, callback, title, limit_num), Common.Pack(RecycleMgr.ui_chariot,limit_num))
end


function RecycleMgr.ShowRule(idx)
    local maxRule = 0
    local prefix_rule = ""
    if RecycleMgr.SHOW_TAB.SOLIDER == idx then
        maxRule = 7
        prefix_rule = "recycle_soldier_rules_"
    elseif RecycleMgr.SHOW_TAB.TREASURE == idx then
        maxRule = 2
        prefix_rule = "recycle_treasure_rules_"
    elseif RecycleMgr.SHOW_TAB.CHARIOT == idx then
        maxRule = 3
        prefix_rule = "recycle_chariot_rules_"
    elseif RecycleMgr.SHOW_TAB.TREASURECLEAR == idx then
        maxRule = 4
        prefix_rule = "recycle_treasure_clear_rules_"
    end
    local list = {}
    for i = 1, maxRule do
        local content = Utils.GenerateHtmlStr({Utils.GetString(prefix_rule .. i), "new_common_24", 24})
        table.insert(list, content)
    end
    PageMgr.OpenView("src.app.arena.view.CommonRuleView", Common.Pack(list))
end