--------------------------------------------------------------------------
-- chengzhijun 2015
-- for load csv
--------------------------------------------------------------------------

function CsvSplit(str, reps)
    reps = reps or ','
    local ret = {}
    string.gsub(str, '[^' .. reps ..']+', function(w) table.insert(ret, w) end)
    return ret
end

function CsvLoadFile(filePath)
    local data = cc.FileUtils:getInstance():getStringFromFile(filePath)
    local lineStr = CsvSplit(data, '\n\r')
    local titles = CsvSplit(lineStr[1], ",")
    local ID = 1
    local arrs = {}
    for i = 2, #lineStr, 1 do
        local content = CsvSplit(lineStr[i], ",")
        arrs[ID] = {}
        for j = 1, #titles, 1 do
            arrs[ID][titles[j]] = content[j]
        end
        ID = ID + 1
    end
    return arrs
end
