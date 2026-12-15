WReportView = class("WReportView")

function WReportView:ctor(data,parent,pos) 
    self.data = data

    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_btl_report")
    self.rootview:NotReleaseByParent()
    self.rootview:SetAnchorPoint(cc.p(0.5,0.5))
    self.rootview:SetLocalPos(pos)
    parent:AddChild(self.rootview)

    self.lbmsg   = wolf.UnitUIMgr:GetUINode(self.rootview, "lbmsg")
    self.lbmsg:SetAnchorPoint(cc.p(0.5,0.5))
    self.ivmsg   = wolf.UnitUIMgr:GetUINode(self.rootview, "ivbg")
    self.ivmsg:SetAnchorPoint(cc.p(0.5,0.5))

    if data.killOfficial then
        self:UpdateKillOfficial(data)
    end

    if data.continueKill then
        self:continueKill(data)
    end

    if data.stopContinueKill then
        self:stopContinueKill(data)
    end
end

function WReportView:UpdateKillOfficial(data)
    local lforce  = Utils.GetAreaName2(data.killOfficial.winner.forceId)
    local lname   = data.killOfficial.winner.playerName
    local lfont   = "new_"..Utils.GetForceName(data.killOfficial.winner.forceId).."3"

    local rforce  = Utils.GetAreaName2(data.killOfficial.loser.forceId)
    local rfont   = "new_"..Utils.GetForceName(data.killOfficial.loser.forceId).."3"
    local roffice = "emperor_bt_grade_"..data.killOfficial.loser.officialLv
    local rname   = data.killOfficial.loser.playerName

    local msg =  Utils.GenerateHtmlStr(
            {lforce, lfont,   24},
            {lname,  lfont,   24},
            {"world_report_1", "new_touxiang_caozuo2", 24},
            {rforce, rfont,   24},
            {roffice,rfont,   24},
            {rname,  rfont,   24}
        )
    self.lbmsg:SetTextStr(msg)
    self:ShowAction()
end

function WReportView:continueKill(data)
    local lforce  = Utils.GetAreaName2(data.continueKill.winner.forceId)
    local lname   = data.continueKill.winner.playerName
    local lfont   = "new_"..Utils.GetForceName(data.continueKill.winner.forceId).."3"
    local lkill   = data.continueKill.winner.killNum
    local tkill   = Utils.GetMultkillTmp(lkill)

    local msg =  Utils.GenerateHtmlStr(
        {lforce, lfont, 24},
        {lname,  lfont, 24},
        {"world_report_2", "new_touxiang_caozuo2", 24},
        {lkill..Utils.GetString("world_report_3"), tkill, 24}
    )
    self.lbmsg:SetTextStr(msg)
    self:ShowAction()
end

function WReportView:stopContinueKill(data)
    local lforce  = Utils.GetAreaName2(data.stopContinueKill.winner.forceId)
    local lname   = data.stopContinueKill.winner.playerName
    local lfont   = "new_"..Utils.GetForceName(data.stopContinueKill.winner.forceId).."3"

    local rforce  = Utils.GetAreaName2(data.stopContinueKill.loser.forceId)
    local rfont   = "new_"..Utils.GetForceName(data.stopContinueKill.loser.forceId).."3"
    local roffice = "emperor_bt_grade_"..Utils.GetForceName(data.stopContinueKill.loser.officialLv)
    local rname   = data.stopContinueKill.loser.playerName..Utils.GetString("world_report_5")
    local rkill   = data.stopContinueKill.loser.killNum
    local tkill   = Utils.GetMultkillTmp(rkill)

    local msg =  Utils.GenerateHtmlStr(
        {lforce, lfont, 24},
        {lname,  lfont, 24},
        {"world_report_4", "new_touxiang_caozuo2", 24},
        {rforce, rfont, 24},
        {rname, rfont, 24},
        {rkill..Utils.GetString("world_report_3"), tkill, 24}
    )
    self.lbmsg:SetTextStr(msg)
    self:ShowAction()
end

function WReportView:ShowAction() 
    local scale = 1
    self.rootview:SetLocalScale(cc.p(scale,scale))
    self.rootview:SetLocalScale(cc.p(0.5*scale,0.5*scale))
    local a = wolf.DoEaseOut:Create(wolf.DoScaleTo:Create(0.05, 1.2*scale),0.05)
    local b = wolf.DoScaleTo:Create(0.1, 1*scale)
    local c = wolf.DoDelayTime:Create(3)
    local d = wolf.DoSequence:Create(a,b,c)
    self.rootview:RunAction(d)
    d:AddEventLua(Evt.Evt_Core_DoAction_Over,function( ... )
        self:Over()
    end)
end

function WReportView:Over() 
    if self.rootview then
        self.rootview:RemoveAllAction()
        self.rootview:LeaveParent()
        self.rootview:UnActive()
        self.rootview = nil
    end
end