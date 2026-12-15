PHandListModel = class("PHandListModel")

function PHandListModel:ctor()
    self.handlist   = {}
    self.onlinelist = {}
    self.lastpos    = cc.p(0,0)
end

function PHandListModel:Start()

end

function PHandListModel:Over()
    for k,whand in pairs(self.handlist) do
        whand:Free()
    end
    self:DelOnline()
    self:DelLock()
end

--初始化部队操作UI
function PHandListModel:InitUI()
    local armylist = PArmyMgr.GetArmyList()
    local pos = cc.p(0,0)
    for id, army in pairs(armylist) do
        self.handlist[id] = PHandModel.new(army.data)
    end
    self:AddLock(PUIMgr.UIRM)
    self:AddOnLine(PUIMgr.UIRM)
end

--关闭所有菜单
function PHandListModel:CloseAllMenu()
    for k,item in pairs(self.handlist) do
        item:CloseMenu()
    end
end

--获取头像节点
function PHandListModel:GetView(id)
    local item = self.handlist[id]
    if item then
        return item:GetView()
    end
    return nil
end 

--获取头像点击btn
function PHandListModel:GetClickBtn(id)
    local item = self.handlist[id]
    if item then
        return item:GetArmyBtn()
    end
    return nil
end 

--设置观战城市
function PHandListModel:SetWatchBtlCity(cityId)
    for k,item in pairs(self.handlist) do
        item:SetWatchBtlCity(cityId)
    end
end

--设置头像蒙版状态
function PHandListModel:SetCoverVisible(state)
    for k,item in pairs(self.handlist) do
        item:SetCoverVisible(state)
    end
end

--获取部队操作UI
function PHandListModel:GetHandView(id)
    if self.handlist[id] then
        return self.handlist[id]
    end
    return nil
end

--关闭导航线
function PHandListModel:CloseLines()
    for k,hand in pairs(self.handlist) do
        hand:CloseLine()
    end
end

--显示部队进城按钮
function PHandListModel:GuideArmy1Menu(data)
    local item = self.handlist[data.id]
    if item then
        item:GuideArmy1Menu()
    end
end

--更新队的状态
function PHandListModel:UpdateArmyState(data)
    local item = self.handlist[data.id]
    if item then
        item:UpdateArmyState(data)
    end
end

--更新菜单
function PHandListModel:UpdateMenuHandle()
    for k,hand in pairs(self.handlist) do
        hand:UpdateMenuHandle()
    end
end

--设置指定项部队显示和隐藏
function PHandListModel:UpdateArmyHp(data)
    local dragItem = self.handlist[data.id]
    if dragItem then
       dragItem:UpdateArmyHp(data.hp,data.maxHp)
    end
end

--更新幻影次数
function PHandListModel:UpdateDuplTimes()
   for k,hand in pairs(self.handlist) do
        hand:UpdateDuplTimes()
    end
end

--加枷锁
function PHandListModel:AddLock(parent,zorder)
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
function PHandListModel:DelLock()
    if self.rtlock then
        self.rtlock:LeaveParent()
        self.rtlock:UnActive()
        self.rtlock = nil
    end
end


--上阵提醒
function PHandListModel:AddOnLine(parent,zorder)
    self:DelOnline()

    local armyIds = PArmyMgr.GetOffArmyId()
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
function PHandListModel:DelOnline()
    for k,rootview in pairs(self.onlinelist) do
        rootview:LeaveParent()
        rootview:UnActive()
    end
    self.onlinelist = {}
end

function PHandListModel:LoadRes()
    for k,item in pairs(self.handlist) do
        item:LoadRes()
    end
end

function PHandListModel:FreeRes()
    for k,item in pairs(self.handlist) do
        item:FreeRes()
    end
end