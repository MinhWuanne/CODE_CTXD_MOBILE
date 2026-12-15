EssayQuestionMgr = tableEx("EssayQuestionMgr", EssayQuestionMgr)

function EssayQuestionMgr.Init()
	EssayQuestionMgr.queMgr = require "src.app.essayQuestion.data.EssayQuestionNetWorkQue"
end

function EssayQuestionMgr.Free()
	EssayQuestionMgr.queMgr.Clear()
	EssayQuestionMgr.queMgr = nil
end

function EssayQuestionMgr.Alloc()
	if EssayQuestionMgr.layout then
		wolf.UnitUIMgr:GetInstance():RemoveUI(EssayQuestionMgr.layout)
	end
	EssayQuestionMgr.layout  = nil
	EssayQuestionMgr.ui_root = nil
	EssayQuestionMgr.view = nil
end

function EssayQuestionMgr.Start(qid)
	EssayQuestionMgr.Alloc()
	--
	EssayQuestionMgr.qid = qid or 1
	EssayQuestionMgr.dataMgr = require("src.app.essayQuestion.data.EssayQuestionData").new()
	EssayQuestionMgr.networkQueue,EssayQuestionMgr.netId = EssayQuestionMgr.queMgr.GetNetWorkQue()
	EssayQuestionMgr.layout  = wolf.UnitUIMgr:GetInstance():GetUI("Data/Art/Layout/essay_question.layout")
	EssayQuestionMgr.ui_root = wolf.UnitUIMgr:GetUINode(EssayQuestionMgr.layout, "answer/root")
	EssayQuestionMgr.ShowQuestionView()
end

function EssayQuestionMgr.Over()
	if EssayQuestionMgr.view then
		EssayQuestionMgr.view:Over()
	end
	EssayQuestionMgr.Alloc()
	EssayQuestionMgr.networkQueue = EssayQuestionMgr.queMgr.ClearNetWorkQue()
    EssayQuestionMgr.netId = -1
end

function EssayQuestionMgr.ShowQuestionView()
	UITitle.SetTitle(EssayQuestionMgr, "essay_question.layout", 0, "essay_question_title_name", nil, nil, TitleType.sp)
	EssayQuestionMgr.view    = require("src.app.essayQuestion.view.EssayQuestionView").new(EssayQuestionMgr.ui_root)
	EssayQuestionMgr.LoadViewInfo()
end

function EssayQuestionMgr.TryToShowViewByQid( qid )
	print("EssayQuestionMgr.TryToShowViewByQid")
	print(qid)
	if EssayQuestionMgr.dataMgr:CheckListDatas(qid) then
		EssayQuestionMgr.qid = qid
		EssayQuestionMgr.ShowView()
	else
		EssayQuestionMgr.NextQuestion(qid - 1)
	end

end

function EssayQuestionMgr.LoadViewInfo(  )
	EssayQuestionMgr.networkQueue[#EssayQuestionMgr.networkQueue + 1] = EssayQuestionMgr.ShowView
	EssayQuestionMgr.dataMgr:LoadListDatas(EssayQuestionMgr.netId)
end

function EssayQuestionMgr.ShowView( )
	local data = EssayQuestionMgr.dataMgr:GetListDatas()
	if data then
		EssayQuestionMgr.view:Start(data)
		UITitle.SetTitleText(data.title,TitleType.sp)
	end
end

function EssayQuestionMgr.TryToAnswerQuestion( content, qid,a_type,v_id,v_len )
	v_id = v_id or " "
	local requestDatas = {name = "answerQuestion",questionId = qid,["content"] = content,type = a_type,voiceId = tostring(v_id), voiceLength = tostring(v_len)}
	EssayQuestionMgr.dataMgr:SetRequestParams(requestDatas)
	EssayQuestionMgr.networkQueue[#EssayQuestionMgr.networkQueue + 1] = EssayQuestionMgr.AnswerQuestion
	EssayQuestionMgr.dataMgr:AnswerQuestion(EssayQuestionMgr.netId)
end

function EssayQuestionMgr.AnswerQuestion( )
	local suc = EssayQuestionMgr.dataMgr:IsAnswerSucc()
	if suc then
		MessageInfo.ShowMsgError("essay_question_answer_suc")
		AudioMgr.PlaySound("answer-right")
	else
		MessageInfo.ShowMsgError("essay_question_answer_fail")
		AudioMgr.PlaySound("answer-wrong")
	end
	EssayQuestionMgr.view:ClearEdit()

	if EssayQuestionMgr.dataMgr.a_type == 1 and suc then
		EssayQuestionMgr.view.isAnswerSucc = true
	end

	EssayQuestionMgr.ShowView()
end

function EssayQuestionMgr.NextQuestion( qid )
	local requestDatas = {name = "nextQuestion",questionId = qid}
	EssayQuestionMgr.dataMgr:SetRequestParams(requestDatas)
	EssayQuestionMgr.networkQueue[#EssayQuestionMgr.networkQueue + 1] = EssayQuestionMgr.ShowNext
	EssayQuestionMgr.dataMgr:RequestNextQuestion(EssayQuestionMgr.netId)
end

function EssayQuestionMgr.ShowNext(  )
	local data = EssayQuestionMgr.dataMgr:GetListDatas()
	if data then
		EssayQuestionMgr.view:Start(data)
	end
end

function EssayQuestionMgr.GetChestRewards( type )
	print("EssayQuestionMgr.GetChestRewards")
	local requestDatas = {name = "getReward",type = type}
	EssayQuestionMgr.dataMgr:SetRequestParams(requestDatas)
	EssayQuestionMgr.networkQueue[#EssayQuestionMgr.networkQueue + 1] = EssayQuestionMgr.GetRewards
	EssayQuestionMgr.dataMgr:RequestGetReward(EssayQuestionMgr.netId)
end

function EssayQuestionMgr.GetRewards(  )
	local data = EssayQuestionMgr.dataMgr:GetReward()
	if data then
		local view_datas = EssayQuestionMgr.dataMgr:GetListDatas()
		EssayQuestionMgr.view:Start(view_datas)
		Utils.ShowRewards(data)
		print("GetRewards")
	end
end

--[[
 	语音回调相关
]]

function EssayQuestionMgr.VoiceCalBack( key,... )

	print("EssayQuestionMgr.VoiceCalBack")
	print(key)
	print(EssayQuestionMgr.view)
	if not EssayQuestionMgr.view then
		return
	end
	local args = {...}
	if key == "OnRecordVolume_" then
		local volume = args[1]
		EssayQuestionMgr.view.voice:OnRecordVolume_(volume)
	elseif key == "OnRecordStart_" then
		local voice_length = args[1]
		EssayQuestionMgr.view.voice:OnRecordStart_(voice_length)
	elseif key == "OnRecordEnd_" then
		local voice_length = args[1]
		EssayQuestionMgr.view.voice:OnRecordEnd_(voice_length)
	elseif key == "OnRecognizeResults_" then
		local text = args[1]
		local isLast = args[2]
		EssayQuestionMgr.view.voice:OnRecognizeResults_(text,isLast)
	elseif key == "OnUploadSuccess_" then
		local name = args[1]
		print(name)
		EssayQuestionMgr.view.voice:OnUploadSuccess_(name)
	elseif key == "OnUploadError_" then
		local name = args[1]
		EssayQuestionMgr.view.voice:OnUploadError_(name)
	elseif key == "OnDownloadSuccess_" then
		local name = args[1]
		EssayQuestionMgr.view.voice:OnDownloadSuccess_(name)
	elseif key == "OnDownloadError_" then
		local name = args[1]
		EssayQuestionMgr.view.voice:OnDownloadError_(name)
	elseif key == "OnError_" then
		local code = args[1]
		local error = args[2]
		EssayQuestionMgr.view.voice:OnError_(code,error)
	end
end

function EssayQuestionMgr.SetSendVoiceTouchInOut(is_in)
    ChatVoice.SetSendVoiceTouchInOut(is_in)
end

function EssayQuestionMgr.NetWorkDidEnd( net_id )
	if net_id ~= EssayQuestionMgr.netId then
		return
	end
	if EssayQuestionMgr.networkQueue[1] then
        local operate = EssayQuestionMgr.networkQueue[1]
        table.remove(EssayQuestionMgr.networkQueue,1)
        operate()
    end
end
