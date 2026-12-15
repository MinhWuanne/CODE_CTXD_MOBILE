
UIViewMgr = UIViewMgr or {}

function UIViewMgr.Init()
    UIViewMgr.cur_ui = nil
    UIViewMgr.vec_ui = {}
    UIViewMgr.in_me  = false
end

function UIViewMgr.Free()

end

function UIViewMgr.Start(ui_mgr, ...)
    if not ui_mgr then
        return
    end
    print("UIViewMgr.Start")
    --
    UIViewMgr.in_me = true
    --
    if UIViewMgr.cur_ui then
        table.insert(UIViewMgr.vec_ui, UIViewMgr.cur_ui)
        UIViewMgr.cur_ui.Over()
    end

    --≤•∑≈±≥æ∞“Ù¿÷
    if ui_mgr == WorldMgr then
        AudioMgr.PlayMusic(AudioMgr.MusicType.CapitalBg)
    elseif ui_mgr == ChapterMgr or ui_mgr == EmperorCityMgr then --’Ω∂∑—¯≥…
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleUI)
    else
        AudioMgr.PlayMusic(AudioMgr.MusicType.OtherUI) --∆’Õ®—¯≥…
    end

    UIViewMgr.cur_ui = ui_mgr
    UIViewMgr.cur_ui.Start(...)
end

function UIViewMgr.Over()
    if not UIViewMgr.cur_ui then
        return
    end
    print("UIViewMgr.Over")
    --
    UIViewMgr.in_me = false
    --
    UIViewMgr.cur_ui.Over()
    UIViewMgr.cur_ui = nil
    --
    local cur_ui = nil
    if #UIViewMgr.vec_ui > 0 then
        cur_ui = UIViewMgr.vec_ui[#UIViewMgr.vec_ui]
        table.remove(UIViewMgr.vec_ui, #UIViewMgr.vec_ui)
    end
    if cur_ui then
        UIViewMgr.Start(cur_ui)
    else
        --±≥æ∞“Ù¿÷
        if MainUI.WORLD == MainUI.type then
            if WNTaskMgr.GetNTaskState() then
                AudioMgr.PlayMusic(AudioMgr.MusicType.CountryWar)
            else
                AudioMgr.PlayMusic(AudioMgr.MusicType.WorldBg)
            end
        elseif MainUI.CAPITAL == MainUI.type then
            AudioMgr.PlayMusic(AudioMgr.MusicType.CapitalBg)
        end
    end
end

function UIViewMgr.BackToWorld()
    UIViewMgr.vec_ui = {}
    UIViewMgr.Over()
end

function UIViewMgr.GotoScene(scene)
    print("+++++ UIViewMgr.GotoScene +++++")
    UIViewMgr.vec_ui = {}
    UIViewMgr.Over()
    
    --≤•∑≈±≥æ∞“Ù¿÷
    if scene == "BattleScene" then
        AudioMgr.PlayMusic(AudioMgr.MusicType.BattleBg)
    end
    
    --
    AppSystem.LoadScene(scene)
end
