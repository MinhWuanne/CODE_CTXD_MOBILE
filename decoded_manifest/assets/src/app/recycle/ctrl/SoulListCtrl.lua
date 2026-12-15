local SoulListCtrl = class("SoulListCtrl")

function SoulListCtrl:ctor()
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
    self.qualNum = {}

    self.cnt = 0
    --
    self.TYPE = {PIECE = 1, SOLDIER = 2}
end

function SoulListCtrl:Start()
    local function Response(tab_type)
        self:ResponseSoulList(tab_type)
    end
    DoEvent.AddListenEvent(Evt.Evt_Recycle_Soul_List, Response)
end

function SoulListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Recycle_Soul_List)
end

function SoulListCtrl:ResponseSoulList(tab_type)
    -- if 0 ~= #self.list[tab_type] then
    --     DoEvent.ResponseEvent(Evt.Evt_Recycle_Soul_List, #self.list[tab_type])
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
                DoEvent.ResponseEvent(Evt.Evt_Recycle_Soul_List)
            end
    	end
        if tab_type == self.TYPE.PIECE then
    	   Network.Send_A("hero@getHeroChips", {}, Recv)
        else
            Network.Send_A("hero@getCanDecomposeHeros", {}, Recv)
        end
    -- end
end

function SoulListCtrl:FormatPieceSoul(recv_data)
    -- self.qualNum[3] = recv_data.data.blueSoulNum
    -- self.qualNum[4] = recv_data.data.purpleSoulNum
    -- self.qualNum[5] = recv_data.data.orangeSoulNum
    -- self.qualNum[6] = recv_data.data.redSoulNum

    for i = 1, HeroMgr.HERO_MAX_STAR, 1 do
        local num = recv_data.data[Utils.GetQuality(i).."SoulNum"] or 0
        table.insert(self.qualNum, num)
    end

    self.noHeroList = recv_data.data.noHeroList
    self.inFormationList = recv_data.data.inFormationList
    self.noInFormationList = recv_data.data.noInFormationList
    self:SortList(self.noHeroList)
    self:SortList(self.inFormationList)
    self:SortList(self.noInFormationList)

    for _, v in ipairs(self.noHeroList) do
        v.bagInfo.notRecruit = true
    end
    for _, v in ipairs(self.inFormationList) do
        v.bagInfo.inFormation = true
    end
    self.list[1] = {}
    table.mergeArray(self.list[1], self.noInFormationList)
    table.mergeArray(self.list[1], self.noHeroList)
    table.mergeArray(self.list[1], self.inFormationList)

    for _, v in ipairs(self.list[1]) do
        self.listVid[1][v.bagInfo.bagVid] = v
    end
    self.cnt = #self.list[1]

    DoEvent.ResponseEvent(Evt.Evt_Recycle_Soul_List, self.cnt)
end

function SoulListCtrl:FormatSoldierSoul(recv_data)
    self.list[2] = {}
    for _, info in ipairs(recv_data.data) do
        info.heroInfo.showLink = info.showLink
        table.insert(self.list[2], info.heroInfo)
        self.listVid[2][info.heroInfo.vid] = info.soulInfo
    end
    self.cnt = #self.list[2]

    DoEvent.ResponseEvent(Evt.Evt_Recycle_Soul_List, self.cnt)
end

function SoulListCtrl:SortList(t)
	if t and #t == 0 then t = {} end
    table.sort(t, function(a, b)
        return a.bagInfo.quality < b.bagInfo.quality
    end)
end

function SoulListCtrl:GetSoulList(tab_type)
    return self.list[tab_type]
end

-- 获取分解的英雄信息
function SoulListCtrl:GetHeroInfo(heroVid)
    for _, heroInfo in ipairs(self.list[2]) do
        if heroInfo.vid == heroVid then
            return heroInfo
        end
    end
    return nil
end

-- 已招募未上阵
function SoulListCtrl:GetSoulNoArmyList()
	return self.noInFormationList
end

function SoulListCtrl:GetSoulDefByVid(tab_type, vid)
    return self.listVid[tab_type][tonumber(vid)]
end

function SoulListCtrl:GetSoulText(tab_type, vid)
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

function SoulListCtrl:GetSoulCnt(_tbagVid, _theroVid)
	local cnt = 0
	for _, vid in ipairs(_tbagVid) do
		if -1 ~= vid then
			local data = self:GetSoulDefByVid(1, vid)
			local num = data.bagInfo.num
			cnt = cnt + self.qualNum[data.bagInfo.quality] * num
		end
	end
    for _, vid in ipairs(_theroVid) do
        if -1 ~= vid then
            local data = self:GetSoulDefByVid(2, vid)
            cnt = cnt + data.num
        end
    end
	return cnt
end

function SoulListCtrl:RemoveSoulDefByVid(vid, tab_type)
    tab_type = tab_type or 1
    if tab_type == self.TYPE.PIECE then
        self:RemoveDef(self.noHeroList, vid)
        self:RemoveDef(self.inFormationList, vid)
        self:RemoveDef(self.noInFormationList, vid)
    end
    self:RemoveDef(self.list[tab_type], vid, tab_type)
    self.listVid[tab_type][tonumber(vid)] = nil
end

function SoulListCtrl:RemoveDef(t, vid, tab_type)
    tab_type = tab_type or 1
    for k, v in ipairs(t) do
        if self.TYPE.PIECE == tab_type then
            if v.bagVid == vid then
                table.remove(t, k)
                break
            end
        else
            if v.vid == vid then
                table.remove(t, k)
                break
            end
        end
    end
end

return SoulListCtrl