local PMenuView = class("PMenuView")
local path = "Data/Art/Layout/prewar_city_menu.layout"

local POS_LIST = {
    [1] = {cc.p(-20,0)},
    [2] = {cc.p(-10,0),cc.p(-10,0)},
    [3] = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
}

function PMenuView:ctor()
    self.rtpos      = nil
    self.cityname   = nil  --所在城市名字
    self.cityid     = nil  --所在城市Id
    self.seltoken   = nil  --选中的TokenUi
    self:Start()
end

function PMenuView:Start()
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    self.rootview:SetLocalPos(cc.p(0,120))

    --城市菜单
    self.pnlmenu = wolf.UnitUIMgr:GetUINode(self.rootview, "world_city_state") 
    self.uifight = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "FightPanel")
    self.uipeace = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "PeacePanel")
    self.tipwatch= wolf.UnitUIMgr:GetUINode(self.pnlmenu, "tipwatch") 

    --默认隐藏
    self.rootview:Hide()
    self.pnlmenu:Hide()
    self.tipwatch:Hide()
    self.uifight:Hide()
end

function PMenuView:Over()
end

function PMenuView:Free()
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
    self.rootview = nil
end


--显示触摸UI
function PMenuView:ShowTouch(cityid,pos,callback)
    local ofs1 = cc.pMul(PViewMgr.GetNodePos(pos),PViewMgr.Scale)
    local ofs2 = cc.p(-547/2*PViewMgr.Scale, -50*PViewMgr.Scale)
    self.pnlmenu:SetLocalPos(cc.pAdd(ofs1,ofs2))
    self.pnlmenu:SetLocalScale(cc.p(PViewMgr.Scale,PViewMgr.Scale))
    self.rtpos = self.pnlmenu:GetLocalPos()

    local function Func()
        self.pnlmenu:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        if callback then callback() end
    end
    
    self.rootview:Show()
    
    self.pnlmenu:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)
    self.pnlmenu:Hide()
    self.pnlmenu:PlayShow()
end

--点选刷新
function PMenuView:UpdateTouch(result,pos)
    self.cityname = result.data.areaName
    self.cityid   = result.data.areaId

    self:UpdateCity(result.data)
end

--更新指定城市UI
function PMenuView:UpdateCity(data)
    self.data = data
    self.pnlmenu:Show()
    self.rootview:Show()

    local ispeace = data.state == WTag.CITY_PEACE
    self.uifight:SetVisible(false)
    self.uipeace:SetVisible(true)

    --战斗
    --1.观战
    local watchbtn = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "btnwatch")  
    local function WatchBattle()
        if watchbtn:IsUIForbid() then
            MessageInfo.ShowMsgError("world_info_uiwathch_failed")
        else
            self:HandleWatchTip(false)
            PCityMgr.SetInCity(data.areaId)
            PageMgr.OpenMgr("BattleMgr", Common.Pack(data.areaId, nil, nil, BattleUIMgr.BattleType.PreWarMacro))
        end
    end
    UnLockMgr.AddBtnEventLua(watchbtn,UnLock.WATCH,WatchBattle,UnLockMgr.CR)


    local index  = data.tokenCanUseList ~= nil and #data.tokenCanUseList or 0
    local state  = WNTaskMgr.GetNTaskState()   
    local office = PlayerData.GetIsOffical()
    local other  = state and office
    print("state,office"..tostring(state).."-"..tostring(office))

    --和平
    if ispeace then 
        local wcity = WCityMgr.GetCityById(data.areaId)
        if wcity then
            local ivnation = self.uipeace:GetChildByName("ivright1", true)
            ivnation:SetImageInfo(Utils.GetMapNationIcon(tonumber(wcity.data.owner)))
        end
        self.uifight:SetVisible(false)
        self.uipeace:SetVisible(true)
        self:HandleWatchTip(false)
    else
        for idx = 1, 3 do
            local ivnation = self.uifight:GetChildByName("ivleft"..idx, true)
            if idx <= #data.attForceList then
                ivnation:SetImageInfo(Utils.GetMapNationIcon(tonumber(data.attForceList[idx].forceId)))
                ivnation:GetChildByName("num", true):SetTextStr(tostring(data.attForceList[idx].unitCount))
                ivnation:SetLocalDeltaPos(POS_LIST[#data.attForceList][idx])
                ivnation:Show()
            else
                ivnation:Hide()    
            end
        end

        local ivright = self.uifight:GetChildByName("ivright1", true)
        ivright:SetImageInfo(Utils.GetMapNationIcon(tonumber(data.owner)))
        ivright:GetChildByName("num", true):SetTextStr(tostring(data.defUnitCount))
        ivright:SetLocalDeltaPos(cc.pMul(POS_LIST[1][1],-1))
        ivright:Show()
        self.uifight:SetVisible(true)
        self.uipeace:SetVisible(false)
        self:HandleWatchTip(true)
    end
end


--获取根节点
function PMenuView:GetRootView()
    return self.rootview
end

--获取观战的按钮
function PMenuView:GetWatchBtn()
   return self.uifight:GetChildByName("btnwatch", true)
end

function PMenuView:IsVisible()
   return self.rootview:IsVisible()
end

function PMenuView:SetVisible(visible)
    if visible then
        self.rootview:Show()
    else
        self.rootview:Hide()
        self.uifight:Hide()
        self.uipeace:Hide()
        self:HandleWatchTip(false)
    end
    if self.seltoken then
        self.seltoken:SetLocalPos(cc.p(0,0))
    end
end

function PMenuView:HandleWatchTip(visible)
    if self.tipwatch and PlayerData.player_lv <= UnLockMgr.FTIP_LEVEL then
        self.tipwatch:SetVisible(visible)
        self.tipwatch:SetLocalPos(cc.p(276,-12))
        if visible then
            if self.tipwatch then
                self.tipwatch:RemoveAllAction()
            end
            GuideMgr.SoftRunAction(self.tipwatch)
        else
            self.tipwatch:RemoveAllAction()
        end
    end
end

return PMenuView
