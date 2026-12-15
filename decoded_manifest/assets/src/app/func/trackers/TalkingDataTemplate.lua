local TalkingDataTemplate = TalkingDataTemplate or {}

-- 玩家数据信息
local tk_user_data = {
    account_id     = "",    -- 用户id 这个id如果用户切换服务器还是一个 切换帐号的时候就不一样了 最多64字符
    account_type   = "",    -- 账户类型
    account_name   = "",    -- 玩家名
    account_level  = "",    -- 玩家等级
    game_server    = "",    -- 服务器id
}

function TalkingDataTemplate.GetUserDataTempObj(  )
	local data = clone(tk_user_data)
	return data
end

return TalkingDataTemplate