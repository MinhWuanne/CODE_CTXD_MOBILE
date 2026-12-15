--手操
WHandView = class("WHandView")

local POS = {cc.p(-69,7),cc.p(-11,-53),cc.p(-89,-53)}
function WHandView:ctor()
    self.idx   = 0
    --菜单状态:开启-true 关闭-false
    self.state = false
    --父节点
    self.parent = nil
    --tip重置
    self.tipvis = true

    self.rtview = wolf.UnitUIMgr:CreateUITemplate("world_hand_army", true ,2)
    self.rtview:NotReleaseByParent()

    --1.头像
    self.rticon = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon")
    self.ivicon = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon/pnicon/icon_clip/iv_icon")

    --2.菜单
    self.menulist = {}
    for id=1,5 do
        self.menulist[id] = wolf.UnitUIMgr:GetUINode(self.rtview, "root_menu/menu"..id)
        self.menulist[id]:Hide()
    end

    --3.拖动    
    self.mvdrag = wolf.UnitUIMgr:GetUINode(self.rtview, "root_move")

    --4.血量
    self.progress = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon/pnicon/pnpg/progress")

    --5.幻影次数
    self.lbtimes1 = wolf.UnitUIMgr:GetUINode(self.menulist[1],"1/lbtip1")
    self.lbtimes2 = wolf.UnitUIMgr:GetUINode(self.menulist[1],"1/lbtip2")
    self.lbtimes3 = wolf.UnitUIMgr:GetUINode(self.menulist[1],"1/lbtip3")
    self.lbtimes1:Hide()
    self.lbtimes2:Hide()
    self.lbtimes3:Hide()

    --6.按钮
    self.duplbtn = wolf.UnitUIMgr:GetUINode(self.menulist[1],"1/icon")
    self.atkbtn  = wolf.UnitUIMgr:GetUINode(self.menulist[1],"2/icon")
    self.watchbtn= wolf.UnitUIMgr:GetUINode(self.menulist[1],"3/icon")
    self.stopbtn = wolf.UnitUIMgr:GetUINode(self.menulist[2],"1/icon")
    self.callbtn = wolf.UnitUIMgr:GetUINode(self.menulist[3],"1/icon")
    self.linebtn = wolf.UnitUIMgr:GetUINode(self.menulist[4],"1/icon")
    self.intobtn = wolf.UnitUIMgr:GetUINode(self.menulist[5],"1/icon")


    --7.Tips
    self.tiplist = {}
    self.tiplist[1] = wolf.UnitUIMgr:GetUINode(self.rtview, "tiparmy")
    self.tiplist[2] = wolf.UnitUIMgr:GetUINode(self.rtview, "tipline")
    self.tiplist[3] = wolf.UnitUIMgr:GetUINode(self.rtview, "tipatk")
    self.tiplist[4] = wolf.UnitUIMgr:GetUINode(self.rtview, "tipwatch")
    self.tiplist[5] = wolf.UnitUIMgr:GetUINode(self.rtview, "tipinto")

    --8.募兵动画
    self.duplani = wolf.UnitUIMgr:GetUINode(self.rtview, "duplani")
    self.duplani:Hide()

    --10.等待倒计时
    self.pgwait = wolf.UnitUIMgr:GetUINode(self.rtview, "pgwait")
    self.ivbg   = wolf.UnitUIMgr:GetUINode(self.rtview, "ivbg")

    --11.连杀数量
    self.lbkill = wolf.UnitUIMgr:GetUINode(self.rtview, "killnum")
    
    self.pgwait:Hide()
    self.ivbg:Hide()

    --11.部队装备和背景颜色
    self.ivstate = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon/state_bg")
    self.lbstate = wolf.UnitUIMgr:GetUINode(self.ivstate, "lbstate")
    self.cpcover = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon/cpcover")
    self.lbleavy = wolf.UnitUIMgr:GetUINode(self.ivstate, "lbleavy")

    self.ptc     = display.newParticle()
    self.ptc:SetFileInfo("Data/Art/Particle/wait.particle")
    self.ptc:SetParticle("wait")
    self.ptc:SetLocalPos(cc.p(0,0))
    self.ivstate:AddChild(self.ptc)
    self.ptc:SetRelative(self.ivstate, false)
    self.ptc:Hide()
    self.lbleavy:Hide()
end


--注册Icon事件
function WHandView:AddIconEvt(onclick,dragstart,dragover)
    self.mvdrag:AddEventLua(Evt.Evt_Core_UI_Move_Move, function(evt)
        if (WGroupMgr.IsInWldOrCrs() or WGroupMgr.IsInCFT()) and PageMgr.IsInBattleMgr() == false then dragstart(evt) end  
    end)
    self.mvdrag:AddEventLua(Evt.Evt_Core_UI_Move_Release, function(evt)
        if(WGroupMgr.IsInWldOrCrs() or WGroupMgr.IsInCFT()) and PageMgr.IsInBattleMgr() == false then dragover(evt) end
    end)
    self.btnclick = wolf.UnitUIMgr:GetUINode(self.mvdrag,"click")
    self.btnclick:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,onclick)
end

--注册菜单事件
function WHandView:AddMenuEvt(oncall,onstop,onwatch,onatk,ondupl,online,oninto)
    self.duplbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,ondupl)
    self.duplbtn:SetUIState(true)

    self.atkbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,onatk)
    self.atkbtn:SetUIState(true)

    self.stopbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,onstop)
    self.stopbtn:SetUIState(true)

    self.linebtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,online)
    self.linebtn:SetUIState(true)

    self.intobtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,oninto)
    self.intobtn:SetUIState(true)

    self.watchbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ( ... )
        if self.watchbtn:IsUIForbid() then
            MessageInfo.ShowMsgError(Utils.GetString("world_catch_hint21"))
        else
            onwatch()
        end
    end)
    self.watchbtn:SetUIState(true)

    self.callbtn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,oncall)
    self.callbtn:SetUIState(true)

    self.btns= { 
                ["dupl"] = self.duplbtn , 
                ["atk"] = self.atkbtn , 
                ["stop"] = self.stopbtn , 
                ["into"] = self.intobtn ,
                ["line"] = self.linebtn , 
                ["watch"] = self.watchbtn , 
                ["call"] = self.callbtn ,
            }
end

--禁用对应的菜单事件

function WHandView:ForbiddenMenuClick( key )
    local btn = self.btns[key]
    if btn then
        btn:SetUIState(false)
    end
end

--显示菜单
function WHandView:ShowMenu(tp,state,isin,areaId)
    print("ShowMenu---->")
    print(areaId)
    self.curmenu = self:GetMenuByState(tp,state,isin or false,areaId)
    self.curmenu:PlayShow()
    Utils.Delay(function() self.state = true end,0.5)
end

--隐藏菜单
function WHandView:CloseMenu()
    if self.curmenu and self.curmenu:IsVisible() then
        self.curmenu:PlayHide()
        Utils.Delay(function() self.state = false end,0.5)
    end
end

--显示连线
function WHandView:ShowLine(armypos) 
    if not self.drawline then
        self.drawline = display.newLineDraw()
        self.drawline:NotReleaseByParent()
        WUIMgr.UILB1:AddChild(self.drawline)
    end

    local fm = WViewMgr.GetScnPos(armypos) 
    local to = WViewMgr.GetDsnPos(self.mvdrag:GetWorldPos()) 
    self.drawline:Show()
    self.drawline:ClearAll()
    self.drawline:AddLine(fm,cc.pAdd(to,cc.p(54,54)),cc.c4b(0, 194, 255, 255)) 
end

--隐藏连线
function WHandView:CloseLine()
    if self.drawline and self.drawline:IsVisible() then
        self.drawline:ClearAll()
        self.drawline:Hide()
    end
end

--删除连线
function WHandView:FreeLine()
    if self.drawline then
        self.drawline:ClearAll()
        self.drawline:UnActive()
        self.drawline = nil
    end
end

--更新部队头像
function WHandView:UpdateArmyIcon(mainGeneralPic)
     UIicon.SetIcon(self.ivicon,102,mainGeneralPic)
end

--更新部队血量
function WHandView:UpdateArmyHp(cur,max)
    if cur == 0 then
        self:PlaySound("sihuicheng")
    end

    local perc = cur/max*100
    if perc < 1 then
        cur = 0.01*max
        perc = 1
    end
    
    self.progress = wolf.UnitUIMgr:GetUINode(self.rtview, "root_icon/pnicon/pnpg/progress")
    self.progress:SetMaxNum(max)
    self.progress:SetCurNum(cur, true)
    
    if perc == 100 then
        self.progress:SetLocalColor(cc.c4b(41,240,21,255))
    end
    if perc < 100 and perc >= 40 then
        self.progress:SetLocalColor(cc.c4b(244,189,57,255))
    end
    if perc >=1 and perc <= 39 then
        self.progress:SetLocalColor(cc.c4b(240,21,21,255))
    end
    self.progress:Show()
end

--更新部队状态
function WHandView:UpdateArmyState(data)
    self.idx = data.armyId
    local cfg = WTag.ARMY_STATE[data.state]
    if cfg then
        local result = Utils.GetString(cfg[1])
        if result == cfg[1] then
            self.lbstate:SetTextStr(Utils.GetString("world_unit_idle"))
        else
            self.lbstate:SetTextStr(result)
        end
        self.ivstate:SetImageInfo(cfg[2])
        WRydMgr.CloseHandRydById(data.id)
        self:CloseMenu()
    end
    self:SetDulpVisible(WTag.UNIT_LEVY == data.state)

    local iswait = data.state == WTag.UNIT_WAIT
    self.pgwait:SetVisible(iswait)
    self.ivbg:SetVisible(iswait)

    self.ptc:SetVisible(false)
    if iswait then
        self.pgwait:Show()
        self.pgwait:RemoveEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End)
        self.pgwait:SetProgressTime(1000000/1000)
        self.pgwait:SetMaxNum(1000000)
        self.pgwait:SetCurNum(data.standMsCd or 0, true)
        self.pgwait:SetCurNum(0, false)
        self.pgwait:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ()
            self.pgwait:Hide()
            self.ivbg:Hide()

            self:StopParticle()
        end)
        self:PlayPartical()
    end
end

function WHandView:UpdateKillNum(killNum)
    print("XP:UpdateKillNum"..killNum)
    if killNum >= 2 then
        local killNumStr = killNum .. Utils.GetString("battle_macro_kill_num")
        local tmp = nil
        if killNum <= 3 then 
            tmp = "new_green2"
        elseif killNum <= 5 then 
            tmp = "new_blue2"
        elseif killNum <= 5 then 
            tmp = "new_purple2"
        elseif killNum <= 8 then 
            tmp = "new_purple2"
        elseif killNum <= 12 then 
            tmp = "new_orange2"
        else 
            tmp = "new_red2" 
        end
        self.lbkill:Show()
        self.lbkill:SetTextTemplate(tmp)
        self.lbkill:SetTextStr(killNumStr)
    else
        self.lbkill:Hide()
    end
end

function WHandView:FreeKillNum()
    if self.lbkill then
        self.lbkill:Hide()
    end
end

function WHandView:UpdateLeavyMsg(state)
    if self.lbleavy ~= nil and self.ivstate ~= nil then
        local visible = state == WTag.UNIT_LEVY and ValueModify.GetValue(ValueModify.type.food) <= 0
        self.lbleavy:SetVisible(visible)
        self.lbstate:SetVisible(not visible)

        if visible == true then
            self.ivstate:SetImageInfo("common_touxiang_duiwu_bg_1")
        end

        if state == WTag.UNIT_IDLE then
            self.ivstate:SetImageInfo("common_touxiang_duiwu_bg")
        end
    end
end

--设置当前菜单显示
function WHandView:GetMenuByState(tp,state,isin,areaId)
    for id=1,5 do
        self.menulist[id]:SetVisible(id == tp)
        if tp == 1 then
            self.duplbtn:SetUIState(true)
            self.atkbtn:SetUIState(true)
            self.watchbtn:SetUIState(true)

            --战斗:出击不可用
            if state == WTag.UNIT_FIGHT then
                self.atkbtn:SetUIState(false)
            end   
            --单挑:出击和幻影不可用
            if state == WTag.UNIT_DUEL then
                self.atkbtn:SetUIState(false)
                self.duplbtn:SetUIState(false)
            end 
            --排队:观战不可用
            if state == WTag.UNIT_BATTLE then
                self.watchbtn:SetUIState(false)
            end
        end
        --空闲:在本城池召集不可用
        if tp == WTag.ARMY_CALL then
            if state == WTag.UNIT_IDLE and isin == true then
                self.callbtn:SetUIState(false)
            else
                self.callbtn:SetUIState(true)
            end
        end
    end
    local _areaId = MainUI.GetBossArear()
    print("GetMenuByState")
    print(_areaId)
    print(areaId)
    if areaId and tonumber(areaId) == tonumber(_areaId) then
        self.duplbtn:SetUIState(false)
    end 
    return self.menulist[tp]
end

--更新幻影的次数
function WHandView:UpdateDuplTimes()
    local freetime = tonumber(ValueModify.GetValue(ValueModify.type.free_jiebing))
    if freetime > 0 then
        self.lbtimes1:SetTextStr(Utils.GetString("san_slg_common_free")..freetime)
        self.lbtimes1:Show()
        self.lbtimes2:Hide()
        self.lbtimes3:Hide()
    else
        local usertimes = ValueModify.GetValue(ValueModify.type.use_jiebing_timers)
        local maxtimers = ValueModify.GetValue(ValueModify.type.max_jiebing_timers)
        if usertimes >= maxtimers then
            self.lbtimes3:Show()
            self.lbtimes1:Hide()
            self.lbtimes2:Hide()
        else
            self.lbtimes2:Show()
            self.lbtimes1:Hide()
            self.lbtimes3:Hide()
            local times = wolf.UnitUIMgr:GetUINode(self.lbtimes2, "times")
            times:SetTextStr("("..usertimes.."/"..maxtimers..")")
        end
    end
end

--获取当前的菜单是否打开
function WHandView:IsMenuOpen()
    return self.state
end

function WHandView:SetVisible(state)
   self.rtview:SetVisible(state)
end

function WHandView:SetParent()
    self.rtview:Show()
    self:UpdateDuplTimes()
    WUIMgr.UIRM1:AddChildAt(self.rtview,self.idx)
    self.parent = WUIMgr.UIRM1
end

function WHandView:SetLocalPos(pos)
   self.rtview:SetLocalPos(pos)
end

function WHandView:GetLocalPos()
   return self.rtview:GetLocalPos()
end

function WHandView:SetLocalScale(scale)
   self.rtview:SetLocalScale(scale)
end

function WHandView:GetContentSize()
    local rect = self.rtview:GetAABBRect()
    return cc.size(rect.w,rect.h)
end

function WHandView:LeaveParent()
    if self.rtview then
        for k,v in pairs(self.tiplist) do
            v:RemoveAllAction()
        end
        self:StopParticle()
        self.rtview:LeaveParent()
        self.rtview:Hide()
    end
end

function WHandView:Free()
    for k,v in pairs(self.tiplist) do
        v:RemoveAllAction()
    end
    self:StopParticle()
    if self.rtview then
        self.rtview:LeaveParent()
        self.rtview:UnActive()
        self.rtview = nil
    end
end

--在攻城地点头像灰态
function WHandView:UpdateIconState(state,iswait)
    if PageMgr.IsInBtlMacro() then
        self.cpcover:SetVisible(not state)
        if iswait then
            self:ShowMenu(WTag.ARMY_LINE,WTag.UNIT_WAIT)
        end
    else
        self.cpcover:SetVisible(not true)
    end
end

--设置头像灰态状态
function WHandView:SetCoverVisible(state)
    if self.cpcover then
        self.cpcover:SetVisible(state)
    end
end

--显示指定的Tip
function WHandView:ShowTip(tp,id,visible,msg)
   local tip = self.tiplist[tp]
   if tip then
        tip:SetVisible(visible)
        if visible then
            self:PlaySound(tp)
            WRydMgr.ShowHandRyd(tp.."-"..id, tip,msg)
        else
            self:CloseSound(tp)
            WRydMgr.CloseHandRyd(tp.."-"..id)
        end
   end
end

--设置募兵特效
function WHandView:SetDulpVisible(visible)
    if self.duplani then
        if visible then
            if not self.duplani:IsVisible() then
                self.duplani:PlayShow()
            end
        else
            if self.duplani:IsVisible() then
                self.duplani:Hide()
            end
        end
    end
end

--重置Tips
function WHandView:ResetTips()
    self.tipvis = true
end

function WHandView:PlayPartical()
    local ctz   = cc.size(48-13,26)
    local xTime = ctz.width / 45 
    local yTime = ctz.height / 45

    local m1    = wolf.DoMoveBy:Create(xTime, cc.p(ctz.width, 0))
    local m2    = wolf.DoBezierBy:Create(yTime, cc.p(0, ctz.height), cc.p(8,12.5), cc.p(8,12.5))
    local m3    = wolf.DoMoveBy:Create(xTime, cc.p(-ctz.width, 0))
    local m4    = wolf.DoBezierBy:Create(yTime, cc.p(0, -ctz.height), cc.p(-8,-12.5), cc.p(-8,-12.5))

    self.ptc:Show()
    self.ptc:SetLocalPos(cc.p(5,0))
    self.ptc:RunAction(wolf.DoRepeatForever:Create(wolf.DoSequence:Create(m1, m2, m3, m4))) 
    self.ivstate:AddChild(self.ptc)
end

function WHandView:StopParticle()
    if self.ptc then
        self.ptc:RemoveAllAction()
        self.ptc:Hide()
    end
end

function WHandView:PlaySound(tp)
    if tp == WTag.TIP_ATK then
        AudioMgr.PlaySound("world_state/chuji")
    end

    if tp == WTag.TIP_ONLINE then
        AudioMgr.PlaySound("world_state/shangzhen")
    end
    if tp == "sihuicheng" and ValueModify.GetValue(ValueModify.type.player_lv) <= 30 then
        AudioMgr.PlaySound("world_state/sihuicheng")
    end
end

function WHandView:CloseSound(tp)
    if tp == WTag.TIP_ATK then
        AudioMgr.StopSound("world_state/chuji")
    end
    if tp == WTag.TIP_ONLINE then
        AudioMgr.StopSound("world_state/shangzhen")
    end
    if tp == "sihuicheng" then
        AudioMgr.StopSound("world_state/sihuicheng")
    end
end