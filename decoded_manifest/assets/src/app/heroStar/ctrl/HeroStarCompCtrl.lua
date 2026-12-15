local HeroStarCompCtrl = class("HeroStarCompCtrl")

function HeroStarCompCtrl:ctor()
	self.list = {}
end

function HeroStarCompCtrl:Start()
    local function Response(args)
        self:ResponseData(args[1], args[2], args[3])
    end
    DoEvent.AddListenEvent(Evt.Evt_HeroStar_Composite, Response)
end

function HeroStarCompCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_HeroStar_Composite)
end

function HeroStarCompCtrl:ResponseData(section, lv, itemId)
    if self.list[section] and self.list[section][lv] and self.list[section][lv][itemId] then
        DoEvent.ResponseEvent(Evt.Evt_HeroStar_Composite, self.list[section][lv][itemId])
    else
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	for _, info in ipairs(recv_data.data) do
	                local heroStarComp = (require "src.app.heroStar.data.HeroStarCompData").new()
	                heroStarComp:SetData(info)
	                if not self.list[section] then
	                	self.list[section] = {}
                        self.list[section][lv] = {}
                        self.list[section][lv][itemId] = {}
                    elseif not self.list[section][lv] then
	                	self.list[section][lv] = {}
                        self.list[section][lv][itemId] = {}
                    elseif not self.list[section][lv][itemId] then
	                	self.list[section][lv][itemId] = {}
	                end
	                table.insert(self.list[section][lv][itemId], heroStarComp)
	            end
                --
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_Composite, self.list[section][lv][itemId])
            else  
                DoEvent.ResponseEvent(Evt.Evt_HeroStar_Composite)
            end
        end
        Network.Send_A("heroStar@compositeList", {sectionId = section, lv = lv, itemId = itemId}, Recv)
    end	
end

function HeroStarCompCtrl:GetCompList(section, lv, itemId)
    return self.list[section][lv][itemId]
end

function HeroStarCompCtrl:GetAllCompRewards(section, lv, itemId)
    local tReward = {}
    for _, info in ipairs(self.list[section][lv][itemId]) do
        if 1 == info.isActivated then
            table.insert(tReward, info.reward)
        end
    end
    return table.concat(tReward, ";")
end

function HeroStarCompCtrl:SetOnePtActivate(section, lv, itemId)
    for _, posInfo in pairs(self.list[section][lv]) do
        for _, comp in ipairs(posInfo) do
            comp:SetOnePtActivate(itemId)
        end
    end
end

function HeroStarCompCtrl:IsOwnUnActivate(section, lv, itemId, idx)
    return self.list[section][lv][itemId][idx]:IsOwnUnActivate(itemId)
end

return HeroStarCompCtrl