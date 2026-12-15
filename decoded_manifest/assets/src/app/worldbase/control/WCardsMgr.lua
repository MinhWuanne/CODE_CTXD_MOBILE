-- 令牌列表
WCardsMgr = WCardsMgr or {}
WCardsMgr.__name = "WCardsMgr"
local path = "Data/Art/Layout/world_card_detail.layout"
--世界军令按钮
function WCardsMgr.Init()
end

function WCardsMgr.Start()
    WCardsMgr.FreeNode()
    WCardsMgr.rtview1 = wolf.UnitUIMgr:CreateUITemplate("world_token_box", true)
    WCardsMgr.rtview1:NotReleaseByParent()
    WCardsMgr.rtview1:Hide()
    WUIMgr.UIBM2:AddChild(WCardsMgr.rtview1)

    WCardsMgr.bxtoken = wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview1, "bxtoken") 
    WCardsMgr.pnbuy   = wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview1, "ivbuytk") 
    WCardsMgr.btnbuy  = wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview1, "ivbuytk/btn")

    WCardsMgr.tkdtl = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    WCardsMgr.tkdtl:Hide()
    WCardsMgr.rtview2 = wolf.UnitUIMgr:GetUINode(WCardsMgr.tkdtl, "rootview") 
end

function WCardsMgr.FreeNode()
    if WCardsMgr.rtview1 then
        WCardsMgr.rtview1:UnActive()
        WCardsMgr.rtview1 = nil
    end
    if WCardsMgr.tkdtl then
        wolf.UnitUIMgr:GetInstance():RemoveUI(WCardsMgr.tkdtl)
        WCardsMgr.tkdtl = nil
    end
end

function WCardsMgr.Over()
    WCardsMgr._DelTouchPress()
    WCardsMgr.FreeNode()
end

function WCardsMgr.Free() 
    WCardsMgr._DelTouchPress()
    WCardsMgr.FreeNode()
end 

function WCardsMgr.TouchPress(x,y)
    if PageMgr.IsInBtlMacro() == true then
        local rect = WCardsMgr.bxtoken:GetAABBRect()
        rect.width = rect.w
        rect.height= rect.h
        if cc.rectContainsPoint(rect,cc.p(x,y)) == false then
            WCardsMgr.Close()
            BattleUI.ShowMacroUI()
        end
    end
end 

function WCardsMgr.PushCard(areaId)
    if PageMgr.IsInBtlMacro() == true then
        local inarea = WHandMgr.GetBtlMacroCity()
        if inarea == areaId then
            WTokenMgr.CloseTokenMenu2()
            WTokenMgr.ShowTokenMenu2(inarea)
        end
    end
end

function WCardsMgr.SetVisible(state) 
     if WCardsMgr.rtview1 then
        WCardsMgr.rtview1:SetVisible(state)
    end
    if WCardsMgr.tkdtl then
        WCardsMgr.tkdtl:SetVisible(state)
    end
end

function WCardsMgr.Show(data)
    WCardsMgr.data   = data
    WCardsMgr.cityid = data.areaId
    WCardsMgr.citynm = data.areaName

    local state  = WNTaskMgr.GetNTaskState()   
    local office = PlayerData.GetIsOffical()
    local other  = state and office

    if #data > 0 then
        WCardsMgr.bxtoken:SetItemNum(#data)
        WCardsMgr.bxtoken:AddEventLua(Evt.Evt_Core_UI_Box_Item_Show, function(evt) WCardsMgr._OnBoxShowItem(evt) end)
        WCardsMgr.bxtoken:RefreshItem()
        WCardsMgr.bxtoken:SetVisible(true)
        WCardsMgr.pnbuy:SetVisible(false)
    else
        WCardsMgr.bxtoken:SetVisible(false)
        if PageMgr.IsInWldOrCrsMgr() == true then
            WCardsMgr.btnbuy:AddEventLua(Evt.Evt_Core_UI_PushButton_Click, function()
                WOrderMgr.ShowOrderShop()
            end)
            WCardsMgr.pnbuy:SetVisible(true and other)
        else
            WCardsMgr.pnbuy:SetVisible(false)
        end
    end

    WCardsMgr._AddTouchPress()
    WCardsMgr.rtview1:PlayShow()
end

function WCardsMgr.ReqWithShow(areaId)
    WCardsMgr._RequestToken(areaId,function(data)
        WCardsMgr.Show(data)
    end)
end

function WCardsMgr.ReqWithShowNoTip(areaId)
    WCardsMgr._RequestTokenNoTip(areaId,function(data)
        WCardsMgr.Show(data)
    end)
end

function WCardsMgr.Close()
    WCardsMgr._DelTouchPress()
    if WCardsMgr.rtview1 then
        WCardsMgr.rtview1:PlayHide()
    end
    if WCardsMgr.tkdtl then
        WCardsMgr.tkdtl:PlayHide()
    end
    WCardsMgr.data = nil
end

function WCardsMgr._OnBoxShowItem(event)
    local item = event:GetData_object()
    local index = item:GetIndex()
    local ui = item:GetUIControl()

    local data  = WCardsMgr.data[index+1]
    local btn   = wolf.UnitUIMgr:GetUINode(ui, "button") 
    local ivsel = wolf.UnitUIMgr:GetUINode(btn, "ivsel") 
    btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        WCardsMgr.bxtoken:RefreshItem()
        ivsel:SetVisible(true)
        btn:SetLocalPos(cc.p(0,50))
        WCardsMgr._OnShowTokenDetail(data.tokenId,function()
            ivsel:SetVisible(false)
            btn:SetLocalPos(cc.p(0,0))
            WCardsMgr.ReqWithShowNoTip(WCardsMgr.cityid)
        end)
    end)

    ivsel:SetVisible(false)
    btn:SetLocalPos(cc.p(0,0))
    local ivbg = wolf.UnitUIMgr:GetUINode(btn, "ivbg")
    ivbg:UseShader(ShaderType.to_color, true, "60,28,101,1") 
    wolf.UnitUIMgr:GetUINode(btn, "lbname"):SetTextStr(Utils.GetString("world_token_"..data.tokenId).."x"..data.num)
    wolf.UnitUIMgr:GetUINode(btn, "ivmsg"):SetTextStr(data.canUse and "" or data.notUseReson)
end

function WCardsMgr._OnShowTokenDetail(tp,cb)
    WCardsMgr.tkdtl:PlayShow()

    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/token/ivbg"):UseShader(ShaderType.to_color, true, "60,28,101,1") 
    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/btnclose"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        WCardsMgr.tkdtl:PlayHide()
        if cb then cb() end
    end)
    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/btnok/btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function() 
        WCardsMgr._UseToken(tp,function()
            WCardsMgr.tkdtl:PlayHide()
            if cb then cb() end
        end)
    end)

    local data = WTokenMgr.GetTokenById(tp)
    local msg = Utils.GenerateHtmlStr(
        {Utils.GetString("world_info_qdsy1"), "new_common_24", 25},
        {WCardsMgr.citynm, "new_talk", 25},
        {Utils.GetString("world_info_qdsy2"), "new_common_24", 25},
        {Utils.GetString(data.name).."?", "new_common_24", 25}
    )
    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/lbdetail"):SetTextStr(msg) 
    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/token/lbname"):SetTextStr(data.name) 
    wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/token/lbdesc"):SetTextStr(data.intro)

    local ivtk = wolf.UnitUIMgr:GetUINode(WCardsMgr.rtview2, "root/token/ivtoken")
    ivtk:SetImageInfo(data.pic) 
    ivtk:SetLocalPos(cc.p(45+15,155+15))
    ivtk:SetLocalScale(cc.p(1.2,1.2))
end

function WCardsMgr._UseToken(tp,callback)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then
            MessageInfo.ShowMsgNormal("world_order_15")
        else
            if result.data ~= nil then
                
                MessageInfo.ShowMsgNormal(result.data.msg)
            end
        end
        if callback then callback() end
    end
    Network.Send_A_2(WPack("token@useToken"), {areaId = WCardsMgr.cityid,tokenType = tp}, Recv)
end

function WCardsMgr._RequestToken(areaId,callback)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then

            local parm = result.data.tokenCanUseList
            if table.nums(parm) > 0 then
                parm.areaId = areaId
                parm.areaName = WCityMgr.GetCityName(areaId)
                BattleUI.HideMacroUI() 
                if callback then callback(parm) end
            else
                PageMgr.OpenView("src.app.common.view.UIDialogBox",
                    Common.Pack(
                        "message_box_title",
                        Common.DialogBox_Str2("world_hint_into_tokenshop"),"",
                        "san_slg_common_confirm",function()
                            PageMgr.CloseView()
                            PageMgr.OpenMgr("WOrderMgr")
                        end,
                        "san_slg_common_cancel",function()
                            PageMgr.CloseView()
                        end,
                        true
                    )
                )
            end

        end
    end
    if WGroupMgr.IsInCrs() == true then
        Network.Send_A_2("cross@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    elseif WGroupMgr.IsInEpt() == true then
        Network.Send_A_2("yz@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    elseif WGroupMgr.IsInCFT() == true then
        Network.Send_A_2("ovo@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    else
        Network.Send_A_2("battle@tokenCanUseListInArea", {areaId = areaId}, Recv)
    end
end

function WCardsMgr._RequestTokenNoTip(areaId,callback)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then

            local parm = result.data.tokenCanUseList
            if table.nums(parm) > 0 then
                parm.areaId = areaId
                parm.areaName = WCityMgr.GetCityName(areaId)
                if PageMgr.IsInBtlMacro() == true then
                    BattleUI.HideMacroUI() 
                end
            end
            if callback then callback(parm) end
        end
    end
    if WGroupMgr.IsInCrs() == true then
        Network.Send_A_2("cross@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    elseif WGroupMgr.IsInEpt() == true then
        Network.Send_A_2("yz@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    elseif WGroupMgr.IsInCFT() == true then
        Network.Send_A_2("ovo@battle@tokenUseLsInArea", {areaId = areaId}, Recv)
    else
        Network.Send_A_2("battle@tokenCanUseListInArea", {areaId = areaId}, Recv)
    end
end

function WCardsMgr._AddTouchPress()
    if PageMgr.IsInBtlMacro() == true then
        AppUser.AddTouch("WCardsMgr",WCardsMgr.TouchPress) 
    end
end

function WCardsMgr._DelTouchPress()
    if PageMgr.IsInBtlMacro() == true then
        AppUser.RemoveTouch("WCardsMgr") 
    end   
end

