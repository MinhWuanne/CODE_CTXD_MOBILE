local SuitsDecoInfoCtrl = class("SuitsDecoInfoCtrl")

function SuitsDecoInfoCtrl:ctor()
    self.decoInfoList = {}
end

function SuitsDecoInfoCtrl:Start()
    local function Response(args)
        self:ResponseDecoList(args[1], args[2], args[3])
    end
    DoEvent.AddListenEvent(Evt.Evt_Suits_Deco_Info, Response)
end

function SuitsDecoInfoCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Suits_Deco_Info)
end

function SuitsDecoInfoCtrl:ResponseDecoList(bagVid, heroVid, pos)
    if not self.decoInfoList[bagVid] then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                local decoInfo = require("src.app.suits.data.SuitsDecoInfo").new()
                decoInfo:SetData(recv_data.data)
                self.decoInfoList[bagVid] = decoInfo
                DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoList[bagVid])
            else  
                DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_Info)
            end
        end
        Network.Send_A("set@getDecorationInfo", {bagVid = bagVid, heroVid = heroVid, position = pos}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_Suits_Deco_Info, self.decoInfoList[bagVid])
    end 
end

function SuitsDecoInfoCtrl:GetDecoInfoByVid(vid)
    return self.decoInfoList[vid]
end

function SuitsDecoInfoCtrl:IsAllDecoActivate(vid)
    return self.decoInfoList[vid]:IsAllDecoActivate()
end

function SuitsDecoInfoCtrl:GetNextActivateIdx(vid)
    return self.decoInfoList[vid]:GetNextActivateIdx()
end

function SuitsDecoInfoCtrl:SetDecoSetNum(vid, addnum)
    if self.decoInfoList[vid] then
        self.decoInfoList[vid]:SetDecoSetNum(addnum)
    end
end

function SuitsDecoInfoCtrl:GetDeltaAttr(preInfo, currInfo)
    local _tAttr = {}
    local _t1 = string.split(currInfo.mainAttr.currMainStr, ",")
    local _t2 = string.split(preInfo.mainAttr.currMainStr, ",")
    local addVal = tonumber(_t1[#_t1]) - tonumber(_t2[#_t2])
    addVal = tonumber(string.format("%.2f",addVal))
    if addVal > 0 then
        _t1[#_t1] = addVal
        local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
        attrDef:SetData(table.concat(_t1, ","))
        _tAttr[_t1[1]] = attrDef:GetValueString(true)
    end
    --
    for i, currattr in ipairs(currInfo.extraAttr.attrs) do
        local preattr = preInfo.extraAttr.attrs[i]
        if currattr.isActivated and not preattr.isActivated then
            local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
            attrDef:SetData(currattr.delta)
            local _t = string.split(currattr.delta, ",")
            _tAttr[_t[1]] = attrDef:GetValueString(true)
        else
            local _t1 = string.split(currattr.delta, ",")
            local _t2 = string.split(preattr.delta, ",")
            local addVal = tonumber(_t1[#_t1]) - tonumber(_t2[#_t2])
            if addVal > 0 then
                _t1[#_t1] = addVal
                local attrDef = require("src.app.hero.model.AttributeRewardDef").new()
                attrDef:SetData(table.concat(_t1, ","))
                _tAttr[_t1[1]] = attrDef:GetValueString(true)
            end
        end
    end
    return _tAttr
end

function SuitsDecoInfoCtrl:ResetDecoInfo(vid)
    self.decoInfoList[vid] = nil
end

return SuitsDecoInfoCtrl