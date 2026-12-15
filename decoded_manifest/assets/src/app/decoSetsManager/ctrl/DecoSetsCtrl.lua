local DecoSetsCtrl = class("DecoSetsCtrl")

function DecoSetsCtrl:ctor()
	self.decoSets = {}
    self.decoList = {}
    self.setDesc = {}
    --
    self.allDecoType = 99999
end

function DecoSetsCtrl:Start()
    local function Response()
    	self:ResponseDecoList()
    end
    DoEvent.AddListenEvent(Evt.Evt_Deco_Sets_Info, Response)
end

function DecoSetsCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_Deco_Sets_Info)
end

function DecoSetsCtrl:ResponseDecoList()
    if #self.decoSets == 0 then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                table.sort(recv_data.data.decorations, function(a, b)
                    if a.pos == b.pos then
                        if a.quality == b.quality then
                            if a.star == b.star then
                                return a.lv > b.lv
                            else
                                return a.star > b.star
                            end
                        else
                            return a.quality > b.quality
                        end
                    else
                        return a.pos < b.pos
                    end
                end)
	            for _, info in pairs(recv_data.data.decorations) do
	                local decoInfo = (require "src.app.decoSetsManager.data.DecoSetsInfo").new()
	                decoInfo:SetData(info)
	                table.insert(self.decoSets, decoInfo)
                    --
                    if not self.decoList[decoInfo.setType] then
                        self.decoList[decoInfo.setType] = {}
                    end
                    table.insert(self.decoList[decoInfo.setType], decoInfo)
	            end
                self.decoList[self.allDecoType] = self.decoSets
                self.setDesc = recv_data.data.setDesc
                DoEvent.ResponseEvent(Evt.Evt_Deco_Sets_Info, self.decoSets)
            else  
                DoEvent.ResponseEvent(Evt.Evt_Deco_Sets_Info)
            end
        end
        Network.Send_A("set@getDecorations", {decorationType = 0, position = 0}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Deco_Sets_Info, self.decoSets)
    end	
end

function DecoSetsCtrl:GetSetDesc()
    return self.setDesc
end

function DecoSetsCtrl:GetSetName(setType)
    for _, info in ipairs(self.setDesc) do
        if setType == info.setType then
            return info.name
        end
    end
    return Utils.GetString("deco_manager_info_8")
end

function DecoSetsCtrl:GetDecoNum(setType)
    if self.decoList[setType] then
        return #self.decoList[setType]
    else
        return 0
    end
end

function DecoSetsCtrl:GetDecoListByType(setType, pos)
    setType = setType or self.allDecoType
    local _t = {}
    local _tDeco = self.decoList[setType] or {}
    if not pos then
        _t = _tDeco
    else
        for _, info in ipairs(_tDeco) do
            if pos == info.pos then
                table.insert(_t, info)
            end
        end
    end
    return _t
end

function DecoSetsCtrl:GetDecoInfoByVid(bagVid)
    for _, info in ipairs(self.decoSets) do
        if info.bagVid == bagVid then
            return info
        end
    end
end

function DecoSetsCtrl:UnLoadDeco(bagVid)
    local decoInfo = self:GetDecoInfoByVid(bagVid)
    decoInfo.champId = nil
    decoInfo.heroName = nil
    decoInfo.heroVid = nil
end

function DecoSetsCtrl:DressDeco(bagVid, champId, heroName, heroVid)
    local decoInfo = self:GetDecoInfoByVid(bagVid)
    decoInfo.champId = champId
    decoInfo.heroName = heroName
    decoInfo.heroVid = heroVid
end

function DecoSetsCtrl:ReplaceDeco(preVid, aftVid, champId, heroName, heroVid)
    self:UnLoadDeco(preVid)
    self:DressDeco(aftVid, champId)
end

return DecoSetsCtrl