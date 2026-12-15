--迷雾数据
PFogAtkModel = class("PFogAtkModel")

PFogAtkData = class(PFogAtkData)
function PFogAtkData:ctor(fogAtkData)
    --迷雾位置
    self.cdpos             = fogAtkData.cdpos
    --小迷雾
    self.mpos              = fogAtkData.mpos
    --攻击位置
    self.atkpos            = fogAtkData.atkpos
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
        self.name          = PFogMgr.GetFogName(self.fogId).." Lv"..tonumber(self.limitLv)
    end
    if self.canFight == true then
        PFogMgr.SetFogAtkPos(self.atkpos)
    end
end

function PFogAtkModel:ctor(data)
    self.data        = PFogAtkData.new(data)

    self.foglist     = {}
    for idx,pos in pairs(data.cdpos) do
        local model = PFogModel.new(cc.p(pos.x,pos.y))
        model:UpdatePos()
        self.foglist[idx] = model
    end
    self.isinit      = true
end

function PFogAtkModel:UpdateData(data)
    self.data = PFogAtkData.new(data)
end

--更新迷雾移动
function PFogAtkModel:UpdatePos()
    if not self.isinit then return end

    for k,wfog in pairs(self.foglist) do
        wfog:UpdatePos()
    end

    self.inscreen = PViewMgr.IsRectInScreen(self.data.rect)
    if self.inscreen and self.data.state then
        if not self.view then
            self.view = WPoolMgr.BorrowFogAtk(PViewMgr.FogNd)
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

--注册
function PFogAtkModel:OnClick()
    if self.view then
        self.view:CloseGuide()
        if ValueModify.GetValue(ValueModify.type.player_lv) < tonumber(self.data.limitLv) then
            StoryMgr.Show(StoryMgr.LowLevel,function ()
                --PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.lv))
            end,true)
        elseif not self.data.canFight then
            StoryMgr.Show(StoryMgr.UnAtkFog,function ()
                PFogMgr.LocateFogAtk()
            end)
        else
            TrackerMgr.SendTrackHelpInfo("Atk_Fog"..self.data.fogId)
            local btldata = {}
            btldata.battleType = BattleUIMgr.BattleType.PreWarFog
            btldata.fogId      = self.data.fogId
            btldata.level      = self.data.limitLv
            PageMgr.OpenMgr("BattleUIMgr", Common.Pack(btldata, nil))
        end
    end
end

--释放迷雾
function PFogAtkModel:Free()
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
function PFogAtkModel:CloseGuide()
    if self.view then
        self.view:CloseGuide()
    end
end

--打开软引导
function PFogAtkModel:ShowGuide()
    if self.view then
        self.view:ShowGuide()
    end
end

-- 迷雾状态发生变化:升级解锁
function PFogAtkModel:SetUIState(state)
    if self.view then
        self.view:SetUIState(state)
    end
end

-- 获取坐标
function PFogAtkModel:GetLocalPos()
    return self.data.atkpos
end

-- 获取迷雾攻击按钮
function PFogAtkModel:GetATKBtn()
    if self.view then
        return self.view:GetAtkBtn()
    end
    return nil
end


