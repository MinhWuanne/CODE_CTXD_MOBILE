-- 据点模型
PCityModel = class("PCityModel")

function PCityModel:ctor(data)
    --城市数据
    self.data        = PCityData.new(data)      
    --城市view   
    self.view        = nil    
    --是否入屏
    self.inscreen    = false   
    --是否播放
    self.playsnd     = false
end

function PCityModel:BorrowCity(nationLv)
    if self.view == nil then
        self.view = WPoolMgr.BorrowCity(PViewMgr.CityNd)
        PCityMgr.AddScreenCity(self.data.id)
        self.view:UpdateData(self.data)
        self.view:UpdateState(self.data)

        --募兵区
        if nationLv >= 2 and self.data.ismbq == true then
            self:BorrowMbq()
        end
    end
end

function PCityModel:ReturnCity()
    if self.view then
        self.data.info = nil
        self:Free()
        self:ReturnMbq()
    end
end

function PCityModel:BorrowMbq()
    self.mbqview = WPoolMgr.BorrowMBQ(PViewMgr.MBNd)
    self.mbqview:SetData(self.data.ismain)
    self.mbqview:UpdatePos(self.data.pos)
end

function PCityModel:ReturnMbq()
    if self.mbqview then
        WPoolMgr.ReturnMBQ(self.mbqview) 
        self.mbqview = nil
    end
end

--更新城市数据
function PCityModel:UpdateData(data)
    print("XP:UpdateData ".. tostring(self.view))
    if self.view then
        self.view:UpdateState(data)
    end
end

function PCityModel:InitNetData(data)
    self.data:InitNetData(data)
end

function PCityModel:PushNetData(data)
    self.data:PushNetData(data)
end

--更新城市状态
function PCityModel:UpdateState()
    if self.view then
        self.view:UpdateState(self.data)
        if self.data.state == WTag.CITY_FIGHT then
            self.view:ShowFightTip()
        end
    end

    if PCityMgr.touchCity == self.data.id and self.data.state == WTag.CITY_PEACE then
        PMenuMgr.SetVisible(false)
        PCityMgr.ClearStrategy()
    end
end

--获取当前城市是否在屏幕内
function PCityModel:GetInScreen()
    return self.inscreen
end 

--释放城市
function PCityModel:Free()
    if self.view then
        self.view:FreeFire()
        self.view:HideFlag()
        self.view:FreeStgy()
        WPoolMgr.ReturnCity(self.view) 
        PCityMgr.DelScreenCity(self.data.id)
        self.view = nil
    end
end

--插旗显示动画
function PCityModel:ShowFlagAmr(heropic,heroname)
    if self.view then
        self.view:ShowFlagAmr(heropic,heroname)
        AudioMgr.PlaySound(AudioMgr.WorldSound.Move)
        Utils.Delay(function ()
           self:HideFlag()
        end,3)
    end
end

--插旗隐藏
function PCityModel:HideFlag()
    if self.view then
        self.view:HideFlag()
    end
end

--显示箭头
function PCityModel:GetRect()
    local pos = cc.p(self.data.rect.x*PViewMgr.Scale,self.data.rect.y*PViewMgr.Scale)
    return cc.rect(pos.x,pos.y,self.data.rect.width,self.data.rect.height)
end

--插旗隐藏
function PCityModel:Return()
    if self.view then
        WPoolMgr.ReturnCity(self.view)
    end
end

--是否处于着火状态
function PCityModel:IsFire()
    return self.data.state == WTag.CITY_FIGHT
end

function PCityModel:IsPeace()
    return self.data.state == WTag.CITY_PEACE
end

function PCityModel:IsOwerNotHuangJin()
    return self.data.owner ~= WTag.OWNER_HJ
end

