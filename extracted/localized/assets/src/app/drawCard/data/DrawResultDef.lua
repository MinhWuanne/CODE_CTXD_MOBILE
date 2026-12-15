local DrawResultDef = class("DrawResultDef")

DrawResultDef.reward_from = nil
DrawResultDef.reward_to = nil

function DrawResultDef:SetData(draw_result_info)
    if 201 == draw_result_info.type then
        self.reward_from = draw_result_info.from
        self.reward_to = draw_result_info.to
    else
        self.reward_to = draw_result_info
    end
end

return DrawResultDef