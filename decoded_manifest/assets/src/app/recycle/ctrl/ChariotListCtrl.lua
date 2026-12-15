local ChariotListCtrl = class("ChariotListCtrl")

function ChariotListCtrl:ctor()
    self.list = {[1] = {}, [2] = {}}
    self.noHeroList = {} -- 未招募
    self.inFormationList = {} -- 已上阵
    self.noInFormationList = {} -- 未上阵

    self.listVid = {[1] = {}, [2] = {},[3] = {}}  -- vid对应的将魂信息

    -- 不同品质将魂分解的数量
    self.blueSoulNum = 0
    self.purpleSoulNum = 0
    self.orangeSoulNum = 0
    self.redSoulNum = 0
    self.qualNum = {0, 0, 0, 0, 0, 0}

    self.cnt = 0
    --
    self.TYPE = {PIECE = 1, SOLDIER = 2 , AWEAKING = 3}
end

function ChariotListCtrl:Start()
    self:AddListener()
end

function ChariotListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Chariot_List)
end

function ChariotListCtrl:AddListener( )
    DoEvent.RemoveListenEvent(Evt.Evt_Chariot_List)
    local function Response(param)
        self:ResponseSoulList(param)
    end
    DoEvent.AddListenEvent(Evt.Evt_Chariot_List, Response)
end

function ChariotListCtrl:ResponseSoulList(param)
    -- if 0 ~= #self.list[tab_type] then
    --     DoEvent.ResponseEvent(Evt.Evt_Chariot_List, #self.list[tab_type])
    -- else
        local tab_type = param.id
        local cal = param.func
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if tab_type == self.TYPE.PIECE then
                    self:FormatPieceSoul(recv_data)
                elseif tab_type == self.TYPE.SOLDIER then
                    self:FormatSoldierSoul(recv_data)
                else
                    self:FormatItem(recv_data)
                end
                -- print("ResponseSoulList")
                -- print(self.list[tab_type])
                cal(self.list[tab_type])
                DoEvent.ResponseEvent(Evt.Evt_Chariot_List, self.cnt)
            else
                DoEvent.ResponseEvent(Evt.Evt_Chariot_List)
            end
        end
        if tab_type == self.TYPE.PIECE then
           Network.Send_A("chariot@getChariotChips", {}, Recv)
        elseif tab_type == self.TYPE.SOLDIER then
            Network.Send_A("chariot@getCanDecomposeList", {}, Recv)
        else
            Network.Send_A("chariot@getChariotUpStarItems", {}, Recv)
        end
    -- end
end

function ChariotListCtrl:FormatPieceSoul(recv_data)
    -- self.qualNum[3] = recv_data.data.blueSoulNum
    -- self.qualNum[4] = recv_data.data.purpleSoulNum
    -- self.qualNum[5] = recv_data.data.orangeSoulNum
    -- self.qualNum[6] = recv_data.data.redSoulNum
    -- self.noHeroList = recv_data.data.noHeroList
    -- self.inFormationList = recv_data.data.inFormationList
    -- self.noInFormationList = recv_data.data.noInFormationList
    -- self:SortList(self.noHeroList)
    -- self:SortList(self.inFormationList)
    -- self:SortList(self.noInFormationList)

    for _, v in ipairs(self.noHeroList) do
        v.bagInfo.notRecruit = true
    end
    for _, v in ipairs(self.inFormationList) do
        v.bagInfo.inFormation = true
    end
    self.list[1] = recv_data.data
    -- table.mergeArray(self.list[1], self.noInFormationList)
    -- table.mergeArray(self.list[1], self.noHeroList)
    -- table.mergeArray(self.list[1], self.inFormationList)

    for _, v in ipairs(self.list[1]) do
        self.listVid[1][v.bagInfo.bagVid] = v
    end
    self.cnt = #self.list[1]

    -- DoEvent.ResponseEvent(Evt.Evt_Chariot_List, self.cnt)
end

function ChariotListCtrl:FormatSoldierSoul(recv_data)
    self.list[2] = {}
    print("FormatSoldierSoul")
    for _, info in ipairs(recv_data.data) do
        -- info.heroInfo.showLink = info.showLink
        -- table.insert(self.list[2], info.heroInfo)
        self.listVid[2][tonumber(info.chariotInfo.chariotVid)] = info
    end
    
    self.list[2] = recv_data.data
    self.cnt = #self.list[2]

    -- DoEvent.ResponseEvent(Evt.Evt_Chariot_List, self.cnt)
end

function ChariotListCtrl:FormatItem(recv_data)
    self.list[3] = {}
    for _, info in ipairs(recv_data.data) do
        -- info.heroInfo.showLink = info.showLink
        -- table.insert(self.list[2], info.heroInfo)
        self.listVid[3][info.upStarItem.itemId] = info
    end
    self.list[3] = recv_data.data
    self.cnt = #self.list[3]

    -- DoEvent.ResponseEvent(Evt.Evt_Chariot_List, self.cnt)
end

function ChariotListCtrl:SortList(t)
    if t and #t == 0 then t = {} end
    table.sort(t, function(a, b)
        return a.bagInfo.quality < b.bagInfo.quality
    end)
end

function ChariotListCtrl:GetChariotChipList(tab_type)
    return self.list[tab_type]
end

-- 获取分解的英雄信息
function ChariotListCtrl:GetChariotInfo(heroVid)
    for _, heroInfo in ipairs(self.list[2]) do
        if heroInfo.chariotInfo.chariotVid == heroVid then
            return heroInfo
        end
    end
    return nil
end

-- 已招募未上阵
function ChariotListCtrl:GetSoulNoArmyList()
    return self.list[2]
end

function ChariotListCtrl:GetChariotDefByVid(tab_type, vid)
    return self.listVid[tab_type][tonumber(vid)]
end

function ChariotListCtrl:GetChariotText(tab_type, vid)
    local soulDef = self:GetChariotDefByVid(tab_type, vid)
    local txt = ""
    local template = "new_common"
    if soulDef.bagInfo and soulDef.bagInfo.inFormation then
        txt = "card_battle_allready"
        template = "new_zhanli2"
    elseif soulDef.bagInfo and soulDef.bagInfo.notRecruit and soulDef.showLink then
        txt = "card_yuanfen"
        template = "new_touxiang_tishi"
    end
    return txt, template
end

function ChariotListCtrl:GetChariotCnt(_tbagVid, _theroVid,_titemVid)
    print("GetChariotCnt")
    local cnt = 0
    for _, vid in ipairs(_tbagVid) do
        if -1 ~= vid then
            local data = self:GetChariotDefByVid(1, vid)
            local num = data.decomposeItem.num * data.bagInfo.num
            cnt = cnt + num
        end
    end
    for _, vid in ipairs(_theroVid) do
        if -1 ~= vid then
            local data = self:GetChariotDefByVid(2, vid)
            if data then
                cnt = cnt + data.returnedItem
            end
        end
    end
    for _, vid in ipairs(_titemVid) do
        if -1 ~= vid then
            local data = self:GetChariotDefByVid(3, vid)
            if data then
                cnt = cnt + data.transferred.num * data.upStarItem.num
            end
        end
    end
    return cnt
end

function ChariotListCtrl:GetRewards( vids )
    local rewards = {}
    local idxs = {}
    for i=1,#vids do
        local vid = vids[i]
        if vid ~= -1 then
            local datas = self:GetChariotDefByVid(2,vid)
            local rwds = datas.returnedItem
            for i=1,#rwds do
                local reward = rwds[i]
                local itemId = reward.itemId
                local type = reward.type
                local idx = idxs[type.."_"..itemId]
                if idx then
                    local rwd = rewards[idx]
                    rwd.num = rwd.num + reward.num
                else
                    rewards[#rewards + 1] = clone(reward)
                    idxs[type.."_"..itemId] = #rewards
                end
            end
        end
    end
    return rewards
end

function ChariotListCtrl:RemoveChariotDefByVid(vid, tab_type)
    tab_type = tab_type or 1
    if tab_type == self.TYPE.PIECE then
        self:RemoveDef(self.noHeroList, vid)
        self:RemoveDef(self.inFormationList, vid)
        self:RemoveDef(self.noInFormationList, vid)
    end
    self:RemoveDef(self.list[tab_type], vid, tab_type)
    self.listVid[tab_type][tonumber(vid)] = nil
end

function ChariotListCtrl:RemoveDef(t, vid, tab_type)
    tab_type = tab_type or 1
    for k, v in ipairs(t) do
        if self.TYPE.PIECE == tab_type then
            if v.bagVid == vid then
                table.remove(t, k)
                break
            end
        elseif tab_type == self.TYPE.SOLDIER then
            if v.chariotInfo.chariotVid == vid then
                table.remove(t, k)
                break
            end
        else
            if v.upStarItem.itemId == vid then
                table.remove(t, k)
                break
            end
        end
    end
end

return ChariotListCtrl