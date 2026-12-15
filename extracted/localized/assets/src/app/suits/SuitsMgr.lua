SuitsMgr = tableEx("SuitsMgr", SuitsMgr)

SuitsMgr.TAB_IDX = {Attr = 0, Lv = 1, Star = 2, Inherit = 3}

function SuitsMgr.Init()
end

function SuitsMgr.Free()
end

function SuitsMgr.Alloc()
    SuitsMgr.layout = nil
    SuitsMgr.ui_root = nil
    SuitsMgr.ui_expDeco = nil
    SuitsMgr.heroCtrl = nil
    SuitsMgr.decoListCtrl = nil
    SuitsMgr.decoInfoCtrl = nil
    SuitsMgr.suitView = nil
end

function SuitsMgr.Start(heroVid, pos, tab_idx)
    SuitsMgr.Alloc()
    --
    if type(tab_idx) == "string" then
        tab_idx = SuitsMgr.TAB_IDX[tab_idx]
    end
    --
    SuitsMgr.layout = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/suits.layout")
    SuitsMgr.ui_root = wolf.UnitUIMgr:GetUINode(SuitsMgr.layout, "layout/root")
    SuitsMgr.ui_expDeco = wolf.UnitUIMgr:GetUINode(SuitsMgr.layout, "layout_exp_deco/root")
    --
    SuitsMgr.heroCtrl = require("src.app.hero.ctrl.HeroCtrl").new()
    SuitsMgr.heroCtrl:Start()
    SuitsMgr.decoListCtrl = require("src.app.suits.ctrl.SuitsDecoListCtrl").new()
    SuitsMgr.decoListCtrl:Start()
    SuitsMgr.decoInfoCtrl = require("src.app.suits.ctrl.SuitsDecoInfoCtrl").new()
    SuitsMgr.decoInfoCtrl:Start()
    --
    SuitsMgr.ShowSuitsView(heroVid, pos, tab_idx)
end

function SuitsMgr.Over()
    SuitsMgr.suitView:Over()
    SuitsMgr.heroCtrl:Over()
    SuitsMgr.decoListCtrl:Over()
    SuitsMgr.decoInfoCtrl:Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/suits.layout")
    --
    SuitsMgr.Alloc()
end

function SuitsMgr.ShowSuitsView(heroVid, pos, tab_idx)
    SuitsMgr.suitView = require("src.app.suits.view.SuitsView").new(SuitsMgr.ui_root)
    SuitsMgr.suitView:Start(heroVid, pos, tab_idx)
    UITitle.SetTitle("SuitsMgr", "suits.layout", 0, "title_yangcheng")
end

---------------------------------------
-- 获得指定位置可装备的饰品集
function SuitsMgr.GetCanLoadDeco(pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            table.sort(recv_data.data.decorations, function(a, b)
                if a.quality > b.quality then
                    return true
                else
                    if a.quality == b.quality then
                        if a.star > b.star then
                            return true
                        else
                            if a.star == b.star then
                                if a.lv > b.lv then
                                    return true
                                else
                                    return false
                                end
                            else
                                return false
                            end
                        end
                    else
                        return false
                    end
                end
            end)
            local decoList = {}
            for _, info in ipairs(recv_data.data.setDesc) do
                decoList[info.setType] = {}
            end
            for _, decoInfo in ipairs(recv_data.data.decorations) do
                if not decoList[decoInfo.setType] then
                    decoList[decoInfo.setType] = {}
                end
                table.insert(decoList[decoInfo.setType], decoInfo)
            end
            local setDesc = recv_data.data.setDesc
            -- table.sort(setDesc, function(a, b)
            --     return #decoList[a.setType] > #decoList[b.setType]
            -- end)
            if callback then
                callback(setDesc, decoList)
            end
        else  
        end
    end
    Network.Send_A("set@getCanLoadDecorations", {position = pos}, Recv)
end
-- 穿戴饰品
function SuitsMgr.DressDeco(info, heroVid, pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local prenum = 0
            local currnum = 0
            local setType = nil
            if "HeroMgr" == PageMgr.GetCurMgrName() then
                prenum, setType = HeroMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
                HeroMgr.decoListCtrl:AddDressDeconInfo(heroVid, pos, info)
                currnum, setType = HeroMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
            elseif "SuitsMgr" == PageMgr.GetCurMgrName() then
                prenum, setType = SuitsMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
                SuitsMgr.decoListCtrl:AddDressDeconInfo(heroVid, pos, info)
                currnum, setType = SuitsMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
            elseif "DecoSetsMgr" == PageMgr.GetCurMgrName() then
                prenum, setType = DecoSetsMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
                DecoSetsMgr.decoListCtrl:AddDressDeconInfo(heroVid, pos, info)
                currnum, setType = DecoSetsMgr.decoListCtrl:GetDecoTypeNum(heroVid, pos)
            end
            if callback then
                local isAchive = currnum>prenum and table.indexof({2, 4}, currnum)~=false
                callback(setType, isAchive)
            end
        else  
        end
    end
    Network.Send_A("set@loadDecoration", {bagVid = info.bagVid, heroVid = heroVid, position = pos}, Recv)
end
-- 卸下饰品
function SuitsMgr.UnLoadDeco(bagVid, heroVid, pos, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if "SuitsMgr" == PageMgr.GetCurMgrName() then
                SuitsMgr.decoListCtrl:DelDeconInfo(heroVid, pos)
            elseif "DecoSetsMgr" == PageMgr.GetCurMgrName() then
                DecoSetsMgr.decoListCtrl:DelDeconInfo(heroVid, pos)
            end
            if callback then
                callback()
            end
        else  
        end
    end
    Network.Send_A("set@unloadDecoration", {bagVid = bagVid, heroVid = heroVid, position = pos}, Recv)
end
-- 升级饰品
function SuitsMgr.UpgradeDeco(bagVid, heroVid, pos, _tVids, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else  
        end
    end
    Network.Send_A("set@upLv", {bagVid = bagVid, heroVid = heroVid, position = pos, bagVidList = _tVids}, Recv)
end
-- 获得所有的经验饰品信息
function SuitsMgr.GetExpDecos(callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local _t = {}
            for _, info in ipairs(recv_data.data) do
                for i = 1, info.num do
                    table.insert(_t, info)
                end
            end
            if callback then
                callback(_t)
            end
        else  
        end
    end
    Network.Send_A("set@getAllDecorationExps", {}, Recv)
end
-- 获得可作为升星材料的列表
function SuitsMgr.GetSameDecos(bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            table.sort(recv_data.data.decorations, function(a, b)
                if a.quality > b.quality then
                    return true
                else
                    if a.quality == b.quality then
                        if a.star > b.star then
                            return true
                        else
                            if a.star == b.star then
                                if a.lv > b.lv then
                                    return true
                                else
                                    return false
                                end
                            else
                                return false
                            end
                        end
                    else
                        return false
                    end
                end
            end)
            local decoList = {}
            for _, info in ipairs(recv_data.data.setDesc) do
                decoList[info.setType] = {}
            end
            for _, decoInfo in ipairs(recv_data.data.decorations) do
                if not decoList[decoInfo.setType] then
                    decoList[decoInfo.setType] = {}
                end
                table.insert(decoList[decoInfo.setType], decoInfo)
            end
            local setDesc = recv_data.data.setDesc
            -- table.sort(setDesc, function(a, b)
            --     return #decoList[a.setType] > #decoList[b.setType]
            -- end)
            if callback then
                callback(setDesc, decoList)
            end
        else  
        end
    end
    Network.Send_A("set@getUpStarStuffList", {bagVid = bagVid}, Recv)
end
-- 升级饰品
function SuitsMgr.UpStarDeco(bagVid, heroVid, pos, _tVids, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else  
        end
    end
    Network.Send_A("set@upStar", {bagVid = bagVid, heroVid = heroVid, position = pos, bagVids = table.concat(_tVids, ",")}, Recv)
end
-- 获得可作为继承材料的列表
function SuitsMgr.GetInhertDecos(bagVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            table.sort(recv_data.data.decorations, function(a, b)
                if a.quality > b.quality then
                    return true
                else
                    if a.quality == b.quality then
                        if a.star > b.star then
                            return true
                        else
                            if a.star == b.star then
                                if a.lv > b.lv then
                                    return true
                                else
                                    return false
                                end
                            else
                                return false
                            end
                        end
                    else
                        return false
                    end
                end
            end)
            local decoList = {}
            for _, info in ipairs(recv_data.data.setDesc) do
                decoList[info.setType] = {}
            end
            for _, decoInfo in ipairs(recv_data.data.decorations) do
                if not decoList[decoInfo.setType] then
                    decoList[decoInfo.setType] = {}
                end
                table.insert(decoList[decoInfo.setType], decoInfo)
            end
            local setDesc = recv_data.data.setDesc
            -- table.sort(setDesc, function(a, b)
            --     return #decoList[a.setType] > #decoList[b.setType]
            -- end)
            if callback then
                callback(setDesc, decoList)
            end
        else  
        end
    end
    Network.Send_A("set@getCanInheritList", {bagVid = bagVid}, Recv)
end
-- 升级饰品
function SuitsMgr.InheritDeco(heroVid, fromVid, toVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback()
            end
        else  
        end
    end
    Network.Send_A("set@inherit", {heroVid = heroVid, fromBagVid = fromVid, toBagVid = toVid}, Recv)
end
-- 获得指定武将所有装备饰品的属性加成
function SuitsMgr.GetSuitsAttrComp(heroVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local attrList, _ = UIHelper.MergeAttribute(recv_data.data.delta)
            if callback then
                callback(attrList)
            end
        else  
        end
    end
    Network.Send_A("set@getDecomposeDeltas", {heroVid = heroVid}, Recv)
end
-- 获得指定武将激活的所有套装属性
function SuitsMgr.GetSuitsAttrs(heroVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data)
            end
        else  
        end
    end
    Network.Send_A("set@getActivatedSets", {heroVid = heroVid}, Recv)
end
-- 获得指定武将激活的套装属性
function SuitsMgr.GetSuitsActivateInfo(heroVid, callback)
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            if callback then
                callback(recv_data.data)
            end
        else  
        end
    end
    Network.Send_A("set@getPlayerHeroDecorationSets", {heroVid = heroVid}, Recv)
end