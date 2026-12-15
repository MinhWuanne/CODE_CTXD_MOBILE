local KfyzTaskInfoCtrl = class("KfyzTaskInfoCtrl")

function KfyzTaskInfoCtrl:ctor()
	self.taskInfo = nil
end

function KfyzTaskInfoCtrl:Start()
    local function Response()
        self:RequestInfo()
    end
    DoEvent.AddListenEvent(Evt.Evt_Kfyz_Task_Info, Response)
end

function KfyzTaskInfoCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Kfyz_Task_Info)
end

function KfyzTaskInfoCtrl:RequestInfo()
	local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
        	local taskId = recv_data.data.taskId
        	self.taskInfo = require("src.app.kfyzTask.data.KfyzTaskData").new()
        	self.taskInfo:SetData(recv_data.data["taskData"..taskId])
            DoEvent.ResponseEvent(Evt.Evt_Kfyz_Task_Info, self.taskInfo)
        else
            DoEvent.ResponseEvent(Evt.Evt_Kfyz_Task_Info)
        end
	end
    Network.Send_A("yz@getNationTaskInfo", {}, Recv)
end

function KfyzTaskInfoCtrl:GetRequestById(requestId)
	return self.taskInfo:GetRewardById(requestId)
end

function KfyzTaskInfoCtrl:GetRewardRatio()
    return self.taskInfo:GetRewardRatio()
end

function KfyzTaskInfoCtrl:GetTargetIntro()
    return self.taskInfo:GetTargetIntro()
end

return KfyzTaskInfoCtrl