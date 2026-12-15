WHandListModel = class("WHandListModel")

function WHandListModel:ctor()
    self.handlist   = {}
    self.onlinelist = {}
    self.lastpos    = cc.p(0,0)
end

function WHandListModel:Start()

end

function WHandListModel:Over()
    for k,whand in pairs(self.handlist) do
        whand:Free()
    end
    self:DelOnline()
    self:DelLock()
end

--初始化部队操作UI
function WHandListModel:InitUI()
    local armylist = WArmyMgr.GetArmyList()
    local pos = cc.p(0,0)
    for id, army in pairs(armylist) do
        self.handlist[id] = WHandModel.new(army.data)
    end
    self:AddLock(WUIMgr.UIRM1)
    self:AddOnLine(WUIMgr.UIRM1)
end

--关闭所有菜单
function WHandListModel:CloseAllMenu()
    for k,item in pairs(self.handlist) do
        item:CloseMenu()
    end
end

--获取头像点击btn
function WHandListModel:GetClickBtn(id)
    local item = self.handlist[id]
    if item then
        return item:GetArmyBtn()
    end
    return nil
end 

--设置观战城市
function WHandListModel:SetWatchBtlCity(cityId)
    for k,item in pairs(self.handlist) do
        item:SetWatchBtlCity(cityId)
    end
end

--设置头像蒙版状态
function WHandListModel:SetCoverVisible(state)
    for k,item in pairs(self.handlist) do
        item:SetCoverVisible(state)
    end
end

--获取部队操作UI
function WHandListModel:GetHandView(id)
    if self.handlist[id] then
        return self.handlist[id]
    end
    return nil
end

--设置部队可见性
function WHandListModel:SetVisible(visible)
    for k,whand in pairs(self.handlist) do
        whand:SetVisible(visible)
    end
end

--关闭导航线
function WHandListModel:CloseLines()
    for k,hand in pairs(self.handlist) do
        hand:CloseLine()
    end
end

--更新队的状态
function WHandListModel:UpdateArmyState(data)
    local item = self.handlist[data.id]
    if item then
        item:UpdateArmyState(data)
    end
end

--更新菜单
function WHandListModel:UpdateMenuHandle()
    for k,hand in pairs(self.handlist) do
        hand:UpdateMenuHandle()
    end
end

function WHandListModel:UpdateKillNum(armyId,killNum)
     for k,whand in pairs(self.handlist) do
        if whand.armyId == armyId then
            whand:UpdateKillNum(killNum)
        end
    end
end

function WHandListModel:FreeKillNum()
    for k,whand in pairs(self.handlist) do
        whand:FreeKillNum()
    end
end

--设置指定项部队显示和隐藏
function WHandListModel:UpdateArmyHp(data)
    local dragItem = self.handlist[data.id]
    if dragItem then
       dragItem:UpdateArmyHp(data.hp,data.maxHp)
    end
end

--更新幻影次数
function WHandListModel:UpdateDuplTimes()
   for k,hand in pairs(self.handlist) do
        hand:UpdateDuplTimes()
    end
end

--加枷锁
function WHandListModel:AddLock(parent,zorder)
    local armyId = UnLockMgr.GetUnLockArmyId()
    if armyId == 0 then self:DelLock() return end

    if not self.rtlock then
        self.rtlock = wolf.UnitUIMgr:CreateUITemplate("world_hand_lock", true ,3)
        self.rtlock:NotReleaseByParent()
        wolf.UnitUIMgr:GetUINode(self.rtlock, "btnshow"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.lv))
        end)
    end

    wolf.UnitUIMgr:GetUINode(self.rtlock, "lbname"):SetTextStr(Utils.GetString("hero_formation_army_"..armyId))
    local funclist = {[1] = UnLock.TEAM,[2] = UnLock.TEAM2,[3] = UnLock.TEAM3}
    wolf.UnitUIMgr:GetUINode(self.rtlock, "lbunlock"):SetTextStr(UnLockMgr.GetUnLockDesc(funclist[armyId]))
    self.rtlock:SetLocalPos(WHandPos[armyId])

    if self.rtlock then self.rtlock:LeaveParent() end
    if parent and self.rtlock then
        parent:AddChildAt(self.rtlock,zorder or 1)
    end
end

--去枷锁
function WHandListModel:DelLock()
    if self.rtlock then
        self.rtlock:LeaveParent()
        self.rtlock:UnActive()
        self.rtlock = nil
    end
end


--上阵提醒
function WHandListModel:AddOnLine(parent,zorder)
    self:DelOnline()

    local armyIds = WArmyMgr.GetOffArmyId()
    for k,armyId in pairs(armyIds) do
        local rtonline = wolf.UnitUIMgr:CreateUITemplate("world_hand_online", true ,3)
        rtonline:NotReleaseByParent()

        wolf.UnitUIMgr:GetUINode(rtonline, "btnshow"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
            PageMgr.OpenMgr("HeroFormationMgr",Common.Pack(armyId-1,nil))
        end)
        wolf.UnitUIMgr:GetUINode(rtonline, "lbname"):SetTextStr(Utils.GetString("hero_formation_army_"..armyId))
        rtonline:SetLocalPos(WHandPos[armyId])
        parent:AddChildAt(rtonline,zorder or 1)
        self.onlinelist[armyId] = rtonline
    end
end

--去上阵提醒
function WHandListModel:DelOnline()
    for k,rootview in pairs(self.onlinelist) do
        rootview:LeaveParent()
        rootview:UnActive()
    end
    self.onlinelist = {}
end

function WHandListModel:LoadRes()
    for k,item in pairs(self.handlist) do
        item:LoadRes()
    end
end

function WHandListModel:FreeRes()
    for k,item in pairs(self.handlist) do
        item:FreeRes()
    end
end