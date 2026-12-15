--跨服远征
WKfyzMgr = WKfyzMgr or {}
WKfyzMgr.__name = "WKfyzMgr"

function WKfyzMgr.Init()
	WKfyzMgr.isYzDef = nil
	WKfyzMgr.msginfo = nil
	WKfyzMgr.uiicion = nil
	WKfyzMgr.unlock  = false
end

function WKfyzMgr.Start()
	WKfyzMgr.unlock = ValueModify.GetValue(ValueModify.type.player_lv) >= 20
	if WKfyzMgr.msginfo ~= nil and WKfyzMgr.unlock == true then
		WKfyzMgr.FreeIconList()
		WKfyzMgr.AddIconList(WKfyzMgr.msginfo)
	end
end

function WKfyzMgr.Over()
	-- WKfyzMgr.FreeIconList()
end

function WKfyzMgr.Free()
	WKfyzMgr.FreeIconList()
	WKfyzMgr.msginfo = nil
	WKfyzMgr.isYzDef = nil
	WKfyzMgr.unlock  = false
end

function WKfyzMgr.InitKfyzData(data)
	if data ~= nil then
		WKfyzMgr.msginfo = data
		WKfyzMgr.isYzDef = data.isYzDef	
	end
end

function WKfyzMgr.PushKfyzData(data)
	if data == nil then return end
	--1.yzState 2.yzLeftMs 3.isYzDef (nil:无状态 true:防御 false:攻击)
	if data ~= nil then
		WKfyzMgr.msginfo = data
		WKfyzMgr.isYzDef = data.isYzDef	
	end
	
	WKfyzMgr.FreeIconList()
	WKfyzMgr.AddIconList(data)

	if data.yzState == WTag.KFYZ_STATE_ZDKS and WKfyzMgr.isYzDef == true and WKfyzMgr.unlock == true and WGroupMgr.IsInWld() == true then
		if false == KfyzEntranceMgr.lock then
			PageMgr.EnterScene("EptScene")
		else
			KfyzEntranceMgr.lock = true
		end
		return
	end

	if (data.yzState == WTag.KFYZ_STATE_BLJS or data.yzState == WTag.KFYZ_STATE_SJJS) and WGroupMgr.IsInEpt() == true then
		PageMgr.EnterScene("WorldScene")
		return
	end
end

function WKfyzMgr.IsCanInKfyz()
	local state = false
	if WKfyzMgr.msginfo == nil then
		state = false
	else
		state = WKfyzMgr.msginfo.yzState == WTag.KFYZ_STATE_ZDKS
	end
	return WKfyzMgr.unlock == true and state == true and WKfyzMgr.isYzDef == true 
end

function WKfyzMgr.IsInDef()
	return WKfyzMgr.isYzDef == true 
end

function WKfyzMgr.AddIconList(data)
	if data.yzState == WTag.KFYZ_STATE_SJJS then 
		print("赛季结束!")
		return 
	end
	local function NewIcon()
		local model  = {}
		model.rtview = MainUI.GetActivityItem( WEvtMgr.TP.KFYZ )
		if not model.rtview then
			model.rtview = wolf.UnitUIMgr:CreateUITemplate("world_event_xsl")
			MainUI.AddActivetyQue(WEvtMgr.TP.KFYZ,nil,model.rtview)
		end
		model.btn    = wolf.UnitUIMgr:GetUINode(model.rtview, "btn")
		model.lbtime = wolf.UnitUIMgr:GetUINode(model.btn, "lbtime")
		model.lbname = wolf.UnitUIMgr:GetUINode(model.btn, "lbname")

		wolf.UnitUIMgr:GetUINode(model.btn, "img"):SetImageInfo("btn_icon_kuafu")
		wolf.UnitUIMgr:GetUINode(model.btn, "img"):SetLocalScale(cc.p(1.2,1.2))
		wolf.UnitUIMgr:GetUINode(model.btn, "lbcnt"):Hide()
		model.lbtime:SetTextTemplate("new_green2")

		model.ShowTime = function (msgdata,prefix)
			model.timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
	            msgdata.yzLeftMs = msgdata.yzLeftMs - 1000
	            if model.lbtime then
	                if data.yzLeftMs > 0 then  
	                    model.lbtime:SetTextStr(prefix..Utils.Time2HMS(msgdata.yzLeftMs/1000))
	                else
	                	model.CloseTime()
	                	model.lbtime:Hide()
	                end
	            end
	        end, 1, false)
		end

		model.CloseTime = function (msgdata)
			if model.timer ~= nil then
				wolf.TimerMgr:GetInstance():RemoveTimer(model.timer)
				model.timer = nil
			end
		end

		model.TipTime = function (msgdata)
			model.lbtime:SetTextStr("world_kfyz_6")
			model.lbtime:Show()
			model.tip_timer = wolf.TimerMgr:GetInstance():CreateTimer(function()
	            msgdata.yzLeftMs = msgdata.yzLeftMs - 1000
                if model.lbtime then
                	if msgdata.yzLeftMs > 0 then  
                    
	                else
	                	model.CloseTipTime()
	                	model.lbtime:Hide()
	                end
                end
                msgdata.yzLeftMs = math.max(0,msgdata.yzLeftMs)
	        end, 1, false)
		end

		model.CloseTipTime = function ()
			if model.tip_timer ~= nil then
				wolf.TimerMgr:GetInstance():RemoveTimer(model.tip_timer)
				model.tip_timer = nil
			end
		end

		model.FreshState = function(msgdata)
			model.lbname:SetTextStr("title_Kuafuyuanzheng")
			if msgdata.yzState == WTag.KFYZ_STATE_YYKS1 or msgdata.yzState == WTag.KFYZ_STATE_YYKS2 then
				model.lbtime:SetTextStr("world_kfyz_1")
			elseif msgdata.yzState == WTag.KFYZ_STATE_YYJS then
				if msgdata.isYzDef ~= nil then
					model.ShowTime(msgdata,"")
				else
					model.lbtime:SetTextStr("world_kfyz_3")
				end
			elseif msgdata.yzState == WTag.KFYZ_STATE_ZDKS then
				model.lbtime:SetTextStr("world_kfyz_4")
			elseif msgdata.yzState == WTag.KFYZ_STATE_BLJS then
				-- model.ShowTime(msgdata,Utils.GetString("world_kfyz_5"))
				model.TipTime(msgdata)
			elseif msgdata.yzState == WTag.KFYZ_STATE_SJJS then
				model.Free()
				WKfyzMgr.uiicion = nil
				model = nil
				return
			end

			model.btn:AddEventLua(Evt.Evt_Core_UI_PushButton_Click,function ()
				if msgdata.yzState == WTag.KFYZ_STATE_BLJS then
					MessageInfo.ShowMsgError(wolf.TranslateMgr:GetInstance():GetText("world_kfyz_5")..Utils.Time2HMS(msgdata.yzLeftMs/1000))
					return
				end
				PageMgr.OpenMgr("KfyzEntranceMgr")
			end)
		end

		model.SetVisible = function (visible)
			if model.rtview then
				if visible and MainUI.GetEventMgrState() == 2 then
					visible = false
				end
				model.rtview:SetVisible(visible)
			end
		end

		model.Free = function ()
			model.CloseTime()
			model.CloseTipTime()
			model.lbtime = nil
			MainUI.RemoveActivety(WEvtMgr.TP.KFYZ)
			WKfyzMgr.uiicion = nil
       	end

		model.FreshState(data)
        return model
	end

	if  WKfyzMgr.unlock == true then
		WKfyzMgr.uiicion = NewIcon(data)
		if WKfyzMgr.uiicion then
			if not MainUI.IsType( MainUI.EPT ) then
				WKfyzMgr.uiicion.SetVisible(true)
			else
				WKfyzMgr.uiicion.SetVisible(false)
			end
		end
	end
end

function WKfyzMgr.SetIconVisible( visible )
	if WKfyzMgr.uiicion then
		WKfyzMgr.uiicion.SetVisible(visible)
	end
end

function WKfyzMgr.UpdateUnlock()
	WKfyzMgr.unlock = ValueModify.GetValue(ValueModify.type.player_lv) >= 20
	if WKfyzMgr.uiicion == nil then
		if WKfyzMgr.msginfo == nil then
			WKfyzMgr.msginfo = {yzState = 5,yzLeftMs = 0}
		end
		WKfyzMgr.FreeIconList()
		WKfyzMgr.AddIconList(WKfyzMgr.msginfo)
	end
end

function WKfyzMgr.FreeIconList()
   	if WKfyzMgr.uiicion ~= nil then
   		WKfyzMgr.uiicion.Free()
   	end
   	WKfyzMgr.uiicion = nil
end

function WKfyzMgr.Test()
	local msg  = {
		state = 4,
		data = {
			yzObject = 
			{
				yzLeftMs = 19951,
				yzState  = 6,
				isYzDef  = true,
			}
		}
	}
 	WKfyzMgr.PushKfyzData(msg.data.yzObject)
end


