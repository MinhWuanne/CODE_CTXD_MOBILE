WHstsMgr = WHstsMgr or {}--护送军车结果提示

function WHstsMgr.Init()
end

function WHstsMgr.Start()
end

function WHstsMgr.Over()
	WHstsMgr.CloseSuccessMsg()
	WHstsMgr.CloseFailMsg()
	WHstsMgr.CloseStartMsg()
	WHstsMgr.CloseXSLMsg()
end

function WHstsMgr.Free()
	WHstsMgr.CloseSuccessMsg()
	WHstsMgr.CloseFailMsg()
	WHstsMgr.CloseStartMsg()
	WHstsMgr.CloseXSLMsg()
end

function WHstsMgr.ShowFailMsg()
	WHstsMgr.failpn = wolf.UnitUIMgr:CreateUITemplate("world_hszc_fail")
	WHstsMgr.failpn:NotReleaseByParent()
	WUIMgr.UICT:AddChild(WHstsMgr.failpn)
	WHstsMgr.failpn:Show()
	WHstsMgr.failpn:SetLocalAlpha(0)

    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	
	WHstsMgr.failpn:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, wolf.DoCallFunc:Create(WHstsMgr.CloseFailMsg)))
	AudioMgr.PlaySound("task-begin")
end

function WHstsMgr.CloseFailMsg()
	if WHstsMgr.failpn then
		WHstsMgr.failpn:RemoveAllAction()
		WHstsMgr.failpn:UnActive()
		WHstsMgr.failpn = nil
	end
end

function WHstsMgr.ShowSuccessMsg()
	WHstsMgr.succpn = wolf.UnitUIMgr:CreateUITemplate("world_hszc_success")
	WHstsMgr.succpn:NotReleaseByParent()
	WUIMgr.UICT:AddChild(WHstsMgr.succpn)
	WHstsMgr.succpn:Show()
	WHstsMgr.succpn:SetLocalAlpha(0)

    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	
	WHstsMgr.succpn:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, wolf.DoCallFunc:Create(WHstsMgr.CloseSuccessMsg)))
	AudioMgr.PlaySound("task-begin")
end

function WHstsMgr.CloseSuccessMsg()
	if WHstsMgr.succpn then
		WHstsMgr.succpn:RemoveAllAction()
		WHstsMgr.succpn:UnActive()
		WHstsMgr.succpn = nil
	end
end

function WHstsMgr.ShowStartMsg()
	WHstsMgr.openpn = wolf.UnitUIMgr:CreateUITemplate("world_hszc_success")
	WHstsMgr.openpn:NotReleaseByParent()
	WUIMgr.UICT:AddChild(WHstsMgr.openpn)

	wolf.UnitUIMgr:GetUINode(WHstsMgr.openpn, "bg_title/lbl_title"):SetTextStr("world_hszc_4") 

	WHstsMgr.openpn:Show()
	WHstsMgr.openpn:SetLocalAlpha(0)

    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	
	WHstsMgr.openpn:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, wolf.DoCallFunc:Create(WHstsMgr.CloseStartMsg)))
	AudioMgr.PlaySound("task-begin")
end

function WHstsMgr.CloseStartMsg()
	if WHstsMgr.openpn then
		WHstsMgr.openpn:RemoveAllAction()
		WHstsMgr.openpn:UnActive()
		WHstsMgr.openpn = nil
	end
end


--临时:悬赏令完成
function WHstsMgr.ShowXSLMsg()
	WHstsMgr.xslpn = wolf.UnitUIMgr:CreateUITemplate("world_hszc_success")
	WHstsMgr.xslpn:NotReleaseByParent()
	WUIMgr.UICT:AddChild(WHstsMgr.xslpn)

	wolf.UnitUIMgr:GetUINode(WHstsMgr.xslpn, "bg_title/lbl_title"):SetTextStr("world_catch_hint23") 

	WHstsMgr.xslpn:Show()
	WHstsMgr.xslpn:SetLocalAlpha(0)

    local fadein = wolf.DoFadeIn:Create(0.5)
    local delay = wolf.DoDelayTime:Create(1)
	local fadeout = wolf.DoFadeOut:Create(0.5)
	
	WHstsMgr.xslpn:RunAction(wolf.DoSequence:Create(fadein, delay, fadeout, wolf.DoCallFunc:Create(WHstsMgr.CloseXSLMsg)))
	AudioMgr.PlaySound("task-begin")
end

function WHstsMgr.CloseXSLMsg()
	if WHstsMgr.xslpn then
		WHstsMgr.xslpn:RemoveAllAction()
		WHstsMgr.xslpn:UnActive()
		WHstsMgr.xslpn = nil
	end
end

