local ReinListCtrl = class("ReinListCtrl")

function ReinListCtrl:ctor()
    self.heros_array = {}
end

function ReinListCtrl:Start()
    local function Response(args)
        local idx = args[1]
        local id = args[2]
        self:ResponseTreasureList(idx,id)
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Rein_List, Response)
end

function ReinListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Rein_List)
end

function ReinListCtrl:ResponseTreasureList(idx,id)
    if true then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            self.heros_array = {}
            if UserDefine.MsgRecvOK == recv_data.state then
                local data = recv_data.data.heroList or recv_data.data

                for i=1,#data do
                    local hero_info = data[i].heroInfo
                    local hero_def = (require "src.app.drawCard.data.HeroDef").new()
                    hero_def:SetData(hero_info)
                    table.insert(self.heros_array, hero_def)
                    hero_def.ifOwn = data[i].ifOwn
                end
                self:SetCostInfo(recv_data.data.costList,recv_data.data.ownNumList)
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Rein_List, #self.heros_array)
            else  
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Rein_List)
            end
        end
        local messages = {"hero@getLunhuiSourceList","hero@getLunhuiTargetList"}
        local parms = {heroId = id}
        Network.Send_A(messages[idx], parms, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Recycle_Rein_List, #self.heros_array)
    end 
end

function ReinListCtrl:GetHeroDefByVid(champ_id)
    local hero_def = nil
    print("ReinListCtrl:GetHeroDefByVid")
    print(self.heros_array)
    print(champ_id)
    for _, hero in pairs(self.heros_array) do
        if hero.champ_id == champ_id then
            hero_def = hero
            break
        end
    end
    return hero_def
end

function ReinListCtrl:GetHerosList()
    return self.heros_array
end

function ReinListCtrl:GetCostInfo( quality )
    local info = nil
    if quality == 5 then
        info = self.cost_info[1].cost
    elseif quality == 6 then
        info = self.cost_info[2].cost
    else
        info = self.cost_info[3].cost
    end
    return info
end

function ReinListCtrl:SetCostInfo( cost_info )
    if not cost_info then
        return
    end
    self.cost_info = {}
    for i=1,#cost_info do
        local temp = cost_info[i]
        local info = {}
        info.cost = temp.cost
        for i=1,#temp.ownNumList do
            local own_info = temp.ownNumList[i]
            if own_info.itemType == info.cost[2].type then
                info.cost[2].has_num = own_info.ownNum
                break
            end
        end
        self.cost_info[#self.cost_info + 1] = info

    end
end

-- 移除已重生的英雄（重生用）
function ReinListCtrl:RemoveHeroDefByVid(champ_id)
    for k, hero_def in ipairs(self.heros_array) do
        if hero_def.champ_id == champ_id then
            table.remove(self.heros_array, k)
            break
        end
    end
end

return ReinListCtrl