local UIHonorChest = class("UIHonorChest")

function UIHonorChest:ctor(node)
	self.chest_num = 0
	self.radius = 70

	-- self.ui_root = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/honor_chest.layout", true)
 --    wolf.UnitUIMgr:GetInstance():ShowUI(self.ui_root)
 --    wolf.UnitUIMgr:GetInstance():ToTop(self.ui_root)

 --    self.panle_honor = wolf.UnitUIMgr:GetUINode(self.ui_root, "honor/panle_honor")
 --    self.honor_chest = wolf.UnitUIMgr:GetUINode(self.panle_honor, "honor_chest")
 --    self.num = wolf.UnitUIMgr:GetUINode(self.honor_chest, "num")
 --    self.btn = wolf.UnitUIMgr:GetUINode(self.honor_chest, "btn")

 --    self.chest_node = wolf.UnitUIMgr:GetUINode(MainUI.GetUI(), "Layout_btn/btn_bg/honor_chest")

 --    self.panle_honor:Hide()

 --    local function CloseHonorChestView()
 --    	PageMgr.CloseView()
 --    	self:Over()
 --    end
 --    self.ui_root:AddEventLua(Evt.Evt_Core_UI_Window_Click, CloseHonorChestView)

 --    local function OpenChest()
 --    	if self.chest_num == 0 then
 --    		CloseHonorChestView()
 --    		return
 --    	else
 --            CloseHonorChestView()
 --    		self:ObtainHonorChest()
 --    	end
 --    end
 --    self.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, OpenChest)

    -- 功勋宝箱UI不要
    self.honor_chest = node
    self:ObtainHonorChest()
end

function UIHonorChest:Start()
	-- self.panle_honor:Show()
 --    self.chest_node:Hide()
 --    self.honor_listenr = ValueModify.AddEventListen(ValueModify.type.honorChest, function() self:SetHonorNum() end)
 --    self:SetHonorNum()
end

function UIHonorChest:Over()
    -- ValueModify.RemoveEventListen(ValueModify.type.honorChest, self.honor_listenr)
    -- self.panle_honor:Hide()
    -- self.chest_node:Show()
    -- wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/honor_chest.layout")
end

function UIHonorChest:ObtainHonorChest()
    local bezierDelta1 = 170
    local bezierDelta2 = 160
    local bezierTime = 0.5
    local bezierDelayTime = 0.01
    local bezierEndPos = nil
    local controllPos1 = nil
    local controllPos2 = nil

    local function CreateBezierAction(node, controllPos1, controllPos2, bezierEndPos, rewardInfo)
        local bezierAction = wolf.DoBezierTo:Create(bezierTime, bezierEndPos, controllPos1, controllPos2)
        local sequence = wolf.DoSequence:Create(wolf.DoDelayTime:Create(bezierDelayTime), bezierAction)
        node:RunAction(sequence)
        local function ActionOver()
            local delay = wolf.DoDelayTime:Create(1.0)
            local callback = wolf.DoCallFunc:Create(function()
                node:SetVisible(false)
                UIReward.ShowGetResourceEffect(rewardInfo)
            end)
            local sq = wolf.DoSequence:Create(delay, callback)
            node:RunAction(sq)
        end
        sequence:AddEventLua(Evt.Evt_Core_DoAction_Over, ActionOver)
    end
    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then
            local rewards = recv_data.data.rewardList[1]
            local disX = 30
            local w = 65*#rewards+(#rewards-1)*disX
            local bPos = -w/2
            for k, reward in ipairs(rewards) do
            	local node = wolf.UnitUIMgr:CreateUITemplate("common_item_65")
            	UIicon.SetItem(node, UIicon.SacrificeRwdData(reward))
            	self.honor_chest:AddChild(node)
            	self.chest_num = self.chest_num - 1
                bezierEndPos = cc.p(bPos+(k-1)*(w+disX), -120)
                if k <= #rewards/2 then
                    controllPos1 = cc.p(node:GetLocalPos().x-bezierDelta1, node:GetLocalPos().y+bezierDelta2)
                    controllPos2 = cc.p(node:GetLocalPos().x-bezierDelta1, node:GetLocalPos().y+bezierDelta2)
                else
                    controllPos1 = cc.p(node:GetLocalPos().x+bezierDelta1, node:GetLocalPos().y+bezierDelta2)
                    controllPos2 = cc.p(node:GetLocalPos().x+bezierDelta1, node:GetLocalPos().y+bezierDelta2)
                end
                local _t = {}
                _t[k] = reward
                CreateBezierAction(node, controllPos1, controllPos2, bezierEndPos, _t)
            end
        end
    end
    Network.Send_A("openHonorChest", {chestType = 1, times = 1}, Recv)	
end

function UIHonorChest:SetHonorNum()
	local num = ValueModify.GetValue(ValueModify.type.honorChest)
	self.chest_num = num
	self.num:SetTextStr(num)
end

return UIHonorChest