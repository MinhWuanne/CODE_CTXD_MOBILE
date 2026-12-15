local FinalInfoCtrl = class("FinalInfoCtrl")

function FinalInfoCtrl:ctor()
	self.finalInfo = nil
end

function FinalInfoCtrl:Start()
    local function Response()
    	self:RequestFinalInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Arena_Final_Info, Response)
    --
    AppUser.AddPush("push@arenaWatchStart", "FinalInfoCtrl", function(pushData) self:PushFunc(pushData, "WATCHBATTLE") end)
    AppUser.AddPush("push@arenaGroupFinish", "FinalInfoCtrl", function(pushData) self:PushFunc(pushData, "GROUPFINISH") end)
    AppUser.AddPush("push@arenaFinalGroupChange", "FinalInfoCtrl", function(pushData) self:PushFunc(pushData, "GROUPCHANGE") end)
end

function FinalInfoCtrl:Over()
    AppUser.RemovePush("push@arenaWatchStart", "FinalInfoCtrl")
    AppUser.AddPush("push@arenaGroupFinish", "FinalInfoCtrl")
    AppUser.AddPush("push@arenaFinalGroupChange", "FinalInfoCtrl")
	DoEvent.RemoveListenEvent(Evt.Evt_Arena_Final_Info)
end

function FinalInfoCtrl:RequestFinalInfo()
    if self.finalInfo then
        DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Info, self.finalInfo)
    else
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
            	self.finalInfo = require("src.app.arena.data.FinalInfo").new()
            	self.finalInfo:SetData(recv_data.data)
                DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Info, self.finalInfo)
            else
                DoEvent.ResponseEvent(Evt.Evt_Arena_Final_Info)
            end
    	end
        Network.Send_A("cross@arenaFinalInfo", {}, Recv)
    end
end

function FinalInfoCtrl:GetFinalInfo()
    return self.finalInfo
end

function FinalInfoCtrl:ResetFinalInfo()
    self.finalInfo = nil
end

function FinalInfoCtrl:GetGroupList()
	return self.finalInfo.groupList
end

function FinalInfoCtrl:GetGroupInfoByIndex(idx)
    return self.finalInfo:GetGroupInfoById(idx)
end

function FinalInfoCtrl:GetGroupInfoById(groupId)
    return self.finalInfo:GetGroupInfoById(groupId)
end

function FinalInfoCtrl:GetGroupListByStage(stage)
    return self.finalInfo:GetGroupListByStage(stage)
end

function FinalInfoCtrl:SetStakeState(groupId, uniqueId)
    local groupInfo, _ = self:GetGroupInfoById(groupId)
    groupInfo.stakeState = true
    self.finalInfo:SetUniqueIdByGroupId(groupId, uniqueId)
end

function FinalInfoCtrl:SetNextMatchTime(leftTime)
    self.finalInfo:SetNextMatchTime(leftTime)
end


function FinalInfoCtrl:PushFunc(pushData, tag)
    if "WATCHBATTLE" == tag then
        if self.finalInfo then
            for _, info in ipairs(self.finalInfo.groupList) do
                if pushData.data.groupId == info.groupId then
                    if 0 == pushData.data.state then
                        info.previewBattle = true
                        info.canWatch = false
                        info.isStopStake = true
                    elseif 1 == pushData.data.state then
                        info.battleId = pushData.data.battleId
                        info.isStopStake = true
                        info.canWatch = true
                        info.previewBattle = false
                    else
                        info.canWatch = false
                        info.previewBattle = false
                        info.isStopStake = false                        
                    end
                end
            end
            self.finalInfo:SetGroupStatus()
        end
    elseif "GROUPFINISH" == tag then
        self.finalInfo = nil
    elseif "GROUPCHANGE" == tag then
        if self.finalInfo then      
            for _, info in pairs(self.finalInfo.groupList) do
                if pushData.data.groupId == info.groupId then
                    info.attWinCount = pushData.data.attWinCount
                    info.defWinCount = pushData.data.defWinCount
                    info.canWatch = false
                    --
                    self.finalInfo:SetGroupResult(info)
                end
            end
        end
    end
end

return FinalInfoCtrl