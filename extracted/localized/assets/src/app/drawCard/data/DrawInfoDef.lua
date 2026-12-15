local DrawInfoDef = class("DrawInfoDef")

function DrawInfoDef:ctor(draw_result_info , limit_info)
    local keys = {}
    self.type = draw_result_info.type
    keys.type = true
    self.name = draw_result_info.name
    keys.name = true
    self.free_time_count = draw_result_info.freeTimes
    self.free_time_max = draw_result_info.maxFreeTimes
    keys.freeTimes = true
    keys.maxFreeTimes = true
    self.free_draw_time_remain = draw_result_info.freeLeftMilsec
    self.timestamp = os.time()
    keys.freeLeftMilsec = true
    self.bingo_times = draw_result_info.bingoTimes
    keys.bingoTimes = true
    self.x1_cost = draw_result_info.costList[1]
    keys.costList = true
    self.x10_cost = draw_result_info.cost10List[1]
    keys.cost10List = true
    self.token = draw_result_info.token
    keys.token = true

    self.limit_info = limit_info

    --自动填充
    for k,v in pairs(draw_result_info) do
        if not keys[k] then
            self[k] = v
        end
    end
end

return DrawInfoDef