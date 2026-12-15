local KFGZGroupCtrl = class("KFGZGroupCtrl")

function KFGZGroupCtrl:ctor()
	self.groupList = {}
end

function KFGZGroupCtrl:Start()
    local function Response(turn_id)
    	self:RequestKFGroup(turn_id)
    end
    DoEvent.AddListenEvent(Evt.Evt_CrossFight_Group, Response)
    --
    AppUser.AddPush("push@cross", "KFGZGroupCtrl", function(pushInfo) self:PushFunc(pushInfo) end)
end

function KFGZGroupCtrl:Over()
	DoEvent.RemoveListenEvent(Evt.Evt_CrossFight_Group)
    --
    AppUser.RemovePush("push@cross", "KFGZGroupCtrl")
end

function KFGZGroupCtrl:RequestKFGroup(turn_id)
    if 0 == turn_id or not self.groupList[turn_id] then
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                --
                local groupInfo = (require "src.app.kfgzEntrance.data.KFGZGroupData").new()
                groupInfo:SetData(recv_data.data)
                self.groupList[groupInfo.turnId] = groupInfo
                --
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Group, self.groupList[groupInfo.turnId])
            else
                DoEvent.ResponseEvent(Evt.Evt_CrossFight_Group)
            end
        end
        Network.Send_A("cross@getCrossGroup", {turnId = turn_id}, Recv)
    else
        DoEvent.ResponseEvent(Evt.Evt_CrossFight_Group, self.groupList[turn_id])
    end
end

function KFGZGroupCtrl:GetGroupInfo(turnId)
	return self.groupList[turnId]
end

function KFGZGroupCtrl:GetGroupTurnsEx(turnId)
	return self.groupList[turnId]:GetGroupTurnsEx()
end

function KFGZGroupCtrl:ResetGroupInfo()
    self.groupList = {}
end


------------------------------

function KFGZGroupCtrl:PushFunc(pushInfo)
    if pushInfo.data.action == "taskStart" then
        self:ResetGroupInfo()
    end
end

return KFGZGroupCtrl