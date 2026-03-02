runMenuIndex(menu)
{
    self endon("disconnect");
    
    switch(menu)
    {
        case "Main":
            self addMenu(menu, (self.menu["MenuDesign"] == "Native") ? "Main Menu" : level.menuName);
            
            if(self getVerification() > 0) //Verified
            {
                self addOpt("Basic Scripts", ::newMenu, "Basic Scripts " + self GetEntityNumber());
                self addOpt("Menu Customization", ::newMenu, "Menu Customization");

                if(self getVerification() > 1) //VIP
                {

                    if(self getVerification() > 2) //Co-Host
                    {
                        
                        if(self getVerification() > 3) //Admin
                        {

                            if(self IsHost())
                                self addOpt("Host Menu", ::newMenu, "Host Menu");
                            
                            self addOpt("Players Menu", ::newMenu, "Players");
                            self addOpt("All Players Menu", ::newMenu, "All Players");
                        }
                    }
                }
            }
            break;
        
        case "Menu Customization":
            self addMenu(menu, "Menu Customization");
                self addOpt("Menu Credits", ::MenuCredits);
                self addOptSlider("Style", ::MenuDesign, level.menuName + ";Native;Old School");
                self addOpt("Design Preferences", ::newMenu, "Design Preferences");
                self addOpt("Main Design Color", ::newMenu, "Main Design Color");
            break;
        
        case "Design Preferences":
            self addMenu(menu, "Design Preferences");
                if(self.menu["MenuDesign"] != "Old School")
                {
                    self addOpt("Menu Position", ::newMenu, "Menu Position");
                    self addOpt("Menu Width", ::newMenu, "Menu Width");
                    self addOptSlider("Toggle Style", ::ToggleStyle, "Boxes;Text Color");
                    self addOptIncSlider("Max Options", ::MenuMaxOptions, 3, 9, 9, 2); //Do Not Change These Values.
                    self addOptBool(self.menu["DisableOptionCounter"], "Disable Option Counter", ::DisableOptionCounter);
                }

                self addOptBool(self.menu["MenuBlur"], "Menu Blur", ::MenuBlur);
                self addOptBool(self.menu["DisableMenuWM"], "Disable Watermark", ::DisableMenuWM);
                self addOptBool(self.menu["LargeCursor"], "Large Cursor", ::LargeCursor);
            break;
        
        case "Menu Position":
            self addMenu(menu, "Menu Position");
                self addOpt("Manually Control", ::MoveMenuControlled);
                self addOptIncSlider("Menu X", ::MoveMenu, -5, 1, 5, 2, "X");
                self addOptIncSlider("Menu Y", ::MoveMenu, -5, 1, 5, 2, "Y");
                self addOpt("Reset", ::ResetMenuPosition);
            break;
        
        case "Menu Width":
            self addMenu(menu, "Menu Width");
                self addOpt("Manually Control", ::MenuWidthControlled);
                self addOptIncSlider("Width", ::MenuWidth, -5, 1, 5, 2);
                self addOpt("Reset", ::ResetMenuWidth);
            break;
        
        case "Main Design Color":
            self addMenu(menu, "Main Design Color");

                for(a = 0; a < level.colorNames.size; a++)
                    self addOpt(level.colorNames[a], ::MenuTheme, divideColor(level.colors[(3 * a)], level.colors[((3 * a) + 1)], level.colors[((3 * a) + 2)]));
                
                self addOpt("Smooth Rainbow", ::SmoothRainbowTheme);
                self addOpt("Custom", ::newMenu, "Custom Menu Theme");
            break;
        
        case "Custom Menu Theme":
            self addMenu(menu, "Custom");
                self addOptIncSlider("Red", ::CustomMenuRGB, 0, (self.menu["Main_Color"][0] * 255), 255, 5, "R");
                self addOptIncSlider("Green", ::CustomMenuRGB, 0, (self.menu["Main_Color"][1] * 255), 255, 5, "G");
                self addOptIncSlider("Blue", ::CustomMenuRGB, 0, (self.menu["Main_Color"][2] * 255), 255, 5, "B");
            break;
        
        case "Host Menu":
            self addMenu(menu, "Host Menu");
                self addOpt("Disconnect", ::disconnect);
            break;
        
        case "All Players":
            self addMenu(menu, "All Players");
                self addOpt("Verification", ::newMenu, "All Players Verification");
            break;
        
        case "All Players Verification":
            self addMenu(menu, "Verification");

                for(a = 0; a < (level.MenuStatus.size - 2); a++)
                    self addOpt(level.MenuStatus[a], ::SetVerificationAllPlayers, a, true);
            break;
        
        case "Players":
            self addMenu(menu, "Players");

                foreach(player in level.players)
                {
                    if(player IsHost() && !self IsHost() || player isDeveloper() && !self isDeveloper()) //This Will Make It So No One Can See The Host In The Player Menu Besides The Host & Developer. No one can see the developer, besides the developer.
                        continue;

                    if(!isDefined(player.menuState["verification"])) //If A Player Doesn't Have A Verification Set, They Won't Show. Mainly Happens If They Are Still Connecting
                        player.menuState["verification"] = level.MenuStatus[level.AutoVerify];
                    
                    self addOpt("[^2" + player.menuState["verification"] + "^7]" + CleanName(player getName()), ::newMenu, "Options " + player GetEntityNumber());
                }
            break;
        
        default:
            foundplayer = false;

            foreach(player in level.players)
            {
                sepmenu = StrTok(menu, " ");

                if(Int(sepmenu[(sepmenu.size - 1)]) == player GetEntityNumber())
                {
                    foundplayer = true;
                    self MenuOptionsPlayer(menu, player);
                }
            }
            
            if(!foundplayer)
            {
                self addMenu(menu, "404 ERROR");
                    self addOpt("Page Not Found");
            }

            break;
    }
}

MenuOptionsPlayer(menu, player)
{
    self endon("disconnect");
    
    newmenu = "";
    sepmenu = StrTok(menu, " " + player GetEntityNumber());

    for(a = 0; a < sepmenu.size; a++)
    {
        newmenu += sepmenu[a];

        if(a != (sepmenu.size - 1))
            newmenu += " ";
    }
    
    switch(newmenu)
    {
        case "Basic Scripts":
            self addMenu(menu, "Basic Scripts");
                self addOptBool(player.godmode, "God Mode", ::Godmode, player);
            break;
        
        case "Options":
            submenus = [
            "Verification",
            "Basic Scripts"
            ];
            
            self addMenu(menu, "[^2" + player.menuState["verification"] + "^7]" + CleanName(player getName()));

                for(a = 0; a < submenus.size; a++)
                    self addOpt(submenus[a], ::newMenu, submenus[a] + " " + player GetEntityNumber());
            break;
        
        case "Verification":
            self addMenu(menu, "Verification");
            
                for(a = 0; a < (level.MenuStatus.size - 2); a++)
                    self addOptBool((player getVerification() == a), level.MenuStatus[a], ::setVerification, a, player, true);
            break;
        
        default:
            self addMenu(menu, "404 ERROR");
                self addOpt("Page Not Found");
            break;
    }
}

menuMonitor()
{
    self endon("disconnect");
    
    while(1)
    {
        if(self getVerification() && !isDefined(self.menu["DisableMenuControls"]))
        {
            if(!self isInMenu())
            {
                if(self AdsButtonPressed() && self MeleeButtonPressed())
                {
                    self openMenu1();
                    wait 0.5;
                }
            }
            else
            {
                menu = self getCurrent();
                curs = self getCursor();

                if(self AdsButtonPressed() || self AttackButtonPressed() || self ActionSlotOneButtonPressed() || self ActionSlotTwoButtonPressed())
                {
                    if(!self AdsButtonPressed() || !self AttackButtonPressed() || !self ActionSlotOneButtonPressed() || !self ActionSlotTwoButtonPressed())
                    {
                        self.menu["curs"][menu] += (self AttackButtonPressed() || self ActionSlotTwoButtonPressed()) ? 1 : -1;
                        
                        if(curs != self.menu["curs"][menu])
                        {
                            self scrollMenu(((self AttackButtonPressed() || self ActionSlotTwoButtonPressed()) ? 1 : -1), curs);
                            self PlaySoundToPlayer("uin_alert_lockon", self);
                        }

                        wait 0.2;
                    }
                }
                else if(self UseButtonPressed())
                {
                    if(isDefined(self.menu["items"][menu].func[curs]))
                    {
                        if(isDefined(self.menu["items"][menu].slider[curs]) || isDefined(self.menu["items"][menu].incslider[curs]))
                            self thread ExeFunction(self.menu["items"][menu].func[curs], isDefined(self.menu["items"][menu].slider[curs]) ? self.menu_S[menu][curs][self.menu_SS[menu][curs]] : self.menu_SS[menu][curs], self.menu["items"][menu].input1[curs], self.menu["items"][menu].input2[curs], self.menu["items"][menu].input3[curs], self.menu["items"][menu].input4[curs]);
                        else
                        {
                            if(self.menu["items"][menu].func[curs] == ::newMenu)
                                self MenuArrays(self BackMenu());
                            
                            self thread ExeFunction(self.menu["items"][menu].func[curs], self.menu["items"][menu].input1[curs], self.menu["items"][menu].input2[curs], self.menu["items"][menu].input3[curs], self.menu["items"][menu].input4[curs]);
                            
                            if(isDefined(self.menu["items"][menu].bool[curs]))
                            {
                                wait 0.18;
                                self RefreshMenu(menu, curs); //This Will Refresh That Bool Option For Every Player That Is Able To See It.
                            }
                        }
                        
                        wait 0.2;
                    }
                }
                else if(self ActionSlotThreeButtonPressed() || self ActionSlotFourButtonPressed())
                {
                    if(!self ActionSlotThreeButtonPressed() || !self ActionSlotFourButtonPressed())
                    {
                        if(isDefined(self.menu["items"][menu].slider[curs]) || isDefined(self.menu["items"][menu].incslider[curs]))
                        {
                            dir = self ActionSlotThreeButtonPressed() ? 1 : -1;
                            
                            if(isDefined(self.menu["items"][menu].slider[curs]))
                                self SetSlider(dir);
                            else
                                self SetIncSlider(dir);
                            
                            self PlaySoundToPlayer("uin_alert_lockon", self);

                            wait 0.2;
                        }
                    }
                }
                else if(self MeleeButtonPressed())
                {
                    if(menu == "Main")
                        self closeMenu1();
                    else
                        self newMenu();

                    wait 0.2;
                }
            }
        }

        wait 0.05;
    }
}

ExeFunction(fnc, i1, i2, i3, i4, i5, i6)
{
    if(!isDefined(fnc))
        return;
    
    if(isDefined(i6))
        return self thread [[ fnc ]](i1, i2, i3, i4, i5, i6);
    
    if(isDefined(i5))
        return self thread [[ fnc ]](i1, i2, i3, i4, i5);
    
    if(isDefined(i4))
        return self thread [[ fnc ]](i1, i2, i3, i4);
    
    if(isDefined(i3))
        return self thread [[ fnc ]](i1, i2, i3);
    
    if(isDefined(i2))
        return self thread [[ fnc ]](i1, i2);
    
    if(isDefined(i1))
        return self thread [[ fnc ]](i1);

    return self thread [[ fnc ]]();
}

drawText()
{
    self endon("menuClosed");
    self endon("disconnect");

    self DestroyOpts();
    self runMenuIndex(self getCurrent());
    self SetMenuTitle();

    if(!isDefined(self.menu["curs"][self getCurrent()]))
        self.menu["curs"][self getCurrent()] = 0;
    
    start = 0;
    text = self.menu["items"][self getCurrent()].name;

    if(!text.size)
    {
        self addOpt("No Options Found");
        text = self.menu["items"][self getCurrent()].name;
    }
    
    if(self getCursor() > Int(((self.menu["MaxOptions"] - 1) / 2)) && self getCursor() < (text.size - Int(((self.menu["MaxOptions"] + 1) / 2))) && text.size > self.menu["MaxOptions"])
        start = (self getCursor() - Int(((self.menu["MaxOptions"] - 1) / 2)));
    
    if(self getCursor() > (text.size - (Int(((self.menu["MaxOptions"] + 1) / 2)) + 1)) && text.size > self.menu["MaxOptions"])
        start = (text.size - self.menu["MaxOptions"]);
    
    if(isDefined(text) && text.size)
    {
        numOpts = text.size;
        
        if(numOpts >= self.menu["MaxOptions"])
            numOpts = self.menu["MaxOptions"];
        
        for(a = 0; a < numOpts; a++)
        {
            text = self.menu["items"][self getCurrent()].name;
            optStr = self.menu["items"][self getCurrent()].name[(a + start)];
            yOffset = (self.menu["MenuDesign"] == "Native") ? 45 : 54;
            
            if(self.menu["MenuDesign"] != "Old School")
            {
                if(isDefined(self.menu["items"][self getCurrent()].bool[(a + start)]) && self.menu["ToggleStyle"] == "Boxes")
                {
                    self.menu["ui"]["BoolBack"][(a + start)] = self createRectangle("CENTER", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 8)), (self.menu["Y"] - yOffset) + (a * 20), 8, 8, (0.15, 0.15, 0.15), 4, 1, "white");
                    self.menu["ui"]["BoolOpt"][(a + start)] = self createRectangle("CENTER", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 8)), (self.menu["Y"] - yOffset) + (a * 20), 7, 7, (isDefined(self.menu_B[self getCurrent()][(a + start)]) && self.menu_B[self getCurrent()][(a + start)]) ? self.menu["Main_Color"] : (0, 0, 0), 5, 1, "white");
                }
                
                if(isDefined(self.menu["items"][self getCurrent()].func[(a + start)]) && self.menu["items"][self getCurrent()].func[(a + start)] == ::newMenu)
                    self.menu["ui"]["subMenu"][(a + start)] = self createText("default", 1.1, 4, ">", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), (self.menu["Y"] - yOffset) + (a * 20), 1, (1, 1, 1));
            
                if(isDefined(self.menu["items"][self getCurrent()].incslider[(a + start)]))
                    self.menu["ui"]["IntSlider"][(a + start)] = self createText("default", 1.1, 4, "< " + self.menu_SS[self getCurrent()][(a + start)] + " >", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), (self.menu["Y"] - yOffset) + (a * 20), 1, (1, 1, 1));

                if(isDefined(self.menu["items"][self getCurrent()].slider[(a + start)]))
                    self.menu["ui"]["StringSlider"][(a + start)] = self createText("default", 1.1, 4, "< " + self.menu_S[self getCurrent()][(a + start)][self.menu_SS[self getCurrent()][(a + start)]] + " > [" + (self.menu_SS[self getCurrent()][(a + start)] + 1) + "/" + self.menu_S[self getCurrent()][(a + start)].size + "]", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), (self.menu["Y"] - yOffset) + (a * 20), 1, (1, 1, 1));
            }
            else
            {
                if(isDefined(self.menu["items"][self getCurrent()].slider[(a + start)]) || isDefined(self.menu["items"][self getCurrent()].incslider[(a + start)]))
                    optStr = isDefined(self.menu["items"][self getCurrent()].slider[(a + start)]) ? optStr + " < " + self.menu_S[self getCurrent()][(a + start)][self.menu_SS[self getCurrent()][(a + start)]] + " > [" + (self.menu_SS[self getCurrent()][(a + start)] + 1) + "/" + self.menu_S[self getCurrent()][(a + start)].size + "]" : optStr + " < " + self.menu_SS[self getCurrent()][(a + start)] + " >";
            }

            fixedScale = (self.menu["MenuDesign"] == "Old School") ? 1.7 : 1.3;
            optColor = (self.menu["MenuDesign"] == "Old School" && (a + start) == self getCursor()) ? self.menu["Main_Color"] : (1, 1, 1);

            self.menu["ui"]["text"][(a + start)] = self createText("default", ((a + start) == self getCursor() && isDefined(self.menu["LargeCursor"])) ? fixedScale : 1.1, 5, optStr, (self.menu["MenuDesign"] == "Old School") ? "CENTER" : "LEFT", "CENTER", (self.menu["X"] + 4), (self.menu["Y"] - yOffset) + (a * 20), 1, (isDefined(self.menu["items"][self getCurrent()].bool[(a + start)]) && isDefined(self.menu_B[self getCurrent()][(a + start)]) && self.menu_B[self getCurrent()][(a + start)] && self.menu["ToggleStyle"] == "Text Color") ? divideColor(0, 255, 0) : optColor);
        }
    }
    
    if(!isDefined(self.menu["ui"]["text"][self getCursor()]))
        self.menu["curs"][self getCurrent()] = (text.size - 1);
    
    if(isDefined(self.menu["ui"]["scroller"]))
        self.menu["ui"]["scroller"].y = (self.menu["ui"]["text"][self getCursor()].y - 8);

    self UpdateOptCount();
}

scrollMenu(dir, OldCurs)
{
    self endon("menuClosed");
    self endon("disconnect");
    
    arry = self.menu["items"][self getCurrent()].name;
    curs = self getCursor();
    
    if(curs < 0 || curs > (arry.size - 1))
    {
        self setCursor((curs < 0) ? (arry.size - 1) : 0);
        
        curs = getCursor();
        OldCurs = curs;

        if(arry.size > self.menu["MaxOptions"])
            self RefreshMenu();
    }
    else if(curs < (arry.size - Int(((self.menu["MaxOptions"] + 1) / 2))) && (OldCurs > Int(((self.menu["MaxOptions"] - 1) / 2))) || (curs > Int(((self.menu["MaxOptions"] - 1) / 2))) && OldCurs < (arry.size - Int(((self.menu["MaxOptions"] + 1) / 2))))
    {
        optStr = self.menu["items"][self getCurrent()].name[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))];
        hud = ["text", "BoolOpt", "BoolBack", "subMenu", "IntSlider", "StringSlider"];
        
        for(a = 0; a < arry.size; a++)
            for(b = 0; b < hud.size; b++)
            {
                if(!isDefined(self.menu["ui"][hud[b]][a]) || a == (curs + ((Int(((self.menu["MaxOptions"] + 1) / 2)) * -1) * dir)))
                    continue;
                
                self.menu["ui"][hud[b]][a] thread hudMoveY((self.menu["ui"][hud[b]][a].y - (20 * dir)), 0.16);
            }
        
        for(a = 0; a < hud.size; a++)
            if(isDefined(self.menu["ui"][hud[a]][(curs + ((Int(((self.menu["MaxOptions"] + 1) / 2)) * -1) * dir))]))
                self.menu["ui"][hud[a]][(curs + ((Int(((self.menu["MaxOptions"] + 1) / 2)) * -1) * dir))] thread hudFadenDestroy(0, 0.16);
        
        if(self.menu["MenuDesign"] != "Old School")
        {
            if(isDefined(self.menu["items"][self getCurrent()].bool[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) && self.menu["ToggleStyle"] == "Boxes")
            {
                self.menu["ui"]["BoolBack"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createRectangle("CENTER", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 8)), self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir), 8, 8, (0.15, 0.15, 0.15), 4, 0, "white");
                self.menu["ui"]["BoolOpt"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createRectangle("CENTER", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 8)), self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir), 7, 7, (isDefined(self.menu_B[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) && self.menu_B[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) ? self.menu["Main_Color"] : (0, 0, 0), 5, 0, "white");
            }
            
            if(isDefined(self.menu["items"][self getCurrent()].func[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) && self.menu["items"][self getCurrent()].func[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] == ::newMenu)
                self.menu["ui"]["subMenu"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createText("default", 1.1, 4, ">", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir), 0, (1, 1, 1));
            
            if(isDefined(self.menu["items"][self getCurrent()].incslider[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]))
                self.menu["ui"]["IntSlider"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createText("default", 1.1, 4, "< " + self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] + " >", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir), 0, (1, 1, 1));
            
            if(isDefined(self.menu["items"][self getCurrent()].slider[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]))
                self.menu["ui"]["StringSlider"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createText("default", 1.1, 4, "< " + self.menu_S[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))][self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]] + " > [" + (self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] + 1) + "/" + self.menu_S[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))].size + "]", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir), 0, (1, 1, 1));
        }
        else
        {
            if(isDefined(self.menu["items"][self getCurrent()].slider[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) || isDefined(self.menu["items"][self getCurrent()].incslider[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]))
                optStr = isDefined(self.menu["items"][self getCurrent()].slider[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) ? optStr + " < " + self.menu_S[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))][self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]] + " > [" + (self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] + 1) + "/" + self.menu_S[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))].size + "]" : optStr + " < " + self.menu_SS[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] + " >";
        }

        self.menu["ui"]["text"][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] = self createText("default", 1.1, 5, optStr, (self.menu["MenuDesign"] == "Old School") ? "CENTER" : "LEFT", "CENTER", (self.menu["X"] + 4), (self.menu["ui"]["text"][curs].y + (((self.menu["MaxOptions"] * 10) - 10) * dir)), 0, (isDefined(self.menu["items"][self getCurrent()].bool[(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) && isDefined(self.menu_B[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]) && self.menu_B[self getCurrent()][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] && self.menu["ToggleStyle"] == "Text Color") ? divideColor(0, 255, 0) : (1, 1, 1));
        
        for(a = 0; a < hud.size; a++)
            if(isDefined(self.menu["ui"][hud[a]][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))]))
                self.menu["ui"][hud[a]][(curs + (Int(((self.menu["MaxOptions"] - 1) / 2)) * dir))] thread hudFade(1, 0.16);
    }
    
    if(isDefined(self.menu["ui"]["scroller"]) && self.menu["ui"]["scroller"].y != (self.menu["ui"]["text"][curs].y - 8))
        self.menu["ui"]["scroller"] thread hudMoveY((self.menu["ui"]["text"][curs].y - 8), 0.13);
    
    if(self.menu["MenuDesign"] == "Old School" || isDefined(self.menu["LargeCursor"]))
    {
        for(a = 0; a < self.menu["ui"]["text"].size; a++)
        {
            if(!isDefined(self.menu["ui"]["text"][a]))
                continue;
            
            if(a == curs)
            {
                if(self.menu["MenuDesign"] == "Old School")
                    self.menu["ui"]["text"][a].color = (isDefined(self.menu["items"][self getCurrent()].bool[a]) && isDefined(self.menu_B[self getCurrent()][a]) && self.menu_B[self getCurrent()][a] && self.menu["ToggleStyle"] == "Text Color") ? divideColor(0, 255, 0) : self.menu["Main_Color"];

                scale = (self.menu["MenuDesign"] == "Old School") ? 1.7 : 1.3;
                
                if(self.menu["ui"]["text"][a].fontScale != scale && isDefined(self.menu["LargeCursor"]))
                    self.menu["ui"]["text"][a] ChangeFontscaleOverTime1(scale, 0.13);

                continue;
            }
            
            if(self.menu["MenuDesign"] == "Old School")
                self.menu["ui"]["text"][a].color = (isDefined(self.menu["items"][self getCurrent()].bool[a]) && isDefined(self.menu_B[self getCurrent()][a]) && self.menu_B[self getCurrent()][a] && self.menu["ToggleStyle"] == "Text Color") ? divideColor(0, 255, 0) : (1, 1, 1);

            if(self.menu["ui"]["text"][a].fontScale != 1.1)
                self.menu["ui"]["text"][a] ChangeFontscaleOverTime1(1.1, 0.13);
        }
    }

    self UpdateOptCount();
}

SetMenuTitle(title)
{
    if(!isDefined(self.menu["ui"]["title"]))
        return;
    
    if(!isDefined(title))
        title = self.menu["items"][self getCurrent()].title;
    
    self.menu["ui"]["title"] SetText(title);

    if(self.menu["MenuDesign"] == "Old School")
        self.menu["ui"]["title"].fontScale = 1.8;
}

openMenu1(menu)
{
    if(!isDefined(menu))
        menu = (isDefined(self.menu["currentMenu"]) && self.menu["currentMenu"] != "") ? self.menu["currentMenu"] : "Main";
    
    if(!isDefined(self.menu["curs"][menu]))
        self.menu["curs"][menu] = 0;
    
    if(self.menu["MenuDesign"] != "Old School")
    {
        self.menu["ui"]["background"] = self createRectangle("TOP_LEFT", "CENTER", self.menu["X"], (self.menu["MenuDesign"] == "Native") ? (self.menu["Y"] - 55) : (self.menu["Y"] - 68), self.menu["MenuWidth"], 150, (0, 0, 0), 2, 0, "white");
        self.menu["ui"]["banners"] = self createRectangle("TOP_LEFT", "CENTER", (self.menu["MenuDesign"] == "Native") ? self.menu["X"] : (self.menu["X"] - 2), (self.menu["MenuDesign"] == "Native") ? (self.menu["Y"] - 108) : (self.menu["Y"] - 82), (self.menu["MenuDesign"] == "Native") ? self.menu["MenuWidth"] : (self.menu["MenuWidth"] + 4), (self.menu["MenuDesign"] == "Native") ? 39 : 168, self.menu["Main_Color"], 1, 0, "white");
        self.menu["ui"]["scroller"] = self createRectangle("TOP_LEFT", "CENTER", self.menu["X"], self.menu["Y"], self.menu["MenuWidth"], 18, self.menu["Main_Color"], 3, 0, "white");
    }

    self.menu["ui"]["title"] = self createText("default", 1.2, 5, "", (self.menu["MenuDesign"] == "Old School") ? "CENTER" : "LEFT", "CENTER", (self.menu["X"] + 4), (self.menu["MenuDesign"] == "Native") ? (self.menu["Y"] - 62) : (self.menu["Y"] - 75), 0, (self.menu["MenuDesign"] == "Old School") ? self.menu["Main_Color"] : (1, 1, 1));
    
    if(!isDefined(self.menu["DisableOptionCounter"]) && self.menu["MenuDesign"] != "Old School")
        self.menu["ui"]["optionCount"] = self createText("default", 1.2, 5, "", "RIGHT", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] - 4)), (self.menu["MenuDesign"] == "Native") ? (self.menu["Y"] - 62) : (self.menu["Y"] - 75), 0, (1, 1, 1));

    if((self.menu["MenuDesign"] == "Native"))
    {
        self.menu["ui"]["MenuName"] = self createText("default", 1.5, 5, level.menuName, "CENTER", "CENTER", (self.menu["X"] + (self.menu["MenuWidth"] / 2)), (self.menu["Y"] - 88), 0, (1, 1, 1));
        self.menu["ui"]["NativeBar"] = self createRectangle("TOP_LEFT", "CENTER", self.menu["X"], (self.menu["Y"] - 70), self.menu["MenuWidth"], 17, (0, 0, 0), 4, 0, "white");
    }
    
    hud = ["banners", "optionCount", "scroller", "MenuName", "NativeBar"];

    alpha = (self.menu["MenuDesign"] != "Old School") ? 1 : 0;
    hudFadeInTime = 0;

    for(a = 0; a < hud.size; a++)
        if(isDefined(self.menu["ui"][hud[a]]))
            self.menu["ui"][hud[a]] thread hudFade(alpha, hudFadeInTime);
    
    self.menu["ui"]["title"] thread hudFade(1, hudFadeInTime);
    
    switch(self.menu["MenuDesign"])
    {
        case "Native":
            alpha = 0.45;
            break;
        
        case "Old School":
            alpha = 0;
            break;
        
        default:
            alpha = 0.8;
            break;
    }

    if(isDefined(self.menu["ui"]["background"]))
        self.menu["ui"]["background"] thread hudFade(alpha, hudFadeInTime);
    
    self.menu["currentMenu"] = menu;
    self drawText();

    if(isDefined(self.menu["MenuBlur"]))
        self SetBlur(self.menu["MenuBlurValue"], 0.1);
    
    self.menuState["isInMenu"] = true;
}

SoftLockMenu(title, optCount, bgHeight)
{
    if(!self hasMenu() || self hasMenu() && !self isInMenu())
        return;
    
    self.menu["DisableMenuControls"] = true;
    self DestroyOpts();

    if(!IsSubStr(title, "Increase Width"))
    {
        self.menu["SoftMenuReset"] = true;

        huds = ["background", "banners", "NativeBar"];

        foreach(hud in huds)
        {
            offset = (hud == "banners" && self.menu["MenuDesign"] != "Native") ? 4 : 0;

            if(isDefined(self.menu["ui"][hud]))
                self.menu["ui"][hud] thread hudScaleOverTime(0.1, (210 + offset), self.menu["ui"][hud].height);
        }
    
        if(isDefined(self.menu["ui"]["optionCount"]))
            self.menu["ui"]["optionCount"].x = (self.menu["X"] + 206);

        if(isDefined(self.menu["ui"]["MenuName"]))
            self.menu["ui"]["MenuName"].x = (self.menu["X"] + 105);

        wait 0.1;
    }
    
    if(isDefined(self.menu["ui"]["background"]))
        self.menu["ui"]["background"] SetShaderValues(self.menu["ui"]["background"].shader, self.menu["ui"]["background"].width, bgHeight);
    
    if(isDefined(self.menu["ui"]["banners"]) && self.menu["MenuDesign"] != "Native")
        self.menu["ui"]["banners"] SetShaderValues(self.menu["ui"]["banners"].shader, self.menu["ui"]["banners"].width, bgHeight + 16);
    
    if(isDefined(self.menu["ui"]["title"]))
        self.menu["ui"]["title"] SetText(title);
    
    if(isDefined(self.menu["ui"]["optionCount"]))
        self.menu["ui"]["optionCount"] SetText(optCount);
}

SoftUnlockMenu()
{
    if(!self hasMenu() || !self isInMenu())
        return;
    
    if(self.menu["MenuDesign"] == "Old School" && isDefined(self.menu["ui"]["scroller"]))
        self.menu["ui"]["scroller"] destroy();
    
    if(isDefined(self.menu["SoftMenuReset"]))
    {
        self.menu["SoftMenuReset"] = undefined;

        huds = ["background", "banners", "NativeBar"];

        foreach(hud in huds)
        {
            offset = (hud == "banners" && self.menu["MenuDesign"] != "Native") ? 4 : 0;

            if(isDefined(self.menu["ui"][hud]))
                self.menu["ui"][hud] thread hudScaleOverTime(0.1, (self.menu["MenuWidth"] + offset), self.menu["ui"][hud].height);
        }

        if(isDefined(self.menu["ui"]["optionCount"]))
            self.menu["ui"]["optionCount"].x = (self.menu["X"] + (self.menu["MenuWidth"] - 4));

        if(isDefined(self.menu["ui"]["MenuName"]))
            self.menu["ui"]["MenuName"].x = (self.menu["X"] + (self.menu["MenuWidth"] / 2));

        wait 0.1;
    }

    if(isDefined(self.menu["ui"]["scroller"]))
    {
        self.menu["ui"]["scroller"] hudMoveX(self.menu["X"], 0.1);
        self.menu["ui"]["scroller"] hudScaleOverTime(0.1, self.menu["MenuWidth"], 18);
        self.menu["ui"]["scroller"] hudFade(1, 0.1);
    }
    
    self.menu["DisableMenuControls"] = undefined;
    self.menu["inKeyboard"] = undefined;
    self.menu["CreditsPlaying"] = undefined;

    self RefreshMenu();
}

UpdateOptCount()
{
    if(self hasMenu() && isDefined(self.menu["ui"]["optionCount"]))
        self.menu["ui"]["optionCount"] SetText((self getCursor() + 1) + "/" + self.menu["items"][self getCurrent()].name.size);
    
    height = (((self.menu["items"][self getCurrent()].name.size >= self.menu["MaxOptions"]) ? self.menu["MaxOptions"] : self.menu["items"][self getCurrent()].name.size) * 20);
    
    if(isDefined(self.menu["ui"]["background"]))
        self.menu["ui"]["background"] SetShaderValues(self.menu["ui"]["background"].shader, self.menu["ui"]["background"].width, (self.menu["MenuDesign"] == "Native") ? height : height + 9);
    
    if(isDefined(self.menu["ui"]["banners"]) && self.menu["MenuDesign"] != "Native")
        self.menu["ui"]["banners"] SetShaderValues(self.menu["ui"]["banners"].shader, self.menu["ui"]["banners"].width, height + 25);
}

closeMenu1()
{
    if(!self isInMenu())
        return;
    
    self DestroyOpts();
    self notify("menuClosed");
    
    vars = ["inKeyboard", "CreditsPlaying"];
    hud = [self.keyboard, self.credits["MenuCreditsHud"]];
    
    for(a = 0; a < vars.size; a++)
    {
        if(isDefined(self.menu[vars[a]]))
        {
            destroyAll(hud[a]);
            self FreezeControls(false);
            
            self.menu[vars[a]] = undefined;
            self.menu["DisableMenuControls"] = undefined;
        }
    }
    
    destroyAll(self.menu["ui"]);
    self SetBlur(0, 0.1);
    
    self.menuState["isInMenu"] = undefined;
}

DestroyOpts()
{
    hud = ["text", "BoolOpt", "BoolBack", "subMenu", "IntSlider", "StringSlider"];

    for(a = 0; a < hud.size; a++)
        destroyAll(self.menu["ui"][hud[a]]);
}

RefreshMenu(menu, curs, force)
{
    if(isDefined(menu) && !isDefined(curs) || !isDefined(menu) && isDefined(curs))
        return;
    
    if(self hasMenu() && self isInMenu() && !isDefined(self.menu["DisableMenuControls"]))
    {
        if(isDefined(menu) && isDefined(curs))
        {
            foreach(player in level.players)
                if(player hasMenu() && player isInMenu() && player getCurrent() == menu && !isDefined(player.menu["DisableMenuControls"]))
                    if(isDefined(player.menu["ui"]["text"][curs]) || isDefined(force) && force)
                        player drawText();
        }
        else
            self drawText();
    }
}