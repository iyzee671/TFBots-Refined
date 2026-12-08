#if defined _tfbr_projectiles_included
    #endinput
#endif
#define _tfbr_projectiles_included

/**
 * Resets the short-lived projectile reaction state for a client.
 */
void TFBR_ResetClient(int client)
{
    if (client < 1 || client > MaxClients)
    {
        return;
    }

    g_flNextThreatScan[client] = 0.0;
    g_flDodgeUntil[client] = 0.0;
    g_flDodgeSide[client] = 0.0;
}

/**
 * Finds the closest predicted pass from the currently supported projectile
 * classes. This intentionally uses a simple linear prediction; it is not a
 * complete physics simulation.
 */
bool TFBR_FindProjectileThreat(
    int client,
    const float botOrigin[3],
    const float botVelocity[3],
    float dodgeDirection[3],
    float &closestTime
)
{
    closestTime = g_cvDodgeHorizon.FloatValue + 1.0;

    float bestDirection[3];
    bool found = false;

    if (TFBR_CheckProjectileClass(
        client,
        "tf_projectile_rocket",
        botOrigin,
        botVelocity,
        bestDirection,
        closestTime
    ))
    {
        found = true;
    }

    if (TFBR_CheckProjectileClass(
        client,
        "tf_projectile_sentryrocket",
        botOrigin,
        botVelocity,
        bestDirection,
        closestTime
    ))
    {
        found = true;
    }

    if (TFBR_CheckProjectileClass(
        client,
        "tf_projectile_energy_ball",
        botOrigin,
        botVelocity,
        bestDirection,
        closestTime
    ))
    {
        found = true;
    }

    if (found)
    {
        dodgeDirection[0] = bestDirection[0];
        dodgeDirection[1] = bestDirection[1];
        dodgeDirection[2] = 0.0;
    }

    return found;
}

/**
 * Checks one projectile classname and updates the best threat if an enemy
 * projectile is on course to pass within the configured radius.
 *
 * The relative-motion calculation uses:
 *     projectile velocity - bot velocity
 *
 * The return value is true only when this projectile improves the current
 * closest threat.
 */
bool TFBR_CheckProjectileClass(
    int client,
    const char[] classname,
    const float botOrigin[3],
    const float botVelocity[3],
    float bestDirection[3],
    float &bestTime
)
{
    int botTeam = GetClientTeam(client);
    float horizon = g_cvDodgeHorizon.FloatValue;
    float radius = g_cvDodgeRadius.FloatValue;
    float radiusSquared = radius * radius;
    bool improved = false;

    int entity = -1;

    while ((entity = FindEntityByClassname(entity, classname)) != -1)
    {
        if (!IsValidEntity(entity))
        {
            continue;
        }

        if (!HasEntProp(entity, Prop_Send, "m_iTeamNum")
            || !HasEntProp(entity, Prop_Send, "m_vecOrigin")
            || !HasEntProp(entity, Prop_Data, "m_vecVelocity"))
        {
            continue;
        }

        int projectileTeam = GetEntProp(entity, Prop_Send, "m_iTeamNum");

        if (projectileTeam <= 1 || projectileTeam == botTeam)
        {
            continue;
        }

        float projectileOrigin[3];
        float projectileVelocity[3];

        GetEntPropVector(entity, Prop_Send, "m_vecOrigin", projectileOrigin);
        GetEntPropVector(entity, Prop_Data, "m_vecVelocity", projectileVelocity);

        float relativePosition[3];
        float relativeVelocity[3];

        SubtractVectors(projectileOrigin, botOrigin, relativePosition);
        SubtractVectors(projectileVelocity, botVelocity, relativeVelocity);

        float speedSquared = GetVectorDotProduct(relativeVelocity, relativeVelocity);

        if (speedSquared < 1.0)
        {
            continue;
        }

        float time = -GetVectorDotProduct(relativePosition, relativeVelocity) / speedSquared;

        if (time < 0.03 || time > horizon || time >= bestTime)
        {
            continue;
        }

        float closest[3];
        closest[0] = relativePosition[0] + (relativeVelocity[0] * time);
        closest[1] = relativePosition[1] + (relativeVelocity[1] * time);
        closest[2] = relativePosition[2] + (relativeVelocity[2] * time);

        float distanceSquared = GetVectorDotProduct(closest, closest);

        if (distanceSquared > radiusSquared)
        {
            continue;
        }

        // Move away from the predicted crossing point. If the paths nearly
        // intersect, use a perpendicular to the projectile's horizontal path.
        float directionX = -closest[0];
        float directionY = -closest[1];
        float horizontalLength = SquareRoot((directionX * directionX) + (directionY * directionY));

        if (horizontalLength < 1.0)
        {
            directionX = -relativeVelocity[1];
            directionY = relativeVelocity[0];
            horizontalLength = SquareRoot((directionX * directionX) + (directionY * directionY));
        }

        // A purely vertical path has no useful horizontal dodge direction.
        if (horizontalLength < 1.0)
        {
            continue;
        }

        bestDirection[0] = directionX / horizontalLength;
        bestDirection[1] = directionY / horizontalLength;
        bestDirection[2] = 0.0;

        bestTime = time;
        improved = true;
    }

    return improved;
}
