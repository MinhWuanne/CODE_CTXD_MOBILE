-- 据点模型
WCityModel = class("WCityModel")

function WCityModel:ctor(data)
    --城市数据
    self.data        = WCityData.new(data)      
    --城市view   
    self.view        = nil  
    --挂载募区
    self.mbqview     = nil 
    --是否播放
    self.playsnd     = false
end

function WCityModel:BorrowCity(nationLv,nationTk)
    if self.view == nil then
        self.view = WPoolMgr.BorrowCity()
        WCityMgr.AddScreenCity(self.data.id)
        self.view:UpdateData(self.data)
        self.view:UpdateState(self.data)

        --募兵区
        self:BorrowMbq(nationLv)

        --奇袭令提示
        if nationTk == true and nationLv >= 4 and self.data.isad == true then
            WTipMgr.UpdateQXLTip(self.data.id,WTag.TOKEN_QXL)
        end

        --复活令提示
        if nationLv >= 2 and self.data.isdc== true and self.data.owner == PlayerData.force and WJjbhMgr.IsInWinter() == false then
            WTipMgr.UpdateFHLTip(self.data.id,WTag.TOKEN_FHL)
        end

        --隐藏势力
        if self:IsRuins() == true then
            self.view:SetForceVisible(false)
        end

        --废墟城市
        if self.data.state == WTag.CITY_RUINS then
            WRuinsMgr.PushArea(self.data.id,self.data.type,self.data.pos)
        end
    end
end

function WCityModel:SetForceVisible(state)
    if self.view ~= nil then
        self.view:SetForceVisible(state)
    end
end

function WCityModel:ReturnCity()
    if self.view then
        self.data.info = nil
        self:Free()
        self:ReturnMbq()
    end
end

function WCityModel:BorrowMbq(nationLv)
    if WJjbhMgr.IsInWinter() == false and nationLv >= 2 and self.data.ismbq == true and WTipMgr.GetUserJzlState() == false then
        self.mbqview = WPoolMgr.BorrowMBQ()
        self.mbqview:SetData(self.data.ismain)
        self.mbqview:UpdatePos(self.data.pos)
    end
end

function WCityModel:ReturnMbq()
    if self.mbqview then
        WPoolMgr.ReturnMBQ(self.mbqview) 
        self.mbqview = nil
    end
end

function WCityModel:FreshFHLTip(nationLv)
    if self.data.isdc== true and self.data.owner == PlayerData.force then
        WTipMgr.UpdateFHLTip(self.data.id,WTag.TOKEN_FHL)
    end
end

function WCityModel:UpdateRuins()
    if self.data.state == WTag.CITY_RUINS then
        WRuinsMgr.PushArea(self.data.id,self.data.type,self.data.pos)
    else
        WRuinsMgr.DelArea(self.data.id)
    end
end

--更新城市数据
function WCityModel:UpdateData(data)
    if self.view then
        self.view:UpdateState(data)
    end
    WMiniMgr.UpdateFightFire(data)
end

function WCityModel:InitNetData(data)
    self.data:InitNetData(data)
    self:UpdateRuins()
end

function WCityModel:PushNetData(data)
    self.data:PushNetData(data)
    self:UpdateRuins()
end

--更新城市状态
function WCityModel:UpdateState()
    if self.view then
        self.view:UpdateState(self.data)
        if self.data.state == WTag.CITY_FIGHT then
            self.view:ShowFightTip()
        end
    end
    WMiniMgr.UpdateFightFire(self.data)

    if WCityMgr.curAreaId == self.data.id and self.data.state == WTag.CITY_PEACE then
        WMenuMgr.SetVisible(false)
        WCityMgr.ClearStrategy()
    end
end

--获取当前城市是否在屏幕内
function WCityModel:GetInScreen()
    return self.inscreen
end 

--释放城市
function WCityModel:Free()
    if self.view then
        self.view:FreeFire()
        self.view:HideFlag()
        self.view:FreeStgy()
        self:ReturnMbq()
        WPoolMgr.ReturnCity(self.view) 
        WCityMgr.DelScreenCity(self.data.id)
        self.view = nil
    end
end

--插旗显示动画
function WCityModel:ShowFlagAmr(heropic,heroname)
    if self.view then
        self.view:ShowFlagAmr(heropic,heroname)
        AudioMgr.PlaySound(AudioMgr.WorldSound.Move)
        Utils.Delay(function ()
           self:HideFlag()
        end,3)
    end
end

--插旗隐藏
function WCityModel:HideFlag()
    if self.view then
        self.view:HideFlag()
    end
end

--显示箭头
function WCityModel:GetRect()
    local pos = cc.p(self.data.rect.x*WViewMgr.Scale,self.data.rect.y*WViewMgr.Scale)
    return cc.rect(pos.x,pos.y,self.data.rect.width,self.data.rect.height)
end

--插旗隐藏
function WCityModel:Return()
    if self.view then
        WPoolMgr.ReturnCity(self.view)
    end
end

--是否处于着火状态
function WCityModel:IsFire()
    return self.data.state == WTag.CITY_FIGHT
end

--是否是废墟
function WCityModel:IsRuins()
    return self.data.state == WTag.CITY_RUINS
end

--襄阳变成废墟
function WCityModel:BeAreaRuins()
    WRuinsMgr.PushArea(self.data.id,3,self.data.pos)
end

--更新国号
function WCityModel:PushNewNation(forcename)
    self.data:PushNewNation(forcename)
    if self.view then
        self.view:UpdateNation(forcename)
    end
end