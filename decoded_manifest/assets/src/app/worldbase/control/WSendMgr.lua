--派遣部队
WSendMgr = WSendMgr or {}
WSendMgr.__name = "WSendMgr"

function WSendMgr.Init()
    
end

function WSendMgr.Start(tktp,cityid,cityname) 
    --1.奖励数量
    local function GetUnitCnt()
        local cs = Config.GetData("c")
        for key, item in pairs(cs) do
            if tonumber(item.id) == 2 then
                return item.param
            end
        end
    end
    local param = GetUnitCnt() or "food,500"
    local list  = string.split(param, ",")
    WSendMgr.UnitCnt = list[2]

    --2.UI布局
    local uiarmys  = {}
    local armylist = WArmyMgr.GetArmyList()
    WSendMgr.chooses  = {[1] = nil,[2] = nil,[3] = nil}

    local function UpdateBtn()
        local btn = wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/btnok")
        local state = false
        for k,v in pairs(WSendMgr.chooses) do
            if v ~= nil and state == false then
                state = true
            end
        end
        btn:SetUIState(state)
    end
    --
    WSendMgr.rtview = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/world_send_army.layout", true)
    local msg = Utils.GenerateHtmlStr(
        {Utils.GetString("world_info_qwbd1"), "new_common_24", 24},
        {cityname, "new_talk", 24},
        {Utils.GetString("world_info_qwbd2"), "new_common_24", 24}
    )
    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/lbtitle"):SetTextStr(msg) 
    
    if tktp == WTag.TOKEN_GYL then
        local msg = Utils.GenerateHtmlStr(
            {Utils.GetString("world_info_xygylhd1"), "new_common_18", 24},
            {WSendMgr.UnitCnt, "new_ts2", 24},
            {Utils.GetString("world_info_xygylhd2"), "new_common_18", 24}
        )
        wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/lbrwd"):SetTextStr(msg)  
    end

    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/btnok"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local result = {}
        for k,value in pairs(WSendMgr.chooses) do
            if value then
                table.insert(result,value)
            end
        end
        if #result > 0 then
            WSendMgr.ResponseSend(tktp,cityid,result)
        else

        end
    end) 
    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/btnbk"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
       WSendMgr.Over() 
    end) 

    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/army1"):Hide()
    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/army2"):Hide()
    wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/army3"):Hide()

    local temp = {}
    local index = 0
    for k,warmy in pairs(armylist) do
        index = index + 1
        temp[index] = warmy
    end
    --
    for k,warmy in pairs(temp) do
        local armyId = warmy.data.armyId
        uiarmys[k] = wolf.UnitUIMgr:GetUINode(WSendMgr.rtview, "world_send_army/army"..armyId)
        wolf.UnitUIMgr:GetUINode(uiarmys[k], "lbname"):SetTextStr(warmy.data.mainGeneralName)
        UIicon.SetIcon(wolf.UnitUIMgr:GetUINode(uiarmys[k], "icon_clip/iv_icon"),102,warmy.data.mainGeneralPic)
        local issend,msg = warmy:IsSend()
        if not issend then
            wolf.UnitUIMgr:GetUINode(uiarmys[k], "lbstate"):SetTextStr(msg)
        end
        wolf.UnitUIMgr:GetUINode(uiarmys[k], "cover"):SetVisible(not issend)
        uiarmys[k]:Show()

        local toggle = wolf.UnitUIMgr:GetUINode(uiarmys[k], "tbsel")
        toggle:AddEventLua(Evt.Evt_Core_UI_ToggleButton_0, function() 
            wolf.UnitUIMgr:GetUINode(uiarmys[k], "cover"):SetVisible(false)
            WSendMgr.chooses[k] = nil 
            UpdateBtn()
        end)
        toggle:AddEventLua(Evt.Evt_Core_UI_ToggleButton_1, function() 
            wolf.UnitUIMgr:GetUINode(uiarmys[k], "cover"):SetVisible(true)
            WSendMgr.chooses[k] = armyId 
            UpdateBtn()
        end)
        UpdateBtn()
        --
        if not issend then
            toggle:UIForbid()
        else
            toggle:UIActive()
            toggle:SetStatus(1)
            wolf.UnitUIMgr:GetUINode(uiarmys[k], "cover"):SetVisible(true)
            WSendMgr.chooses[k] = armyId 
            UpdateBtn()
        end

    end
end

function WSendMgr.Free() 

end 

function WSendMgr.Over()
    wolf.UnitUIMgr:GetInstance():RemoveUI("Data/Art/Layout/world_send_army.layout")
    WSendMgr.rtview = nil
end

function WSendMgr.ResponseSend(tktp,cityid,choose)
    local function Recv(recvdata)
        local result = Network.RecvEvt(recvdata)
        if UserDefine.MsgRecvOK == result.state then
            WTokenMgr.UseTokenFresh({type = tktp,areaId = cityid})
            WCardsMgr.PushCard(cityid)
            WSendMgr.Over()
        end
    end
    Network.Send_A_2(WPack("token@responseToken"), {areaId = cityid, armiesId = choose, tokenId = tktp}, Recv)
end
