local function TimeOut(  )
    MessageInfo.ShowMsgError("san_slg_common_time_out")
end

local DrawCardCtrl = class("DrawCardCtrl")

local DrawCostType = {None = 0,FreeTime = 1, Token = 2, Coin = 3}

function DrawCardCtrl:ctor()
    self.drawInfo = {}
    self.results_cnt = 0
    self.drawAdditionalReward = nil
    self.drarResults = {}
end

function DrawCardCtrl:Start()
    DrawCardMgr.drawCardCtrl:_ResponseGetInfo(function ( results )
        self:CheckShow(results)
    end)
    
end

function DrawCardCtrl:CheckShow( results )
    if not results then
        PageMgr.CloseMgr()
        return
    end

    self.view = (require "src.app.drawCard.view.DrawCardViewNew").new(DrawCardMgr.layout)
    self.view:Start()
    self:Refresh()

end

function DrawCardCtrl:Over()

    if self.view then
        self.view:Over()
    end

end
function DrawCardCtrl:_ResponseGetInfo(calBack)

    local function Recv(evt_data)
        local recv_data = Network.RecvEvt(evt_data)
        if UserDefine.MsgRecvOK == recv_data.state then

            local limitInfo = {}
            limitInfo.drawCurLimit3 = recv_data.data.todayTenDrawTimes
            limitInfo.drawMaxLimit3 = recv_data.data.todayTenDrawTotalTimes
            limitInfo.drawCurLimit30 = recv_data.data.todayTimes
            limitInfo.drawMaxLimit30 = recv_data.data.todayTotalTimes


            for _, drawInfo in pairs(recv_data.data.drawTypes) do
                local drawInfoDef = (require "src.app.drawCard.data.DrawInfoDef").new(drawInfo , limitInfo)
                self.drawInfo[drawInfoDef.type] = drawInfoDef
            end
            self.recruitCoin = recv_data.data.recruitCoin
            ValueModify.ModifyValue(ValueModify.type.recruitCoin, recv_data.data.recruitCoin)
            if calBack then
                calBack(true)
            else
                self:Refresh()
            end

            -- DoEvent.ResponseEvent(Evt.Evt_Draw_Card_Get_Info, self.drawInfo)
        else
            if calBack then --kzp 
                calBack(false)
            end
        end
    end

    local ret = Network.Send_A_2("getPlayerDrawCardInfo", {}, Recv,TimeOut)

    if ret == -1 then
        TimeOut()
    end
end

function DrawCardCtrl:_ResponseDraw( type,times,overLook,cost )
    if self.results_cnt > 0 then
        return
    end

    local can_draw,draw_cost_type = self:CheckCost(type,times,overLook)
    if not can_draw then
        return
    end

    if type == DrawCardConstants.DrawType.SUPER then
        TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueGetHero)
    end
    
    self.results_cnt = self.results_cnt + 1

    times = times or 1

    local function _TimeOut(  )
        self.results_cnt = self.results_cnt - 1
        TimeOut()
    end

    if times == 1 then
        local drawInfoDef = self.drawInfo[type]
        local tempCd = nil
        local use_token = false
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.drawAdditionalReward = recv_data.data.additionalReward[1]
                drawInfoDef.free_time_count = drawInfoDef.free_time_count - 1
                drawInfoDef.free_time_count = math.max(drawInfoDef.free_time_count,0)
                drawInfoDef.free_draw_time_remain = tempCd
                local drawResultDef = (require "src.app.drawCard.data.DrawResultDef").new()
                drawResultDef:SetData(recv_data.data.rewardList[1])
                self.drarResults = {}
                self.drarResults[1] = drawResultDef

                local drawInfoDef = self.drawInfo[type]

                if use_token then
                    self.drawInfo[type].token = drawInfoDef.token - times
                end
                -- DoEvent.ResponseEvent(Evt.Evt_Draw_Card_Draw_X1, {self.drawAdditionalReward, self.drarResults})
                if overLook then
                    self:_ShowResult(type,times)
                    return
                end

                self.view:BegainDrawAction(type,function ( ... )
                    self:TurnToRotateView(type,times)
                end)

                if DrawCardConstants.DrawType.SUPER == type then
                    GuideMgr.CheckClose()
                end
            else
                self.results_cnt = self.results_cnt - 1
                if nil ~= cost then
                    PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SacrificeRwdData(cost)))
                end
            end
        end

        local ret = nil

        if draw_cost_type == DrawCostType.Coin then
            tempCd = drawInfoDef.free_draw_time_remain
            ret = Network.Send_A_2("normalDraw ", {["type"] = type},Recv,_TimeOut)    
        elseif draw_cost_type == DrawCostType.FreeTime then
            tempCd = 600000
            ret = Network.Send_A_2("freeDraw", {["type"] = type}, Recv,_TimeOut)
        else
            use_token = true
            tempCd = 600000
            ret = Network.Send_A_2("drawCard@tokenDraw", {["type"] = type}, Recv,_TimeOut)
        end

        if ret == -1 then
            _TimeOut()
        end

    else
        local use_token = false
        local function Recv(evt_data)
            local recv_data = Network.RecvEvt(evt_data)
            if UserDefine.MsgRecvOK == recv_data.state then
                self.drawAdditionalReward = recv_data.data.additionalReward[1]

                self.drarResults = {}
                for _, drarResultInfo in pairs(recv_data.data.times) do
                    local drawResultDef = (require "src.app.drawCard.data.DrawResultDef").new()
                    drawResultDef:SetData(drarResultInfo.rewardList[1])
                    table.insert(self.drarResults, drawResultDef)
                end
                
                 for i=1, #self.drarResults do
                    local j = math.random(#self.drarResults + 1 - i)
                    self.drarResults[j], self.drarResults[#self.drarResults + 1 - i] = self.drarResults[#self.drarResults + 1 - i], self.drarResults[j]
                end

                local drawInfoDef = self.drawInfo[type]

                if use_token then
                    self.drawInfo[type].token = drawInfoDef.token - times
                end
                if overLook then
                    self:_ShowResult(type,times)
                    return
                end

                self.view:BegainDrawAction(type,function ( ... )
                    self:TurnToRotateView(type,times)
                end)
            else
                self.results_cnt = self.results_cnt - 1
                if nil ~= cost then
                    PageMgr.OpenView("src.app.common.view.UIItemAccess", Common.Pack(ItemAccessType.item, UIicon.SacrificeRwdData(cost)))
                end
            end
        end
        local ret = nil
        if draw_cost_type == DrawCostType.Token then
            use_token = true
            ret = Network.Send_A_2("drawCard@continuesDrawByToken", {["type"] = type}, Recv,_TimeOut)

            if ret == -1 then
                _TimeOut()
            end

            return
        end

        ret = Network.Send_A_2("continuousDraw", {["type"] = type}, Recv,_TimeOut)
        if ret == -1 then
            _TimeOut()
        end
    end

end

function DrawCardCtrl:Refresh( )
    wolf.UnitUIMgr:GetUINode(DrawCardMgr.layout, "Layout_card_rotate"):Hide()
    if self.drawInfo then
        self.view:UpdataUI(self.drawInfo, self.recruitCoin)
        self:RefreshRedPoint()
    end
end

function DrawCardCtrl:_ShowResult( type,times )
    local isX10 = times > 1

    self.view.ui:Hide()
    self.results_cnt = self.results_cnt - 1
    self:_ResponseGetInfo(function ( ... )
        PageMgr.OpenView("src.app.drawCard.view.DrawResultView", 
            Common.Pack(type, self.drawAdditionalReward, self.drarResults, self.drawInfo, function ( ... )
                self:_ResponseGetInfo()
            end), Common.Pack(isX10))
    end)
end

function DrawCardCtrl:TurnToRotateView( type,times )
    -- body
    PageMgr.OpenView("src.app.drawCard.view.CardRotateView", Common.Pack(function()
                self:_ShowResult(type,times)
            end))
    -- self.view.ui:Hide()
end


function DrawCardCtrl:TurnToTavernView( )
    PageMgr.OpenView("src.app.drawCard.view.TavernView")
    -- self.view:Hide()
end

function DrawCardCtrl:CheckCost(type,times,overLook)
    local results = false
    local draw_type = DrawCostType.None
    if not type or not times then
        return results,draw_type
    end
    local drawInfoDef = self.drawInfo[type]
    if drawInfoDef.token <= 0 and ( drawInfoDef.free_time_count <= 0 or (drawInfoDef.free_draw_time_remain - (os.time() - drawInfoDef.timestamp) * 1000) > 0 )then
        
    elseif times == 1 then
        if drawInfoDef.free_time_count > 0 and (drawInfoDef.free_draw_time_remain - (os.time() - drawInfoDef.timestamp) * 1000) <= 0 then
            draw_type = DrawCostType.FreeTime
            return true,draw_type
        elseif drawInfoDef.token > 0 then
            draw_type = DrawCostType.Token
            return true,draw_type
        end
    end

    if drawInfoDef.token >= times then
        draw_type = DrawCostType.Token
        return true,draw_type
    end

    local have = nil
    local price = nil
    local cost = nil
    local left = 0
    local coin_type = 0
    local tips = nil
    if DrawCardConstants.DrawType.NORMAL == type then
        have = ValueModify.GetValue(ValueModify.type.gold)
        price = self.drawInfo[type].x1_cost.num
        tips = Utils.GenerateHtmlStr({"draw_card_money_tip", "new_common", 35})
        coin_type = 2

        if times > 1 then
            price = self.drawInfo[type].x10_cost.num
        end
    elseif DrawCardConstants.DrawType.SUPER == type then
        have = ValueModify.GetValue(ValueModify.type.recruitCoin)
        price = self.drawInfo[type].x1_cost.num
        tips = Utils.GenerateHtmlStr({"sacrifice_tip_charge", "new_common", 35})
        coin_type = 1
        if times > 1 then
            price = self.drawInfo[type].x10_cost.num
        end
    end
    cost = price

    left = have - cost

    if left < 0 then
        Utils.DebugLog("DrawCard","drarResultsleft")
        Utils.DebugLog("DrawCard",left)
        if     DrawCardConstants.DrawType.NORMAL == type then
            PageMgr.OpenView("src.app.common.view.UIDialogMoney", Common.Pack(1, tips,coin_type))
        elseif DrawCardConstants.DrawType.SUPER == type then
            CostLimitMgr.CostDiamond(CostLimitMgr.Type.BuyCoinToken, 0 - left, function ( ... )
                Network.Send_A("buyRecruitCoin", {["num"] = 0 - left}, function (evt_data)
                    local recv_data = Network.RecvEvt(evt_data)
                    if UserDefine.MsgRecvOK == recv_data.state then
                        self:_ResponseGetInfo(function ( ... )
                            self:_ResponseDraw(type, times, overLook)
                            self:Refresh()
                        end)
                    end
                end)
            end)
        end
    end

    draw_type = DrawCostType.Coin

    return left >= 0,draw_type
end

function DrawCardCtrl:RefreshRedPoint( )
    local data = nil
    for i=1,2 do
        data = self.drawInfo[i]
        local idx = 2 * i - 1
        local visible = false
        --使用免费次数
        if data.free_draw_time_remain < 0 and data.free_time_count > 0 then
            visible = true
        end

        if data.token > 0 then
            visible = true
        end

        if visible then
            self.view:ShowRedPoint(idx)
        else
            self.view:HideRedPoint(idx)
        end

        idx = 2 * i
        --X10红点检测
        if data.token > 10 then
            visible = true
        else
            visible = false
        end

        if visible then
            self.view:ShowRedPoint(idx)
        else
            self.view:HideRedPoint(idx)
        end
    end
end

return DrawCardCtrl