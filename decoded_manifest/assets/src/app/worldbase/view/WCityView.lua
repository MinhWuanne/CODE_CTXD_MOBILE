-- 初始化据点显示
WCityView = class("WCityView")

function WCityView:ctor() 
    local cityplist = "Data/Art/UI_new/world/world_city.plist"
    self.node  = display.newNode()
    self.node:NotReleaseByParent()

    --1层城市
    self.ivcity = display.newFrame()
    self.ivcity:SetFileInfo(cityplist)
    self.ivcity:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivcity:SetRenderLayer(1)
    self.node:AddChild(self.ivcity)

    --2层名字背景
    self.ivbg = display.newScale9()
    self.ivbg:SetFileInfo(cityplist)
    self.ivbg:SetFrame("world_city_name",{x = 30, y = 0, w = 40, h = 34})
    self.ivbg:SetLocalPos(cc.p(0,-44))
    self.ivbg:SetRenderLayer(2)
    self.node:AddChild(self.ivbg)

    --3层国别
    self.ivforce = display.newFrame()
    self.ivforce:SetFileInfo(cityplist)
    self.ivforce:SetLocalPos(cc.p(0,-44))
    self.ivforce:SetRenderLayer(3)
    self.node:AddChild(self.ivforce)

    --4层国号
    self.lbforce = display.newText()
    local attr = self.lbforce:GetTextData()
    attr:SetFontTemplate("new_common")
    self.lbforce:SetLocalPos(cc.p(0,-44))
    self.lbforce:SetRenderLayer(4)
    self.node:AddChild(self.lbforce)

    --5层名字
    self.lbname = display.newText()
    local attr = self.lbname:GetTextData()
    attr:SetFontTemplate("new_talk")
    attr:SetRectW(self.ivbg:GetRect().w+50)
    attr:SetRectH(self.ivbg:GetRect().h)
    attr:SetHorAligment(0)
    self.lbname:SetText(attr)
    self.lbname:SetAnchorPoint(cc.p(0, 0.5))
    self.lbname:SetLocalPos(cc.p(70,-41))
    self.lbname:SetRenderLayer(5)
    self.node:AddChild(self.lbname)

    --6层地形
    self.ivterrain = display.newFrame()
    self.ivterrain:SetFileInfo(cityplist)
    self.ivterrain:SetLocalPos(cc.p(-65,-41))
    self.ivterrain:SetRenderLayer(6)
    self.node:AddChild(self.ivterrain)

    --7层特效
    self.iveft   = display.newFrame()
    self.iveft:SetAnchorPoint(cc.p(0.5, 0.5))
    self.iveft:SetRenderLayer(7)
    self.node:AddChild(self.iveft)

    --8层令牌
    self.ivorder = display.newFrame()
    self.ivorder:SetAnchorPoint(cc.p(0.5, 0.5))
    self.ivorder:SetRenderLayer(8)
    self.node:AddChild(self.ivorder)

    --9层攻陷城池
    self.ndrgd = display.newNode()
    self.ndrgd:SetLocalPos(cc.p(-40,130))
    self.ndrgd:SetRenderLayer(9)
    self.node:AddChild(self.ndrgd)
    
    --10层插旗
    self.flagview = nil

    --11层other
    self.fightview = nil
end

--更新数据
function WCityView:UpdateData(citydata)
    local nameattr  = self.lbname:GetTextData()
    local forceattr = self.lbforce:GetTextData()
    if ConstantConfig.isDebug then
        nameattr:SetText(citydata.id..citydata.name)
    else
        nameattr:SetText(citydata.name)
    end
    forceattr:SetText(citydata.forcename)

    if WTag.CITY_MAIN == citydata.type then
        self.ivforce:SetLocalScale(1.2)
        self.bgsize = cc.p(160,38)
        self.ivbg:SetContentSize(self.bgsize)
        self.ivbg:SetLocalPos(cc.p(0,-44))
        nameattr:SetFontSize(30)
        forceattr:SetFontSize(28)
        self.ivterrain:SetLocalScale(1.2)
    else
        self.ivforce:SetLocalScale(1)
        self.bgsize = cc.p(120,27)
        self.ivbg:SetContentSize(self.bgsize)
        self.ivbg:SetLocalPos(cc.p(0,-30))
        nameattr:SetFontSize(20)
        forceattr:SetFontSize(20)
        self.ivterrain:SetLocalScale(1)
    end
    
    if ConstantConfig.isDebug == true then
        nameattr:SetFontSize(14)
    else
        self.lbname:SetLocalScale(cc.p(1,1))
    end
    self.lbname:SetText(nameattr)
    self.lbforce:SetText(forceattr)

    self.ivforce:SetFrame(Utils.GetMapNationIconNew(tonumber(citydata.owner)))
    self.ivterrain:SetFrame(Utils.GetTerrainIcon(tonumber(citydata.terrain)))
    self.lbforce:SetVisible(citydata.state ~= WTag.CITY_RUINS or ProductLine.UseMainland == true)

    if WTag.CITY_MAIN == citydata.type then
        self.ivforce:SetLocalPos(cc.p(-self.bgsize.x/2+10,-self.bgsize.y-2))
        self.lbforce:SetLocalPos(cc.p(-self.bgsize.x/2+9,-self.bgsize.y-2))
        self.ivbg:SetLocalPos(cc.p(0,-42))
        self.ivterrain:SetLocalPos(cc.p(-30,-40))
    else
        self.ivforce:SetLocalPos(cc.p(-self.bgsize.x/2+10,-self.bgsize.y-12))
        self.lbforce:SetLocalPos(cc.p(-self.bgsize.x/2+9,-self.bgsize.y-12))
        self.ivbg:SetLocalPos(cc.p(0,-41))
        self.ivterrain:SetLocalPos(cc.p(-20,-40))
    end
    self.lbname:SetLocalPos(cc.p(70,-41))
    self.ndrgd:SetLocalPos(cc.p(-40,130))
    if self.flagview then
        self.flagview:UpdatePos(citydata.pos)
    end
    self.node:SetLocalPos(citydata.pos)
end

--更新国号
function WCityView:UpdateNation(forcename)
    local forceattr = self.lbforce:GetTextData()
    forceattr:SetText(forcename)
    self.lbforce:SetText(forceattr)
end

--更新数据
function WCityView:ShowFightTip()
    self:FreeFight()
    self.lbfight = display.newText()
    self.lbfight:NotReleaseByParent()
    local attr = self.lbfight:GetTextData()
    attr:SetFontTemplate("new_zhanli")
    attr:SetText(Utils.GetString("world_talk_2"))
    attr:SetHorAligment(1)
    self.lbfight:SetText(attr)
    self.iveft:AddChildAt(self.lbfight,10)
    self.lbfight:SetLocalPos(cc.p(0,100))
    self.lbfight:SetLocalScale(cc.p(1,1))
    self.lbfight:SetLocalAlpha(0)
    local a1 = wolf.DoFadeIn:Create(0.2)
    local a2 = wolf.DoDelayTime:Create(0.5)
    local a3 = wolf.DoEaseInOut:Create(wolf.DoFadeOut:Create(1),1) 
    local action = wolf.DoSequence:Create(a1, a2, a3)
    action:AddEventLua(Evt.Evt_Core_DoAction_Over,function( ... )
        self:FreeFight()
    end)
    self.lbfight:RunAction(action)
end

--更新据点状态
function WCityView:UpdateState(citydata)
    self:FreeFire()
    self:FreeFight()
    self.iveft:ClearChild()
    self.ivorder:ClearChild()
   
    if citydata.state == WTag.CITY_FIGHT then
        self.fightview = WPoolMgr.BorrowFight(self.iveft)
        self.fightview:Play()
    end

    self.ivforce:SetFrame(Utils.GetMapNationIconNew(tonumber(citydata.owner)))
    self.ivforce:SetVisible(citydata.state ~=WTag.CITY_RUINS)

    local forceattr = self.lbforce:GetTextData()
    forceattr:SetText(citydata.forcename)

    self.lbforce:SetText(forceattr)
    self.lbforce:SetVisible(citydata.state ~= WTag.CITY_RUINS or ProductLine.UseMainland == false)

    self:CreateStgView(citydata)
    
    --攻陷城池动画
    if citydata.info then
        local data = clone(citydata.info)
        citydata.info = nil
        
        AudioMgr.PlaySound(AudioMgr.WorldSound.FORCE)
        self.rgdview = WPoolMgr.BorrowRgd(self.ndrgd)     
        self.rgdview:Play(data,function()
            self:FreeRgd()
        end)
    end
end

--创建策略选择
function WCityView:CreateStgView(citydata)
    local function UpdateTip(node,state)
        local msg = ""
        --战斗
        if state == WTag.UNIT_FIGHT then
            msg = WTag.CELUE_CHETUI_DIS == citydata.celue and "world_celue_1" or "world_celue_2"
        end
        --出击
        if state == WTag.UNIT_DUEL then
            msg = WTag.CELUE_CHETUI_DIS == citydata.celue and "world_celue_3" or "world_celue_4"
        end
        --排队 | 待命
        if state == WTag.UNIT_BATTLE or state == WTag.UNIT_WAIT then
            if citydata:IsMainCity() == true then
                msg = "world_celue_6"
            else
                msg = "world_celue_5"
            end
        end
        node:SetTextStr(Utils.GetString(msg))
    end

    local state = WArmyMgr.GetSelectArmyState()
    local function SelectCelue(evt) end
    if WTag.CELUE_TUJING == citydata.celue then
        local btn = wolf.UnitUIMgr:CreateUITemplate("world_city_choose", true)
        self.ivorder:AddChild(btn)
        btn:SetLocalPos(cc.p(0, 120))
        btn = btn:GetChildByName("tujing", true)
        btn:Show()
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectCelue)
    elseif WTag.CELUE_CHETUI == citydata.celue  then
        local btn = wolf.UnitUIMgr:CreateUITemplate("world_city_choose", true)
        self.ivorder:AddChild(btn)
        btn:SetLocalPos(cc.p(0, 120))
        btn = btn:GetChildByName("chetui", true)
        btn:Show()
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectCelue)
    elseif WTag.CELUE_TUJING_DIS == citydata.celue then
        local btn = wolf.UnitUIMgr:CreateUITemplate("world_city_choose", true)
        self.ivorder:AddChild(btn)
        btn:SetLocalPos(cc.p(0, 120))
        btn = btn:GetChildByName("btn_dart_dis", true)
        btn:Show()
        UpdateTip(btn:GetChildByName("tip"),state)
    elseif WTag.CELUE_CHETUI_DIS == citydata.celue then   
        local btn = wolf.UnitUIMgr:CreateUITemplate("world_city_choose", true)
        self.ivorder:AddChild(btn)
        btn:SetLocalPos(cc.p(0, 120))
        btn = btn:GetChildByName("btn_retreat_dis", true)
        btn:Show()
        UpdateTip(btn:GetChildByName("tip"),state)
    end
    if self.guanyuan then
        local btn = wolf.UnitUIMgr:CreateUITemplate("world_city_guanyuan", true)
        self.ivorder:AddChild(btn)
        btn:SetLocalPos(cc.p(0, 150))
        btn = btn:GetChildByName("btn", true)
        btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, SelectGuanyuan)
    end
end

--插旗动画
function WCityView:ShowFlagAmr(heropic,heroname)
    if not self.flagview then
        self.flagview = WPoolMgr.BorrowFlag()
    end
    local pos = self.ivcity:GetWorldPos()
    self.flagview:UpdatePos(WViewMgr.GetDsnPos(pos))
    self.flagview:PlayShow(heropic,heroname)
end

--插旗隐藏
function WCityView:HideFlag()
    if self.flagview then
        WPoolMgr.ReturnFlag(self.flagview)
    end
    self.flagview = nil
end

--势力隐藏
function WCityView:SetForceVisible(state)
    if self.ivforce ~= nil then
        self.ivforce:SetVisible(state)
    end
end

--添加父亲
function WCityView:SetParent(parent)
    self.ivforce:Show()
    parent:AddChild(self.node)
end

--重置
function WCityView:LeaveParent()
    self.ivcity:ClearChild()
    self.iveft:ClearChild()
    self.node:LeaveParent()
end

--归还战火
function WCityView:FreeFire()
    if self.fightview then
        WPoolMgr.ReturnFight(self.fightview)
        self.fightview = nil
    end
end

--归还攻守城池
function WCityView:FreeRgd()
     if self.rgdview then
        WPoolMgr.ReturnRgd(self.rgdview)
        self.rgdview = nil
    end
end

function WCityView:FreeFight()
    if self.lbfight then
        self.lbfight:RemoveAllAction()
        self.lbfight:LeaveParent()
        self.lbfight:UnActive()
        self.lbfight = nil
    end
end

--销毁策略
function WCityView:FreeStgy()
     if self.ivorder then
        self.ivorder:ClearChild()
    end
end

function WCityView:Free()
    self:FreeRgd()
    self:FreeFire()
    self:FreeFight()
    self:HideFlag()

    if self.node then
        self.node:UnActive()
        self.node = nil
    end
end
