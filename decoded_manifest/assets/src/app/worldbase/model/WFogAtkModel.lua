--迷雾数据
WFogAtkModel = class("WFogAtkModel")

WFogAtkData = class(WFogAtkData)
function WFogAtkData:ctor(fogAtkData)
    --迷雾位置
    self.cdpos             = fogAtkData.cdpos
    --小迷雾
    self.mpos              = fogAtkData.mpos
    --攻击位置
    self.atkpos            = cc.pAdd(fogAtkData.atkpos,cc.p(-276/2,-276/2))
    --矩形区域
    self.rect              = cc.rect(self.atkpos.x-276/2,self.atkpos.y-276/2,276,276)
    
    -- 迷雾编号
    self.fogId             = fogAtkData.fogId      
    -- 迷雾限制等级       
    self.limitLv           = fogAtkData.limitLv  or nil    
    -- 是否已经开启了迷雾             
    self.isOpen            = fogAtkData.isOpen   or nil            
    -- 是否可以攻打迷雾    
    self.canFight          = fogAtkData.canFight or nil      
     --奖励
    self.rewards           = fogAtkData.rewards  or nil 
    -- 不能攻打的原因      
    self.canNotFightReason = fogAtkData.canNotFightReason or nil    
    --显示
    self.state             = fogAtkData.state
    --名称
    if self.limitLv then
        local fogname = Utils.GetString(WFogMgr.GetFogName(self.fogId))
        self.name          = fogname.." Lv"..tonumber(self.limitLv)
    end
    if self.canFight == true then
        WFogMgr.SetFogAtkPos(self.atkpos)
    end
end

function WFogAtkModel:ctor(data)
    self.data        = WFogAtkData.new(data)

    self.foglist     = {}
    for idx,pos in pairs(data.cdpos) do
        local model = WFogModel.new(cc.p(pos.x,pos.y))
        model:UpdatePos()
        self.foglist[idx] = model
    end
    self.isinit      = true
end

function WFogAtkModel:UpdateData(data)
    self.data = WFogAtkData.new(data)
    if self.data.canFight == true then
        WMiniMgr.AddMWZMark(self.data.atkpos)
    end
end

--更新迷雾移动
function WFogAtkModel:UpdatePos()
    if not self.isinit then return end

    for k,wfog in pairs(self.foglist) do
        wfog:UpdatePos()
    end

    self.inscreen = WViewMgr.IsRectInScreen(self.data.rect)
    if self.inscreen and self.data.state then
        if self.view == nil then
            self.view = WPoolMgr.BorrowFogAtk()
            self.view.btnatk:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
                self:OnClick()
            end)
            self.view:UpdateData(self.data)
            self:SetUIState(self.data.canFight)
            self.view:UpdatePos(self.data)
        end
    else
        if self.view then
            WPoolMgr.ReturnFogAtk(self.view) 
            self.view = nil
        end
    end
end

function WFogAtkModel:OnClick()
    print("XP:OnClick"..tostring(self.view))
    if self.view then
        self.view:CloseGuide()
        if ValueModify.GetValue(ValueModify.type.player_lv) < tonumber(self.data.limitLv) then
            StoryMgr.Show(StoryMgr.LowLevel,function ()
                PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.lv))
            end,true)
        elseif not self.data.canFight then
            StoryMgr.Show(StoryMgr.UnAtkFog,function ()
                WFogMgr.LocateFogAtk()
            end)
        else
            local btldata = {}
            btldata.battleType = BattleConstants.BattleType.Fog
            btldata.fogId      = self.data.fogId
            btldata.level      = self.data.limitLv
            PageMgr.OpenMgr("BattleUIMgr", Common.Pack(btldata, nil))
        end
    end
end

--释放迷雾
function WFogAtkModel:Free()
    if self.view then
        WPoolMgr.ReturnFogAtk(self.view) 
        self.view:CloseGuide()
        self.view = nil
    end

    for k,wfog in pairs(self.foglist) do
        wfog:Free()
    end
    self.foglist = {}
end

--关闭软引导
function WFogAtkModel:CloseGuide()
    if self.view then
        self.view:CloseGuide()
    end
end

--打开软引导
function WFogAtkModel:ShowGuide()
    if self.view then
        self.view:ShowGuide()
    end
end

-- 迷雾状态发生变化:升级解锁
function WFogAtkModel:SetUIState(state)
    if self.view then
        self.view:SetUIState(state)
    end
end

-- 获取坐标
function WFogAtkModel:GetLocalPos()
    return self.data.atkpos
end

-- 获取迷雾攻击按钮
function WFogAtkModel:GetATKBtn()
    if self.view then
        return self.view:GetAtkBtn()
    end
    return nil
end


