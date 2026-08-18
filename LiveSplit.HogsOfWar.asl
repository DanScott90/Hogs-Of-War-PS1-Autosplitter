// Autosplitter for:
// Hogs of War            (SLES-01041 & SLUS-01195)
// Cochons de Guerre, Les (SLES-02766)
// Frontschweine          (SLES-02767)
// Marranos en Guerra     (SLES-02768)
// Nati per Soffritto     (SLES-02769)

state("LiveSplit")
{
    
}

startup
{
    Assembly.Load(File.ReadAllBytes("Components/emu-help-v3")).CreateInstance("PS1");
    vars.Log = (Action<object>)(output => print("[ASL - Hogs of War] " + output));
    vars.LocalGameCode = string.Empty;
    vars.UpdateGameCode = (Action) (() =>
    {
        vars.GAMECODE = vars.Helper.MakeString(13, 0x8000937C); //"SLUS_011.95;1", "SLES_010.41;1", "SLES_027.66;1", "SLES_027.67;1", "SLES_027.68;1", "SLES_027.69;1"
    
        if (vars.GAMECODE.Current.Contains("SLES_010.41") || vars.GAMECODE.Current.Contains("SLES_027.67") || vars.GAMECODE.Current.Contains("SLES_027.68") || vars.GAMECODE.Current.Contains("SLES_027.69")) {
            vars.LocalGameCode = vars.GAMECODE.Current;
            vars.MISSION_NUMBER = vars.Helper.Make<byte>(0x8002B5D1);
            vars.IS_LEVEL_ACTIVE = vars.Helper.Make<bool>(0x800F5784);
            vars.DEBUG_TURN_INFO = vars.Helper.MakeString(42, 0x800F71A8);
            vars.DEBUG_TURN_INFO_B1 = vars.Helper.Make<byte>(0x800F71A8);
        } else if (vars.GAMECODE.Current.Contains("SLES_027.66")) {
            vars.LocalGameCode = vars.GAMECODE.Current;
            vars.MISSION_NUMBER = vars.Helper.Make<byte>(0x8002B5D1);
            vars.IS_LEVEL_ACTIVE = vars.Helper.Make<bool>(0x800F5884);
            vars.DEBUG_TURN_INFO = vars.Helper.MakeString(42, 0x800F72A8);
            vars.DEBUG_TURN_INFO_B1 = vars.Helper.Make<byte>(0x800F72A8);
        } else if (vars.GAMECODE.Current.Contains("SLUS_011.95")) {
            vars.LocalGameCode = vars.GAMECODE.Current;
            vars.MISSION_NUMBER = vars.Helper.Make<byte>(0x8002B1F9);
            vars.IS_LEVEL_ACTIVE = vars.Helper.Make<bool>(0x800F5254);
            vars.DEBUG_TURN_INFO = vars.Helper.MakeString(42, 0x800F6C78);
            vars.DEBUG_TURN_INFO_B1 = vars.Helper.Make<byte>(0x800F6C78);
            vars.Log("Why are you running this version, it's so slow!");
        } else {
            vars.LocalGameCode = string.Empty;
        }

        if (vars.LocalGameCode != string.Empty) {
            vars.Log("Found Valid Gamecode: " + vars.LocalGameCode);
        }
    });

    // Expose settings to user
    //settings.Add("AutoReset", true, "Reset splits when restarting starting mission. Turn off for a race type event where timer should keep going on restarting the starting mission.");
}

init
{
    vars.ReadyToStart = false;
    vars.RunActive = false;
    vars.SplitState = "AWAIT_START";
    vars.MissionStart = 0;
    vars.MissionNext = 0;
}

update
{
    if (vars.SplitState == "AWAIT_MISSION_UP") {
        if (vars.MISSION_NUMBER.Current == vars.MissionNext) {
            vars.MissionNext++;
            vars.SplitState = "AWAIT_DEBUG_B1_FF";
        }
    }

    if (vars.SplitState == "AWAIT_DEBUG_B1_FF" && vars.DEBUG_TURN_INFO_B1.Current == 0xff) {
        vars.SplitState = "AWAIT_DEBUG_B1_00";
    }

    if (vars.SplitState == "AWAIT_DEBUG_B1_00" && vars.DEBUG_TURN_INFO_B1.Current == 0x00) {
        vars.SplitState = "AWAIT_START";
    }

    if (vars.SplitState == "AWAIT_START" && vars.RunActive && vars.IS_LEVEL_ACTIVE.Current) {
        vars.SplitState = "AWAIT_GAME_OVER";
    }
}

start
{
    if (vars.LocalGameCode == string.Empty || vars.LocalGameCode != vars.GAMECODE.Current) {
        vars.UpdateGameCode();
        if (vars.LocalGameCode == string.Empty) 
        {
            return false;
        }
    }

    if (!vars.RunActive && !vars.ReadyToStart) {
        vars.ReadyToStart = !vars.IS_LEVEL_ACTIVE.Current;
    }

    if (!vars.RunActive && vars.ReadyToStart) {
        vars.RunActive = vars.IS_LEVEL_ACTIVE.Current;
    }

    return vars.RunActive;
}

onStart
{
    vars.SplitState = "AWAIT_GAME_OVER";
    vars.MissionStart = vars.MISSION_NUMBER.Current;
    vars.MissionNext = vars.MissionStart + 1;
}

split
{
    if (vars.SplitState == "AWAIT_GAME_OVER") {
        if (vars.IS_LEVEL_ACTIVE.Current && vars.DEBUG_TURN_INFO.Current.Contains("Game over")) {
            vars.SplitState = "AWAIT_MISSION_UP";
            return true;
        }
    }
    return false;
}

reset
{
    //TODO
    //return vars.RunActive && !vars.IS_LEVEL_ACTIVE.Current;
}

onReset
{
    vars.ReadyToStart = false;
    vars.RunActive = false;
    vars.SplitState = "AWAIT_START";
    vars.MissionStart = 0;
    vars.MissionNext = 0;
}
