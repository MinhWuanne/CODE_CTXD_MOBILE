local HeroListCtrl = class("HeroListCtrl")

function HeroListCtrl:ctor()
    self.heros_array = {}
end

function HeroListCtrl:Start()
    local function Response()
        self:ResponseTreasureList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Hero_List, Response)
end

function HeroListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Hero_List)
end

function HeroListCtrl:ResponseTreasureList()
    if #self.heros_array == 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                for _, hero_info in pairs(recv_data.data) do
                    local hero_def = (require "src.app.drawCard.data.HeroDef").new()
                    hero_def:SetData(hero_info)
                    table.insert(self.heros_array, hero_def)
                end
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Hero_List, #self.heros_array)
            else  
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Hero_List)
            end
        end
        Network.Send_A("hero@getCanRebornHeros", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Hero_List, #self.heros_array)
    end 
end

function HeroListCtrl:GetHeroDefByVid(hero_vid)
    local hero_def = nil
    for _, hero in pairs(self.heros_array) do
        if hero.hero_vid == hero_vid then
            hero_def = hero
            break
        end
    end
    return hero_def
end

function HeroListCtrl:GetHerosList()
    return self.heros_array
end

-- 移除已重生的英雄（重生用）
function HeroListCtrl:RemoveHeroDefByVid(vid)
    for k, hero_def in ipairs(self.heros_array) do
        if hero_def.hero_vid == vid then
            table.remove(self.heros_array, k)
            break
        end
    end
end

return HeroListCtrl