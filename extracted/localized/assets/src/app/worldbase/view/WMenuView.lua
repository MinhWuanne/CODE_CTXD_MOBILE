local WMenuView = class("WMenuView")
local path = "Data/Art/Layout/world_city_menu.layout"

function WMenuView:ctor()
    self.rtpos      = nil
    self.cityname   = nil  --所在城市名字
    self.cityid     = nil  --所在城市Id
    self.seltoken   = nil  --选中的TokenUi
    self:Start()
    self.timer      = nil
end

function WMenuView:Start()
    --常驻
    self.rootview = wolf.UnitUIMgr:GetInstance():GetUI(path, true)
    
    --城市菜单
    self.pnlmenu = wolf.UnitUIMgr:GetUINode(self.rootview, "world_city_state") 
    self.pnbwz   = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "pnbwz")
    self.uifight = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "FightPanel")
    self.uipeace = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "PeacePanel")

    --城市TIP
    self.pnltip  = wolf.UnitUIMgr:GetUINode(self.rootview, "world_city_tip/pntip") 
    --军师TIP
    self.pnljs   = wolf.UnitUIMgr:GetUINode(self.rootview, "world_city_tip/pnjshl") 
    --软引导tip
    self.tipwatch= wolf.UnitUIMgr:GetUINode(self.pnlmenu, "tipwatch") 

    --默认隐藏
    self.rootview:Hide()
    self.pnlmenu:Hide()
    self.pnbwz:Hide()
    self.pnltip:Hide()
    self.tipwatch:Hide()
    self.uifight:Hide()
end

function WMenuView:Over()
    self:ClearTimer()
end

function WMenuView:Free()
    wolf.UnitUIMgr:GetInstance():RemoveUI(path)
    self.rootview = nil
end

--显示触摸UI
function WMenuView:ShowTouch(cityid,pos,callback)
    local ofs1 = cc.pMul(WViewMgr.GetNodePos(pos),WViewMgr.Scale)
    local ofs2 = cc.p(-547/2*WViewMgr.Scale, -50*WViewMgr.Scale)
    self.pnlmenu:SetLocalPos(cc.pAdd(ofs1,ofs2))
    self.pnlmenu:SetLocalScale(cc.p(WViewMgr.Scale,WViewMgr.Scale))
    self.rtpos = self.pnlmenu:GetLocalPos()

    local function Func()
        self.pnlmenu:RemoveEventLua(Evt.Evt_Core_UI_Show_Over)
        if callback then callback() end
    end
    
    self.rootview:Show()
    
    self.pnlmenu:AddEventLua(Evt.Evt_Core_UI_Show_Over, Func)
    self.pnlmenu:Hide()
    self.pnlmenu:PlayShow()

    self.pnltip:Show()
    self:ShowJshl(cityid)
    
    wolf.UnitUIMgr:GetUINode(self.pnltip, "btn"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        self:SetVisible(false)
        WorldMgr.SetUIVisible(true)
        ChatMgr.AppendTextContent(self.cityname)
    end)
end

function WMenuView:ShowJshl(cityid)
    self.pnljs:SetVisible(PlayerData.isCounsellor == true and WGroupMgr.IsInWld() == true)
    self:CheckJSHLTimes()

    local lbstate1 = wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_atk/lbstate")
    local lbstate2 = wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_def/lbstate")
    local lbstate3 = wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_retreat/lbstate")
    local lbstate4 = wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_clump/lbstate")
    local tp = WJshlMgr.GetTpByAreaId(cityid)
    lbstate1:SetTextStr(Utils.GetString(tp ~= WTag.JSHL_ATK and "tech_show_tech_close" or "upgrade_info_4")) 
    lbstate2:SetTextStr(Utils.GetString(tp ~= WTag.JSHL_DEF and "tech_show_tech_close" or "upgrade_info_4"))
    lbstate3:SetTextStr(Utils.GetString(tp ~= WTag.JSHL_RETREAT and "tech_show_tech_close" or "upgrade_info_4")) 
    lbstate4:SetTextStr(Utils.GetString(tp ~= WTag.JSHL_CLUMP and "tech_show_tech_close" or "upgrade_info_4"))
    lbstate1:SetTextTemplate(tp ~= WTag.JSHL_ATK and "new_red2" or "new_green2")
    lbstate2:SetTextTemplate(tp ~= WTag.JSHL_DEF and "new_red2" or "new_green2")
    lbstate3:SetTextTemplate(tp ~= WTag.JSHL_RETREAT and "new_red2" or "new_green2")
    lbstate4:SetTextTemplate(tp ~= WTag.JSHL_CLUMP and "new_red2" or "new_green2")
    local lbls = {lbstate1,lbstate2,lbstate3,lbstate4}
    local function SetSeletState(lbmsg,state)
        lbmsg:SetTextStr(Utils.GetString(state == true and "upgrade_info_4" or "tech_show_tech_close")) 
        lbmsg:SetTextTemplate(state == true and "new_green2" or "new_red2")  
    end

    local function SetSeletOtherState( idx,state )
        for i=1,#lbls do
            if i ~= idx then
                local lbl = lbls[i]
                SetSeletState(lbl,state)
            end
        end
    end

    wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_atk"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local tp     = WJshlMgr.GetTpByAreaId(self.cityid)
        local action = tp ~= WTag.JSHL_ATK and "ATTACK_ORDER" or "NO_ORDER" 
        WJshlMgr.SendJshl(self.cityid,action,function ()
            SetSeletOtherState(1,false)
            -- if tp == WTag.JSHL_DEF then
            --     SetSeletOtherState(1,false)
            -- end
            SetSeletState(lbstate1,tp ~= WTag.JSHL_ATK)
            WJshlMgr.SetTpByAreaId(self.cityid,tp  ~= WTag.JSHL_ATK and "ATTACK_ORDER" or "NO_ORDER")
        end)
    end)

    wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_def"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local tp     = WJshlMgr.GetTpByAreaId(self.cityid)
        local action = tp ~= WTag.JSHL_DEF and "DEFEND_ORDER" or "NO_ORDER" 
        WJshlMgr.SendJshl(self.cityid,action,function ()
            SetSeletOtherState(2,false)
            -- if tp == WTag.JSHL_ATK then
            --     SetSeletOtherState(2,false)
            -- end
            SetSeletState(lbstate2,tp ~= WTag.JSHL_DEF)
            WJshlMgr.SetTpByAreaId(self.cityid,tp ~= WTag.JSHL_ATK and "DEFEND_ORDER" or "NO_ORDER")
        end)
    end)

    wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_retreat"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local tp     = WJshlMgr.GetTpByAreaId(self.cityid)
        local action = tp ~= WTag.JSHL_RETREAT and WTag.JSHL_RETREAT or "NO_ORDER" 
        WJshlMgr.SendJshl(self.cityid,action,function ()
            SetSeletOtherState(3,false)
            -- if tp ~= WTag.JSHL_RETREAT then
            --     SetSeletOtherState(3,false)
            -- end
            SetSeletState(lbstate3,tp ~= WTag.JSHL_RETREAT)
            WJshlMgr.SetTpByAreaId(self.cityid,tp  ~= WTag.JSHL_RETREAT and WTag.JSHL_RETREAT or "NO_ORDER")
        end)
    end)

    wolf.UnitUIMgr:GetUINode(self.pnljs, "btn_clump"):AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function()
        local tp     = WJshlMgr.GetTpByAreaId(self.cityid)
        local action = tp ~= WTag.JSHL_CLUMP and WTag.JSHL_CLUMP or "NO_ORDER" 
        WJshlMgr.SendJshl(self.cityid,action,function ()
            SetSeletOtherState(4,false)
            -- if tp == WTag.JSHL_CLUMP then
            --     SetSeletOtherState(4,false)
            -- end
            SetSeletState(lbstate4,tp ~= WTag.JSHL_CLUMP)
            WJshlMgr.SetTpByAreaId(self.cityid,tp ~= WTag.JSHL_CLUMP and WTag.JSHL_CLUMP or "NO_ORDER")
        end)
    end)

end

function WMenuView:ShowBwz(data)
    if data.closeObj == nil then
        data.closeObj = {closeType = ""}
    end
    if data.closeObj.closeType == WBwzModel.BREAK then
        self.pnbwz:SetVisible(false)
    else
        self.pnbwz:SetVisible(true)
        wolf.UnitUIMgr:GetUINode(self.pnbwz, "num1"):SetTextStr(tostring("x"..data.closeObj.HOSTILE))
        wolf.UnitUIMgr:GetUINode(self.pnbwz, "num2"):SetTextStr(tostring("x"..data.closeObj.FIRE))
        wolf.UnitUIMgr:GetUINode(self.pnbwz, "num3"):SetTextStr(tostring("x"..data.closeObj.SELF))
        local msg = ""
        if data.closeObj.closeType == WBwzModel.CLOSEIN then
            msg = Utils.GenerateHtmlStr(
                {"world_bwz_6", "new_touxiang_caozuo",18},
                {"world_bwz_7", "new_chengchi_caozuo2",18}
            )
        else
            msg = Utils.GenerateHtmlStr(
                {"world_bwz_8", "new_touxiang_caozuo",18},
                {"world_bwz_9", "new_chengchi_caozuo2",18}
            )
        end
        wolf.UnitUIMgr:GetUINode(self.pnbwz, "lbhint"):SetTextStr(msg)
    end
end

function WMenuView:CheckJSHLTimes()
    local msg = string.format(Utils.GetString("world_jnhl_4"),WJshlMgr.GetJshlTimes())
    wolf.UnitUIMgr:GetUINode(self.pnljs, "lbmsg"):SetTextStr(msg)
end

--点选刷新
function WMenuView:UpdateTouch(result,pos)
    self.cityname = result.data.areaName
    self.cityid   = result.data.areaId

    wolf.UnitUIMgr:GetUINode(self.pnltip, "btn/lbname"):SetTextStr(self.cityname)
    self:UpdateCity(result.data)
end

--更新指定城市UI
function WMenuView:UpdateCity(data)
    self.data = data
    self.pnlmenu:Show()
    self.pnltip:Show()
    self.rootview:Show()

    local ispeace = data.state == WTag.CITY_PEACE
    self.uifight:SetVisible(false)
    self.uipeace:SetVisible(true)
    self:ClearTimer()
    --战斗
    --1.观战
    local watchbtn = wolf.UnitUIMgr:GetUINode(self.pnlmenu, "btnwatch")  
    local function WatchBattle()
        if watchbtn:IsUIForbid() then
            MessageInfo.ShowMsgError("world_info_uiwathch_failed")
        else
            self:HandleWatchTip(false)
            
            local tp = nil
            if WGroupMgr.IsInWld() == true then
                tp = BattleConstants.BattleType.WorldMacro
            elseif WGroupMgr.IsInEpt() == true then
                tp = BattleConstants.BattleType.CrossExpeditionWorldMacro
            elseif WGroupMgr.IsInCrs() == true then
                tp = BattleConstants.BattleType.CrossWorldMacro
            elseif WGroupMgr.IsInCFT() == true then
                tp = BattleConstants.BattleType.CrossConfrontationWorldMacro
            end
            PageMgr.OpenMgr("BattleMgr", Common.Pack(data.areaId, nil, nil, tp))
        end
    end
    UnLockMgr.AddBtnEventLua(watchbtn,UnLock.WATCH,WatchBattle,UnLockMgr.CR)
    self:ShowBwz(data)

    local parm = data.tokenCanUseList
    parm.areaId   = data.areaId
    parm.areaName = data.areaName
    WCardsMgr.Show(parm)

    --和平
    if ispeace then 
        local wcity = WCityMgr.GetCityById(data.areaId)
        if wcity then
            local ivnation = self.uipeace:GetChildByName("ivright1", true)
            local forceId  = tonumber(wcity.data.owner)
            if ProductLine.UseMainland == true then
                Utils.GetNationAlias(ivnation, forceId, WXgghMgr.GetForceName(forceId), cc.p(0,0))
            else
                ivnation:SetImageInfo(Utils.GetMapNationIcon(tonumber(wcity.data.owner)))
            end
        end
        self.uifight:SetVisible(false)
        self.uipeace:SetVisible(true)
        self:HandleWatchTip(false)
    else
        if data.defForceList == nil then data.defForceList = {} end
        if data.attForceList == nil then data.attForceList = {} end

        for idx = 1, 3 do
            local ivnation = self.uifight:GetChildByName("ivleft"..idx, true)
            local nation_name = ivnation:GetChildByName("name", true)
            if idx <= #data.attForceList then
                local forceId  = tonumber(data.attForceList[idx].forceId)
                Utils.GetNationAlias(ivnation, forceId, WXgghMgr.GetForceName(forceId), cc.p(0,0))
                ivnation:GetChildByName("num", true):SetTextStr(tostring(data.attForceList[idx].unitCount))
                ivnation:Show()
            else
                ivnation:Hide()    
            end
        end

        for idx = 1, 3 do
            local ivnation = self.uifight:GetChildByName("ivright"..idx, true)
            if idx <= #data.defForceList  then
                local forceId  = tonumber(data.defForceList[idx].forceId)
                Utils.GetNationAlias(ivnation, forceId, WXgghMgr.GetForceName(forceId), cc.p(0,0))
                ivnation:GetChildByName("num", true):SetTextStr(tostring(data.defForceList[idx].unitCount))
                ivnation:Show()
            else
                ivnation:Hide()    
            end
        end
        self.timer = Utils.Delay(function ( ... )
            self.timer = nil
            WMenuMgr.OnTouchCity(self.cityid,nil,true)
        end,1)
        self.uifight:SetVisible(true)
        self.uipeace:SetVisible(false)
        self:HandleWatchTip(true)
    end
end


--获取根节点
function WMenuView:GetRootView()
    return self.rootview
end

--获取观战的按钮
function WMenuView:GetWatchBtn()
   return self.uifight:GetChildByName("btnwatch", true)
end

function WMenuView:IsVisible()
   return self.rootview:IsVisible()
end

function WMenuView:SetVisible(visible)
    if visible then
        self.rootview:Show()
    else
        self.rootview:Hide()
        self.uifight:Hide()
        self.uipeace:Hide()
        self.pnbwz:Hide()
        self:HandleWatchTip(false)
        self:ClearTimer()
    end
    if self.seltoken then
        self.seltoken:SetLocalPos(cc.p(0,0))
    end
    WCardsMgr.Close()
end

function WMenuView:HandleWatchTip(visible)
    if self.tipwatch and PlayerData.player_lv <= UnLockMgr.FTIP_LEVEL then
        self.tipwatch:SetVisible(visible)
        self.tipwatch:SetLocalPos(cc.p(276,-12))
        if visible then
            if self.tipwatch then
                self.tipwatch:RemoveAllAction()
            end
            GuideMgr.SoftRunAction(self.tipwatch)
        else
            self.tipwatch:RemoveAllAction()
        end
    end
end

function WMenuView:ClearTimer( )
    if self.timer then
        self.timer:TimerOver()
    end
    self.timer = nil
end

return WMenuView
