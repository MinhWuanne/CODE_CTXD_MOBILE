local ChariotCtrl = class("ChariotCtrl")

function ChariotCtrl:ctor()
    self.list = {}
    self.cnt = 0
end

function ChariotCtrl:Start()
    self:AddListener()
end

function ChariotCtrl:Over()
    DoEvent.RemoveListenEvent(Evt.Evt_Chariot_List)
end

function ChariotCtrl:AddListener( )
    DoEvent.RemoveListenEvent(Evt.Evt_Chariot_List)
    local function Response( param )
        self:ResponseChariotList( param )
    end
    DoEvent.AddListenEvent(Evt.Evt_Chariot_List, Response)
end

function ChariotCtrl:ResponseChariotList( param )
    local cal = param.func
    if 0 ~= #self.list then
        cal(self.list)
        DoEvent.ResponseEvent(Evt.Evt_Chariot_List, #self.list)
    else        
    	local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.list = {}
                for i=1,#recv_data.data do
                    self.list[i] = {}
                    self.list[i].chariotInfo = recv_data.data[i]
                end
                cal(self.list)
                DoEvent.ResponseEvent(Evt.Evt_Chariot_List, #self.list)
            else
                DoEvent.ResponseEvent(Evt.Evt_Chariot_List)
            end
    	end
    	Network.Send_A("chariot@getCanRebornList", {}, Recv)
    end
end

function ChariotCtrl:GetChariotList()
    return self.list
end


function ChariotCtrl:GetChariotDefByVid(bagVid)
    for _, v in ipairs(self.list) do
        if v.chariotInfo.chariotVid == bagVid then
            return v
        end
    end
    return nil
end

function ChariotCtrl:GetRewards( sel_bagVid )
    self.rewards = {}
    for idx=1,#sel_bagVid do

        if sel_bagVid[idx] ~= -1 then
            for i=1,#self.list do
                local vid = self.list[i].chariotInfo.chariotVid
                if vid == sel_bagVid[idx] then
                    for _, info in ipairs(self.list[i].tranferList) do
                        self.rewards[#self.rewards + 1] = info
                    end
                    break
                end
            end
        end
    end
    return self.rewards
end

function ChariotCtrl:RemoveChariotDefByVid(bagVid)
    if bagVid ~= -1 then
        for i=1,#self.list do
            local vid = self.list[i].chariotInfo.chariotVid
            if vid == bagVid then
                print("find")
                table.remove(self.list, i)
                break
            end
        end
    end
    print(self.list)
end


return ChariotCtrl