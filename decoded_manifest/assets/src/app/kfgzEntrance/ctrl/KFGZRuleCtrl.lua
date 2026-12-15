local KFGZRuleCtrl = class("KFGZRuleCtrl")

function KFGZRuleCtrl:ctor()
	self.ruleInfo = nil
end

function KFGZRuleCtrl:Start()
    local function Response()
    	self:RequestKFRule()
    end
    DoEvent.AddListenEvent(Evt.Evt_CrossFight_Rule, Response)
    --
    AppUser.AddPush("push@cross", "KFGZRuleCtrl", function(pushInfo) self:PushFunc(pushInfo) end)
end

function KFGZRuleCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_CrossFight_Rule)
    --
    AppUser.RemovePush("push@cross", "KFGZRuleCtrl")
end

function KFGZRuleCtrl:RequestKFRule()
    if not self.ruleInfo then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.ruleInfo = (require "src.app.kfgzEntrance.data.KFGZRuleData").new()
                self.ruleInfo:SetData(recv_data.data)
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rule, self.ruleInfo)
            else  
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rule)
            end
        end
        Network.Send_A("cross@getNationScore", {}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_CrossFight_Rule, self.ruleInfo)
    end
end

function KFGZRuleCtrl:GetKFRuleInfo()
	return self.ruleInfo
end

function KFGZRuleCtrl:GetDivInfoByDiv(div)
	return self.ruleInfo:GetDivInfoByDiv(div)
end

function KFGZRuleCtrl:GetDivisonsByDiv(div)
    return self.ruleInfo:GetDivisonsByDiv(div)
end

-- 当前段位及下一段位第一个
function KFGZRuleCtrl:GetDivisonsByDivEx(div)
    local _t1 = self.ruleInfo:GetDivisonsByDiv(div)
    local _t2 = self.ruleInfo:GetDivisonsByDiv(div+1)
    if _t2 then
        table.insert(_t1, _t2[1])
    end
    return _t1
end


-----------------------------------------------

function KFGZRuleCtrl:SetDivRewardStatus(div, status)
	self.ruleInfo:SetDivRewardStatus(div, status)
end

function KFGZRuleCtrl:CanReward()
    return self.ruleInfo:CanReward()
end


function KFGZRuleCtrl:PushFunc(pushInfo)
    if self.ruleInfo then
        self.ruleInfo.cd        = pushInfo.data.cd
        self.ruleInfo.action    = pushInfo.data.action
        self.ruleInfo.zoonName  = pushInfo.data.zoonName
        self.ruleInfo.nextTime  = pushInfo.data.nextTime
        self.ruleInfo.seasonOver= pushInfo.data.seasonOver
    end
end

return KFGZRuleCtrl