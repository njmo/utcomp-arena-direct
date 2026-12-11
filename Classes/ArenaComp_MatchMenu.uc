// Added by arena.direct on 2026-11-23.
class ArenaComp_MatchMenu extends UTComp_Menu_MainMenu;

var automated GUIButton ReadyButton, PauseButton, SurrenderButton;
var automated GUILabel MatchStateLabel, VerifiedLabel, VoteLabel;
var automated GUILabel GuestHeading;
var automated array<GUILabel> GuestRows;
var ReplicationInfo MatchState, TeamVote;

function string TakeGuest(out string Names)
{
    local int Separator;
    local string Guest;
    Separator = InStr(Names, "|");
    if (Separator < 0)
    {
        Guest = Names;
        Names = "";
        return Guest;
    }
    Guest = Left(Names, Separator);
    Names = Mid(Names, Separator + 1);
    return Guest;
}

function UpdateGuestRows(string Names)
{
    local int Row;
    local string First, Second;
    GuestHeading.SetVisibility(Names != "");
    for (Row = 0; Row < GuestRows.Length; Row++)
    {
        First = TakeGuest(Names);
        Second = TakeGuest(Names);
        GuestRows[Row].Caption = First;
        if (Second != "") GuestRows[Row].Caption $= ", " $ Second;
    }
}

function bool RefreshMatch(Canvas C)
{
    local PlayerController Player;
    local byte Phase, VoteKind;
    local int Seconds;
    Player = PlayerOwner();
    if (Player == None) return false;
    if (MatchState == None || MatchState.bDeleteMe) MatchState = class'ArenaComp_ClientState'.static.MatchFor(Player);
    if (MatchState != None)
    {
        Phase = byte(MatchState.GetPropertyText("Phase"));
        Seconds = int(MatchState.GetPropertyText("PhaseSeconds"));
    }
    MatchStateLabel.Caption = class'ArenaComp_ClientState'.static.PhaseLabel(Phase);
    if (Seconds > 0 && Phase != 4) MatchStateLabel.Caption $= "  " $ Seconds $ "s";
    if (TeamVote == None || TeamVote.bDeleteMe) TeamVote = class'ArenaComp_ClientState'.static.VoteFor(Player);
    if (TeamVote != None) VoteKind = byte(TeamVote.GetPropertyText("Kind"));
    VoteLabel.SetVisibility(VoteKind == 1 || VoteKind == 2);
    if (VoteKind == 1) VoteLabel.Caption = "Surrender vote";
    else if (VoteKind == 2) VoteLabel.Caption = "Pause vote";
    if (VoteKind != 0)
        VoteLabel.Caption $= "  " $ TeamVote.GetPropertyText("Yes") $ "/" $ TeamVote.GetPropertyText("Need")
            $ "  " $ TeamVote.GetPropertyText("Seconds") $ "s";
    // A local non-spectator in an Arena match has already passed ticket admission.
    if (class'ArenaComp_ClientState'.static.IsVerified(Player) || (MatchState != None
        && Player.PlayerReplicationInfo != None && !Player.PlayerReplicationInfo.bOnlySpectator))
        VerifiedLabel.Caption = "Verified by arena.direct";
    else
        VerifiedLabel.Caption = "";
    if (MatchState != None) UpdateGuestRows(MatchState.GetPropertyText("GuestNames"));
    else UpdateGuestRows("");
    ReadyButton.SetVisibility(Phase > 0 && Phase <= 3);
    PauseButton.SetVisibility(Phase == 4 || Phase == 6);
    SurrenderButton.SetVisibility(Phase >= 4 && Phase <= 6);
    return false;
}

function InitComponent(GUIController MyController, GUIComponent MyComponent)
{
    Super.InitComponent(MyController, MyComponent);

    if (PlayerOwner().GameReplicationInfo != None && PlayerOwner().GameReplicationInfo.bTeamGame)
        PauseButton.Caption = "Vote to pause";
    else
        PauseButton.Caption = "Request timeout";
}

function bool SendMatchAction(GUIComponent Sender)
{
    local string Command;

    if (Sender == ReadyButton)
        Command = "!ready";
    else if (Sender == SurrenderButton)
        Command = "!surrender";
    else if (PlayerOwner().GameReplicationInfo != None && PlayerOwner().GameReplicationInfo.bTeamGame)
        Command = "!pause";
    else
        Command = "!timeout";

    PlayerOwner().ServerSay(Command);
    Controller.CloseMenu(false);
    return true;
}

defaultproperties
{
    ActiveMenuButton=6
    OnPreDraw=RefreshMatch

    Begin Object Class=GUILabel Name=MatchStateText
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.345
        WinWidth=0.340
        WinHeight=0.045
    End Object
    MatchStateLabel=GUILabel'MatchStateText'

    Begin Object Class=GUILabel Name=VerifiedText
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.398
        WinWidth=0.340
        WinHeight=0.040
    End Object
    VerifiedLabel=GUILabel'VerifiedText'

    Begin Object Class=GUILabel Name=VoteText
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.448
        WinWidth=0.340
        WinHeight=0.039
        bVisible=False
    End Object
    VoteLabel=GUILabel'VoteText'

    Begin Object Class=GUILabel Name=ArenaGuestHeading
        Caption="Guests"
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.505
        WinWidth=0.340
        WinHeight=0.026
        bVisible=False
    End Object
    GuestHeading=GUILabel'ArenaGuestHeading'

    Begin Object Class=GUILabel Name=ArenaGuestRow0
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.540
        WinWidth=0.340
        WinHeight=0.028
    End Object
    GuestRows(0)=GUILabel'ArenaGuestRow0'

    Begin Object Class=GUILabel Name=ArenaGuestRow1
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.570
        WinWidth=0.340
        WinHeight=0.028
    End Object
    GuestRows(1)=GUILabel'ArenaGuestRow1'

    Begin Object Class=GUILabel Name=ArenaGuestRow2
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.600
        WinWidth=0.340
        WinHeight=0.028
    End Object
    GuestRows(2)=GUILabel'ArenaGuestRow2'

    Begin Object Class=GUILabel Name=ArenaGuestRow3
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.630
        WinWidth=0.340
        WinHeight=0.028
    End Object
    GuestRows(3)=GUILabel'ArenaGuestRow3'

    Begin Object Class=GUILabel Name=ArenaGuestRow4
        StyleName="WSLabelWhite"
        WinLeft=0.510
        WinTop=0.660
        WinWidth=0.340
        WinHeight=0.028
    End Object
    GuestRows(4)=GUILabel'ArenaGuestRow4'

    Begin Object Class=GUIButton Name=ReadyAction
        Caption="Ready"
        StyleName="WSButton"
        WinLeft=0.200
        WinTop=0.340
        WinWidth=0.270
        WinHeight=0.073
        OnClick=SendMatchAction
    End Object
    ReadyButton=GUIButton'ReadyAction'

    Begin Object Class=GUIButton Name=PauseAction
        StyleName="WSButton"
        WinLeft=0.200
        WinTop=0.430
        WinWidth=0.270
        WinHeight=0.073
        OnClick=SendMatchAction
    End Object
    PauseButton=GUIButton'PauseAction'

    Begin Object Class=GUIButton Name=SurrenderAction
        Caption="Surrender"
        StyleName="WSButton"
        WinLeft=0.200
        WinTop=0.520
        WinWidth=0.270
        WinHeight=0.073
        OnClick=SendMatchAction
    End Object
    SurrenderButton=GUIButton'SurrenderAction'
}
