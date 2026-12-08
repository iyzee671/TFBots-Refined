#pragma semicolon 1
#pragma newdecls required

#include <sourcemod>
#include <sdktools>
#include <entity>
#include <vector>

#define PLUGIN_VERSION "0.1.0"

public Plugin myinfo =
{
    name = "TFBots Refined",
    author = "iyzee671",
    description = "Modular improvements for Team Fortress 2's built-in bots.",
    version = PLUGIN_VERSION,
    url = "https://github.com/iyzee671/TFBots-Refined"
};

ConVar g_cvEnabled;
ConVar g_cvProjectileDodge;
ConVar g_cvDodgeHorizon;
ConVar g_cvDodgeRadius;
ConVar g_cvDodgeStrength;
ConVar g_cvDodgeDuration;
ConVar g_cvScanInterval;
ConVar g_cvDebug;

float g_flNextThreatScan[MAXPLAYERS + 1];
float g_flDodgeUntil[MAXPLAYERS + 1];
float g_flDodgeSide[MAXPLAYERS + 1];

#include <tfbr_projectiles>

public void OnPluginStart()
{
    g_cvEnabled = CreateConVar(
        "tfbr_enabled",
        "1",
        "Master enable switch for TFBots Refined.",
        FCVAR_NONE,
        true,
        0.0,
        true,
        1.0
    );

    g_cvProjectileDodge = CreateConVar(
        "tfbr_projectile_dodge",
        "0",
        "Enables experimental dodging of selected straight-moving projectiles.",
        FCVAR_NONE,
        true,
        0.0,
        true,
        1.0
    );

    g_cvDodgeHorizon = CreateConVar(
        "tfbr_dodge_horizon",
        "0.65",
        "Maximum projectile closest-approach prediction time in seconds.",
        FCVAR_NONE,
        true,
        0.10,
        true,
        1.50
    );

    g_cvDodgeRadius = CreateConVar(
        "tfbr_dodge_radius",
        "88.0",
        "Predicted closest-approach distance that triggers a dodge, in game units.",
        FCVAR_NONE,
        true,
        32.0,
        true,
        192.0
    );

    g_cvDodgeStrength = CreateConVar(
        "tfbr_dodge_strength",
        "350.0",
        "Side-movement input strength used while dodging.",
        FCVAR_NONE,
        true,
        100.0,
        true,
        450.0
    );

    g_cvDodgeDuration = CreateConVar(
        "tfbr_dodge_duration",
        "0.20",
        "Duration of one evasive movement response in seconds.",
        FCVAR_NONE,
        true,
        0.05,
        true,
        0.60
    );

    g_cvScanInterval = CreateConVar(
        "tfbr_scan_interval",
        "0.08",
        "Minimum time between projectile scans for each bot, in seconds.",
        FCVAR_NONE,
        true,
        0.03,
        true,
        0.50
    );

    g_cvDebug = CreateConVar(
        "tfbr_debug",
        "0",
        "Enables diagnostic messages in the server console.",
        FCVAR_NONE,
        true,
        0.0,
        true,
        1.0
    );

    HookEvent("player_spawn", Event_PlayerSpawn, EventHookMode_Post);
    HookEvent("player_death", Event_PlayerDeath, EventHookMode_Post);

    RegConsoleCmd("sm_tfbr_status", Command_Status, "Shows TFBots Refined status and the current bot roster.");

    AutoExecConfig(true, "tfbots_refined");

    PrintToServer("[TFBR] TFBots Refined %s loaded. Experimental projectile dodging is %s.",
        PLUGIN_VERSION,
        g_cvProjectileDodge.BoolValue ? "enabled" : "disabled"
    );
}

public void OnClientPutInServer(int client)
{
    TFBR_ResetClient(client);
}

public void OnClientDisconnect(int client)
{
    TFBR_ResetClient(client);
}

public void Event_PlayerSpawn(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));

    if (client > 0 && client <= MaxClients && IsClientInGame(client) && IsFakeClient(client))
    {
        TFBR_ResetClient(client);
    }
}

public void Event_PlayerDeath(Event event, const char[] name, bool dontBroadcast)
{
    int client = GetClientOfUserId(event.GetInt("userid"));

    if (client > 0 && client <= MaxClients && IsClientInGame(client) && IsFakeClient(client))
    {
        TFBR_ResetClient(client);
    }
}

public Action Command_Status(int client, int args)
{
    int totalBots = 0;
    int aliveBots = 0;

    for (int target = 1; target <= MaxClients; target++)
    {
        if (!IsClientInGame(target) || !IsFakeClient(target))
        {
            continue;
        }

        totalBots++;

        if (IsPlayerAlive(target))
        {
            aliveBots++;
        }
    }

    ReplyToCommand(client, "[TFBR] Version %s | master: %s | projectile dodge: %s",
        PLUGIN_VERSION,
        g_cvEnabled.BoolValue ? "on" : "off",
        g_cvProjectileDodge.BoolValue ? "on" : "off"
    );
    ReplyToCommand(client, "[TFBR] Bots: %d connected, %d alive.", totalBots, aliveBots);

    for (int target = 1; target <= MaxClients; target++)
    {
        if (!IsClientInGame(target) || !IsFakeClient(target))
        {
            continue;
        }

        ReplyToCommand(client, "[TFBR] #%d %N | team %d | %s | health %d",
            target,
            target,
            GetClientTeam(target),
            IsPlayerAlive(target) ? "alive" : "dead",
            IsPlayerAlive(target) ? GetClientHealth(target) : 0
        );
    }

    return Plugin_Handled;
}

public Action OnPlayerRunCmd(
    int client,
    int &buttons,
    int &impulse,
    float vel[3],
    float angles[3],
    int &weapon,
    int &subtype,
    int &cmdnum,
    int &tickcount,
    int &seed,
    int mouse[2]
)
{
    if (!g_cvEnabled.BoolValue || !g_cvProjectileDodge.BoolValue)
    {
        return Plugin_Continue;
    }

    if (client < 1 || client > MaxClients
        || !IsClientInGame(client)
        || !IsFakeClient(client)
        || !IsPlayerAlive(client))
    {
        return Plugin_Continue;
    }

    float now = GetGameTime();

    // Continue an already selected dodge without rescanning every command.
    if (g_flDodgeUntil[client] > now)
    {
        vel[1] = g_flDodgeSide[client] * g_cvDodgeStrength.FloatValue;
        return Plugin_Continue;
    }

    if (g_flNextThreatScan[client] > now)
    {
        return Plugin_Continue;
    }

    g_flNextThreatScan[client] = now + g_cvScanInterval.FloatValue;

    float botOrigin[3];
    float botVelocity[3];
    float dodgeDirection[3];
    float closestTime;

    GetClientAbsOrigin(client, botOrigin);

    if (!HasEntProp(client, Prop_Data, "m_vecVelocity"))
    {
        return Plugin_Continue;
    }

    GetEntPropVector(client, Prop_Data, "m_vecVelocity", botVelocity);

    if (!TFBR_FindProjectileThreat(client, botOrigin, botVelocity, dodgeDirection, closestTime))
    {
        return Plugin_Continue;
    }

    float forwardVector[3];
    float right[3];
    float up[3];
    GetAngleVectors(angles, forwardVector, right, up);

    right[2] = 0.0;
    float rightLength = SquareRoot((right[0] * right[0]) + (right[1] * right[1]));

    if (rightLength < 0.01)
    {
        return Plugin_Continue;
    }

    right[0] /= rightLength;
    right[1] /= rightLength;

    float alignment = (dodgeDirection[0] * right[0]) + (dodgeDirection[1] * right[1]);
    float side = alignment >= 0.0 ? 1.0 : -1.0;

    // Avoid unstable direction choices when the desired vector is almost
    // perpendicular to the bot's current right vector.
    if (FloatAbs(alignment) < 0.05)
    {
        side = GetRandomInt(0, 1) == 0 ? -1.0 : 1.0;
    }

    g_flDodgeSide[client] = side;
    g_flDodgeUntil[client] = now + g_cvDodgeDuration.FloatValue;
    vel[1] = side * g_cvDodgeStrength.FloatValue;

    if (g_cvDebug.BoolValue)
    {
        PrintToServer("[TFBR] %N selected a projectile dodge (closest approach %.2fs).", client, closestTime);
    }

    return Plugin_Continue;
}
