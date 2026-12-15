local SuitsDecoListCtrl = class("SuitsDecoListCtrl")

function SuitsDecoListCtrl:ctor()
    self.decoList = {}
end

function SuitsDecoListCtrl:Start()
    local function Response(heroVid)
        self:ResponseDecoList(heroVid)
    end
    DoEvent.AddListenEvent(Evt.Evt_Suits_Deco_List, Response)
end

function SuitsDecoListCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Suits_Deco_List)
end

function SuitsDecoListCtrl:ResponseDecoList(heroVid)
    if not self.decoList[heroVid] then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.decoList[heroVid] = {}
                for _, info in ipairs(recv_data.data) do
                    local decoInfo = require("src.app.suits.data.SuitsDressInfo").new()
                    decoInfo:SetData(info)
                    table.insert(self.decoList[heroVid], decoInfo)
                end
                table.sort(self.decoList[heroVid], function(a, b)
                    return a.pos < b.pos
                end)
                DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_List, self.decoList[heroVid])
            else  
                DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_List)
            end
        end
        Network.Send_A("set@getHeroDecorations", {heroVid = heroVid}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_List, self.decoList[heroVid])
    end 
end

function SuitsDecoListCtrl:GetFirstPosDressDeco(heroVid)
    local pos = 1
    for _, info in ipairs(self.decoList[heroVid]) do
        if 3 == self:GetDecoLoadStatus(heroVid, info.pos) then
            pos = info.pos
            break
        end
    end
    return pos
end

function SuitsDecoListCtrl:GetDressDecos(heroVid)
    local _tmp1 = {}
    local list = self.decoList[heroVid]
    for _, decoInfo in pairs(list) do
        local info = decoInfo.info
        if info then
            if not _tmp1[info.setType] then
                _tmp1[info.setType] = {}
            end
            table.insert(_tmp1[info.setType], info)
        end
    end
    --
    local _tmp2 = {}
    for _, tInfo in pairs(_tmp1) do
        table.insert(_tmp2, tInfo)
    end
    table.sort(_tmp2, function(a, b)
        return #a >#b
    end)
    --
    local _t = {}
    local m
    for i = 1, #_tmp2 do
        if #_tmp2[i] > 1 then
            local _tmp3 = {info = _tmp2[i], type = "MORE"}
            table.insert(_t, _tmp3)
        else
            if nil == m then
                m = {_tmp2[i]}
                if i == #_tmp2 then
                    local _tmp3 = {info = m, type = "SINGLE"}
                    table.insert(_t, _tmp3)
                end
            else
                table.insert(m, _tmp2[i])
                local _tmp3 = {info = m, type = "SINGLE"}
                table.insert(_t, _tmp3)
                m = nil
            end
        end
    end
    return _t
end

function SuitsDecoListCtrl:GetDecoTypeNum(heroVid, pos)
    local cnt = 0
    local info = self.decoList[heroVid][pos]["info"]
    local setType = nil
    if info then
        setType = info["setType"]
        for i = 1, 6 do
            local decoInfo = self.decoList[heroVid][i]["info"]
            if decoInfo and decoInfo.setType == setType then
                cnt = cnt + 1
            end
        end
    end
    return cnt, setType
end

function SuitsDecoListCtrl:GetDecoInfo(heroVid, pos)
    return self.decoList[heroVid][pos]["info"]
end

function SuitsDecoListCtrl:GetDecoVid(heroVid, pos)
    return self.decoList[heroVid][pos]["info"]["bagVid"]
end

function SuitsDecoListCtrl:GetDecoLoadStatus(heroVid, pos)
    return self.decoList[heroVid][pos]:GetDecoLoadStatus()
end

function SuitsDecoListCtrl:SetDecoLv(heroVid, pos, lv)
    self.decoList[heroVid][pos]:SetDecoLv(lv)
end

function SuitsDecoListCtrl:SetDecoStar(heroVid, pos, star)
    self.decoList[heroVid][pos]:SetDecoStar(star)
end

function SuitsDecoListCtrl:AddDressDeconInfo(heroVid, pos, info)
    if self.decoList[heroVid] and self.decoList[heroVid][pos] then
        self.decoList[heroVid][pos]:AddDressDeconInfo(info)
        if "SuitsMgr" == PageMgr.GetCurMgrName() then
            for _, decoInfo in ipairs(self.decoList[heroVid]) do
                if decoInfo.info then
                    SuitsMgr.decoInfoCtrl:SetDecoSetNum(decoInfo.info.bagVid, 1)
                end
            end
        end
    end
end

function SuitsDecoListCtrl:DelDeconInfo(heroVid, pos)
    if self.decoList[heroVid] and self.decoList[heroVid][pos] then
        self.decoList[heroVid][pos]:DelDeconInfo()
        if "SuitsMgr" == PageMgr.GetCurMgrName() then
            for _, decoInfo in ipairs(self.decoList[heroVid]) do
                if decoInfo.info then
                    SuitsMgr.decoInfoCtrl:SetDecoSetNum(decoInfo.info.bagVid, -1)
                end
            end
        end
    end
end

return SuitsDecoListCtrl