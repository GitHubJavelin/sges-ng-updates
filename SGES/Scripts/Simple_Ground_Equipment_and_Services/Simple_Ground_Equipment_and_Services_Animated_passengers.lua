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


-- /////////////////////////////////////////// --
-- This script contains the passengers related
-- animation control and display.
-- /////////////////////////////////////////// --

-- PASSENGERS ------------------------------------------------------------------
Prefilled_PassengerMilObject = User_Custom_Prefilled_PassengerMilObject
Prefilled_Passenger1Object = User_Custom_Prefilled_Passenger1Object
Prefilled_Passenger2Object = User_Custom_Prefilled_Passenger2Object
Prefilled_Passenger3Object = User_Custom_Prefilled_Passenger3Object
Prefilled_Passenger4Object = User_Custom_Prefilled_Passenger4Object
Prefilled_Passenger5Object = User_Custom_Prefilled_Passenger5Object
Prefilled_Passenger6Object = User_Custom_Prefilled_Passenger6Object
Prefilled_Passenger7Object = User_Custom_Prefilled_Passenger7Object
Prefilled_Passenger8Object = User_Custom_Prefilled_Passenger8Object
Prefilled_Passenger9Object = User_Custom_Prefilled_Passenger2Object
Prefilled_Passenger10Object = User_Custom_Prefilled_Passenger3Object
Prefilled_Passenger11Object = User_Custom_Prefilled_Passenger4Object
Prefilled_Passenger12Object = User_Custom_Prefilled_Passenger5Object
Prefilled_Passenger13Object = User_Custom_Prefilled_Passenger13Object
Prefilled_Passenger14Object = User_Custom_Prefilled_Passenger14Object
Paxref0 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref1 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref2 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref3 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref4 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref5 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref6 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref7 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref8 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref9 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref10 = ffi.new("XPLMObjectRef")            -- for the ground service
Paxref11 = ffi.new("XPLMObjectRef")            -- for the ground service
progressions1_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions2_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions3_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions4_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions5_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions6_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions7_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions8_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions9_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions10_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions11_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions12_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
progressions_t  = {Pax1=progressions1_t, Pax2=progressions2_t, Pax3=progressions3_t, Pax4=progressions4_t, Pax5=progressions5_t, Pax6=progressions6_t, Pax7=progressions7_t, Pax8=progressions8_t, Pax9=progressions9_t, Pax10=progressions10_t, Pax11=progressions11_t, Pax12=progressions12_t}
Pax_lat_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
Pax_lon_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
Pax_hgt_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
Pax_hdg_t = {Pax1=sges_gs_plane_head[0] - 90,Pax2=sges_gs_plane_head[0] - 90,Pax3=sges_gs_plane_head[0] - 90,Pax4=sges_gs_plane_head[0] - 90,Pax5=sges_gs_plane_head[0] - 90,Pax6=sges_gs_plane_head[0] - 90,Pax7=sges_gs_plane_head[0] - 90,Pax8=sges_gs_plane_head[0] - 90,Pax9=sges_gs_plane_head[0] - 90,Pax10=sges_gs_plane_head[0] - 90,Pax11=sges_gs_plane_head[0] - 90,Pax12=sges_gs_plane_head[0] - 90}
finalPax_lon_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
last_recorded_pax_height_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
last_recorded_pax_latitude_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
--Passenger_step_t = {Pax1=-1,Pax2=-1,Pax3=-1,Pax4=-1,Pax5=-1,Pax6=-1,Pax7=-1,Pax8=-1,Pax9=-1,Pax10=-1,Pax11=-1,Pax12=-1} --line 890+-
Pax_chrono_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
checkpoint_chrono_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
--~ To represent records, you use the field name as an index.
--~ Lua supports this representation by providing a.name as syntactic sugar for a["name"].
--~ A common mistake for beginners is to confuse a.x with a[x]. The first form
--~ represents a["x"], that is, a table indexed by the string "x".
-- https://stackoverflow.com/questions/15730646/variable-names-in-table-field-not-working
saved_checkpoint_time = 0
PreviousPax = "none"
StairFinalH = 0
X_speed_part_1 = 0.0073 
H_speed_part_1 = 0.0053
X_speed_part_2 = 0.005
H_speed_part_2 = 0.005
spacer = 0

function passenger_search_of_stairs(longpos,latpos,lontarget,lattarget,latobstacle,lonobstacle,Paxname,PreviousPax)
    ----------------------------------------------------------------
    -- passengers are walking upon each others.
    -- we want to reduce the effect by applying a displacement modifier when it happens
    --~ local pax_in_conflict = deconflict_two_passengers(Paxname,PreviousPax)
    ----------------------------------------------------------------

    if latobstacle == nil then latobstacle = lattarget end
    if lonobstacle == nil then lonobstacle = lontarget end
    -- longitudinal position
    longthreshold = 0.01
    -- if passenger is in front of target but after cone, then continue backward and sided
    if longpos > lontarget + longthreshold then longadvance = -0.007	passenger_heading = 45
    -- if passenger is behind of target, then continue forward
    elseif longpos < lontarget - longthreshold then longadvance = 0.007 passenger_heading = 135
    -- if passenger is inside target area, stop longitudinal move
    elseif longpos <= lontarget + longthreshold or longpos >= lontarget - longthreshold then longadvance = 0 passenger_heading = 90
    else longadvance = 0 passenger_heading = 90
    end

    --~ if pax_in_conflict then longadvance = longadvance / 4 end
    longpos = longpos + longadvance

    -- lateral position (made simple but watch the val.abs in the future)    test lontarget < 0 is because we want this for pax going rearward only
    if math.abs(latpos) < math.abs(lattarget) + 0.05 then -- reached the stairs
        latadvance = 0
    elseif lontarget < 0 and show_Cones and longadvance ~= 0 and latpos < latobstacle + 1.25 and longpos < lonobstacle and SecondStairsFwdPosition < 1 then -- reached the cone when walking to aft stairs
        latadvance = 0.0022 passenger_heading = 12
    elseif lontarget < 0 and show_Cones and longadvance ~= 0 and latpos < latobstacle + 1.25 and SecondStairsFwdPosition < 1 then -- reached the cone when walking to aft stairs
        latadvance = 0.0003 passenger_heading = -3
    else
        math.randomseed(os.time())
        randomView = math.random()
        if randomView > 0.3 and randomView <= 0.8 then latadvance = 0.006
        elseif randomView > 0.8 then latadvance = 0.007
        else  latadvance = 0.005
        end
        -- random to deconflict personnas
    end
    --~ if pax_in_conflict then latadvance = latadvance / 4 end
    latpos = latpos - latadvance

    return longpos,latpos,passenger_heading,longadvance,latadvance
end




initial_pax_start = true
if debugging_passengers then
    walking_direction = "deboarding" -- deboarding / boarding
    show_Bus = true
    Bus_chg = true
    show_StairsXPJ = true
    StairsXPJ_chg = true
    show_Pax = true
    Pax_chg = true
    initial_pax_start = true
    SGES_start_delay = 0
end

function navigate_the_pax_priority_rear()
    local FinalY = nil
    local FinalH = nil
    local FinalX = nil
    local HigherPartX = nil
    local PaxHeight = nil
    -- whatever happens, don't make them move on non existent airstairs :
    if not show_StairsXPJ2 and  show_StairsXPJ and StairFinalY_stairIII ~= nil then-- default to the front 
        FinalY = StairFinalY_stairIII
        FinalH = StairFinalH_stairIII
        FinalX = StairFinalX_stairIII
        HigherPartX = StairHigherPartX_stairIII
        PaxHeight = InitialPaxHeight_stairIII
    elseif show_StairsXPJ2 and  not show_StairsXPJ and StairFinalY_stairIV ~= nil then  -- go to the rear
        FinalY = StairFinalY_stairIV
        FinalH = StairFinalH_stairIV
        FinalX = StairFinalX_stairIV
        HigherPartX = StairHigherPartX_stairIV
        PaxHeight = InitialPaxHeight_stairIV
    elseif show_StairsXPJ2 and  show_StairsXPJ and StairFinalY_stairIV ~= nil then -- dualboard dual board
        -- PRIORITY -- go to the rear
        FinalY = StairFinalY_stairIV
        FinalH = StairFinalH_stairIV
        FinalX = StairFinalX_stairIV
        HigherPartX = StairHigherPartX_stairIV
        PaxHeight = InitialPaxHeight_stairIV
    end
    if FinalY == StairFinalY_stairIII or FinalY == StairFinalY_stairIV then
        if walking_direction == "boarding"  then
            if FinalX ~= nil and (SGES_stairs_type == "New_Small" or SGES_stairs_type == "Boarding_without_stairs") then
                FinalX = FinalX + 0.5
            end
        end
        if walking_direction == "deboarding"  then
            if FinalX ~= nil and (SGES_stairs_type == "New_Small" or SGES_stairs_type == "Boarding_without_stairs") then
                FinalX = FinalX - 8
            end
            if FinalX ~= nil and SGES_stairs_type == "New_Normal" then
                -- FinalX = FinalX - 7.4
                FinalX = FinalX - 6.5
            end
        end
    end
    --~ print(" PRIO REAR" .. StairFinalX)
    return FinalX,FinalY,HigherPartX,FinalH,PaxHeight
end


function navigate_the_pax_priority_front()
    local FinalY = nil
    local FinalH = nil
    local FinalX = nil
    local HigherPartX = nil
    local PaxHeight = nil
    -- whatever happens, don't make them move on non existent airstairs :
    if not show_StairsXPJ2 and  show_StairsXPJ and StairFinalY_stairIII ~= nil then-- default to the front 
        FinalY = StairFinalY_stairIII
        FinalH = StairFinalH_stairIII
        FinalX = StairFinalX_stairIII
        HigherPartX = StairHigherPartX_stairIII
        PaxHeight = InitialPaxHeight_stairIII
    elseif show_StairsXPJ2 and  not show_StairsXPJ and StairFinalY_stairIV ~= nil then  -- go to the rear
        FinalY = StairFinalY_stairIV
        FinalH = StairFinalH_stairIV
        FinalX = StairFinalX_stairIV
        HigherPartX = StairHigherPartX_stairIV
        PaxHeight = InitialPaxHeight_stairIV
    elseif show_StairsXPJ2 and  show_StairsXPJ and StairFinalY_stairIII ~= nil then -- dualboard dual board
        FinalY = StairFinalY_stairIII
        FinalH = StairFinalH_stairIII
        FinalX = StairFinalX_stairIII
        HigherPartX = StairHigherPartX_stairIII
        PaxHeight = InitialPaxHeight_stairIII
    end
    if FinalY == StairFinalY_stairIII or FinalY == StairFinalY_stairIV then
        if walking_direction == "boarding"  then
            if FinalX ~= nil and (SGES_stairs_type == "New_Small" or SGES_stairs_type == "Boarding_without_stairs") then
                FinalX = FinalX + 0.5
            end
        end
        if walking_direction == "deboarding"  then
            if FinalX ~= nil and (SGES_stairs_type == "New_Small" or SGES_stairs_type == "Boarding_without_stairs") then
                FinalX = FinalX - 8
            end
            if FinalX ~= nil and SGES_stairs_type == "New_Normal" then
                --FinalX = FinalX - 7.4
                FinalX = FinalX - 6.5
                --~ print("FinalX = FinalX - 6.5 (rear priority)")
            end
        end
    end

    --~ print(" PRIO FRONT" .. StairFinalX)
    return FinalX,FinalY,HigherPartX,FinalH,PaxHeight
end
        

function service_object_physicsPax()

    if debugging_passengers then
        X_speed_part_1 = 0.0073  *10
        H_speed_part_1 = 0.0053  *10
        X_speed_part_2 = 0.005  *10
        H_speed_part_2 = 0.005 *10
        spacer = -2
    else
        X_speed_part_1 = 0.0073 
        H_speed_part_1 = 0.0053
        X_speed_part_2 = 0.005
        H_speed_part_2 = 0.005
        if PLANE_ICAO =="DH8D" and string.find(SGES_Author,"FlyJSim") then spacer = 6 else spacer = 0 end -- Q4XP has low frame rate
    end
    --------------
    -- delay door closing after airstairs is folded
    if PLANE_ICAO == "E19L"
    and PaxLineageStairs_time ~= nil and SGES_total_flight_time_sec > PaxLineageStairs_time + 16
    and PaxDoor1Left ~= nil and PaxDoor1Left ~= target_to_open_the_door-1
    and PaxLineageStairs ~= nil and PaxLineageStairs ~= target_to_open_the_door then
        -- insist on closing the Embraer Lineage jet door : waiting for stairs
        Pax_chg = true
        print("[Ground Equipment " .. version_text_SGES .. "] Lineage, allowing delayed door closing after stairs are retracted.")
        PaxLineageStairs_time = nil -- very important otherwise the user looses control on the door in a permanent fashion
    end
    --------------

      if Pax_chg then
        if show_Pax then
            if BusFinalX == nil then BusFinalX = 29 end -- very important to secure passenger movement even without bus.
            if BusFinalY == nil then BusFinalY = 7 end
            load_Passengers()
            pax1_disapp = false
            pax2_disapp = false
            pax3_disapp = false
            pax4_disapp = false
            pax5_disapp = false
            pax6_disapp = false
            pax7_disapp = false
            pax8_disapp = false
            pax9_disapp = false
            pax10_disapp = false
            pax11_disapp = false
            pax12_disapp = false
            if PaxLineageStairs_time ~= nil then PaxLineageStairs_time = nil end
        else
            unload_Passengers() --triggers an unwanted walking_direction_changed_armed = true at first in a new flight session, So I'll revert initial status of walking direciton to "Deboarding"
            ------------------
            if PLANE_ICAO == "E19L" and PaxLineageStairs ~= nil and PaxLineageStairs == target_to_open_the_door then
                PaxLineageStairs = target_to_open_the_door-1
                if PaxLineageStairs_time == nil then PaxLineageStairs_time = SGES_total_flight_time_sec end
            end
            --------------
            if dataref_to_open_the_door == "DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door" and PLANE_ICAO == "AT76" then
                if not show_Pax and get("DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door") ~= 0 then
                    command_once("DWSim/ATR_Series/commands/misc/cabin/doors/passenger/door/toggle")
                end
            end
            if PaxDoor1Left ~= nil and PaxDoor1Left == target_to_open_the_door then
                PaxDoor1Left = target_to_open_the_door-1 -- we will try with -1 if that's Ok for the airplane, otherwise the user will hopefully correct that manually in game
            end
            if PaxDoorRearLeft ~= nil and PaxDoorRearLeft == target_to_open_the_door then
                PaxDoorRearLeft = target_to_open_the_door-1 -- we will try with -1 if that's Ok for the airplane, otherwise the user will hopefully correct that manually in game
            end
        end


          if walking_direction == "boarding" then
              if Passenger_instance[0] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[0],"Pax1") -- for future usage and rationalisation
              end
              if Passenger_instance[1] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[1],"Pax2")
              end
              if Passenger_instance[2] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[2],"Pax3")
              end
              if Passenger_instance[3] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[3],"Pax4")
              end
              if Passenger_instance[4] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[4],"Pax5")
              end
              if Passenger_instance[5] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[5],"Pax6")
              end
              -- added 12-2022 :
              if Passenger_instance[6] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[6],"Pax7")
              end
              if Passenger_instance[7] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[7],"Pax8")
              end
              if Passenger_instance[8] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[8],"Pax9")
              end
              if Passenger_instance[9] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[9],"Pax10")
              end
              if Passenger_instance[10] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[10],"Pax11")
              end
              if Passenger_instance[11] ~= nil then
                draw_all_Passengers(StairFinalX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[11],"Pax12")
              end

           elseif  walking_direction == "deboarding" then


                math.randomseed(os.time())
                randomView = math.random()
                if randomView > 0.5 then
                    _,StairFinalY,StairHigherPartX,_,_ =  navigate_the_pax_priority_front()
                else
                    _,StairFinalY,StairHigherPartX,_,_ =  navigate_the_pax_priority_rear()
                end
                    

              if Passenger_instance[0] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[0],"Pax1")
              end
              if Passenger_instance[1] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[1],"Pax2")
              end
              if Passenger_instance[2] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[2],"Pax3")
              end
              if Passenger_instance[3] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[3],"Pax4")
              end
              if Passenger_instance[4] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[4],"Pax5")
              end
              if Passenger_instance[5] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[5],"Pax6")
              end
              -- added 12-2022
              if Passenger_instance[6] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[6],"Pax7")
              end
              if Passenger_instance[7] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[7],"Pax8")
              end
              if Passenger_instance[8] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[8],"Pax9")
              end
              if Passenger_instance[9] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[9],"Pax10")
              end
              if Passenger_instance[10] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[10],"Pax11")
              end
              if Passenger_instance[11] ~= nil then
                draw_all_Passengers_deboarding(StairHigherPartX,StairFinalY,BusFinalX,BusFinalY,Passenger_instance[11],"Pax12")
              end
          end
    end
end


		
--------------------------------------------------------------------------------------------------------------------------------



-- BOARDING


--------------------------------------------------------------------------------------------------------------------------------
function draw_all_Passengers(StairFinal_lat,StairFinal_lon,BusFinalX,BusFinalY,Instance,Paxname)

    if Paxname == "Pax3" or Paxname == "Pax7" or Paxname == "Pax8"
    or Paxname == "Pax9" or Paxname == "Pax10" or Paxname == "Pax11"
    or Paxname == "Pax12" then

        StairFinal_lat, StairFinal_lon, StairHigherPartX, StairFinalH, InitialPaxHeight =
            navigate_the_pax_priority_rear()
    else
        StairFinal_lat, StairFinal_lon, StairHigherPartX, StairFinalH, InitialPaxHeight =
            navigate_the_pax_priority_front()
    end
    
    -- wait for stairs or crash !
    if StairFinal_lat == nil then StairFinal_lat = BusFinalX end -- patch march 2024 to avoid LUA crash
    if StairFinal_lon == nil then  StairFinal_lon = BusFinalY end -- patch march 2024 to avoid LUA crash
    -- the patch gives a temporary difinition until updated by "stairs" or "no stairs" (over written)

    -- when a different offset exist as passenger anchor point for boarding, adjust it here the consequences
    if targetDoorX_alternate_boarding ~= nil then StairFinal_lat = StairFinal_lat - targetDoorX_alternate + targetDoorX_alternate_boarding end

    if SGES_mirror == 1 and StairFinal_lat > 0 then
        StairFinal_lat = -1 * StairFinal_lat
    end
    --~ print(StairFinal_lat)
           
    finalPax_lat 			= StairFinal_lat
    finalPax_lon_t[Paxname] 	= StairFinal_lon
    if SGES_stairs_type ~= "Boarding_without_stairs" and  Paxname == "Pax4" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.6 -- suit guy is on the left hand side of the stair
    elseif Paxname == "Pax4" then -- Boarding_without_stairs
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.1 -- suit guy is on the left hand side of the stair
    end



    if SGES_stairs_type ~= "Boarding_without_stairs" then
        if Paxname == "Pax6" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.6 -- suit guy 2 is on the left hand side of the stair
        end
        if Paxname == "Pax7" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.4 --  guy is on the right hand side of the stair to avoid colisions
        end
        if Paxname == "Pax9" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.3 --  guy is on the right hand side of the stair to avoid colisions
        end
        if Paxname == "Pax10" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.6 -- suit guy is on the left hand side of the stair
        end
        if Paxname == "Pax11" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.1 --  guy is on the right hand side of the stair to avoid colisions
        end
        if Paxname == "Pax12" then
            finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] + 0.4 -- suit guy 2 is on the left hand side of the stair
        end
    end

    if SGES_stairs_type == "Boarding_without_stairs" then
        if finalPax_lon_t[Paxname] ~= nil then finalPax_lon_t[Paxname] 	= finalPax_lon_t[Paxname] - 0.15 end
    end

    -- define initial positions
    --if Passenger_step_t[Paxname] == -1 and Pax_lat_t[Paxname] == 0 and Pax_lon_t[Paxname] == 0 then
    if Passenger_step_t[Paxname] == -1 then
        --~ if Paxname ~= nil then print("[Ground Equipment " .. version_text_SGES .. "] starting Passenger " .. Paxname) end
        -- taking note of the current elpased time to sequence the passengers departures
        Pax_chrono_t[Paxname] = SGES_total_flight_time_sec

        if Paxname == "Pax1" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY
        elseif Paxname == "Pax2" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY - 1
        elseif Paxname == "Pax3" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY - 4
        elseif Paxname == "Pax4" then
            Pax_lat_t[Paxname] =  		BusFinalX - 3
            Pax_lon_t[Paxname] =  		BusFinalY + 3.5
        elseif Paxname == "Pax5" then
            Pax_lat_t[Paxname] =  		BusFinalX - 1
            Pax_lon_t[Paxname] =  		BusFinalY  - 5
        elseif Paxname == "Pax6" then
            Pax_lat_t[Paxname] =  		BusFinalX - 2
            Pax_lon_t[Paxname] =  		BusFinalY + 2
        end

        -- added12-2022 :

        if Paxname == "Pax7" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY
        elseif Paxname == "Pax8" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY - 1
        elseif Paxname == "Pax9" then
            Pax_lat_t[Paxname] =  		BusFinalX
            Pax_lon_t[Paxname] =  		BusFinalY - 4
        elseif Paxname == "Pax10" then
            Pax_lat_t[Paxname] =  		BusFinalX - 3
            Pax_lon_t[Paxname] =  		BusFinalY - 2
        elseif Paxname == "Pax11" then
            Pax_lat_t[Paxname] =  		BusFinalX - 1
            Pax_lon_t[Paxname] =  		BusFinalY  - 5
        elseif Paxname == "Pax12" then
            Pax_lat_t[Paxname] =  		BusFinalX - 2
            Pax_lon_t[Paxname] =  		BusFinalY + 1
        end

        if SGES_mirror == 1 then
            Pax_lat_t[Paxname] =  		BusFinalX + 2
            Pax_lon_t[Paxname] =  		StairFinal_lon
            -- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
               progressions_t[Paxname] = {-0.008, 0.0075, 0.00, sges_gs_plane_head[0] + 90}
            --~ print(Paxname .. " is starting to board in the mirrored way. " .. StairFinal_lat)
        else
            -- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
               progressions_t[Paxname] = {0.006, 0.0075, 0.00, sges_gs_plane_head[0] - 90}
        end

        if initial_pax_start then

            --~ if spacer == nil then fps = get("sim/time/framerate_period")
                --~ if     fps <= 30 then spacer = 4 print(fps .. "FPS quite low, spacing passengers more")
                --~ elseif fps <= 34 then spacer = 3 print(fps .. "FPS low, spacing passengers")
                --~ elseif fps <= 36 then spacer = 2 print(fps .. "FPS average low, spacing passengers a little more")
                --~ elseif fps <= 40 then spacer = 1.5 print(fps .. "FPS average, spacing passengers a little") end
            --~ end -- WIP
            if spacer == nil and PLANE_ICAO =="DH8D" and string.find(SGES_Author,"FlyJSim") then spacer = 6 else spacer = 0 end -- Q4XP has low frame rate

            -- sequencing every n seconds
            if Passenger_step_t.Pax1 == -1 and Pax_chrono_t.Pax1 ~= 0 					  then  Passenger_step_t.Pax1 = 0 end
            if Passenger_step_t.Pax2 == -1 and Pax_chrono_t.Pax2 >= Pax_chrono_t.Pax1 + spacer + 5 then  Passenger_step_t.Pax2 = 0 end
            if Passenger_step_t.Pax3 == -1 and Pax_chrono_t.Pax3 >= Pax_chrono_t.Pax2 + spacer + 11 then  Passenger_step_t.Pax3 = 0 end
            if Passenger_step_t.Pax4 == -1 and Pax_chrono_t.Pax4 >= Pax_chrono_t.Pax3 + spacer + 7 then  Passenger_step_t.Pax4 = 0 end
            if Passenger_step_t.Pax5 == -1 and Pax_chrono_t.Pax5 >= Pax_chrono_t.Pax4 + spacer + 6 then  Passenger_step_t.Pax5 = 0  end
            if Passenger_step_t.Pax6 == -1 and Pax_chrono_t.Pax6 >= Pax_chrono_t.Pax5 + spacer + 8 then  Passenger_step_t.Pax6 = 0 end --initial_pax_start = false end

            if Passenger_step_t.Pax7 == -1 and Pax_chrono_t.Pax7 >= Pax_chrono_t.Pax6 + spacer + 3 then  Passenger_step_t.Pax7 = 0 if debugging_passengers then print("pax7") end end
            if Passenger_step_t.Pax8 == -1 and Pax_chrono_t.Pax8 >= Pax_chrono_t.Pax7 + spacer + 5 then  Passenger_step_t.Pax8 = 0 if debugging_passengers then print("pax8") end end
            if Passenger_step_t.Pax9 == -1 and Pax_chrono_t.Pax9 >= Pax_chrono_t.Pax8 + spacer + 10 then  Passenger_step_t.Pax9 = 0 if debugging_passengers then print("pax9") end end
            if Passenger_step_t.Pax10 == -1 and Pax_chrono_t.Pax10 >= Pax_chrono_t.Pax9 + spacer + 6 then  Passenger_step_t.Pax10 = 0 if debugging_passengers then print("pax10") end end
            if Passenger_step_t.Pax11 == -1 and Pax_chrono_t.Pax11 >= Pax_chrono_t.Pax10 + spacer + 2 then  Passenger_step_t.Pax11 = 0 if debugging_passengers then print("pax11") end  end
            if Passenger_step_t.Pax12 == -1 and Pax_chrono_t.Pax12 >= Pax_chrono_t.Pax11 + spacer + 9 then  Passenger_step_t.Pax12 = 0 if debugging_passengers then print("pax12") end  initial_pax_start = false end

            -- when boarding into a small aircraft or an helicopter, limit immediatly the number of passengers
            if math.abs(BeltLoaderFwdPosition) < 4.5 or (IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1) or PLANE_ICAO == "GLF650ER" or PLANE_ICAO == "E19L" then
                terminate_passenger_action = true
                if Paxname ~= nil and (tonumber(Paxname:sub(-1)) % 2 == 0 or tonumber(Paxname:sub(-1)) > 8 or Paxname == "Pax11") and Passenger_step_t[Paxname] == 0 then
                    Passenger_step_t[Paxname] = 5
                    print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  removed due to aircraft seating capacity (boarding).")
                end -- kill one pax over 2
            end
            --------------------------------------------------------
            -- user choice to reduce even more the number of passengers
            if  reduce_even_more_the_number_of_passengers and Passenger_instance[2] ~= nil and Paxname ~= nil and Paxname == "Pax3" and Passenger_step_t[Paxname] == 0 then
                Passenger_step_t[Paxname] = 5
                print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  also removed due to seating capacity (boarding) (user option).")
            end
            if  reduce_even_more_the_number_of_passengers and Passenger_instance[6] ~= nil and Paxname ~= nil and Paxname == "Pax7" and Passenger_step_t[Paxname] == 0 then
                Passenger_step_t[Paxname] = 5
                print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  also removed due to seating capacity (boarding) (user option).")
            end
            --------------------------------------------------------
        else
            Passenger_step_t[Paxname] = 0
        end
        --if Passenger_step_t[Paxname] == 0  then print("[Ground Equipment " .. version_text_SGES .. "] starting Passenger " .. Paxname .. " at " .. Pax_chrono_t[Paxname])	end

    end

    if Passenger_step_t[Paxname] == 0  then -- passenger is walking to the boarding stairs
        --if debugging_passengers then print("step 0 " .. Paxname) end
        if SGES_stairs_type == "Boarding_without_stairs" then
            if finalPax_lat == nil then finalPax_lat = 0 end -- PATCH MARCH 2024 to avoid LUA Crash
            if finalPax_lon_t[Paxname] == nil then finalPax_lon_t[Paxname] = 0 end
            finalPax_lat = finalPax_lat -6
            if SGES_mirror == 1 then -- ////// MIRROR BOARDING CASE ///////////
                finalPax_lat = finalPax_lat + 11.96
            end
        end --hugly patch


        --~ Pax_lon_t[Paxname],Pax_lat_t[Paxname],hdg_component,progressions_t[Paxname][2],progressions_t[Paxname][1] = passenger_search_of_stairs(Pax_lon_t[Paxname],Pax_lat_t[Paxname],finalPax_lon_t[Paxname],finalPax_lat,latcone,loncone,Paxname,PreviousPax)

        if SGES_mirror == 1 then -- ////// MIRROR BOARDING CASE ///////////
            Pax_lat_t[Paxname] = Pax_lat_t[Paxname] - progressions_t[Paxname][1]
            Pax_lon_t[Paxname] = StairFinal_lon -- fixed
            hdg_component = -90
        else
            Pax_lon_t[Paxname],Pax_lat_t[Paxname],hdg_component,progressions_t[Paxname][2],progressions_t[Paxname][1] = passenger_search_of_stairs(Pax_lon_t[Paxname],Pax_lat_t[Paxname],finalPax_lon_t[Paxname],finalPax_lat,latcone,loncone,Paxname,PreviousPax)
        end
        Pax_hdg_t[Paxname] = sges_gs_plane_head[0] - hdg_component -- hdg component in this case is variable cause it's defined per the passenger search of stairs

        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )

        if SGES_mirror == 1 then -- ////// MIRROR BOARDING CASE ///////////
            Pax_hgt_t[Paxname] = probe_y(g_shifted_x, 0, g_shifted_z)
        end

        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,Pax_hdg_t[Paxname],nil,"grd2stairs")
        XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
        -- SAVE HEIGHT :
        if SGES_mirror == 0 and progressions_t[Paxname][1] == 0 and progressions_t[Paxname][2] == 0 then
            Pax_hgt_t[Paxname] = probe_y(g_shifted_x, 0, g_shifted_z)
            last_recorded_pax_height_t[Paxname] = Pax_hgt_t[Paxname]

            progressions_t[Paxname] = {0, 0, 0, sges_gs_plane_head[0] - 90}
            checkpoint_chrono_t[Paxname] = sges_current_time
            if debugging_passengers then print("paxname " .. Paxname .. " / PreviousPax " .. PreviousPax) end
            -- init
            if PreviousPax == "none" or IsPassengerPlane == 0 then Passenger_step_t[Paxname] = 1 PreviousPax = Paxname else Passenger_step_t[Paxname] = 0.5 end
        elseif SGES_mirror == 1 and Pax_lat_t[Paxname] >= finalPax_lat then	-- a simple trigger in this case, just based on the lateral distance to the targeted aircraft door -- ////// MIRROR BOARDING CASE ///////////
            if terminate_passenger_action then
                Passenger_step_t[Paxname] = 5 --kill the pax instead of recycling it.
                --~ print("[Ground Equipment " .. version_text_SGES .. "] [MIRROR BOARDING] Removed " .. Paxname .. " Lat " .. Pax_lat_t[Paxname] .. " Going to " .. StairFinal_lat .. " / Lon " .. Pax_lon_t[Paxname] .. " Height " .. Pax_hgt_t[Paxname])
                print(string.format("[Ground Equipment %s] [MIRROR BOARDING] Removed %s Lat %.2f (Going to %.2f) | Lon %.2f Height %.2f",
version_text_SGES, Paxname, Pax_lat_t[Paxname], finalPax_lat, Pax_lon_t[Paxname], Pax_hgt_t[Paxname]))

            else
                Passenger_step_t[Paxname] = -1 -- recycle the pax
                --~ if Paxname == "Pax1" then print("Cycling " .. Paxname) end
            end
        end
        --~ if Paxname == "Pax1" then print("Seeing " .. Paxname .. " Lat " .. Pax_lat_t[Paxname] .. " Lon " .. Pax_lon_t[Paxname] .. " Height " .. Pax_hgt_t[Paxname]) end


    elseif Passenger_step_t[Paxname] == 0.5 and checkpoint_chrono_t[Paxname] >= checkpoint_chrono_t[PreviousPax] + 5 then -- wait for first part of the stairs if too near from previous pax
            Passenger_step_t[Paxname] = 1
            PreviousPax = Paxname
            if debugging_passengers then print("Passed. Calling PreviousPax " .. PreviousPax .. ".") end
            checkpoint_chrono_t[PreviousPax] = sges_current_time

    elseif Passenger_step_t[Paxname] == 0.5 then
            checkpoint_chrono_t[Paxname] = sges_current_time --update that to watch it
            if debugging_passengers then print("Not Passed for " .. Paxname .. ". Chrono pax was " .. checkpoint_chrono_t[Paxname] .. " and chrono previous pax was " .. checkpoint_chrono_t[PreviousPax]) end

    elseif Passenger_step_t[Paxname] == 1 then -- first part of the stairs
        --if debugging_passengers then print("step 1 " .. Paxname) end
        progressions_t[Paxname] = {X_speed_part_1/1.3, 0.0001, H_speed_part_1/1.3, sges_gs_plane_head[0] - 90}
        if Paxname == "Pax4" or Paxname == "Pax6" then progressions_t[Paxname] = {X_speed_part_1/1.4, 0.0001, H_speed_part_1/1.4, Pax_hdg_t[Paxname]} end --suit guy is slower
        if Paxname == "Pax1" then progressions_t[Paxname] = {X_speed_part_1/1.2, 0.0001, H_speed_part_1/1.2, Pax_hdg_t[Paxname]} end --first guy is faster
        if SGES_stairs_type == "New_Normal" then
            if Pax_hgt_t[Paxname] > last_recorded_pax_height_t[Paxname] - 0.05 + 3.6	then Passenger_step_t[Paxname] = 2  	last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname] end
        else -- if the stair is the small variant, we don't climb that much as above in the taller airstair
            if Pax_hgt_t[Paxname] > StairFinalH - 0.1 + 5.68 		then   Passenger_step_t[Paxname] = 4   	last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname] end
        end





    elseif Passenger_step_t[Paxname] == 2 then -- first platform of the stairs
        progressions_t[Paxname] = {0.01/1.3, 0.001/1.3, 0, sges_gs_plane_head[0] - 90}

        if Pax_lat_t[Paxname] < last_recorded_pax_latitude_t[Paxname] - 0.05 - 0.7 and SGES_stairs_type == "New_Normal" then Passenger_step_t[Paxname] = 3 end
        -- we will sequence also to avoid superposed passengers, and I elect to do this at this first platform arbitrary

    elseif Passenger_step_t[Paxname] == 3 then -- second part of the stairs if any
        progressions_t[Paxname] = {X_speed_part_2, 0.0005, H_speed_part_2, sges_gs_plane_head[0] - 90}
        --~ lateral_progression = 0.005
        --~ height_progression = 0.005
        --~ hdg_component = 90
        if Pax_hgt_t[Paxname] > StairFinalH - 0.1 + 5.68 then Passenger_step_t[Paxname] = 4 last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname] end


    elseif Passenger_step_t[Paxname] == 4 then -- second platform of the stairs
        -- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
        progressions_t[Paxname] = {0.01, 0.0007, 0.00, sges_gs_plane_head[0] - 90}
        --~ lateral_progression = 0.01
        --~ height_progression = 0
        --~ longitudinal_progression = 0.0015
        if Pax_lat_t[Paxname] < last_recorded_pax_latitude_t[Paxname] - 0.05 - 9 and Passenger_step_t[Paxname] ~= -99 then Passenger_step_t[Paxname] = 5 if debugging_passengers then print("step 5 - cycle " .. Paxname) end end



    elseif Passenger_step_t[Paxname] == 5 then -- KILL
        Passenger_step_t[Paxname] = -99 -- removed from the loop

        if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger " .. Paxname .. " status is " .. Passenger_step_t[Paxname]) end
        --~ if Paxname == "Pax1" then print("[Ground Equipment " .. version_text_SGES .. "] Passenger " .. Paxname .. " status is " .. Passenger_step_t[Paxname]) end
        -- when ALL passengers have been prevented to be recycled (because the user asked to end the boarding)
        -- then remove the passengers for good and the bus :
        --~ if terminate_passeng

        --test_pax_99_status = (Passenger_step_t["Pax1"] == -99) and (Passenger_step_t["Pax2"] == -99) and (Passenger_step_t["Pax3"] == -99) and (Passenger_step_t["Pax4"] == -99) and (Passenger_step_t["Pax5"] == -99) and (Passenger_step_t["Pax6"] == -99) and (Passenger_step_t["Pax7"] == -99) and (Passenger_step_t["Pax8"] == -99) and (Passenger_step_t["Pax9"] == -99) and (Passenger_step_t["Pax10"] == -99) and (Passenger_step_t["Pax11"] == -99) and (Passenger_step_t["Pax12"] == -99)

        -- souci dans le language LUA pas capable de tester dans de nombreux tableaux simultanément. ?!?

        if Passenger_step_t["Pax1"] == -99 then pax1_disapp = true end
        if Passenger_step_t["Pax2"] == -99 then pax2_disapp = true end
        if Passenger_step_t["Pax3"] == -99 then pax3_disapp = true end
        if Passenger_step_t["Pax4"] == -99 then pax4_disapp = true end
        if Passenger_step_t["Pax5"] == -99 then pax5_disapp = true end
        if Passenger_step_t["Pax6"] == -99 then pax6_disapp = true end
        if Passenger_step_t["Pax7"] == -99 then pax7_disapp = true end
        if Passenger_step_t["Pax8"] == -99 then pax8_disapp = true end
        if Passenger_step_t["Pax9"] == -99 then pax9_disapp = true end
        if Passenger_step_t["Pax10"] == -99 then pax10_disapp = true end
        if Passenger_step_t["Pax11"] == -99 then pax11_disapp = true end
        if Passenger_step_t["Pax12"] == -99 then pax12_disapp = true end

        --if test_pax_99_status then print(" ========================== test est vrai ==========================") end

        --if terminate_passenger_action and show_Pax and test_pax_99_status
        if terminate_passenger_action and show_Pax and pax1_disapp and pax2_disapp and pax3_disapp and pax4_disapp and pax5_disapp and pax6_disapp  and pax7_disapp and pax8_disapp and pax9_disapp  and pax10_disapp and pax11_disapp and pax12_disapp
        then
            show_Pax = false   
            show_Bus = false
            boarding_from_the_terminal = false
            Pax_chg = true
            Bus_chg = true
            print("[Ground Equipment " .. version_text_SGES .. "] All boarding passengers have progressively disappeared.")
            -- added stuff :
            show_People4 = false
            show_People3 = false
            show_People2 = false
            show_People1 = false
            People2_chg = true
            People1_chg = true
            People4_chg = true
            People3_chg = true
            terminate_passenger_action = false -- reset
        end

        if Instance ~= nil and terminate_passenger_action then       XPLM.XPLMDestroyInstance(Instance) end
    end

    --~ if Pax_lat_t[Paxname] ~= nil and Pax_lat_t[Paxname] < 1.3 then -- RECYCLE
    if SGES_mirror == 0 and Pax_lat_t[Paxname] ~= nil and Pax_lat_t[Paxname] < 1.3 and Passenger_step_t[Paxname] ~= -1 then -- RECYCLE (changed in July 2024 to avoid Too many callback error : Passenger_step_t[Paxname] ~= -1 condition added)

-- change some passengers, only if they are designed to continue looping

        ----------------------------------------------------------------
            ------- WARNING JULY 2024 ----------
            -- -- UNLOADING TO RANDOMLY POP UP ANOTHER CHARACTER
            -- -- will cause "too many callback frequently
            -- What I did is to be sure to apply this only once :
            -- when Passenger_step_t[Paxname] == 4 and we now at this time
            -- is going to be -1 or 5 or -99 soon, so limitating
            -- a loop with an XPLM loadin insctruction that the XPLM engine
            -- cannot coop with !
            ------------------------------------
        ----------------------------------------------------------------

        if terminate_passenger_action == false and show_Pax and Passenger_step_t[Paxname] == 4 and Pax_lat_t[Paxname] ~= 0 and Pax_lon_t[Paxname] ~= 0 then

            if Paxname == "Pax1" then
                -- UNLOADING HERE WILL ALLOW TO RANDOMLY pop ANOTHER CHARACTER
                if Passenger_instance[0] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[0]) end
                if Paxref0 ~= nil then     XPLM.XPLMUnloadObject(Paxref0)  end
                Passenger_instance[0] = nil
                Paxref0 = nil
                passenger1_show_only_once = true
                --Passenger_step_t[Paxname] = -99 -- removed from the loop

                -- RELOAD WITH ANOTHER HUMAN CHARACTER
                math.randomseed(os.time())
                randomView = math.random()
                if randomView > 0.5 and randomView <= 0.8 then Passenger1Object = Prefilled_Passenger3Object
                elseif randomView > 0.8 and randomView <= 0.9 then Passenger1Object = Prefilled_Passenger2Object
                elseif randomView > 0.9 then Passenger1Object = Prefilled_Passenger5Object
                else Passenger1Object = Prefilled_Passenger1Object end

                if Passenger_instance[0] == nil and passenger1_show_only_once and terminate_passenger_action == false then
                    if sges_military == 1 or sges_military_default == 1 then Passenger1Object = Prefilled_PassengerMilObject end
                    --~ print("[Ground Equipment " .. version_text_SGES .. "] Randomly loading another Passenger1Object (with corrections to avoid 'too many callbacks' issue)")
                    XPLM.XPLMLoadObjectAsync(Passenger1Object,
                        function(inObject, inRefcon)
                            Passenger_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            Paxref0 = inObject
                        end,
                        inRefcon )
                    passenger1_show_only_once = false
                end
            end


            if Paxname == "Pax5" then
                -- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
                if Passenger_instance[4] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[4]) end
                if Paxref4 ~= nil then     XPLM.XPLMUnloadObject(Paxref4)  end
                Passenger_instance[4] = nil
                Paxref4 = nil
                passenger5_show_only_once = true
                --Passenger_step_t[Paxname] = -99 -- removed from the loop
                -- RELOAD WITH ANOTHER HUMAN CHARACTER
                math.randomseed(os.time())
                randomView = math.random()
                if randomView > 0.2 and randomView <= 0.8 then Passenger5Object = Prefilled_Passenger6Object
                else Passenger5Object = Prefilled_Passenger4Object end
                if Passenger_instance[4] == nil and passenger5_show_only_once then
                    if sges_military == 1 or sges_military_default == 1 then Passenger5Object = Prefilled_PassengerMilObject end
                    --~ print("[Ground Equipment " .. version_text_SGES .. "] UNLOADING TO RANDOMLY POP UP ANOTHER CHARACTER: Passenger5Object swap")
                    XPLM.XPLMLoadObjectAsync(Passenger5Object,
                        function(inObject, inRefcon)
                            Passenger_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            Paxref4 = inObject
                        end,
                        inRefcon )
                    passenger5_show_only_once = false
                end
            end


            if Paxname == "Pax11" then
                -- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
                if Passenger_instance[10] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[10]) end
                if Paxref10 ~= nil then     XPLM.XPLMUnloadObject(Paxref10)  end
                Passenger_instance[10] = nil
                Paxref10 = nil
                passenger11_show_only_once = true
                --Passenger_step_t[Paxname] = -99 -- removed from the loop
                -- RELOAD WITH ANOTHER HUMAN CHARACTER
                math.randomseed(os.time())
                randomView = math.random()
                if randomView < 0.4 then Passenger11Object = Prefilled_Passenger4Object
                else Passenger11Object = Prefilled_Passenger7Object end
                if Passenger_instance[10] == nil and passenger11_show_only_once then
                    --~ print("[Ground Equipment " .. version_text_SGES .. "] UNLOADING TO RANDOMLY POP UP ANOTHER CHARACTER: Passenger11Object swap")
                    XPLM.XPLMLoadObjectAsync(Passenger11Object,
                        function(inObject, inRefcon)
                            Passenger_instance[10] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            Paxref10 = inObject
                        end,
                        inRefcon )
                    passenger11_show_only_once = false
                end
            end
            if Paxname == "Pax12" then
                -- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
                if Passenger_instance[11] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[11]) end
                if Paxref11 ~= nil then     XPLM.XPLMUnloadObject(Paxref11)  end
                Passenger_instance[11] = nil
                Paxref11 = nil
                passenger12_show_only_once = true
                --Passenger_step_t[Paxname] = -99 -- removed from the loop
                -- RELOAD WITH ANOTHER HUMAN CHARACTER
                math.randomseed(os.time())
                randomView = math.random()
                if randomView < 0.5 then Passenger12Object = Prefilled_Passenger4Object
                else Passenger12Object = Prefilled_Passenger7Object end
                if Passenger_instance[11] == nil and passenger12_show_only_once then

                    --~ print("[Ground Equipment " .. version_text_SGES .. "] UNLOADING TO RANDOMLY POP UP ANOTHER CHARACTER: Passenger12Object swap")
                    XPLM.XPLMLoadObjectAsync(Passenger12Object,
                        function(inObject, inRefcon)
                            Passenger_instance[11] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            Paxref11 = inObject
                        end,
                        inRefcon )
                    passenger12_show_only_once = false
                end
            end
        --~ elseif Passenger_step_t[Paxname] ~= -99 then
            --~ Passenger_step_t[Paxname] = 5
        end
        -- preparation to swap pax objects finished

        -- ACTION TO LOOP? MAIN ACTION IS HERE :


        if terminate_passenger_action == true and Passenger_step_t[Paxname] ~= -99 then Passenger_step_t[Paxname] = 5
            -- arm the kill of passengers in progressive terminating
        elseif show_Pax then Passenger_step_t[Paxname] = -1
            -- make the pax reinitiate the boarding or depoarding pass
        elseif Passenger_step_t[Paxname] ~= -99 then Passenger_step_t[Paxname] = 5 end
        --~ print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  vanishing (has boarded) #code : " .. Passenger_step_t[Paxname])



    end

    ------------------------------------------------------------------------
    -- applying modifiers defined above to actual next target location
    if Passenger_step_t[Paxname] ~= nil and (Passenger_step_t[Paxname] >= 1 or (SGES_mirror == 1 and Passenger_step_t[Paxname] >= 0)) and Passenger_step_t[Paxname] <= 4 then
        --if Passenger_step_t[Paxname] == 0 then drapeau = "grd2stairs" end

        -- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}

        ----------- sub modifiers 11TH JANUARY 2025 --------------------

        ----------- sub modifiers 11TH JANUARY 2025 --------------------


        Pax_lat_t[Paxname] = Pax_lat_t[Paxname] - progressions_t[Paxname][1]
        Pax_lon_t[Paxname] = Pax_lon_t[Paxname] - progressions_t[Paxname][2]
        Pax_hgt_t[Paxname] = Pax_hgt_t[Paxname] + progressions_t[Paxname][3]

        Pax_hdg_t[Paxname] = progressions_t[Paxname][4] --sges_gs_plane_head[0] - 90
        --print(Pax_hgt_t[Paxname])

        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )

        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,Pax_hgt_t[Paxname],Pax_hdg_t[Paxname],nil,"stairs")
        XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
    end
end
--------------------------------------------------------------------------------------------------------------------------------


--------------------------------------------------------------------------------------------------------------------------------
	function draw_all_Passengers_deboarding(Depart_lat,Depart_lon,FinalX,FinalY,Instance,Paxname)


			--------------------------------------------------------------------
			--safeguard :
			if Depart_lat == nil then
				Depart_lat =  targetDoorX + targetDoorX_alternate
				--if Passenger_step_t[Paxname] == -1 then print("I don't have the departing coordinates in function draw_all_Passengers_deboarding.") end
			end
			if Depart_lon == nil then Depart_lon = -targetDoorZ + targetDoorZ_alternate end
			finalPax_lat 				= FinalX - 1 --is the bus in reality, I've inversed the entries above
			finalPax_lon_t[Paxname] 	= FinalY

			if groundh == nil then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )
				groundh = probe_y (sges_gs_plane_x[0], 0,sges_gs_plane_z[0])
			end
			local first_stairs_height = 3.4 -- this is the 3D height of the first part of the stairs, linked to the base, on ground.
			local depart_lat_correcting_term = 7.3
			--------------------------------------------------------------------

			-- define initial positions
			if Passenger_step_t[Paxname] == -1 then
				--if Paxname ~= nil then print("[Ground Equipment " .. version_text_SGES .. "] starting Passenger " .. Paxname) end
				-- taking note of the current elapsed time to sequence the passengers departures
				Pax_chrono_t[Paxname] = SGES_total_flight_time_sec

				-- -------------- Pax_lat_t[Paxname] definition ----------------
				--~ if Depart_lat ~= targetDoorX then Pax_lat_t[Paxname] =  		Depart_lat - 7 end
				--~ -- note : applying Depart_lat - 7 is doing that on some occasion the characters are poping up very far outside the fuselage.
				--~ -- therefore I excluded the case when a correction Depart_lat =  targetDoorX was made

				--~ So, some notes for myself as I follow the debugging process : the passengers has got the status 4 (passenger is walking to the bus) correctly. At the end of 4, the passenger normally detects the final destination (has reached the bus). As a consequence, the switch to status -1 (passenger is at the aircraft door ready to disembark) is correct. However, regeneration back from status 4 to status -1 happens on wrong coordinates if the passenger is emanating from the front door, if dual deboarding is activated, if early in the FlyWithLua session run, if dual board happened first. The height goes back correctly to door height, but not the latitude and longitude.
				if SGES_stairs_type ~= "Boarding_without_stairs" then
					if show_StairsXPJ2 then
						Pax_lat_t[Paxname] =  StairHigherPartX_stairIV - depart_lat_correcting_term-- was missing until 4th of november, 2023 - reported by an user on the forum
					else
						Pax_lat_t[Paxname] =  StairHigherPartX_stairIII - depart_lat_correcting_term -- was missing until 4th of november, 2023 - reported by an user on the forum
					end
				end
				-- in case of dual deboarding, those values above may be rewritten depending on pax attribution : aft or forward door to disembark
				--~ if Paxname == "Pax1" then print("Pax_lat_t[Pax1] (begin) " .. Pax_lat_t[Paxname]) end
				-- -------------- Pax_lon_t[Paxname] definition ----------------
				Pax_lon_t[Paxname] = Depart_lon - 0.1 --  to be able to change the deboarding door


				-- -------------- Pax_lon/lat_t[Paxname] special definitions ---
				-- if center of aircraft is start of the passengers (I have seen that happen !), reatribute to something else less bad :
				if Pax_lon_t[Paxname] == 0 then
					Pax_lon_t[Paxname] =  		-targetDoorZ + targetDoorZ_alternate
					--~ print("Don't have the longitudinal departure of passengers. Recenter by default to targetDoorX + 3 and -targetDoorZ.")
				end
				if Pax_lat_t[Paxname] == 0 then
					Pax_lat_t[Paxname] =  		 targetDoorX + 3 + targetDoorX_alternate
					print("[Ground Equipment " .. version_text_SGES .. "] draw_all_Passengers_deboarding() set automatically the lateral attachement of the passengers to targetDoorX + 3.")
				end
				-- don't change the value 8 anywhere :
				if SGES_stairs_type == "New_Small" 					then Pax_lat_t[Paxname] = StairFinalX_stairIII -8 end -- SMALL STAIRS DEPARTURE
				if SGES_stairs_type == "Boarding_without_stairs" 	then Pax_lat_t[Paxname] = StairFinalX_stairIII -8 end -- NO STAIRS DEPARTURE -- then adjusted in game by the user
				if show_StairsXPJ2 and StairsXPJ2_instance[0] ~= nil then
					if SGES_stairs_type == "New_Small"					then Pax_lat_t[Paxname] = StairFinalX_stairIV -8 end -- SMALL STAIRS DEPARTURE
					if SGES_stairs_type == "Boarding_without_stairs" 	then Pax_lat_t[Paxname] = StairFinalX_stairIV -8 end -- NO STAIRS DEPARTURE -- then adjusted in game by the user
				end

				-- -------------- Pax_hgt_t[Paxname] definition ----------------
				if show_StairsXPJ2 then
					-- when deboarding from aft door, set that to aft door altitude as accurately as possible
					if targetDoorAltitude2 ~= nil then
						Pax_hgt_t[Paxname] = targetDoorAltitude2 + 5.525
					else
						Pax_hgt_t[Paxname] = 		probe_door() + 5.5 -- better than nothing
					end
				else
					-- when deboarding from the front door, set initial height
					Pax_hgt_t[Paxname] = 		probe_door() + 5.525 + targetDoorH_alternate -- better than nothing
					--~ Pax_lat_t[Paxname] = Pax_lat_t[Paxname] + targetDoorX_alternate
					--~ Pax_lon_t[Paxname] = Pax_lon_t[Paxname] + targetDoorZ_alternate
				end
				if SGES_stairs_type == "Boarding_without_stairs" then --hugly patch
					Pax_hgt_t[Paxname] = Pax_hgt_t[Paxname] - 0.75 --descend directly out of the acft door, as if on the ladder
				end



				-- dual deboarding section ---------------------------------------
				--if DualBoard send some pax to the back exit (rewritting departure coordinates)

				--~ if show_StairsXPJ2 and show_StairsXPJ then
					--~ math.randomseed(os.time())
					--~ randomView = math.random()
					--~ if randomView > 0.5 then
						--~ -- if aft stair is available, as well as aft stairs, attribute this pax to forward exit
						--~ if show_StairsXPJ2 and StairHigherPartX_stairIII ~= nil then -- then redirect to stair Mk III
                            
                        
							--~ Pax_lat_t[Paxname] =  		StairHigherPartX_stairIII - depart_lat_correcting_term
							--~ Pax_lon_t[Paxname] =  		StairFinalY_stairIII
							--~ Pax_hgt_t[Paxname] = 		probe_door() + 5.525 -- better than nothing
						--~ -- if aft stair is available, as well as aft stairs, attribute this pax to aft exit
						--~ elseif show_StairsXPJ and StairHigherPartX_stairIV ~= nil then -- then redirect to stair Mk IV


                        
							--~ Pax_lat_t[Paxname] =  		StairHigherPartX_stairIV - depart_lat_correcting_term
							--~ Pax_lon_t[Paxname] =  		StairFinalY_stairIV
							--~ if targetDoorAltitude2 ~= nil then
								--~ Pax_hgt_t[Paxname] = targetDoorAltitude2 + 5.525
							--~ else
								--~ Pax_hgt_t[Paxname] = 		probe_door() + 5.5 -- better than nothing
							--~ end
						--~ end
					--~ end
				--~ end
				----------------------------------------------------------------

				--~ if Paxname == "Pax1" then print("Pax_lat_t[Pax1] (ends) " .. Pax_lat_t[Paxname]) end

				last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname]
				last_recorded_pax_height_t[Paxname] = Pax_hgt_t[Paxname]

				progressions_t[Paxname] = {0.006, 0.0075, 0.00, sges_gs_plane_head[0] - 90} -- will be rewritten soon in the following timeline

				-- exiting to next step, either 2 for small staires or 0 for big stairs
				-- sequencing every n seconds
				if Passenger_step_t.Pax1 == -1 and Pax_chrono_t.Pax1 ~= 0 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax1 = 0 else Passenger_step_t.Pax1 = 2 end end
				if Passenger_step_t.Pax2 == -1 and Pax_chrono_t.Pax2 >= Pax_chrono_t.Pax1 + 15 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax2 = 0 else Passenger_step_t.Pax2 = 2 end end
				if Passenger_step_t.Pax3 == -1 and Pax_chrono_t.Pax3 >= Pax_chrono_t.Pax2 + 6 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax3 = 0 else Passenger_step_t.Pax3 = 2 end end
				if Passenger_step_t.Pax4 == -1 and Pax_chrono_t.Pax4 >= Pax_chrono_t.Pax3 + 5 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax4 = 0 else Passenger_step_t.Pax4 = 2 end end
				if Passenger_step_t.Pax5 == -1 and Pax_chrono_t.Pax5 >= Pax_chrono_t.Pax4 + 6 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax5 = 0 else Passenger_step_t.Pax5 = 2 end end
				if Passenger_step_t.Pax6 == -1 and Pax_chrono_t.Pax6 >= Pax_chrono_t.Pax5 + 5 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax6 = 0 else Passenger_step_t.Pax6 = 2 end end
				-- added 12-2022 :
				if Passenger_step_t.Pax7 == -1 and Pax_chrono_t.Pax7 >= Pax_chrono_t.Pax6 + 6 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax7 = 0 else Passenger_step_t.Pax7 = 2 end if debugging_passengers then print("pax7 deb") end end
				if Passenger_step_t.Pax8 == -1 and Pax_chrono_t.Pax8 >= Pax_chrono_t.Pax7 + 4 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax8 = 0 else Passenger_step_t.Pax8 = 2 end if debugging_passengers then print("pax8 deb") end end
				if Passenger_step_t.Pax9 == -1 and Pax_chrono_t.Pax9 >= Pax_chrono_t.Pax8 + 5 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax9 = 0 else Passenger_step_t.Pax9 = 2 end if debugging_passengers then print("pax9 deb") end end
				if Passenger_step_t.Pax10 == -1 and Pax_chrono_t.Pax10 >= Pax_chrono_t.Pax9 + 6 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax10 = 0 else Passenger_step_t.Pax10 = 2 end if debugging_passengers then print("pax10 deb") end end
				if Passenger_step_t.Pax11 == -1 and Pax_chrono_t.Pax11 >= Pax_chrono_t.Pax10 + 4 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax11 = 0 else Passenger_step_t.Pax11 = 2 end if debugging_passengers then print("pax11 deb") end  end
				if Passenger_step_t.Pax12 == -1 and Pax_chrono_t.Pax12 >= Pax_chrono_t.Pax11 + 4 then  if SGES_stairs_type == "New_Normal" then Passenger_step_t.Pax12 = 0 else Passenger_step_t.Pax12 = 2 end if debugging_passengers then print("pax12 deb") end  initial_pax_start = false end

				-- when deboarding into a small aircraft or an helicopter, limit immediatly the number of passengers
				if math.abs(BeltLoaderFwdPosition) < 4.5 or (IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1) or PLANE_ICAO == "GLF650ER" or PLANE_ICAO == "E19L" then
					terminate_passenger_action = true
					if Paxname ~= nil and (tonumber(Paxname:sub(-1)) % 2 == 0 or tonumber(Paxname:sub(-1)) > 8 or Paxname == "Pax11") and Passenger_step_t[Paxname] >= 0 then
						Passenger_step_t[Paxname] = 5
						print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  removed due to aircraft seating capacity (deboarding).")
					end -- kill one pax over 2
				end
				--------------------------------------------------------
				-- user choice to reduce even more the number of passengers
				if  reduce_even_more_the_number_of_passengers and Passenger_instance[2] ~= nil and Paxname ~= nil and Paxname == "Pax3" and Passenger_step_t[Paxname] >= 0 then
					Passenger_step_t[Paxname] = 5
					print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  also removed due to seating capacity (deboarding) (user option).")
				end
				if  reduce_even_more_the_number_of_passengers and Passenger_instance[6] ~= nil and Paxname ~= nil and Paxname == "Pax7" and Passenger_step_t[Paxname] >= 0 then
					Passenger_step_t[Paxname] = 5
					print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  also removed due to seating capacity (deboarding) (user option).")
				end
				--------------------------------------------------------
			end

			if Passenger_step_t[Paxname] == 4  then -- passenger is walking to the bus
				progressions_t[Paxname] = {X_speed_part_1, -0.001, 0, sges_gs_plane_head[0] - 90}

					-- try to catch the bus longitudinally :
					if Pax_lon_t[Paxname] > finalPax_lon_t[Paxname] + 0.1 then -- if the passenger is forward of the bus, make it walk to the rear
						progressions_t[Paxname][2] = -0.006
						progressions_t[Paxname][4] = sges_gs_plane_head[0] - 90 - 20
				--~ elseif show_Cones and Pax_lon_t[Paxname] < 5 and  Pax_lon_t[Paxname] < finalPax_lon_t[Paxname] - 3 and Pax_lat_t[Paxname] < finalPax_lat - 1 then  -- if the passenger comes from the rear and is far, make it walk forward more
						--~ progressions_t[Paxname][1] = 0.0005
						--~ progressions_t[Paxname][2] =  0.025
						--~ progressions_t[Paxname][4] = sges_gs_plane_head[0] - 90 + 85
						--~ print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. " extending walking leg to the front.")
				elseif Pax_lon_t[Paxname] < 5 and Pax_lon_t[Paxname] < finalPax_lon_t[Paxname] - 0.1 then  -- if the passenger comes from the rear, make it walk forward more
						progressions_t[Paxname][1] = X_speed_part_1/2
						progressions_t[Paxname][2] =  0.015
						progressions_t[Paxname][4] = sges_gs_plane_head[0] - 90 + 80

						if loncone ~= nil and loncone ~= 0 and BeltLoaderFwdPosition >= 17 and (Pax_lon_t[Paxname] > loncone or Pax_lat_t[Paxname] > latcone + 1)  then
							progressions_t[Paxname][1] = 0
							progressions_t[Paxname][2] =  0.02
							progressions_t[Paxname][4] = sges_gs_plane_head[0]
						end

				elseif Pax_lon_t[Paxname] < finalPax_lon_t[Paxname] - 0.1 then
						-- - 0.1 then -- if the passenger is rearward of the bus, make it walk to the front
						progressions_t[Paxname][2] =  0.008
						progressions_t[Paxname][4] = sges_gs_plane_head[0] - 90 + 30
				else   	progressions_t[Paxname][2] =  0					-- if the passenger is forward of the bus, make it walk sideways only. Cancel longitudinal romming.
						progressions_t[Paxname][4] = sges_gs_plane_head[0] - 90 end


				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  walking at " .. Pax_lat_t[Paxname] .. " for " .. finalPax_lat) end
				--if Paxname == "Pax1" then  print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  walking at " .. Pax_lat_t[Paxname] .. " for " .. finalPax_lat) end
				-- VANISH the passenger :
				-- when the latitude is the bus one  Pax_lat_t[Paxname] > finalPax_lat
				-- but also not too far from the bus longitude  when coming from teh rear as a pax  Pax_lon_t[Paxname] > finalPax_lon_t[Paxname] - 5
				if (BeltLoaderFwdPosition >= 10 and Pax_lat_t[Paxname] > finalPax_lat and Pax_lon_t[Paxname] > finalPax_lon_t[Paxname] - 4) or (BeltLoaderFwdPosition < 17 and Pax_lat_t[Paxname] > finalPax_lat and Pax_lon_t[Paxname] > finalPax_lon_t[Paxname] - 7) then -- height is nice enough, hard to do better
					if show_Pax then
						-- regenerate the passenger back to the aircraft door and ready to disembark (cycling)
						Passenger_step_t[Paxname] = -1 -- rechecked on 2023-11-03
						--~ So, some notes for myself as I follow the debugging process : the passengers has got the status 4 (passenger is walking to the bus) correctly. At the end of 4, the passenger normally detects the final destination (has reached the bus). As a consequence, the switch to status -1 (passenger is at the aircraft door ready to disembark) is correct. However, regeneration back from status 4 to status -1 happens on wrong coordinates if the passenger is emanating from the front door, if dual deboarding is activated, if early in the FlyWithLua session run, if dual board happened first. The height goes back correctly to door height, but not the latitude and longitude.
						last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname]
						last_recorded_pax_height_t[Paxname] = Pax_hgt_t[Paxname]
					elseif Passenger_step_t[Paxname] ~= -99 then
						-- kill the passenger is passengers are no more desired
						Passenger_step_t[Paxname] = 5
					end

					if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  vanishing (has deboarded) " .. finalPax_lon_t[Paxname]  - Pax_lon_t[Paxname]) end
					--~ if Paxname == "Pax5" then print("[Ground Equipment " .. version_text_SGES .. "] Passenger  " .. Paxname .. "  vanishing (has deboarded) " .. finalPax_lon_t[Paxname]  - Pax_lon_t[Paxname]) end

					-- specificities

					if not terminate_passenger_action then
						if Paxname == "Pax5" then
							-- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
							if Passenger_instance[4] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[4]) end
							if Paxref4 ~= nil then     XPLM.XPLMUnloadObject(Paxref4)  end
							Passenger_instance[4] = nil
							Paxref4 = nil
							passenger5_show_only_once = true
							-- RELOAD WITH ANOTHER HUMAN CHARACTER
							math.randomseed(os.time())
							randomView = math.random()
							if randomView > 0.3 and randomView <= 0.6 then Passenger5Object = Prefilled_Passenger6Object
							else Passenger5Object = Prefilled_Passenger4Object end
							if Passenger_instance[4] == nil and passenger5_show_only_once then
								if sges_military == 1 or sges_military_default == 1 then Passenger5Object = Prefilled_PassengerMilObject end
								--~ print("[Ground Equipment " .. version_text_SGES .. "] DEBOARDING : XPLM.XPLMLoadObjectAsync: Passenger5Object " .. Passenger5Object)
								XPLM.XPLMLoadObjectAsync(Passenger5Object,
									function(inObject, inRefcon)
										Passenger_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										Paxref4 = inObject
									end,
									inRefcon )
								passenger5_show_only_once = false
							end
						end
						if Paxname == "Pax11" then
							-- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
							if Passenger_instance[10] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[10]) end
							if Paxref10 ~= nil then     XPLM.XPLMUnloadObject(Paxref10)  end
							Passenger_instance[10] = nil
							Paxref10 = nil
							passenger11_show_only_once = true
							-- RELOAD WITH ANOTHER HUMAN CHARACTER
							math.randomseed(os.time())
							randomView = math.random()
							if randomView < 0.4 then Passenger11Object = Prefilled_Passenger4Object
							else Passenger11Object = Prefilled_Passenger13Object end
							if Passenger_instance[10] == nil and passenger11_show_only_once then
								if sges_military == 1 or sges_military_default == 1  then Passenger11Object = Prefilled_PassengerMilObject end
								XPLM.XPLMLoadObjectAsync(Passenger11Object,
									function(inObject, inRefcon)
										Passenger_instance[10] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										Paxref10 = inObject
									end,
									inRefcon )
								passenger11_show_only_once = false
							end
						end
						if Paxname == "Pax12" then
							-- UNLOADING HERE WILL ALLOW TO RANDOMLY POP ANOTHER CHARACTER
							if Passenger_instance[11] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[11]) end
							if Paxref11 ~= nil then     XPLM.XPLMUnloadObject(Paxref11)  end
							Passenger_instance[11] = nil
							Paxref11 = nil
							passenger12_show_only_once = true
							-- RELOAD WITH ANOTHER HUMAN CHARACTER
							math.randomseed(os.time())
							randomView = math.random()
							if randomView < 0.6 then Passenger12Object = Prefilled_Passenger14Object
							else Passenger12Object = Prefilled_Passenger5Object end
							if Passenger_instance[11] == nil and passenger12_show_only_once then
								if sges_military == 1 or sges_military_default == 1  then Passenger12Object = Prefilled_PassengerMilObject end
								XPLM.XPLMLoadObjectAsync(Passenger12Object,
									function(inObject, inRefcon)
										Passenger_instance[11] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										Paxref11 = inObject
									end,
									inRefcon )
								passenger12_show_only_once = false
							end
						end
					else
						Passenger_step_t[Paxname] = 5 -- confirm that (not usefull but you know !)
					end
				end


			elseif Passenger_step_t[Paxname] == 3.6 then -- try to avoid engine number 1, smooth the turn on apron, only for rear deboarding pax
				if Pax_lat_t[Paxname] >= last_recorded_pax_latitude_t[Paxname] + 10 or show_Cones == false then
					Passenger_step_t[Paxname] = 4
					if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  skips the engine avoidance.") end
				end
				if ( Pax_lat_t[Paxname] < latcone - 1 ) and Pax_lon_t[Paxname] < finalPax_lon_t[Paxname] then
					progressions_t[Paxname] = {X_speed_part_1, 0.015/2, 0, sges_gs_plane_head[0] - 90 + 35}
					if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  trying to avoid the engine.") end
				else   	Passenger_step_t[Paxname] = 4
						if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  has avoided the engine.") end
				end -- fwd pax don't walk that part

			elseif Passenger_step_t[Paxname] == 3.5 then -- first part on the ground after the stairs, smooth the turn on apron
				progressions_t[Paxname] = {0.01/1.3, 0, 0, sges_gs_plane_head[0] - 90}
				if Pax_lat_t[Paxname] >= last_recorded_pax_latitude_t[Paxname] + 1 then
					Passenger_step_t[Paxname] = 3.6
				end
				--print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  is walking the turn at altitude " .. Pax_hgt_t[Paxname] .. " for ground " .. groundh)


			elseif Passenger_step_t[Paxname] == 3 then -- first part of the stairs
				progressions_t[Paxname] = {X_speed_part_1/1.3, -0.00005, H_speed_part_1/1.3, sges_gs_plane_head[0] - 90}
				if groundh == nil then
					coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )
					groundh = probe_y (sges_gs_plane_x[0], 0,sges_gs_plane_z[0])
				end
				if Pax_hgt_t[Paxname] <= groundh	then Passenger_step_t[Paxname] = 3.5  last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname] end
				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  descending last steps  at altitude " .. Pax_hgt_t[Paxname] .. " for ground " .. groundh) end




			elseif Passenger_step_t[Paxname] == 2  then -- first platform of the stairs
				progressions_t[Paxname] = {0.01/1.3, 0, 0, sges_gs_plane_head[0] - 90}

				Pax_hgt_t[Paxname] = last_recorded_pax_height_t[Paxname]
				if Pax_lat_t[Paxname] > last_recorded_pax_latitude_t[Paxname] + 1.1 and SGES_stairs_type == "New_Normal" then Passenger_step_t[Paxname] = 3 end
				if Pax_lat_t[Paxname] > last_recorded_pax_latitude_t[Paxname] + 4.25 and SGES_stairs_type == "New_Small" then Passenger_step_t[Paxname] = 3 end

				if SGES_stairs_type == "Boarding_without_stairs" then --hugly patch
					Passenger_step_t[Paxname] = 3 --descend directly out of the acft door, as if on the ladder
				end

				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  on 1st plateform : " .. Pax_lat_t[Paxname] .. " and " .. Pax_lon_t[Paxname] .. " at altitude " .. Pax_hgt_t[Paxname]) end




			elseif Passenger_step_t[Paxname] == 1 then -- second part of the stairs descending to the first platform
				progressions_t[Paxname] = {X_speed_part_2, 0.0001, H_speed_part_2, sges_gs_plane_head[0] - 90}
				if Pax_hgt_t[Paxname] <= groundh + first_stairs_height + 0.1	then Passenger_step_t[Paxname] = 2  last_recorded_pax_height_t[Paxname] = Pax_hgt_t[Paxname] last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname] end
				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  descending first steps  at altitude " .. Pax_hgt_t[Paxname] .. " for platform at " .. groundh + first_stairs_height) end




			elseif Passenger_step_t[Paxname] == 0.5 and checkpoint_chrono_t[Paxname] >= checkpoint_chrono_t[PreviousPax] + 4 then -- wait for first part of the stairs if too near from previous pax
					Passenger_step_t[Paxname] = 1
					PreviousPax = Paxname
					if debugging_passengers then print("Passed for descent. Calling PreviousPax " .. PreviousPax .. ".") end
					checkpoint_chrono_t[PreviousPax] = sges_current_time

			elseif Passenger_step_t[Paxname] == 0.5 then
					checkpoint_chrono_t[Paxname] = sges_current_time --update that to watch it
					if debugging_passengers then print("Not Passed for " .. Paxname .. ".") end



			elseif Passenger_step_t[Paxname] == 0 then -- second platform of the stairs if is a big stair

				if groundh == nil then
					coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )
					groundh = probe_y (sges_gs_plane_x[0], 0,sges_gs_plane_z[0])
				end
				-- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}
				progressions_t[Paxname] = {0.01, 0, 0.00, sges_gs_plane_head[0] - 90}
				if Pax_lat_t[Paxname] > last_recorded_pax_latitude_t[Paxname] + 4.3 then


					progressions_t[Paxname] = {0, 0, 0, sges_gs_plane_head[0] - 90}
					checkpoint_chrono_t[Paxname] = sges_current_time
					if debugging_passengers then print("paxname " .. Paxname .. " / PreviousPax " .. PreviousPax) end
					-- init
					if PreviousPax == "none" or IsPassengerPlane == 0 then Passenger_step_t[Paxname] = 1 PreviousPax = Paxname else Passenger_step_t[Paxname] = 0.5 end

				end -- here I have a parameter: the geometry of the platform

				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  on 2nd plateform : " .. Pax_lat_t[Paxname] .. " and " .. Pax_lon_t[Paxname] .. " at altitude " .. Pax_hgt_t[Paxname]) end


			elseif Passenger_step_t[Paxname] == 5 then -- KILL
				Passenger_step_t[Paxname] = -99 -- removed from the loop

				--if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger deboarding  " .. Paxname .. "  in final position " .. Pax_lat_t[Paxname] .. " and " .. Pax_lon_t[Paxname]) end

				if debugging_passengers then print("[Ground Equipment " .. version_text_SGES .. "] Passenger " .. Paxname .. " status is " .. Passenger_step_t[Paxname]) end
				if Paxname == "Pax1" then print("[Ground Equipment " .. version_text_SGES .. "] Passenger " .. Paxname .. " status is " .. Passenger_step_t[Paxname]) end

				-- when ALL passengers have been prevented to be recycled (because the user asked to end the boarding)
				-- then remove the passengers for good and the bus :
				--~ if terminate_passeng

				if Passenger_step_t["Pax1"] == -99 then pax1_disapp = true end
				if Passenger_step_t["Pax2"] == -99 then pax2_disapp = true end
				if Passenger_step_t["Pax3"] == -99 then pax3_disapp = true end
				if Passenger_step_t["Pax4"] == -99 then pax4_disapp = true end
				if Passenger_step_t["Pax5"] == -99 then pax5_disapp = true end
				if Passenger_step_t["Pax6"] == -99 then pax6_disapp = true end
				if Passenger_step_t["Pax7"] == -99 then pax7_disapp = true end
				if Passenger_step_t["Pax8"] == -99 then pax8_disapp = true end
				if Passenger_step_t["Pax9"] == -99 then pax9_disapp = true end
				if Passenger_step_t["Pax10"] == -99 then pax10_disapp = true end
				if Passenger_step_t["Pax11"] == -99 then pax11_disapp = true end
				if Passenger_step_t["Pax12"] == -99 then pax12_disapp = true end

				if terminate_passenger_action and show_Pax and pax1_disapp and pax2_disapp and pax3_disapp and pax4_disapp and pax5_disapp and pax6_disapp  and pax7_disapp and pax8_disapp and pax9_disapp  and pax10_disapp and pax11_disapp and pax12_disapp
				then
					show_Pax = false
					show_Bus = false
					boarding_from_the_terminal = false
					Pax_chg = true
					Bus_chg = true
					terminate_passenger_action = false -- reset
					print("[Ground Equipment " .. version_text_SGES .. "] All deboarding passengers have progressively disappeared.")
				end

				if Instance ~= nil and terminate_passenger_action then       XPLM.XPLMDestroyInstance(Instance) end
			end


			------------------------------------------------------------------------
			-- applying modifiers defined above to actual next target location
			if Passenger_step_t[Paxname] ~= nil and Passenger_step_t[Paxname] >= 0 and Passenger_step_t[Paxname] <= 4 then
				-- progressions[pax#]_t = {lateral_progression, longitudinal_progression, height_progression, hdg_component}

				----------- sub modifiers 11TH JANUARY 2025 --------------------
				-- when the ground equipments are mirrored, the passengers are deboarding form the starboard side, instead of the regulat pattern to the laft hand side.
				-- DEBOARDING WAY
				if SGES_mirror == 1 then
					progressions_t[Paxname][1] = -1* progressions_t[Paxname][1]
					progressions_t[Paxname][4] = progressions_t[Paxname][4] + 180
					-- in this specific case, the point where to recycle each passenger is not reached. So we need a specific trigger when the situaiton is mirrored.
					if Pax_lat_t[Paxname] <= FinalX then	-- a simple trigger in this case, just based on the lateral distance to the bus or terminal.
						-- regenerate the passenger back to the aircraft door and ready to disembark (cycling)
						Passenger_step_t[Paxname] = -1 -- rechecked on 2023-11-03
						last_recorded_pax_latitude_t[Paxname] = Pax_lat_t[Paxname]
						last_recorded_pax_height_t[Paxname] = Pax_hgt_t[Paxname]
						if terminate_passenger_action then
							Passenger_step_t[Paxname] = 5 --kill the pax
						end
					end
				end
				----------- sub modifiers 11TH JANUARY 2025 --------------------

				Pax_lat_t[Paxname] = Pax_lat_t[Paxname] + progressions_t[Paxname][1]
				Pax_lon_t[Paxname] = Pax_lon_t[Paxname] + progressions_t[Paxname][2]
				Pax_hgt_t[Paxname] = Pax_hgt_t[Paxname] - progressions_t[Paxname][3]

				Pax_hdg_t[Paxname] = progressions_t[Paxname][4] - 180



				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Pax_lat_t[Paxname], Pax_lon_t[Paxname], sges_gs_plane_head[0] )
				local flag = "stairs"
				if Passenger_step_t[Paxname] >= 3.5 and Passenger_step_t[Paxname] <= 4 then flag = "grd2stairs" end
				objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,Pax_hgt_t[Paxname],Pax_hdg_t[Paxname],nil,flag)
				XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
			end
	end

do_every_frame("if SGES_XPlaneIsPaused == 0 and sges_gs_gnd_spd[0] < 1 then service_object_physicsPax() 	end")
