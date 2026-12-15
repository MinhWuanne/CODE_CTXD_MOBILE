WWinView = class("WWinView")

function WWinView:ctor() 
    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_army_win")
    self.rootview:NotReleaseByParent()
    self.rootview:Hide()
 
    self.ivlt    = wolf.UnitUIMgr:GetUINode(self.rootview, "ivleft")
    self.hplt1   = wolf.UnitUIMgr:GetUINode(self.ivlt, "plicon/pnpg/progress1")
    self.hplt2   = wolf.UnitUIMgr:GetUINode(self.ivlt, "plicon/pnpg/progress2")
    self.iclt    = wolf.UnitUIMgr:GetUINode(self.ivlt, "plicon/icon_clip/iv_icon")

    self.ivrt    = wolf.UnitUIMgr:GetUINode(self.rootview, "ivright")
    self.lbrt    = wolf.UnitUIMgr:GetUINode(self.ivrt, "lbname")
    self.icon    = wolf.UnitUIMgr:GetUINode(self.ivrt, "ivicon")

    self.hprt1   = wolf.UnitUIMgr:GetUINode(self.ivrt, "plicon/pnpg/progress1")
    self.hprt2   = wolf.UnitUIMgr:GetUINode(self.ivrt, "plicon/pnpg/progress2")
    self.icrt    = wolf.UnitUIMgr:GetUINode(self.ivrt,  "plicon/icon_clip/iv_icon")

    self.ivls1   = wolf.UnitUIMgr:GetUINode(self.rootview,  "ivls1")
    self.ivls2   = wolf.UnitUIMgr:GetUINode(self.rootview,  "ivls2")
    self.ivls1:Hide()
    self.ivls2:Hide()

    self.ivkill   = wolf.UnitUIMgr:GetUINode(self.rootview, "ivkill")
    self.ivkill:Hide()  

    self.ivzn   = wolf.UnitUIMgr:GetUINode(self.rootview, "ivtitle")
    self.ivzn:Hide()
end


function WWinView:SetParent(parent) 
    if parent then
        self.rootview:Show()
        parent:AddChild(self.rootview)
    end
end

function WWinView:PlayShow(data,callback) 
    self.hplt2:SetCurNum(100, true)
    self.hprt2:SetCurNum(100, true)

    self.result = data
    self.ivlt:SetLocalPos(cc.p(-371,0))
    self.ivrt:SetLocalPos(cc.p(76,0))

    self.ivls1:Hide()
    self.ivls2:Hide()
    self.ivkill:Hide()  
    self.ivzn:Hide()

    local a = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.2, cc.p(100, 0)),0.2)
    local b = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.05, cc.p(-20, 0)),0.05)
    local c = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.05, cc.p(20, 0)),0.05)
    self.ivlt:RunAction(wolf.DoSequence:Create(a, b, c))

    local a = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.2, cc.p(-100, 0)),0.2)
    local b = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.05, cc.p(20, 0)),0.05)
    local c = wolf.DoEaseOut:Create(wolf.DoMoveBy:Create(0.05, cc.p(-20, 0)),0.05)
    self.ivrt:RunAction(wolf.DoSequence:Create(a, b, c))
    self.ivzn:PlayShow()

    local iswin = self.result.winner.playerId == PlayerData.id
    local ltarea = Utils.GetString(Utils.GetAreaName2(self.result.winner.forceId))
    local rtarea = Utils.GetString(Utils.GetAreaName2(self.result.loser.forceId))

    local wcrhp   = self.result.winner.hp
    local whthp   = self.result.winner.hurt
    local wmxhp   = self.result.winner.maxHp
    local wcrper  = wcrhp/wmxhp
    local wltper  = (wcrhp+whthp)/wmxhp

    local lcrhp   = self.result.loser.hp
    local lhthp   = self.result.loser.hurt
    local lmxhp   = self.result.loser.maxHp
    local lcrper  = lcrhp/lmxhp
    local lltper  = (lcrhp+lhthp)/lmxhp

    if iswin then
        self.iclt:SetImageInfo(self.result.winner.mainGeneralPic)
        self.icrt:SetImageInfo(self.result.loser.mainGeneralPic)

        self.icon:SetImageInfo(Utils.GetMapNationIcon(self.result.loser.forceId))
        self.lbrt:SetTextStr( self.result.loser.playerName.."  "..self.result.loser.playerLv..Utils.GetString("world_evt_msg_3"))

        self:ShowHp(self.hplt2,wltper,wltper,true,true)
        self:ShowHp(self.hplt1,wcrper,wltper,true,false)

        self:ShowHp(self.hprt2,lltper,lltper,true,true)
        self:ShowHp(self.hprt1,lcrper,lltper,true,false,callback)
    else
        self.icrt:SetImageInfo(self.result.winner.mainGeneralPic)
        self.iclt:SetImageInfo(self.result.loser.mainGeneralPic)

        self.icon:SetImageInfo(Utils.GetMapNationIcon(self.result.winner.forceId))
        self.lbrt:SetTextStr(self.result.winner.playerName.."  "..self.result.winner.playerLv..Utils.GetString("world_evt_msg_3"))
        
        self:ShowHp(self.hplt2,lltper,lltper,false,true)
        self:ShowHp(self.hplt1,lcrper,lltper,false,false,callback)

        self:ShowHp(self.hprt2,wltper,wltper,false,true)
        self:ShowHp(self.hprt1,wcrper,wltper,false,false)
    end
end


function WWinView:ShowHp(hppg,curhp,lasthp,isleft,isred,callback)
    self.iclt:UseShader(ShaderType.null)
    self.icrt:UseShader(ShaderType.null)
    hppg:SetLocalColor(isred == false and cc.c4b(41,240,21,255) or cc.c4b(255,0,0,255))
    hppg:SetMaxNum(100)
    hppg:SetPercentage(lasthp)
    hppg:GotoPercentage(curhp)
    hppg:Show()
    hppg:AddEventLua(Evt.Evt_Core_UI_ProgressBar_Change_End, function ()
        if curhp > 0 then return end

        local function Handle()
            print("Handle!!!!!!!!!!!!!!")
            if self.result.winner.killNum > 1 then
                self:ShowLX(isleft,self.result.winner.killNum,callback)
            else
                if callback then callback() end
            end
        end

        if isleft == false then
            self.ivkill:PlayShow()
            self.ivkill:SetLocalPos(cc.p(-190,-37))
            self.iclt:UseShader(ShaderType.grey, true) 
            self.ivkill:AddEventLua(Evt.Evt_Core_UI_Show_Over,Handle)
        else
            self.ivkill:PlayShow()
            self.ivkill:SetLocalPos(cc.p(20,-37))
            self.icrt:UseShader(ShaderType.grey, true)
            self.ivkill:AddEventLua(Evt.Evt_Core_UI_Show_Over,Handle)
        end
    end)
end


function WWinView:ShowLX(isleft,lx,callback)     
    self.ivls1:SetLocalPos(cc.p(-131,76))
    self.ivls2:SetLocalPos(cc.p(-131,76))

    local lblx = wolf.UnitUIMgr:GetUINode(self.ivls1, "lbmsg")
    lblx:SetTextStr(string.format(Utils.GetString("world_info_nliansha"), lx))

    self.ivls1:PlayShow()
    self.ivls2:PlayShow()
    self.ivls2:AddEventLua(Evt.Evt_Core_UI_Show_Over,function ()
        if callback then callback() end
    end)
end

function WWinView:Free() 
    if self.rootview then
        self.hplt1:RemoveAllAction()
        self.hprt1:RemoveAllAction()
        self.ivrt:RemoveAllAction()
        self.ivlt:RemoveAllAction()
        self.ivkill:RemoveAllAction()
        self.ivls2:RemoveAllAction()
        self.ivls1:RemoveAllAction()

        self.rootview:LeaveParent()
        self.rootview:UnActive()
        self.rootview = nil
    end
end

function WWinView:LeaveParent() 
    if self.rootview then
        self.hplt1:RemoveAllAction()
        self.hprt1:RemoveAllAction()
        self.ivrt:RemoveAllAction()
        self.ivlt:RemoveAllAction()
        self.ivkill:RemoveAllAction()
        self.ivls2:RemoveAllAction()
        self.ivls1:RemoveAllAction()
        self.iclt:UseShader(ShaderType.null)
        self.icrt:UseShader(ShaderType.null)

        self.rootview:Hide()
        self.rootview:SetLocalScale(cc.p(1,1))
        self.rootview:LeaveParent()
    end
end

function WWinView:Return() 
    if self.rootview then
        WPoolMgr.ReturnWin(self)
    end
end