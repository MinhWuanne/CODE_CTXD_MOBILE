CommentMgr = CommentMgr or {}

function CommentMgr.Init()
	CommentMgr.canshow = false
	CommentMgr.canred  = false
end

function CommentMgr.Start()

end

function CommentMgr.Over()
	CommentMgr.canshow = false
end

function CommentMgr.Free()
	CommentMgr.canshow = false
end

function CommentMgr.PushData(data)
	print("CMT:PushData:"..Tab2String(data))
	if data.pushType == "evaluation" then
		CommentMgr.canshow = true
	else
		CommentMgr.canshow = false
	end
end

function CommentMgr.PushRedData(data)
	print("CMT:PushRedData:"..Tab2String(data))
	if data.promptType == "evaluation" then
		CommentMgr.canred = data.value == "RED" 
	end
end

function CommentMgr.GetRedState()
	return CommentMgr.canred
end

function CommentMgr.CheckShow(tp)
	if CommentMgr.canshow == true then
		PageMgr.OpenView("src.app.comment.CommentView", Common.Pack(1))
		CommentMgr.canshow = false
	end
end

return CommentMgr



