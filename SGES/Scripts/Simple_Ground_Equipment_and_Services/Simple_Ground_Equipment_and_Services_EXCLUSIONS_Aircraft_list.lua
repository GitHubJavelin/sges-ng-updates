--    --------------------------------------------------------------------------
--          LICENSE
--    --------------------------------------------------------------------------
--    Copyright © 2026 XPJavelin. All rights reserved.
--    This software, including its source code, object code, documentation, graphics,
--    assets, and associated materials, is proprietary and protected by applicable
--    intellectual property laws.
--    No permission is granted to use, copy, reproduce, modify, adapt, distribute,
--    publish, sublicense, sell, or commercially exploit any part of this
--    software without the prior express written permission of the copyright holder.
--    Unauthorized use, reproduction, redistribution, modification, or derivative
--    works are strictly prohibited.
--    ALL RIGHTS RESERVED.
--    This software is provided without any license for public use or redistribution.
--    No rights are granted except where expressly authorized in
--    writing by the copyright holder.
--------------------------------------------------------------------------------


-- //////////////////////////////////////////////////// --
-- Exclude Aircraft types for SGES
-- //////////////////////////////////////////////////// --

-- This list allows aircraft to raise a red flag : ie, do NOT activate SGES

PLANE_ICAO_exclusions_t = {"JohnDoe", "JohnDeere", "JohnDue", "JohnDie", "JohnDae"}

-- Please replace the values by your aircraft PLANE_ICAO code
-- For instance "BE76" is PLANE_ICAO for the Beechcraft Duchess Model 76
--PLANE_ICAO_exclusions_t = {"BE76", "JohnDeere", "JohnDue", "JohnDie", "JohnDae"}

-- the maximum size of this table is 5, so please only replace the temporary data
-- but do not expand the table. You can disable SGES for 5 aircraft types at max.

-- To obtain the PLANE_ICAO value go to Plugins -> FlyWithLua -> Macros -> Enter
-- a line of code -> type "PLANE_ICAO" in the bottom bar.
