AddictionMgr = tableEx("AddictionMgr",AddictionMgr)

AddictionMgr.TipTypes = {None = 0, MessageBox = 1, Chat = 2, Announcement = 3,MessageBox_1 = 4}

local isOpen = false

function AddictionMgr.Init(  )
	AddictionMgr.operationQueue = {}
end

function AddictionMgr.Free(  )
	AddictionMgr.operationQueue = nil
	AddictionMgr.Over()
end

function AddictionMgr.Start(  )
	AddictionMgr.operationQueue = {}
	AddictionMgr.dataMgr = require("src.app.addiction.model.addictionData").new()
	AddictionMgr.identifications = {}
	AddictionMgr.TryToRegisterIdentification()
end

function AddictionMgr.Over(  )
	print("AddictionMgr.Over")
	AddictionMgr.identifications = nil

	if AddictionMgr.view then
		AddictionMgr.view:Destroy()
	end
	AddictionMgr.view = nil
end

function AddictionMgr.TryToRegisterIdentification(  )
	local isRegistered = PlayerData.isAdult
	if isRegistered then
		MessageInfo.ShowMsgError("您已被纳入防沉迷系统/您已通过防沉迷验证")
		return
	end

	AddictionMgr.ShowTip(AddictionMgr.TipTypes.MessageBox,"您的账号还没有经过实名认证，为了保证您在游戏中的利益，请尽快完成实名验证。")
end

function AddictionMgr.TurnIdentificationView( )
	-- PageMgr.CloseView()
	
	MainUI.DelayCal( function ( ... )
		if cc.PLATFORM_OS_ANDROID == TargetPlatform then
	        YmnSdkMgr.AuthRealNameCallBack = function (  )
	            if not SdkMgr.hasAuth or  SdkMgr.isNonage then -- 未成年不关闭弹窗view，如果强制关闭的话就退出游戏
	                MessageInfo.ShowMsgError("请去对应的认证界面认证身份证!")
	                return 
	            end
	            SdkMgr.GetRoleInfoComplete()
	            MessageInfo.ShowMsgError("同步成功")
	            return
	        end
	        YmnSdkMgr.CallYmnCallFunction("show_verify_realname", SdkMgr.cjson.encode({}))
	        return
	    end
		PageMgr.OpenView("src.app.addiction.view.addictionView")
	end,0.25 )
	
	-- AddictionMgr.view:Show()
end

function AddictionMgr.SetIdentification( identifications )
	if identifications then
		for k,v in pairs(identifications) do
			AddictionMgr.identifications[k] = v
		end
	end
end

function AddictionMgr.GetIdentification( )
	return AddictionMgr.identifications
end

function AddictionMgr.TryToIdentification( )
	
	if not AddictionMgr.identifications.name or string.len(AddictionMgr.identifications.name) < 2 or not AddictionMgr.identifications.id or string.len(AddictionMgr.identifications.id) < 2 then
		AddictionMgr.ShowTip( AddictionMgr.TipTypes.Announcement, "请填写完整信息!")
		return
	end

    AddictionMgr.operationQueue[#AddictionMgr.operationQueue + 1] = AddictionMgr.RegisterIdentification
	AddictionMgr.dataMgr:RegisterIdentification(AddictionMgr.identifications.name,AddictionMgr.identifications.id)
end

function AddictionMgr.RegisterIdentification(  )
	if AddictionMgr.dataMgr.is_ok then
		-- MessageBox.ShowMsg("验证成功", "确 定", AddictionMgr.closeBox,AddictionMgr.closeBox)
		PlayerData.isAdult = true
		PageMgr.CloseView()
	end
end

function AddictionMgr.closeBox()
	print("closeBox")

	if AddictionMgr.view and AddictionMgr.view.isShow then
		return
	end
	print("PageMgr")
	PageMgr.CloseView()
	PageMgr.CloseMgr()
end

function AddictionMgr.ShowTip( type, text, time)
	if     type == AddictionMgr.TipTypes.MessageBox then
		text = Utils.GenerateHtmlStr({text, "new_common", 26})
		PageMgr.OpenView("src.app.common.view.UIDialogBox", 
                    Common.Pack("提示", text, nil, "填写", AddictionMgr.ExitGame,nil, nil,false))
		-- MessageBox.ShowMsg(text, "填写", AddictionMgr.TurnIdentificationView, AddictionMgr.closeBox)
	elseif type == AddictionMgr.TipTypes.MessageBox_1 then
		if PageMgr.IsViewOpened("addictionPopupView") then
			-- do nothing.
		else
			PageMgr.OpenView("src.app.addiction.view.addictionPopupView", Common.Pack(nil), Common.Pack(text), false)
		end
	elseif type == AddictionMgr.TipTypes.Announcement then
		if not isOpen then
			return
		end
		MessageInfo.ShowMsgError(text,time)
	end

end

--后端通讯信息
function AddictionMgr.PushCal( key,values )
	-- body
end

function AddictionMgr.ExitGame(  )
	os.exit(0)
end


function AddictionMgr.NetWorkDidFinished( )
	print("NetWorkDidFinished")
	if AddictionMgr.operationQueue[1] then
		local operate = AddictionMgr.operationQueue[1]
		table.remove(AddictionMgr.operationQueue,1)
		operate()
	end
end
