/*
    Menu: Apparition
    Developer: CF4_99
    Version: 0.0.1
    Project Start Date: 6/10/21
    Initial Release Date: -

    Discord: CF4_99#9999
    YouTube: https://www.youtube.com/c/CF499
    https://discord.gg/MXT

    If you find any bugs, or come across something that you feel isn't working as it should, please message me on discord.

    Discord: CF4_99#9999
*/

#include scripts\codescripts\struct;
#include scripts\shared\callbacks_shared;
#include scripts\shared\clientfield_shared;
#include scripts\shared\math_shared;
#include scripts\shared\system_shared;
#include scripts\shared\util_shared;
#include scripts\shared\hud_util_shared;
#include scripts\shared\hud_message_shared;
#include scripts\shared\hud_shared;
#include scripts\shared\array_shared;
#include scripts\shared\rank_shared;
#include scripts\shared\flag_shared;
#include scripts\shared\killstreaks_shared;
#include scripts\shared\load_shared;
#include scripts\shared\weapons_shared;
#include scripts\shared\weapons\_weapons;
#include scripts\shared\persistence_shared;
#include scripts\shared\medals_shared;
#include scripts\shared\scoreevents_shared;
#include scripts\shared\visionset_mgr_shared;
#include scripts\shared\lui_shared;

#include scripts\mp\gametypes\_globallogic;
#include scripts\mp\gametypes\_globallogic_actor;
#include scripts\mp\gametypes\_globallogic_player;
#include scripts\mp\gametypes\_globallogic_vehicle;
#include scripts\mp\gametypes\_globallogic_score;
#include scripts\mp\gametypes\_globallogic_utils;
#include scripts\mp\gametypes\_globallogic_ui;
#include scripts\mp\gametypes\_loadout;
#include scripts\mp\gametypes\_spectating;
#include scripts\mp\killstreaks\_killstreaks;
#include scripts\mp\_contracts;
#include scripts\mp\_arena;

#namespace duplicate_render;

autoexec __init__system__()
{
    system::register("duplicate_render", ::__init__, undefined, undefined);
}

__init__()
{
    callback::on_start_gametype(::init);
    callback::on_connect(::onPlayerConnect);
    callback::on_spawned(::onPlayerSpawned);
}

init()
{
    level thread RGBFade();
    level thread DefineOnce();
}

OnPlayerConnect(){}

onPlayerSpawned()
{
    self endon("disconnect");
    
    if(self IsHost())
        level thread DefineMenuArrays();
    
    self thread playerSetup();
}

DefineOnce()
{
    if(isDefined(level.DefineOnce))
        return;
    level.DefineOnce = true;
    
    level.menuName = "Apparition";
    level.menuVersion = "0.0.1";

    level.MenuStatus = ["None", "Verified", "VIP", "Co-Host", "Admin", "Host", "Developer"];
    level.AutoVerify = 0;

    level.colorNames = ["Light Blue", "Raspberry", "Skyblue", "Pink", "Green", "Brown", "Blue", "Red", "Orange", "Purple", "Cyan", "Yellow", "Black", "White"];
    level.colors = [0, 110, 255, 135, 38, 87, 135, 206, 250, 255, 110, 255, 0, 255, 0, 101, 67, 33, 0, 0, 255, 255, 0, 0, 255, 128, 0, 100, 0, 255, 0, 255, 255, 255, 255, 0, 0, 0, 0, 255, 255, 255];
}

DefineMenuArrays()
{
    if(isDefined(level.MenuArraysDefined))
        return;
    level.MenuArraysDefined = true;
}

playerSetup()
{
    if(isDefined(self.menuThreaded))
        return;
    
    self defineVariables();

    if(self isDeveloper() || self isHost())
        self.menuState["verification"] = self isDeveloper() ? level.MenuStatus[(level.MenuStatus.size - 1)] : level.MenuStatus[(level.MenuStatus.size - 2)];
    else
        self.menuState["verification"] = level.MenuStatus[level.AutoVerify];
    
    if(self hasMenu())
        self thread ApparitionWelcomeMessage();
    
    self thread menuMonitor();
    self.menuThreaded = true;
}
 
defineVariables()
{
    if(isDefined(self.DefinedVariables))
        return;
    self.DefinedVariables = true;
    
    if(!isDefined(self.menu))
        self.menu = [];
    
    if(!isDefined(self.menu["ui"]))
        self.menu["ui"] = [];
    
    if(!isDefined(self.menuState))
        self.menuState = [];
    
    self.menu["currentMenu"] = "";
    self.menuState["isInMenu"] = undefined;
    
    //Menu Design Variables
    self thread LoadMenuVars();
}

ApparitionWelcomeMessage()
{
    //You can add a welcome message that will show for players when they're given the menu.
    if(isDefined(self.WelcomeDisplay))
        return;
    
    self.WelcomeDisplay = true;
    

    //Only displays when the player is verified, and isn't in the menu.
    //Can be disabled in Menu Customization
    //If you want to disable by default: menu_customization.gsc -> LoadMenuVars() -> self.menu["DisableMenuWM"] = undefined; <- Change to true

    while(1)
    {
        if(!isDefined(self.MenuWatermark) && !isDefined(self.menu["DisableMenuWM"]))
            self.MenuWatermark = self LUI_createText("", 2, 129, 650, 1023, (0, 0, 0));
        
        if(isDefined(self.MenuWatermark) && (isDefined(self.menu["DisableMenuWM"]) || self isInMenu() || !self hasMenu()))
        {
            self CloseLUIMenu(self.MenuWatermark);
            self.MenuWatermark = undefined;
        }
        
        if(isDefined(self.MenuWatermark) && self GetLUIMenuData(self.MenuWatermark, "text") != "Status: " + self.menuState["verification"] + "\n[{+speed_throw}] & [{+melee}] To Open")
            self SetLUIMenuData(self.MenuWatermark, "text", "Status: " + self.menuState["verification"] + "\n[{+speed_throw}] & [{+melee}] To Open");
        
        if(isDefined(self.MenuWatermark))
            self lui::set_color(self.MenuWatermark, level.RGBFadeColor);

        wait 0.01;
    }
}