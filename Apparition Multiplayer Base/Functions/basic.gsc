Godmode(player)
{
    player.godmode = isDefined(player.godmode) ? undefined : true;

    if(isDefined(player.godmode))
    {
        player endon("disconnect");
        
        while(isDefined(player.godmode))
        {
            player EnableInvulnerability();

            wait 0.05;
        }
    }
    else
        player DisableInvulnerability();
}