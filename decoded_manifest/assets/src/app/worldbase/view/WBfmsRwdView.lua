local WBfmsRwdView = class("WBfmsRwdView")
local path = "Data/Art/Layout/world_bfms_rwd.layout"

function WBfmsRwdView:ctor()
    self.window   = wolf.UnitUIMgr:GetInstance():GetUI(path,true)
    self.rootview = wolf.UnitUIMgr:GetUINode(self.window, "rootview")
    self.rwdview  = wolf.UnitUIMgr:GetUINode(self.rootview, "rwd")
    self.cmnview  = wolf.UnitUIMgr:GetUINode(self.rootview, "cmn")

    self.btnclose  = wolf.UnitUIMgr:GetUINode(self.window, "screen/btn")
    self.heroId = nil
    self.rootview:Hide()
    self.rootview:PlayShow()
end

function WBfmsRwdView:Start(data)
    local itemdata1 = data[1].item1[1]
    local itemdata2 = data[1].item2[1]
    local honordata = data[1].reputationAdd

    local costdata1 = data[1].cost1
    local costdata2 = data[1].cost2
    local callback  = data[3]

    self.heroId     = data[2].heroId
    self.heropic    = data[2].pic
    self.cityId     = data[2].cityid
    self.evtId      = data[2].id

    local titlelb = wolf.UnitUIMgr:GetUINode(self.cmnview, "title/label")
    titlelb:SetTextStr(string.format(Utils.GetString("world_bfms_6"),data[1].heroName))

    local heroAmt = wolf.UnitUIMgr:GetUINode(self.cmnview, "ivgirl/hero")
    UICreature.Set("WBfmsRwdView", heroAmt, false, self.heroId, nil, true, nil, true)
    heroAmt:SetLocalScale(0.7)

    local lbtalk = wolf.UnitUIMgr:GetUINode(self.rwdview, "lbtalk")
    lbtalk:SetTextStr("mingshi_reward_"..self.heropic)

    local item1 = wolf.UnitUIMgr:GetUINode(self.rwdview, "item1")
    local item2 = wolf.UnitUIMgr:GetUINode(self.rwdview, "item2")

    local icon1 = wolf.UnitUIMgr:GetUINode(item1, "icon/item/common_item") 
    local icon2 = wolf.UnitUIMgr:GetUINode(item2, "icon/item/common_item")

    UIicon.SetItem(icon1, UIicon.EvtBfmsRwd(itemdata1))
    UIicon.SetItem(icon2, UIicon.EvtBfmsRwd(itemdata2))

    local desclbl1   = wolf.UnitUIMgr:GetUINode(item1, "desclbl")
    local desclbl2   = wolf.UnitUIMgr:GetUINode(item2, "desclbl")

    if costdata1.type ~= 0 then
        desclbl1:SetTextStr("world_bfms_7")
        desclbl2:SetTextStr("world_bfms_8")
    else
        desclbl1:SetTextStr("world_bfms_8")
        desclbl2:SetTextStr("world_bfms_7")
    end

    local hdvalue1   = wolf.UnitUIMgr:GetUINode(item1, "hdvalue")
    local hdvalue2   = wolf.UnitUIMgr:GetUINode(item2, "hdvalue")

    hdvalue1:SetTextStr(Utils.GetString("world_bfms_11").." "..honordata.."  "..itemdata1.name.." "..itemdata1.num)
    hdvalue2:SetTextStr(Utils.GetString("world_bfms_11").." "..honordata.."  "..itemdata2.name.." "..itemdata2.num)

    local needvalue1 = wolf.UnitUIMgr:GetUINode(item1, "needvalue")
    local needvalue2 = wolf.UnitUIMgr:GetUINode(item2, "needvalue")

    local prefix = Utils.GetString("world_bfms_3")
    WLog("UIicon.GetName",UIicon.GetName(costdata1.item.type),UIicon.GetName(costdata2.item.type))
    needvalue1:SetTextStr(prefix..costdata1.item.name..costdata1.item.num)
    needvalue2:SetTextStr(prefix..costdata2.item.name..costdata2.item.num)

    needvalue1:SetTextTemplate(costdata1.isEnough == true and "new_ts2" or "new_ts4")
    needvalue2:SetTextTemplate(costdata2.isEnough == true and "new_ts2" or "new_ts4")

    local function Send(choose)
        if choose == 1 and costdata1.isEnough == false then
            if costdata1.type == 0 then
                StoryMgr.Show(12490,nil,true,self.heroId)
            else
                StoryMgr.Show(12489,nil,true,self.heroId)
            end
            return
        end

        if choose == 2 and costdata2.isEnough == false then
            if costdata2.type == 0 then
                StoryMgr.Show(12490,nil,true,self.heroId)
            else
                StoryMgr.Show(12489,nil,true,self.heroId)
            end
            return
        end

        local data = choose == 1 and itemdata1 or itemdata2
        Network.Send_B("world@doAreaEvent", {id = self.evtId, areaId = self.cityId, choose = choose},function (recv)
            local recvdata = Network.RecvEvt(recv)
            if UserDefine.MsgRecvOK == recvdata.state then
                PageMgr.CloseView()
                Utils.ShowRewards(recvdata.data.data.rewards,function() 
                    if callback then callback() end
                end)
            end
        end)
    end

    local btn1  = wolf.UnitUIMgr:GetUINode(item1, "btnExchange")
    local btn2  = wolf.UnitUIMgr:GetUINode(item2, "btnExchange")
    btn1:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function() 
        Send(1) 
    end)
    btn2:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
        CostLimitMgr.CostDiamond(CostLimitMgr.Type.SearchFamous, costdata2.item.num, function()
            Send(2)
        end)
         
    end)
    self.btnclose:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, PageMgr.CloseView)
end

function WBfmsRwdView:Over()
    if self.window then
        UICreature.Release("WBfmsRwdView")
        wolf.UnitUIMgr:GetInstance():RemoveUI(path)
        self.window = nil
    end
end

return WBfmsRwdView