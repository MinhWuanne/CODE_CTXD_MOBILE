local EssayQuestionNetWorkQue = {}
local id = 0

function EssayQuestionNetWorkQue.Clear( )
	id = 0
end

function EssayQuestionNetWorkQue.GetNetWorkQue( )
	id = id + 1
	EssayQuestionNetWorkQue.que = {}
	return EssayQuestionNetWorkQue.que,id
end

function EssayQuestionNetWorkQue.ClearNetWorkQue( )
	EssayQuestionNetWorkQue.que = nil
	return EssayQuestionNetWorkQue.que
end

return EssayQuestionNetWorkQue