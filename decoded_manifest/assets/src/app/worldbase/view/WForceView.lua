WForceView = class("WForceView")

function WForceView:ctor() 
    self.rootview = wolf.UnitUIMgr:CreateUITemplate("world_army_force")
    self.rootview:NotReleaseByParent()
    self.rootview:Hide()
 
    self.pnassist    = wolf.UnitUIMgr:GetUINode(self.rootview, "pnassist")
    self.lbmsg1      = wolf.UnitUIMgr:GetUINode(self.rootview, "lbmsg1")
    self.lbmsg2      = wolf.UnitUIMgr:GetUINode(self.rootview, "lbmsg2")
    self.lbtrn       = wolf.UnitUIMgr:GetUINode(self.rootview, "ivicon")

    self.ivicon      = wolf.UnitUIMgr:GetUINode(self.rootview, "plicon/icon_clip/iv_icon")
    self.ivicon1     = wolf.UnitUIMgr:GetUINode(self.pnassist, "plicon1/icon_clip/iv_icon")
    self.ivicon2     = wolf.UnitUIMgr:GetUINode(self.pnassist, "plicon2/icon_clip/iv_icon")
    self.lbmsg3      = wolf.UnitUIMgr:GetUINode(self.pnassist, "lbmsg")
    self.pnicon1     = wolf.UnitUIMgr:GetUINode(self.pnassist, "plicon1")
    self.pnicon2     = wolf.UnitUIMgr:GetUINode(self.pnassist, "plicon2")

    self.pnassist:Hide()
end


function WForceView:SetParent(parent) 
    if parent then
        self.rootview:Show()
        parent:AddChild(self.rootview)
    end
end

function WForceView:PlayShow(data,callback) 
    self.result = data
    self.rootview:SetLocalPos(cc.p(-150,0))

    local c1 = self.result.occupy ~= nil and table.nums(self.result.occupy) > 0
    local c2 = self.result.assist ~= nil and table.nums(self.result.assist) > 0
    local tp = 0
    if c1 == true and c2 == false then
        tp = WTag.OCCUPY
    end
    if c1 == false and c2 == true then
        tp = WTag.ASSIST
    end
    if c1 == true and c2 == true then
        tp = WTag.ASSOCC
    end

    local function SetMainInfo(data,areaId,force,msg)
        self.ivicon:SetImageInfo(data[1].mainGeneralPic)
        local city= WCityMgr.GetCityById(areaId)
        local pic = Utils.GetMapNationIcon(force)

        self.lbmsg1:SetTextStr(msg)
        local str = string.format('<FRAME "file"=%s "scale"=%f>%s</FRAME>', "Data/Art/UI_new/ui_city.plist",0.6,pic)
        str = str .. "   ".. Utils.GenerateHtmlStr({city.data.name, "new_touxiang_caozuo", 24})
        self.lbmsg2:SetTextStr(str)
        self.lbtrn:SetImageInfo("gongchengzhan_tuisong_vs_bg"..tostring(city.data.terrain))
    end

    if tp == WTag.OCCUPY then
        SetMainInfo(self.result.occupy,self.result.areaId,self.result.orgForceId,"world_evt_msg_1")
    end

    if tp == WTag.ASSIST then
        SetMainInfo(self.result.assist,self.result.areaId,self.result.orgForceId,"world_evt_msg_2")
    end

    if tp == WTag.ASSOCC then
        SetMainInfo(self.result.occupy,self.result.areaId,self.result.orgForceId,"world_evt_msg_1")

        self.pnassist:Show()
        local cnt = table.nums(self.result.assist) 
        self.pnicon1:SetVisible(cnt >= 1)
        self.pnicon2:SetVisible(cnt >= 2)

        if cnt >= 1 then
            self.ivicon1:SetImageInfo(self.result.assist[1].mainGeneralPic)
            self.lbmsg3:SetLocalPos(cc.p(-6,-5))
            self.pnicon1:SetLocalPos(cc.p(131,-10))
        end

        if cnt >= 2 then
            self.ivicon2:SetImageInfo(self.result.assist[2].mainGeneralPic)
            self.lbmsg3:SetLocalPos(cc.p(-34,-5))
            self.pnicon1:SetLocalPos(cc.p(105,-10))
            self.pnicon2:SetLocalPos(cc.p(155,-10))
        end
    end

    --事件
    local function Func()
        self.rootview:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        if callback then callback() end
    end
    self.rootview:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)


    self.rootview:Hide()
    self.rootview:PlayShow()
end

function WForceView:LeaveParent() 
    if self.rootview then
        self.rootview:Hide()
        self.rootview:SetLocalScale(cc.p(1,1))
        self.rootview:LeaveParent()
    end
end

function WForceView:Return() 
    if self.rootview then
        WPoolMgr.ReturnForce(self)
    end
end

function WForceView:Free() 
    if self.rootview then
        self:LeaveParent()
        self.rootview:UnActive()
        self.rootview = nil
    end
end