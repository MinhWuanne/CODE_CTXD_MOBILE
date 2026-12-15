WTipModel = class("WTipModel")

local short = cc.p(200,32)
local long  = cc.p(260,32)

function WTipModel:ctor(data)
    self.pos           = WRoadMgr.GetCityPos(data.areaId)
    self.tp            = data.type
    self.areaId        = data.areaId

    --1.奇袭令
    if self.tp == WTag.TOKEN_QXL then
        self.leftMilsec    = data.leftMilsec 
        self.cdLeftMilsec  = data.cdLeftMilsec
        self.hasResponsed  = data.hasResponsed
        self.cntdown       = data.cntdown
        self.size          = self.cntdown and short or long

        local wcity = WCityMgr.GetCityById(data.areaId)
        if wcity then
            self.name = WCityMgr.GetCityName(wcity.data.andao)
        else
            self.name = ""
        end
    end

     --2.复活令
    if self.tp == WTag.TOKEN_FHL then
        self.leftCount     = data.leftCount or 0
        self.isuse         = data.isuse
        self.size          = short
    end

    --3.杀敌令
     if WTipMgr.TIME_TYPELIST[self.tp] == true then
        self.leftMilsec    = data.leftMilsec 
        self.cdLeftMilsec  = data.cdLeftMilsec
        self.hasResponsed  = data.hasResponsed
        self.size          = short
    end

    --4.疾行令
     if self.tp == WTag.TOKEN_JXL then
        self.leftMilsec    = data.leftMilsec 
        self.cdLeftMilsec  = data.cdLeftMilsec
        self.hasResponsed  = data.hasResponsed
        self.size          = short
    end

    --需要时间类型  
    self.istime = WTipMgr.TIME_TYPELIST[self.tp] == true or self.tp == WTag.TOKEN_QXL or self.tp == WTag.TOKEN_JXL
   
    self.rect   = {x = self.pos.x - self.size.x/2, y = self.pos.y - self.size.y/2 + 70, width = self.size.x, height = self.size.y} 
    self.view   = nil 

    self.init   = true 
    self.delta  = 0   
end

function WTipModel:Update(delta)
    if self.init == true and self.istime == true then
        self.delta = self.delta + delta
        if self.delta >= 1 then
            self.leftMilsec = self.leftMilsec - (self.delta*1000)
            if self.leftMilsec > 0 then
                if self.view  and self.tp ~= WTag.TOKEN_JXL then
                    self.view:SetMsg2Time(Utils.Time2MS(self.leftMilsec/1000))
                end
                self.delta = 0
            else
                self.init = false
            end
        end
    end
end

function WTipModel:BorrowTip()
    if self.view == nil then
        self.view = WPoolMgr.BorrowTip()
        local msg = ""

        --1.奇袭令
        if self.tp == WTag.TOKEN_QXL then
            msg = self.cntdown and  "world_order_10" or "world_order_9"
            local str = Utils.GenerateHtmlStr({msg, "new_common", 20},{self.name, "new_ts1", 20})
            if self.cntdown then
                self.view:SetMsg2(str)
            else
                self.view:SetMsg1(str)
            end
        end

        --2.复活令
        if self.tp == WTag.TOKEN_FHL then
            if self.isuse == false then
                self.view:SetMsg1(Utils.GenerateHtmlStr({"world_order_11", "new_common", 20}))
            else
                local msg = string.format(Utils.GetString("world_order_12"),self.leftCount)
                self.view:SetMsg1(Utils.GenerateHtmlStr({msg, "new_common", 20}))
            end
        end

        --3.杀敌令&乱击令
        if self.tp == WTag.TOKEN_SDL then
            self.view:SetMsg2(Utils.GenerateHtmlStr({"world_order_13", "new_common", 20}))
        end

        --4.乱击令
        if self.tp == WTag.TOKEN_LJL then
            self.view:SetMsg2(Utils.GenerateHtmlStr({"world_order_18", "new_common", 20}))
        end

        --5.屠城令
        if self.tp == WTag.TOKEN_TCL then
            self.view:SetMsg2(Utils.GenerateHtmlStr({"world_order_19", "new_common", 20}))
        end
        self.view:UpdatePos(self.pos,self.size)

        --6.禁足令
        if self.tp == WTag.TOKEN_JZL then
            self.view:SetMsg2(Utils.GenerateHtmlStr({"world_order_21", "new_common", 20}))
        end

        --7.疾行令
        if self.tp == WTag.TOKEN_JXL then
            self.view:SetVisible(false)
        end

        --7.疾行令
        if self.tp >= WTag.TOKEN_JGL and self.tp <= WTag.TOKEN_CFL then
            self.view:SetMsg2(Utils.GenerateHtmlStr({"world_token_"..self.tp, "new_common", 20}))
        end
    end
end

function WTipModel:ReturnTip()
    if self.view then
        WPoolMgr.ReturnTip(self.view) 
        self.view = nil
    end
end

function WTipModel:GetCntDownTime()
    return self.leftMilsec or 0
end



