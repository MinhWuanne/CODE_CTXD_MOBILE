require "src.app.show.control.SInitMgr"

--游戏开场秀
ShowMgr = tableEx("ShowMgr",ShowMgr,PCore.ACTIVE.HIDE)

function ShowMgr.Init()
	ShowMgr.istrace   = false    --是否统计
	ShowMgr.isOver    = true     --劇情是否結束
	ShowMgr.isfirst   = true     --首次進入
    SWldMgr.Init()
end

function ShowMgr.Start()
	ShowMgr.isOver  = false
	SWldMgr.Start()
	AppUser.AddUpdate("ShowMgr", ShowMgr.Update)
	ShowMgr.isfirst = false
	ShowMgr.istrace = true
end

function ShowMgr.Free()
	SWldMgr.Over()
	SWldMgr.Free()
end

function ShowMgr.ChangeUser()
	ShowMgr.Free()
	ShowMgr.Init()
end

function ShowMgr.Over()
	AppUser.RemoveUpdate("ShowMgr")
	SWldMgr.Over()
end

function ShowMgr.SetIsOver(state)
	ShowMgr.isOver = state
end

function ShowMgr.GetIsOver()
	return ShowMgr.isOver
end

function ShowMgr.IsFirst()
	return ShowMgr.isfirst
end

function ShowMgr.Intent()
	SWldMgr.Intent()
end

function ShowMgr.Update(delta)
	SWldMgr.Update(delta)
end

function ShowMgr.Hide()
	SCityMgr.CloseSound()
	SMapMgr.SetVisible(false)
end

function ShowMgr.Show()
	SCityMgr.CheckSound()
    SMapMgr.SetVisible(true)
end

function ShowMgr.GoSelectCountry()
	FuncCheckMgr.SetFuncIsDone(FuncCheckMgr.TP.GAMESTORY,function ()
		UIMeteor.Close()
		ShowMgr.istrace = false
		ShowMgr.isOver = true
		PageMgr.CloseView()
		TrackerMgr.SendClickStoryEvent()
		StoryMgr.Close()
	    PageMgr.EnterScene("CountryScene")
	end)
	TrackerMgr.SendFtueEvent(TrackerMgr.UserEventKey.FtueGuideJump)
end

