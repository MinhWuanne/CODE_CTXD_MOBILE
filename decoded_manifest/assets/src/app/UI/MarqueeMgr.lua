MarqueeMgr = MarqueeMgr or {}

MarqueeMgr.marquees_array = {}

function MarqueeMgr.Init()

end

function MarqueeMgr.Free()
	MarqueeMgr.DisposeAllMarquees()
end

function MarqueeMgr.Start()

end

function MarqueeMgr.Over()
    MarqueeMgr.DisposeAllMarquees()
end

function MarqueeMgr.CreateMarquee(marquee_node)
    local marquee = require("src.app.UI.Marquee").new(marquee_node)
    table.insert(MarqueeMgr.marquees_array, marquee)
    return marquee
end

function MarqueeMgr.DisposeMarquee(marquee)
    for i = 1, #MarqueeMgr.marquees_array do
        if marquee == MarqueeMgr.marquees_array[i] then
            marquee:Free()
        	table.remove(MarqueeMgr.marquees_array, i)
        	break
        end
    end
end

function MarqueeMgr.DisposeAllMarquees()
    for var, marquee in pairs(MarqueeMgr.marquees_array) do
        marquee:Free()
    end

    MarqueeMgr.marquees_array = {}
end

function MarqueeMgr.Update(delta)
    for var, marquee in pairs(MarqueeMgr.marquees_array) do
        marquee:Update(delta)
    end
end
