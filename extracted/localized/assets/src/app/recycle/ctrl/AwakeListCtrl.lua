local AwakeListCtrl = class("AwakeListCtrl")

function AwakeListCtrl:ctor()
    self.list = {[1] = {}, [2] = {}}
    self.noHeroList = {} -- 未招募
    self.inFormationList = {} -- 已上阵
    self.noInFormationList = {} -- 未上阵

    self.listVid = {[1] = {}, [2] = {}}  -- vid对应的将魂信息

    -- 不同品质将魂分解的数量
    self.blueSoulNum = 0
    self.purpleSoulNum = 0
    self.orangeSoulNum = 0
    self.redSoulNum = 0
    self.qualNum = {0, 0, 0, 0, 0, 0}

    self.cnt = 0
    --
    self.TYPE = {PIECE = 1, SOLDIER = 2}
end

function AwakeListCtrl:Start()
    local function Response(tab_type)
        self:ResponseSoulList(tab_type)
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Awake_List, Response)
end

function AwakeListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Awake_List)
end

function AwakeListCtrl:ResponseSoulList(tab_type)
    -- if 0 ~= #self.list[tab_type] then
    --     DoEvent.ResponseEvent(Evt.Evt_Recycle_Awake_List, #self.list[tab_type])
    -- else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                if tab_type == self.TYPE.PIECE then
                    self:FormatPieceSoul(recv_data)
                else
                    self:FormatSoldierSoul(recv_data)
                end
            else
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Awake_List)
            end
    	end
        if tab_type == self.TYPE.SOLDIER then
    	   Network.Send_A("hero@getJxItem", {}, Recv)
        else
            Network.Send_A("hero@getJxItemChip", {}, Recv)
        end
    -- end
end

function AwakeListCtrl:FormatPieceSoul(recv_data)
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

    -- for _, v in ipairs(self.noHeroList) do
    --     v.bagInfo.notRecruit = true
    -- end
    -- for _, v in ipairs(self.inFormationList) do
    --     v.bagInfo.inFormation = true
    -- end
    -- table.mergeArray(self.list[1], self.noInFormationList)
    -- table.mergeArray(self.list[1], self.noHeroList)
    -- table.mergeArray(self.list[1], self.inFormationList)

    self.list[1] = {}
    for _, info in ipairs(recv_data.data.jxItemChipList) do
        table.insert(self.list[1], info.bagInfo)
        info.returnList = self:FormatReturnList(info.returnItemList)
        self.listVid[1][info.bagInfo.bagVid] = info

    end

    self.cnt = #self.list[1]

    DoEvent.ResponseEvent(Evt.Evt_Recycle_Awake_List, self.cnt)
end

function AwakeListCtrl:FormatReturnList( returnList )
    local list = {}
    local item_types = {}
    print("FormatReturnList")
    print(returnList)
    for i=1,#returnList do
        local item = returnList[i]
        local type = item.type
        local itemId = item.itemId
        local key = type.."_"..itemId
        local num = item.num
        local idx = item_types[key]
        if idx then
            item = returnList[idx]
            item.num = item.num + num
        else
            list[#list + 1] = item
            item_types[key] = i
        end
    end

    print("SQW")
    print(list)

    return list
end

function AwakeListCtrl:FormatSoldierSoul(recv_data)
    self.list[2] = {}
    for _, info in ipairs(recv_data.data.jxItemList) do
        table.insert(self.list[2], info.bagInfo)
        info.returnList = self:FormatReturnList(info.returnItemList)
        self.listVid[2][info.bagInfo.bagVid] = info
    end
    self.cnt = #self.list[2]

    DoEvent.ResponseEvent(Evt.Evt_Recycle_Awake_List, self.cnt)
end

function AwakeListCtrl:SortList(t)
	if t and #t == 0 then t = {} end
    table.sort(t, function(a, b)
        return a.bagInfo.quality < b.bagInfo.quality
    end)
end

function AwakeListCtrl:GetSoulList(tab_type)
    return self.list[tab_type]
end

-- 获取分解的英雄信息
function AwakeListCtrl:GetHeroInfo(heroVid)
    print("GetHeroInfo")
    for _, heroInfo in ipairs(self.list[2]) do
        if heroInfo.bagVid == heroVid then
            print("find")
            print(heroInfo)
            return heroInfo
        end
    end
    return nil
end

-- 已招募未上阵
function AwakeListCtrl:GetSoulNoArmyList()
	return self.list
end

function AwakeListCtrl:GetSoulDefByVid(tab_type, vid)
    print("GetSoulDefByVid")
    return self.listVid[tab_type][tonumber(vid)]
end

function AwakeListCtrl:GetSoulText(tab_type, vid)
    local soulDef = self:GetSoulDefByVid(tab_type, vid)
    local txt = ""
    local template = "new_common"
    if soulDef.bagInfo.inFormation then
        txt = "card_battle_allready"
        template = "new_zhanli2"
    elseif soulDef.bagInfo.notRecruit and soulDef.showLink then
        txt = "card_yuanfen"
        template = "new_touxiang_tishi"
    end
    return txt, template
end

function AwakeListCtrl:GetSoulCnt(_tbagVid, _theroVid)
	local cnt_1 = 0
    local cnt_2 = 0
    print("AwakeListCtrlGetSoulCnt")

	for _, vid in ipairs(_tbagVid) do
		if -1 ~= vid then
			local data = self:GetSoulDefByVid(1, vid)
			for i=1,#data.returnList do
                if i == 1 then
                    cnt_1 = cnt_1 + data.returnList[i].num
                else
                    cnt_2 = cnt_2 + data.returnList[i].num
                end
                print(data.returnList[i])
            end
		end
	end

    for _, vid in ipairs(_theroVid) do
        if -1 ~= vid then
            local data = self:GetSoulDefByVid(2, vid)
            for i=1,#data.returnList do
                if i == 1 then
                    cnt_1 = cnt_1 + data.returnList[i].num
                else
                    cnt_2 = cnt_2 + data.returnList[i].num
                end
            end
        end
    end
	return cnt_1,cnt_2
end

function AwakeListCtrl:RemoveSoulDefByVid(vid, tab_type)
    tab_type = tab_type or 1
    if tab_type == self.TYPE.PIECE then
        -- self:RemoveDef(self.noHeroList, vid)
        -- self:RemoveDef(self.inFormationList, vid)
        -- self:RemoveDef(self.noInFormationList, vid)
    end
    self:RemoveDef(self.list[tab_type], vid, tab_type)
    self.listVid[tab_type][tonumber(vid)] = nil
end

function AwakeListCtrl:RemoveDef(t, vid, tab_type)
    tab_type = tab_type or 1
    for k, v in ipairs(t) do
        if self.TYPE.PIECE == tab_type then
            if v.bagVid == vid then
                table.remove(t, k)
                break
            end
        else
            if v.bagVid == vid then
                table.remove(t, k)
                break
            end
        end
    end
end

return AwakeListCtrl