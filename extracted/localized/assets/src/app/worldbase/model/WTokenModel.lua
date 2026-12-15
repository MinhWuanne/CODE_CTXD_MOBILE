--官员令
WTokenModel = class("WTokenModel")

function WTokenModel:ctor(data)
    self.data = {}
    self.data.cityid        = data.areaId
    self.data.type          = data.type
    self.data.leftMilsec    = data.leftMilsec            --令牌可操剩余时间
    self.data.cdLeftMilsec  = data.cdLeftMilsec          --冷却时间
    self.data.pic           = data.pic

    self.pos                = WRoadMgr.GetCityPos(data.areaId)
    self.rect               = {x = self.pos.x - 75, y = self.pos.y + 70, width = 150, height = 110}
    self.pos                = cc.p(self.pos.x - 75,self.pos.y + 70)

    self.view               = nil 
    self.delta              = 0
    self.init               = true   

    self.name               = WTag.TOKEN_NAME[data.type] or ""  
    -- self:UpdatePos()
end

function WTokenModel:Udpate(delta)
    if self.init == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.data.leftMilsec = self.data.leftMilsec - (self.delta*1000)
            if self.data.leftMilsec > 0 then
                if self.view then
                    self.view:UpdateTime(Utils.Time2MS(self.data.leftMilsec/1000))
                end
                self.delta = 0
            else
                self.init = false
            end
        end
    end
end

function WTokenModel:BorrowToken()
    if self.view == nil then
        self.view = WPoolMgr.BorrowToken()
        self:RegistClick()
        self.view:UpdateName(self.name,self.data.pic)
        self.view:UpdatePos(self.pos)
    end
end


function WTokenModel:ReturnToken()
    if self.view then
        WPoolMgr.ReturnToken(self.view) 
        self.view = nil
    end
end

--释放城市
function WTokenModel:Free()
    if self.view then
        WPoolMgr.ReturnToken(self.view) 
        self.view = nil
    end
     self.init = false
end

function WTokenModel:RegistClick()
    if self.view.btnClick then
        self.view.btnClick:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
            local wcity = WCityMgr.GetCityById(self.data.cityid)
            if wcity then
                WMenuMgr.SetVisible(false) 
                WSendMgr.Start(self.data.type,self.data.cityid,wcity.data.name) 
            end
        end)
    end
end

--判断令牌类型
function WTokenModel:IsType(tp)
    return self.data.type == tp
end

function WTokenModel:GetCntDownTime()
    return self.data.leftMilsec or 0
end