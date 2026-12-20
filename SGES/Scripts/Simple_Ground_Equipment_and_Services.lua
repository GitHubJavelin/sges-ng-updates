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
version_text_SGES = "NG 1.3"
--------------------------------------------------------------------------------
--[[





        USERS SHOULD NOT CHANGE ANYTHING HERE, PLEASE REPORT YOURSELF TO THE USER CONFIG FILE






]]

-- Required dependencies from the very beginning
dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_aircraft.lua")
dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_options.lua")
dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_vehicles.lua")
SGES_start_delay = 1
SGES_start_time = os.clock() + SGES_start_delay
SGES_loaded = false
rebours_delay = 1
PLANE_ICAO_exclusions_t = {}
read_the_SGES_startup_options_delayed_elapsed = false
print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " will be loaded after a delay of " .. SGES_start_delay .. " seconds.")
print("[Ground Equipment " .. version_text_SGES .. "] "  .. os.clock())
function delay_SGES_loading()
	if os.clock() > SGES_start_time and SGES_loaded == false then

		SGES_loaded = true

		-- make a ding to warn SGES is loaded !



		-- now we read if "true" is allowed (the user can now exclude certain aircraft types from triggering SGES) :
		dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_EXCLUSIONS_Aircraft_list.lua")
		-- SGES_script() -- critical launch deported into the exclusion file
		-- check if the current aircraft PLANE_ICAO was excluded in the exclusion list :
		exclusion_exists = false
		local exclusion_ICAO = nil
		for item=1,5 do -- table starts at 1, not zero !
			exclusion_ICAO = 	tostring(PLANE_ICAO_exclusions_t[item])
			--print(item .. " " .. exclusion_ICAO .. "\n")
			if PLANE_ICAO == exclusion_ICAO then exclusion_exists = true end
			if exclusion_exists then break end
		end
		if exclusion_exists then
			print("====\n\n[Ground Equipment " .. version_text_SGES .. "] This aircraft (" .. PLANE_ICAO .. ") prevents Simple Ground Equipment & Services to run because it is volontarily written in your exclusion list to do so.\n\n====")
		else
			print("====================================\n\n[Ground Equipment " .. version_text_SGES .. "] To prevent activating me, you may write up to five aircraft codes in Simple_Ground_Equipment_and_Services_EXCLUSIONS_Aircraft_list.lua\n")

            release_override_engine_forces_value = get("sim/operation/override/override_engine_forces")
            release_override_wing_forces_value = get("sim/operation/override/override_wing_forces")
            print("[Ground Equipment " .. version_text_SGES .. "] " .. PLANE_ICAO .. ": override_engine_forces at startup is \t"  .. get("sim/operation/override/override_engine_forces") .. "\t(We will restore that value that when releasing the chocks).")
            print("[Ground Equipment " .. version_text_SGES .. "] " .. PLANE_ICAO .. ": override_wing_forces at startup is \t"  .. get("sim/operation/override/override_wing_forces")  .. "\t(We will restore that value that when releasing the chocks).")

			SGES_script()					-- Do not edit this line
			print("[Ground Equipment " .. version_text_SGES .. "] Loading at " .. string.format("%02d",SGES_zulu_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " Z   " .. string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " Loc.    " .. string.format("%02d",os.date("%H")) .. "h" ..  string.format("%02d",os.date("%M")) .. " at real computer time")
			-- we need functions, even if the script is loaded in the air :
			dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Specific_airports.lua") -- big airports with specific ground services
		end



	end

	if os.clock() > SGES_start_time + rebours_delay * SGES_start_delay and read_the_SGES_startup_options_delayed_elapsed == false and not exclusion_exists then
        --~ print("[DEBUG] startup_options__delayed = "
            --~ .. tostring(startup_options__delayed))

        --~ print("[DEBUG] sges_nearest_airport_type = "
            --~ .. tostring(sges_nearest_airport_type))
        print("[Ground Equipment " .. version_text_SGES .. "] " .. PLANE_ICAO .. ": waiting for startup_options__delayed")
        if tostring(sges_nearest_airport_type) ~= nil then
            startup_options__delayed() -- important, services whished at startup
            -- but a delay is required to allow the situation and plane to settle
            read_the_SGES_startup_options_delayed_elapsed = true
            -- remark : for display, change the variable "rebours" if you change the delay above
        else
            print("[Ground Equipment " .. version_text_SGES .. "] " .. PLANE_ICAO .. ": waiting for sges_nearest_airport_type ===================")
        end
	end
end

do_sometimes("delay_SGES_loading()")



function SGES_script()

    print("Loading SGES_script Main")

	function file_exists(name)
		local f=io.open(name,"r")
		if f~=nil then io.close(f) return true else return false end
	end

	-- test it is x-plane 12 instead of 11
	if IsXPlane12 == nil then IsXPlane12 = false  IsXPlane1209 = false IsXPlane1211 = false end-- safety

	if XPLMFindDataRef("sim/version/xplane_internal_version") ~= nil then

    
		if SGES_xplane_internal_version == nil 		then  SGES_xplane_internal_version = get("sim/version/xplane_internal_version") end
		print("[Ground Equipment " .. version_text_SGES .. "] sim/version/xplane_internal_version " .. SGES_xplane_internal_version .. ".")
		if string.find(SGES_xplane_internal_version,"12") then
			IsXPlane12 = true
			print("[Ground Equipment " .. version_text_SGES .. "] X-Plane is X-Plane 12.")
		else
			IsXPlane12 = false
			print("[Ground Equipment " .. version_text_SGES .. "] X-Plane is not X-Plane 12.")
		end

		xpversionobjects = 11
		if SGES_xplane_internal_version >= 120907 then -- 3D objects changed in X-Plane 12.0.9 and subsequent editions, so we need to test that
			IsXPlane1209 = true
			xpversionobjects = "12.0.9"
		end
		if SGES_xplane_internal_version >= 121100 then -- 3D objects changed in X-Plane 12.1.1 and subsequent editions, so we need to test that
			IsXPlane1211 = true
			xpversionobjects = "12.1.1"
		end
		if SGES_xplane_internal_version >= 121200 then -- 3D objects changed in X-Plane 12.1.2 and subsequent editions, so we need to test that
			IsXPlane1212 = true
			xpversionobjects = "12.1.2"
		else
			IsXPlane1212 = false
		end
		if SGES_xplane_internal_version >= 121400 then  -- I think you undestood it by now.
			IsXPlane1214 = true
			xpversionobjects = "12.1.4"
		else
			IsXPlane1214 = false
		end
		if SGES_xplane_internal_version >= 122000 then  -- I think you undestood it by now.
			IsXPlane1220 = true -- true !
			xpversionobjects = "12.2.0"
		else
			IsXPlane1220 = false
		end
		if SGES_xplane_internal_version >= 122100 then
			IsXPlane1221 = true
			xpversionobjects = "12.2.1"
		else
			IsXPlane1221 = false
		end
		if SGES_xplane_internal_version >= 123000 then
			IsXPlane1230 = true
			xpversionobjects = "12.3.0"
		else
			IsXPlane1230 = false
		end
		if SGES_xplane_internal_version >= 124000 then
			IsXPlane1240 = true
			xpversionobjects = "12.4.0"
		else
			IsXPlane1240 = false
		end
		if SGES_xplane_internal_version >= 124100 then
			IsXPlane1241 = true
			xpversionobjects = "12.4.1"
		else
			IsXPlane1241 = false
		end
		if SGES_xplane_internal_version >= 124410 then
			IsXPlane1244 = true
			xpversionobjects = "12.4.4"
		else
			IsXPlane1244 = false
		end
		if xpversionobjects ~= 11 then
			print("[Ground Equipment " .. version_text_SGES .. "] Utilizing 3D objects introduced in X-Plane " .. xpversionobjects)
		end
	end

    
	----------------------------------------------------------------------------
	-- FOR DEVELOPMENT PURPOSE -------------------------------------------------
	--~ IsXPlane12 = false  IsXPlane1209 = false IsXPlane1211 = false -- do not activate this -- only for XPJavelin
	----------------------------------------------------------------------------
	----------------------------------------------------------------------------

    release_override = true

	if file_exists(XPlane_Ramp_Equipment_directory  .. "heli_dolly_2_white.obj") then
		heliDollyObject =        		XPlane_Ramp_Equipment_directory  .. "heli_dolly_2_white.obj"
	end

	if IsXPlane1244 then
		AccessiblePassengerBoardingRampsObject =        XPlane_Ramp_Equipment_directory .. "boarding_ramp_2.obj" -- tempo value, but essential to discriminate
	end

	IsSimcoders = false
	if XPLMFindDataRef("simcoders/rep/landinggear/tires/show_chocks_2") ~= nil then
		IsSimcoders = true
		print("[Ground Equipment " .. version_text_SGES .. "] REP from simcoders detected.")
	end

	if XPLMFindDataRef("opensam/jetway/status") ~= nil then
		sges_openSAM 		= dataref_table("opensam/jetway/status")
		print("[Ground Equipment " .. version_text_SGES .. "] openSAM, an open source replacement for SAM, detected. https://forums.x-plane.org")
	else
		print("[Ground Equipment " .. version_text_SGES .. "] openSAM not installed or dataref 'opensam/jetway/status' not found.")
	end


	SGES_stopPB_time = 9999999999999
	SGES_startPB_time = SGES_stopPB_time
	SGES_stopPB_delay = 0

    

	--########################################
	--#  CLOCK                               #
	--########################################
	-- keep track of the current time
	-- init :
	sges_current_time = math.floor(os.clock())
	--	then update :
	function SGESTime()
		sges_current_time = math.floor(os.clock())
	end
	print("[Ground Equipment " .. version_text_SGES .. "] Loading SGESTime() function in main")
	do_every_frame("SGESTime()") -- mind the constraint : DO NOT MOVE that function
	--########################################

	-- -----------------------------------------------------------------------------
	if not SUPPORTS_FLOATING_WINDOWS then
		-- to make sure the script doesn't stop old versions
		logMsg("imgui not supported by your runtime version")
		--~ return
	end
	--~ require("bit")
	--~ require("graphics")

    require("XPLM/XPLMload")
	--========= Update below for new objects to draw =================
	proberef = ffi.new("XPLMProbeRef")           -- for the probe
	rampserviceref0 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref1 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref2 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref2FK = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref3 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref4 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref4L = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref5 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBulk = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref6 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref7 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref7L = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref8 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref8h = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref8E = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefPRM = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerePRM2 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref9 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref52 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref53 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref71 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref71L = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref710 = ffi.new("XPLMObjectRef")            -- for the ground service
	 rampserviceref72 = ffi.new("XPLMObjectRef")            -- for the ground serviceULD
	 rampserviceref722 = ffi.new("XPLMObjectRef")            -- for the ground serviceULD plate
	 rampserviceref7222 = ffi.new("XPLMObjectRef")            -- for the ground serviceULD plate
	rampserviceref73 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref74 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref75 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref76 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref91 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref92 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref93 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref100 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref101 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref102 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampserviceref200 = ffi.new("XPLMObjectRef")            -- for the ground light
	rampserviceref300 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref301 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref301b = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref302 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref303 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref304 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampserviceref305 = ffi.new("XPLMObjectRef")            -- for the custom stairs
	rampservicerefTargetMarker = ffi.new("XPLMObjectRef")            -- for the Target Marker, not local, but global
	rampservicerefTargetSelfPushback = ffi.new("XPLMObjectRef")            -- for the Target Marker
	rampservicerefASU_ACU = ffi.new("XPLMObjectRef")
	rampservicerefASU_ACU1 = ffi.new("XPLMObjectRef")
	rampserviceref010 = ffi.new("XPLMObjectRef")            -- for the ground service
	 rampservicerefBo = ffi.new("XPLMObjectRef")            -- right wing traffic pole 1
	 rampservicerefBo4 = ffi.new("XPLMObjectRef")            -- right wing traffic pole 2
	rampservicerefRBL = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefPonev = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefForklift = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefGenericDriver = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefAAR = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefAS = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage1 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage2 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage3 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage4 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggage5 = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggageRear = ffi.new("XPLMObjectRef")            -- for the ground service
	rampservicerefBaggageRear1 = ffi.new("XPLMObjectRef")            -- for the ground service   
	rampservicerefArms = ffi.new("XPLMObjectRef")            -- for the ground service

	if IsXPlane12 then
		rampservicerefXP12Carrier = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP2 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP3 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP4 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP5 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP6 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefXP12CarrierP7 = ffi.new("XPLMObjectRef")            -- for the ground service
		rampservicerefCockpitLight = ffi.new("XPLMObjectRef")            -- for the cockpit light
		rampservicerefXP12Helicopter0 = ffi.new("XPLMObjectRef")
		rampservicerefXP12Helicopter1 = ffi.new("XPLMObjectRef")
		rampservicerefXP12Helicopter2 = ffi.new("XPLMObjectRef")
		rampservicerefXP12Helicopter3 = ffi.new("XPLMObjectRef")
        rampservicerefForce1 = ffi.new("XPLMObjectRef")
        rampservicerefForce2 = ffi.new("XPLMObjectRef")
        rampservicerefForce3 = ffi.new("XPLMObjectRef")
        rampservicerefForce4 = ffi.new("XPLMObjectRef")
        rampservicerefForce5 = ffi.new("XPLMObjectRef")
        rampservicerefForce6 = ffi.new("XPLMObjectRef")
        rampservicerefForce7 = ffi.new("XPLMObjectRef")
        rampservicerefForce8 = ffi.new("XPLMObjectRef")
        rampservicerefForce9 = ffi.new("XPLMObjectRef")
        rampservicerefForce10 = ffi.new("XPLMObjectRef")
        rampservicerefForce11 = ffi.new("XPLMObjectRef")
        rampservicerefForce12 = ffi.new("XPLMObjectRef")      
	end

	 Cones_instance = ffi.new("XPLMInstanceRef[5]")
	 GPU_instance = ffi.new("XPLMInstanceRef[1]")
	 FUEL_instance = ffi.new("XPLMInstanceRef[2]")
	 Cleaning_instance = ffi.new("XPLMInstanceRef[2]")
	 BeltLoader_instance = ffi.new("XPLMInstanceRef[4]")   -- one more for the associated cart -- one more for rear Loader
	 Stairs_instance = ffi.new("XPLMInstanceRef[1]")
	 StairsXPJ_instance = ffi.new("XPLMInstanceRef[3]")
	 StairsXPJ2_instance = ffi.new("XPLMInstanceRef[2]")
	 StairsXPJ3_instance = ffi.new("XPLMInstanceRef[2]")
	 Bus_instance = ffi.new("XPLMInstanceRef[2]")
	 Catering_instance = ffi.new("XPLMInstanceRef[3]")
	 PRM_instance = ffi.new("XPLMInstanceRef[2]")
	 FM_instance = ffi.new("XPLMInstanceRef[1]")
	 FireVehicle_instance = ffi.new("XPLMInstanceRef[4]")
	 ArrestorSystem_instance = ffi.new("XPLMInstanceRef[1]")
	 FireSmoke_instance = ffi.new("XPLMInstanceRef[1]")
	 ULDLoader_instance = ffi.new("XPLMInstanceRef[3]")
	 People4_instance = ffi.new("XPLMInstanceRef[1]")
	 People3_instance = ffi.new("XPLMInstanceRef[1]")
	 People2_instance = ffi.new("XPLMInstanceRef[1]")
	 People1_instance = ffi.new("XPLMInstanceRef[1]")
	 Ship1_instance = ffi.new("XPLMInstanceRef[2]")
	 Ship2_instance = ffi.new("XPLMInstanceRef[2]")
	 Chocks_instance = ffi.new("XPLMInstanceRef[3]")
	 Deice_instance = ffi.new("XPLMInstanceRef[3]")
	 Light_instance = ffi.new("XPLMInstanceRef[2]")
	TargetMarker_instance = ffi.new("XPLMInstanceRef[3]") -- global, not  !
	TargetSelfPushback_instance = ffi.new("XPLMInstanceRef[1]")
	PB_instance = ffi.new("XPLMInstanceRef[2]")
	 ASU_ACU_instance = ffi.new("XPLMInstanceRef[2]")
	 Passenger_instance = ffi.new("XPLMInstanceRef[12]")
	 Ponev_instance = ffi.new("XPLMInstanceRef[1]")
	 Forklift_instance = ffi.new("XPLMInstanceRef[1]")
	GenericDriver_instance = ffi.new("XPLMInstanceRef[1]")
	 AAR_instance = ffi.new("XPLMInstanceRef[1]")
	Baggage_instance = ffi.new("XPLMInstanceRef[8]") -- must not be loca, for subscript

	-- Generic
	Instance = ffi.new("XPLMInstanceRef[5]")
	if IsXPlane12 then
		XP12Carrier_instance = ffi.new("XPLMInstanceRef[7]")
		CockpitLight_instance = ffi.new("XPLMInstanceRef[1]")
		Helicopters_instance = ffi.new("XPLMInstanceRef[4]")
		Submarine_instance = ffi.new("XPLMInstanceRef[1]")
        Force_instance = ffi.new("XPLMInstanceRef[13]")
	end
	IndustrialFire_instance = ffi.new("XPLMInstanceRef[32]") -- 31 is critical for the threat.lua



	acft_x, acft_y, acft_z = 0, 0, 0     -- position in local coordinates

	--~ local BusFinalX = 29
	--~ local BusFinalY = 7

	StairFinalX = targetDoorX
	StairFinalY = targetDoorZ

	StairHigherPartX_stairIII = StairFinalX
	--local Runway = ffi.new("XPLMDrawInfo_t[4]")
	Runway = {{name="Name"},{name="EndName"},{name="RunwayEnd_lat"},{name="RunwayEnd_lon"},{name="RunwayEnd_hdg"},{name="outHeading"},{name="7"},{name="8"},{name="7"},{name="8"},{name="7"},{name="8"}} -- weird

	for i=1,12 do
		Runway[i].Name = "**"
	end


	-- ||||||||||||||||| Set the paths |||||||||||||||||||||||||||||||||||||||||||||
	global_apt_dat = SCRIPT_DIRECTORY .. "../../../default scenery/default apt dat/Earth nav data/apt.dat" -- commented out in january 2022
	--local global_apt_dat = SCRIPT_DIRECTORY .. "../../../../Custom Scenery/Global Airports/Earth nav data/apt.dat" -- Added in january 2022 but removed since it does ont contain enough runways. Not sure why There are more updated, but not worldwide

	if IsXPlane12 then -- global_apt_dat was relocated in 12 !
		global_apt_dat = SCRIPT_DIRECTORY .. "../../../../Global Scenery/Global Airports/Earth nav data/apt.dat"
	end
	--   X-Plane objects folders (you must NOT edit)
	XPlane_objects_directory =          SCRIPT_DIRECTORY .. "../../../default scenery/sim objects/apt_vehicles/" -- do not edit
	XPlane_Ramp_Equipment_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Ramp_Equipment/" -- do not edit
	XPlane12_Common_Equipment_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Common_Elements/Miscellaneous/" -- do not edit
	XPlane12_Common_Vehicules_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Common_Elements/Vehicles/" -- do not edit
	XPlane12_BushObjects_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/1000 autogen/global_objects/objects/" -- do not edit
	XPlane12_ford_carrier_accessories_directory  =  SCRIPT_DIRECTORY ..  "../../../default scenery/sim objects/dynamic/ford_carrier_accessories/"

	-- ||||||||| LOOK FOR USER PREFERENCES |||||||||||||||||||||||||||||||||||||||||

	-- detection of the nearest parking stand. Which distance threshold from the aircaft to allow detection ?
	automatic_marshaller_capture_position_threshold = 0.0004 -- calibrated at LTBA facing North and facing West
	RunwayEnd_capture_position_threshold = 0.1

	-- For safety, we initialize a variable that directs toward the use of X-Plane objects by default
	UseXplaneDefaultObject = true -- user should NOT intervene here, but in the user config file
	UseXplane1214DefaultObject = true
	UseXplane1220Chocks = false
	UseXplane1220Chocks_specific = UseXplane1220Chocks
	LoadXplane1220Chocks_specific = false
	-- if they want some custom objects instead, as this master setting is amended later from the config file

	debugging_passengers = false -- accelerate testing conditions

	--anti-ice / deice stuff :
	Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = 2700 -- 45 min
	temperature_below_which_we_display_the_active_deicing_service = 10

	ULDthresholdx = 13 -- above this value, an ULD loader instead of a Belt Loader


    if type(AIRCRAFT_PATH) == "string" then
        --~ print("[DEBUG] Recherche A310...")
        local result = string.match(AIRCRAFT_PATH, "A310")
        --~ print("[DEBUG] Résultat = " .. tostring(result))

        if result then
            ULDthresholdx = 10.9
        end
    else
        print("[DEBUG] AIRCRAFT_PATH invalide")
    end

    stored_AIRCRAFT_PATH = AIRCRAFT_PATH

    

	-- many variable are just temporary set, and should not be changed here, but changed in the configuration files instead !
	User_prefers_containerized_freight = false
	sges_use_bagage_at_rear = true
	reduce_even_more_the_number_of_passengers = false
	SpeedyCopilotForFelis = false
	SpeedyCopilotForFelis_wait4spoilers = true
	walking_direction_changed_armed = false
	get_hospital_ambulance = false
	BeltLoaderFwdPosition = 10 -- do not change here
	SecondStairsFwdPosition = -30 	-- do NOT (not !) change here
	sges_tank_to_refuel = 0 -- when zero is default to all aircaft, prevent refueling aircraft to fill any tank at all -- do not change here
	sges_gs_plane_head_correction = 0
	sges_gs_plane_head_correction2 = 0
	sges_gs_plane_head_correction3 = 0
	vertical_door_position = -799 	-- initial value before config file loading
	vertical_door_position2 = -799 	-- initial value before config file loading
	height_factor3 = 0
	longitudinal_factor3 = 0
	bulkloader_longitudinal_factor = 0
	lateral_factor3 = 0
	-- USE SOME ENGINE SOUND WITH SGES SERVICES ?
	SGES_sound = true -- set that to false to remove sounds -- only applicable to X-Plane 11 -- initial value before config file loading
	-- in X-Plane 12, this setting is applicable only to Pushback crew communications
	-- SHOW THE FRONT STAIRS WHEN THE 1L DOOR IS OPENED ?
	show_auto_stairs = false		-- initial value before config file loading
	-- setting the show_auto_stairs value to "true" will allow the stairs to be shown automatically on door opening
	-- this will work only with a selection of airplanes, when the dataref is referenced in the acft config file.
	-- setting the show_auto_stairs value to "false" will disable all automatic stairs appearance
	config_helper = false
	config_options = false
	PRM_is_catering = false

	show_Front_Line = false
	Front_Line_chg = false

	pitch_hel = -8
	targetDoorX_alternate = 0
	targetDoorZ_alternate = 0
	targetDoorH_alternate = 0
	plane_has_cargo_hold_on_the_left_hand_side = false
	play_sound_SGES_is_available = true

	SGES_Embraer_catering_is_small = true
	sges_airport_ID = "ZZZZ"
	current_X = {}
	current_Z = {}
	heading_corr = {}
	dZ_depart = {}
	dX_depart = {}
	object_name_t = {}
	groundAlt = {}
	groundPitch = {}
    SGES_deer_run_cycle  = {}
    SGES_deer_run_cycle[0] = 0
	selected_boat = 97 --IAS24
	-- WHICH DISTANCE TO CRASH AND WRECKRAGE SITES ?
	DistanceToCrashSite = 1000 -- DEPRECATED settings : can be set in game
	 -- 1920 au = 1 nm
	-- When you set emergency services ahead to simulate a car accident site
	-- You can increase that in-game
	DistanceToShipWreckSite = 2000  -- DEPRECATED settings : can be set in game
	-- When you set boats on sea ahead to simulate a boat accident site
	-- You can increase that in-game
	SGES_mirror = 0 -- mirror some services to inverse left and right services around the plane. The value 1 is set somewhere else.
	sges_tank_to_refuel = get("sim/aircraft/overflow/acf_num_tanks")
	print("[Ground Equipment " .. version_text_SGES .. "] SGES thinks there are " .. sges_tank_to_refuel .. " fuel tanks to refuel from the air refueler.")
	-- we'll chek if updated by user in the configuration file.

	-- |||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
	-- then load the user preferences :


	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_aircraft.lua") -- user settings and preferences
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_vehicles.lua") -- user settings and preferences
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Menu_position.lua") -- user settings and preferences
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Developer_export.lua") -- user settings and preferences

	--------------------------------------------------------------------

	-- |||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||

	BeltLoaderFwdPosition = AircraftParameters()
	if SGES_mirror == 1 and BeltLoaderFwdPosition > 5 then SGES_mirror = 0 print("[Ground Equipment " .. version_text_SGES .. "] =!= SGES has cancelled mirrored ground services read from the aircraft definition. Conditions are not met for that. =!=") end -- we need to forbid acess to mirrorring passengers when this is NOT suitable to mirror
	user_sges_tank_to_refuel = sges_tank_to_refuel


	FileName_Menu_position = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Menu_position.lua"
	function SGES_WriteToDisk()
		fileES = io.open(FileName_Menu_position, "w")
		fileES:write("float_wnd_saved_position_x = " .. float_wnd_saved_position_x)
		fileES:write("\nfloat_wnd_saved_position_y = " .. float_wnd_saved_position_y)
		fileES:close()
        float_wnd_live_position_x = nil -- to allow reloading from file
        float_wnd_live_position_y = nil
	end

	function SGES_RevertUI(groundservices_float_wnd, posx,  posy)
        posx = 100
        if SCREEN_HIGHT > 2* sges_menu_height then
            posy = SCREEN_HIGHT*0.5-sges_menu_height/2 - (100 * 2 * SGES_XPlane_user_interface_scale)
        else
            posy = SCREEN_HIGHT*0.5-sges_menu_height/2
        end
        float_wnd_saved_position_x = posx
        float_wnd_saved_position_y = posy
        float_wnd_set_position(groundservices_float_wnd, posx,  posy)
        SGES_WriteToDisk()
	end

	--print("[Ground Equipment " .. version_text_SGES .. "] BeltLoaderFwdPosition " .. BeltLoaderFwdPosition)
	--print("[Ground Equipment " .. version_text_SGES .. "] " .. PLANE_ICAO)

	if UseXplaneDefaultObject == false then -- use some user objects
	 -- BUS OBJECT -------------------------------------------------------------
		Prefilled_BusObject_option1 = User_Custom_Prefilled_BusObject_option1
		Prefilled_BusObject_option2 = User_Custom_Prefilled_BusObject_option2
		Prefilled_BusObject_doublet = User_Custom_Prefilled_BusObject_doublet
		Prefilled_AlternativeBusObject = User_Custom_Prefilled_AlternativeBusObject
		--

		-- Fuel TRUCK -------------------------------------------------------------
		Prefilled_FuelObject_option1 = User_Custom_Prefilled_FuelObject_option1
		Prefilled_FuelObject_option2 = User_Custom_Prefilled_FuelObject_option2

		-- STAIRS -----------------------------------------------------------------
		Prefilled_StairsObject = User_Custom_Prefilled_StairsObject
		-- however when it's abig airliner and when it is used as the marshaller stairs, we must use our variant instead, which is higher than the LR maintenance stairs
		if BeltLoaderFwdPosition >= 14 then
			if file_exists(SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Stair_maintenance.obj") then
				print("[Ground Equipment " .. version_text_SGES .. "] Preparing custom marshalling stairs.")
				Prefilled_StairsObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Stair_maintenance.obj"
				User_Custom_Prefilled_StairsObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Stair_maintenance.obj"
			end
		end

		-- GPU --------------------------------------------------------------------
		Prefilled_GPUObject = User_Custom_Prefilled_GPUObject
		Prefilled_GA_GPUObject = User_Custom_Prefilled_GA_GPUObject

		-- CATERING ----------------------------------------------------------------
		Prefilled_CateringObject		 = User_Custom_Prefilled_CateringObject
		Prefilled_CateringHighPartObject = User_Custom_Prefilled_CateringHighPartObject
		Prefilled_CateringHighPart_GG_Object = User_Custom_Prefilled_CateringHighPart_GG_Object
		Prefilled_CateringHighPart_NR_Object = User_Custom_Prefilled_CateringHighPart_NR_Object
		Prefilled_CateringHighPart_MI_Object = User_Custom_Prefilled_CateringHighPart_MI_Object
		Prefilled_AlternativeCateringObject = User_Custom_Prefilled_AlternativeCateringObject

		-- REAR LEFT TRUCK ---------------------------------------------------------
		Prefilled_CleaningTruckObject = User_Custom_Prefilled_CleaningTruckObject

		-- CARGO HOLD LOADER ------------------------------------------------------
		Prefilled_BeltLoaderObject = User_Custom_Prefilled_BeltLoaderObject
		-- BAGAGE CARTS TRAIN ------------------------------------------------------
		Prefilled_2CartObject = User_Custom_Prefilled_2BaggageTrainObject
		Prefilled_5CartObject = User_Custom_Prefilled_5BaggageTrainObject

		-- CARGO FREIGHTER LOADER & TRAIN ------------------------------------------
		Prefilled_ULDLoaderObject = User_Custom_Prefilled_ULDLoaderObject
		Prefilled_ULDTrainObject  = User_Custom_Prefilled_ULDTrainObject
		Prefilled_CargoDeck_ULDLoaderObject = Prefilled_ULDLoaderObject

		if IsXPlane1211 then
			Prefilled_ULDLoaderObject = XPlane_Ramp_Equipment_directory .. "cargo_loader_ch70w.obj"
			Prefilled_CargoDeck_ULDLoaderObject = XPlane_Ramp_Equipment_directory .. "cargo_loader_ch70w_up.obj"
		end

		-- FOLLOW ME VEHICLE ------------------------------------------------------
		if BeltLoaderFwdPosition < 4 and (not string.match(PLANE_ICAO,"B46") and not string.match(PLANE_ICAO,"RJ") ) then
			-- for the smaller aircraft, use the smallest follow-me we provide
			Prefilled_FMObject = User_Custom_Prefilled_FMObject
		else
			if User_Custom_Prefilled_FMObject_2 == nil then User_Custom_Prefilled_FMObject_2 = User_Custom_Prefilled_FMObject end
			if User_Custom_Prefilled_FMObject_3 == nil then User_Custom_Prefilled_FMObject_3 = User_Custom_Prefilled_FMObject end
			-- two lines for safety if the user has a vehicle configuration file without 3 follow-me links
			-- then show randomly a follow-me vehicle :
			math.randomseed(os.time())
			randomView = math.random()
			if randomView > 0.40 then
				Prefilled_FMObject = User_Custom_Prefilled_FMObject_2 -- the yellow
			else
				Prefilled_FMObject = User_Custom_Prefilled_FMObject_3 -- the grey one
			end
		end

		-- FIRE DEP VEHICLE --------------------------------------------------------
		Prefilled_FireObject = User_Custom_Prefilled_FireObject
		Prefilled_AlternativeFireObject = User_Custom_Prefilled_AlternativeFireObject
		function XP12_Fire_VH()
			if IsXPlane1221 and UseXplane1214DefaultObject then
				Prefilled_FireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_2.obj" -- red
				Prefilled_AlternativeFireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_1.obj" -- yellow
				if IsPassengerPlane == 0 then -- for cargo airplanes, add the deployable hose
					Prefilled_FireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_2_hret.obj" -- red
					Prefilled_AlternativeFireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_1_hret.obj" -- yellow
				end
				Prefilled_FireObject_lights = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "Fire/Striker_lights.obj"
				Prefilled_AlternativeFireObject_lights = Prefilled_FireObject_lights
			else
				Prefilled_FireObject = User_Custom_Prefilled_FireObject
				Prefilled_AlternativeFireObject = User_Custom_Prefilled_AlternativeFireObject
			end
			if show_FireVehicleAhead then Prefilled_FireObject = User_Custom_Prefilled_AlternativeFireObject end
		end
		XP12_Fire_VH()

		-- PRM CAR --------------------------------------------------------------
		Prefilled_PRM_carObject = User_Custom_Prefilled_PRM_carObject

		-- HOT START CHALLENGER 650 DEICING VEHICLE ----------------------------
		Prefilled_DeiceObject =  User_Custom_Prefilled_DeiceObject -- can be "nil"
		Prefilled_DeiceObject2 =  User_Custom_Prefilled_DeiceObject -- can be "nil"

		-- PEOPLE ------------------------------------------------------------------
		Prefilled_PeopleObject4 = User_Custom_Prefilled_PeopleObject4
		Prefilled_PeopleObject3 = User_Custom_Prefilled_PeopleObject3
		Prefilled_PeopleObject2 = User_Custom_Prefilled_PeopleObject2
		Prefilled_PeopleObject1 = User_Custom_Prefilled_PeopleObject1
		Prefilled_GenericDriverObject = User_Custom_Prefilled_PeopleObject5
		Prefilled_GenericDriverObject_anim = 	User_Custom_Prefilled_PeopleObject6


		function Load_Cami_de_Bellis_Objects()
			if not string.match(Prefilled_CleaningTruckObject,"lsu") then
				if Cami_de_Bellis_authorized == nil then Cami_de_Bellis_authorized = true end

				if Cami_de_Bellis_Directory ~= nil and Cami_de_Bellis_authorized and not file_exists(SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/pilots/peeps_pilots_P2-goingup.obj") then
					print("[Ground Equipment " .. version_text_SGES .. "] Problem with Cami de Bellis library path in SGES " .. Prefilled_PeopleObject4 .. "\nReverting to MisterX People. An immediate solution is to deactivate the use of the CDB-LIbrary in SGES options.")
					Cami_de_Bellis_authorized = false
				end

				if Cami_de_Bellis_Directory ~= nil and Cami_de_Bellis_authorized and file_exists(SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/pilots/peeps_pilots_P2-goingup.obj") then

					-- test if no error

					Prefilled_PeopleObject4 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/pilots/peeps_pilots_P2-goingup.obj" -- Pilot
					--~ print("[Ground Equipment " .. version_text_SGES .. "]  Loading Cami de Bellis people in SGES " .. Prefilled_PeopleObject4)
					Prefilled_PeopleObject3 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/airMarshall/peeps_ramp_agentM3.obj" -- Cleaner
					if BeltLoaderFwdPosition < 5 or PLANE_ICAO == "E19L"  then
						Prefilled_PeopleObject2 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/airMarshall/peeps_ramp_agentF2.obj" -- agent near the fuselage door
					else
						Prefilled_PeopleObject2 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/AA_peeps/AA_peepsF2.obj" -- agent near the fuselage door
					end
					Prefilled_PeopleObject1 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/airMarshall/peeps_AirMarshallM2.obj" -- Air Marshall
					-- military handler
					--~ Prefilled_GenericDriverObject = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/airMarshall/peeps_AirMarshallM1.obj"
					Prefilled_Ponev =  SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/Militare_Peeps/peeps_militareF1.obj"


					if Transporting_Jetsetpeople ~= nil and Transporting_Jetsetpeople and outsideAirTemp > 10 and sges_big_airport ~= nil and not sges_big_airport then
						Prefilled_PeopleObject3 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Flora_Fauna/Birds_pets/fauna_dog5.obj" -- Cleaner
					end

					if SGES_BushMode then
						Prefilled_PeopleObject3 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/polynesian/polynesian/polynesian_peeps_airstaff_vigili.obj" -- Cleaner
						Prefilled_PeopleObject2 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/polynesian/polynesian/aitutaki3_peeps_F4.obj" -- agent near the fuselage door
						Prefilled_PeopleObject4 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/polynesian/polynesian/polynesian_passF1.obj" -- Pilot
					end

					if Transporting_Jetsetpeople ~= nil and Transporting_Jetsetpeople and outsideAirTemp >= 27 and SGES_BushMode and sges_big_airport ~= nil and not sges_big_airport then
						Prefilled_PeopleObject2 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/beach/peeps_beachF13.obj" -- agent near the fuselage door
						Prefilled_PeopleObject4 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/beach/peeps_beachM2.obj" -- Pilot
					end


					if GUImilitary_default_sges or GUImilitary_sges then
						--~ print("military objects CDB-Library")
						Prefilled_PeopleObject3 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/Militare_Peeps/peeps_militareF1.obj" -- Cleaner
						Prefilled_PeopleObject2 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/Militare_Peeps/peeps_militareM18.obj" -- agent near the fuselage door
						Prefilled_PeopleObject4 = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/Militare_Peeps/peeps_rampAgentF1.obj" -- Pilot
						Prefilled_GenericDriverObject = SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/Militare_Peeps/peeps_rampAgentM1.obj" -- Push Back driver
					else
						Prefilled_GenericDriverObject = User_Custom_Prefilled_PeopleObject5
					end
				else
					Prefilled_PeopleObject4 = User_Custom_Prefilled_PeopleObject4
					Prefilled_PeopleObject3 = User_Custom_Prefilled_PeopleObject3
					Prefilled_PeopleObject2 = User_Custom_Prefilled_PeopleObject2
					Prefilled_PeopleObject1 = User_Custom_Prefilled_PeopleObject1
					Prefilled_GenericDriverObject = User_Custom_Prefilled_PeopleObject5
					Prefilled_Ponev = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/3d_marshaller_animated/Ponev.obj"
				end
			end
		end


		-- SMALL SHIP AT SEA -------------------------------------------------------
		Prefilled_SmallShipObject = User_Custom_Prefilled_SmallShipObject

		-- LARGE SHIP AT SEA ----------------------------------------------------------
		Prefilled_LargeShipObject = User_Custom_Prefilled_LargeShipObject

		Prefilled_CanoeObject = User_Custom_Prefilled_CanoeObject

	end


	-- ||||||||||||||||| Set the Belt Loader corrective factor ||||||||||||||||||||||||



	-- -----------------------------------------------------------------------------












	--                  USER ACCESS NOT REQUIRED BELOW THIS LIMIT











	-- INITIALISATION OF REQUIRED OBJECTS ------------------------------------------

	--~ XPlane_objects_directory =          SCRIPT_DIRECTORY .. "../../../default scenery/sim objects/apt_vehicles/" -- do not edit
	--~ XPlane_Ramp_Equipment_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Ramp_Equipment/" -- do not edit


	if IsXPlane12 then
		XPlane_objects_directory =          SCRIPT_DIRECTORY .. "../../../default scenery/sim objects/apt_vehicles/" -- do not edit
	end
	-- never edit that please :

		-- LAMINAR BUS (XP12.1.2)
	if IsXPlane1212 then
		Dayonly_BusObject_option =       XPlane_Ramp_Equipment_directory  .. "pax_bus_1.obj" -- not lighted at night
		--~ Dayonly_BusObject_option =       XPlane_Ramp_Equipment_directory  .. "pax_bus_2.obj" -- PROTERRA : The company filed for Chapter 11 bankruptcy in August 2023
	end
		-- LAMINAR objects (XP12.1.4)
	if IsXPlane1214 then
		-- not lighted at night, we will use it day only !
		-- we will keep our lighted objects at night.
		Dayonly_airsideops_pickup_white =       XPlane12_Common_Vehicules_directory  .. "airsideops_pickup_04.obj"
		Dayonly_airsideops_SUV_white =       	XPlane12_Common_Vehicules_directory  .. "airsideops_vw2_04.obj"
		Dayonly_airsideops_van_white =       	XPlane12_Common_Vehicules_directory  .. "airsideops_vw_04.obj"
		Dayonly_airsideops_pickup_yellow =      XPlane12_Common_Vehicules_directory  .. "airsideops_pickup_03.obj"
		Dayonly_airsideops_SUV_yellow =     	XPlane12_Common_Vehicules_directory  .. "airsideops_vw2_03.obj"
		Dayonly_airsideops_van_yellow =       	XPlane12_Common_Vehicules_directory  .. "airsideops_vw_03.obj"
		Dayonly_airsideops_pickup_checkerboard = XPlane12_Common_Vehicules_directory  .. "airsideops_pickup_01.obj"
		Dayonly_airsideops_SUV_checkerboard =   XPlane12_Common_Vehicules_directory  .. "airsideops_vw2_01.obj"
		Dayonly_airsideops_van_checkerboard =   XPlane12_Common_Vehicules_directory  .. "airsideops_vw_01.obj"

		Dayonly_airsideops_Ambulance_yellow =   XPlane12_Common_Vehicules_directory  .. "ambulance_us_03.obj"

		Dayonly_truck_flatbed_01 =       		XPlane12_Common_Vehicules_directory  .. "truck_flatbed_01.obj"
		Dayonly_truck_tanker_01 =       		XPlane12_Common_Vehicules_directory  .. "truck_tanker_01.obj"
		Dayonly_deicing_truck_01 =       		XPlane12_Common_Vehicules_directory  .. "../../snow_equipment/aircraft_deicing_truck_1.obj"
	end


	--local XPlane_objects_directory = SCRIPT_DIRECTORY .. "../../../default scenery/sim objects/apt_vehicles/" -- do not edit
	--local XPlane_Ramp_Equipment_directory  =  SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Ramp_Equipment/" -- do not edit
	if Prefilled_FMObject == nil then
		Prefilled_BusObject_option1 =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_01.obj"
		Prefilled_BusObject_option2 =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_02.obj"
		Prefilled_BusObject_doublet =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_02.obj"
		Prefilled_FuelObject_option1 =      XPlane_objects_directory   .. "fuel/fuelHydDisp_truck.obj"
		Prefilled_FuelObject_option2 =      XPlane_objects_directory   .. "fuel/fuelHydDisp_truck.obj"
		Prefilled_StairsObject =            XPlane_Ramp_Equipment_directory .. "Stair_Maint_1.obj"
		Prefilled_GPUObject =               XPlane_Ramp_Equipment_directory   .. "GPU_1.obj"
		Prefilled_GA_GPUObject = 			XPlane_Ramp_Equipment_directory   .. "GPU_2.obj"
		Prefilled_CateringObject =          XPlane_Ramp_Equipment_directory   .. "catering_truck.obj"
		Prefilled_CateringHighPartObject =	XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
		Prefilled_CateringHighPart_GG_Object = Prefilled_CateringHighPartObject
		Prefilled_CateringHighPart_NR_Object = Prefilled_CateringHighPartObject
		Prefilled_CateringHighPart_MI_Object = Prefilled_CateringHighPartObject
		Prefilled_CleaningTruckObject =     XPlane_Ramp_Equipment_directory   .. "XPlane_objects_directory"
		Prefilled_AlternativeCateringObject = XPlane_Ramp_Equipment_directory   .. "crew_car.obj"
		Prefilled_FMObject =                XPlane_Ramp_Equipment_directory   .. "crew_car.obj"
		PRM_carObject = Prefilled_FMObject
		Prefilled_BeltLoaderObject =        XPlane_Ramp_Equipment_directory   .. "Belt_Loader.obj"
		Prefilled_2CartObject =				XPlane_Ramp_Equipment_directory   .. "Lugg_Train_Str2.obj" -- baggage cart XP11
		Prefilled_5CartObject = 			XPlane_Ramp_Equipment_directory   .. "Lugg_Train_Str5.obj" -- baggage cart
		if IsXPlane12 then -- 2024 April
			Prefilled_2CartObject = 			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str2.obj" -- baggage cart XP12
			Prefilled_5CartObject = 			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str4.obj" -- baggage cart
		end
		--~ Prefilled_ULDLoaderObject =         XPlane_Ramp_Equipment_directory   .. "Cargo_Loader_1.obj" -- doesn't work very well after 2023 at least
		Prefilled_ULDLoaderObject = 		SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/Generic.obj"-- force Mister X
		Prefilled_CargoDeck_ULDLoaderObject = Prefilled_ULDLoaderObject
		Prefilled_ULDTrainObject =			XPlane_Ramp_Equipment_directory   .. "Lugg_Train_Str2.obj" -- baggage cart
		Prefilled_AlternativeBusObject =    XPlane_Ramp_Equipment_directory   .. "Cargo_Container_6.obj"
		Prefilled_FireObject =              XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars/dynamic/police_car_var1.obj"
		Prefilled_AlternativeFireObject =   XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars/dynamic/police_car_var1.obj"
		Prefilled_PeopleObject1 =           XPlane_Ramp_Equipment_directory   .. "Towbar_1.obj"
		if IsXPlane1209 then
			Prefilled_PeopleObject1 = 		XPlane_Ramp_Equipment_directory   .. "towbar_10ft_1.obj"
		end
		Prefilled_PeopleObject2 =           XPlane_Ramp_Equipment_directory   .. "Chocks_1.obj"
		Prefilled_PeopleObject3 =           XPlane_Ramp_Equipment_directory   .. "Chocks_2.obj"
		Prefilled_PeopleObject4 =           XPlane_Ramp_Equipment_directory   .. "Chocks_1.obj"
		Prefilled_GenericDriverObject = 	Prefilled_PeopleObject2
		Prefilled_GenericDriverObject_anim = 	Prefilled_PeopleObject2
		Prefilled_PassengerMilObject =		Prefilled_PeopleObject2
		Prefilled_Passenger1Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger2Object = 		Prefilled_PeopleObject3
		Prefilled_Passenger3Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger4Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger5Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger6Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger7Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger8Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger9Object = 		Prefilled_PeopleObject3
		Prefilled_Passenger10Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger11Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger12Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger13Object = 		Prefilled_PeopleObject2
		Prefilled_Passenger14Object = 		Prefilled_PeopleObject2
		Prefilled_SmallShipObject =         XPlane_objects_directory   .. "../dynamic/SailBoat.obj"
		Prefilled_LargeShipObject =         XPlane_objects_directory   .. "../dynamic/Perry.obj"
		if IsXPlane12 then
			Prefilled_BusObject_option1 =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_01.obj"
			Prefilled_BusObject_option2 =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_02.obj"
			Prefilled_BusObject_doublet =       XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_02.obj"
			Prefilled_FuelObject_option1 =      XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/Fuel_Truck_Large.obj"
			Prefilled_FuelObject_option2 =      XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj"
			Prefilled_CateringObject =          XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/catering_truck.obj"
			Prefilled_CleaningTruckObject =     XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_mercedes_C2.obj"
			Prefilled_LargeShipObject =         XPlane_objects_directory   .. "../ships/parts/BulkCarrier_342B_BaseModel.obj"
			Prefilled_SmallShipObject =         XPlane_objects_directory   .. "../ships/Sail_1500_02.obj"
			-- crew car was moved :
			Prefilled_AlternativeCateringObject = XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/crew_car.obj"
			Prefilled_FMObject =                XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/crew_car.obj"
			Prefilled_PRM_carObject = Prefilled_FMObject
		end
		Prefilled_CanoeObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Canot.obj"
	end




	----------------------------------------------------------------------------
	-- non customisable objects :
	----------------------------------------------------------------------------

	Prefilled_TargetSelfPushbackObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/Airplane_model_aplaned.obj" -- Target
	--~ Prefilled_TargetMarkerObject =       XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj" -- Target for noseweel on stand TEMPO
	Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular_noticeable.obj" -- Target for noseweel on stand --IAS24
	Original_CleaningTruckObject = Prefilled_CleaningTruckObject
	Prefilled_Mil_Van =  			SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/Cleaning/Van_Mil.obj"
	if IsXPlane12 then
		Prefilled_XP12_LargeShip_1 =         XPlane_objects_directory   .. "../ships/parts/BulkCarrier_342B_BaseModel.obj"
		Prefilled_XP12_LargeShip_2 =         XPlane_objects_directory   .. "../ships/parts/BulkCarrier_190C_BaseModel.obj"
		Prefilled_XP12_LargeShip_3 =         XPlane_objects_directory   .. "../ships/parts/OilTanker_250A_BaseModel.obj"
		Prefilled_XP12_LargeShip_4 =         Prefilled_LargeShipObject
		Prefilled_XP12Carrier =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_Hull.obj"
		Prefilled_XP12CarrierP2 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_Deck.obj"
		Prefilled_XP12CarrierP3 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_Island.obj"
		Prefilled_XP12CarrierP4 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_HangarPavement.obj"
		Prefilled_XP12CarrierP5 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_Bridge.obj"
		Prefilled_XP12CarrierP6 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_Glass.obj"
		--Prefilled_XP12CarrierP7 =         	 SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Landable_area.obj"
		Prefilled_XP12CarrierP7 =         	 XPlane_objects_directory   .. "../dynamic/ford_carrier_parts/Gerald_R_Ford_SmallDetails.obj"
		Prefilled_XP12Frigate =         	 XPlane_objects_directory   .. "../dynamic/Perry.obj"

		Prefilled_XP12Helicopter =         	 XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"
	end
	Prefilled_CartObject =		Prefilled_2CartObject
	Prefilled_LD3CartObject	=	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/LD3_Train.obj"
	Prefilled_LightObject = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Empty.obj" -- [IMPORTANT !] used as alternative catering for small acft !!
	Prefilled_CockpitLightObject = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/CockpitLight.obj" -- [IMPORTANT !] used as alternative catering for small acft !!
	Prefilled_LightObject_height = 0.5
	Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "Towbar_1.obj" --  was yellow
	if IsXPlane1209 then
		math.randomseed(os.time())
		randomView = math.random()
		if PLANE_ICAO == "A320" or PLANE_ICAO == "A20N" then -- just for fun
			if randomView > 0.7 then
				Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "towbar_15ft_3.obj" -- Blue
			elseif randomView > 0.4 then
				Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "towbar_15ft_1.obj" -- White
			else
				Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "towbar_15ft_2.obj" -- Yellow
			end

		else
			if randomView > 0.65 then
				Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "towbar_15ft_1.obj" -- White
			else
				Prefilled_PushBackObject = 	XPlane_Ramp_Equipment_directory   .. "towbar_15ft_2.obj" -- Yellow
			end
		end
	end
	PushBackBar = Prefilled_PushBackObject
	Prefilled_PushBack1Object = XPlane_Ramp_Equipment_directory   .. "Tow_Tractor_2.obj"
	Prefilled_ForkliftObject = 	SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Euro_Airports/Vehicles/Forklifts/Forklift_DFG430_red_barrel_up.obj"
	Prefilled_MilForkliftObject = SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Euro_Airports/Vehicles/Forklifts/Forklift_DFG430_green_bags_up.obj"
	Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround.obj"
	if IsXPlane12 then
		Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12.obj"
	end
	Prefilled_ArrestorNet = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/NetBarrier.obj"
	Prefilled_ArrestorCable = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/ArrestorCable.obj"
	Prefilled_EMAS = 			SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/EMAS.obj"
	Prefilled_ASU_ACU = 		SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/ASU_ACU.obj"
	Prefilled_StopSignObject =  XPlane_Ramp_Equipment_directory   .. "../Euro_Airports/Objects/Traffic_Signs/Germany/sign_stop.obj" -- Target for noseweel on stand
	Prefilled_StopSignArms =  XPlane_Ramp_Equipment_directory   .. "../Euro_Airports/Objects/Traffic_Signs/Germany/sign_stop.obj" -- Target for noseweel on stand
	Prefilled_StopSignFixedObject =  XPlane_Ramp_Equipment_directory   .. "../Euro_Airports/Objects/Traffic_Signs/Germany/sign_stop.obj" -- Target for noseweel on stand
	Prefilled_Ponev = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/3d_marshaller_animated/Ponev.obj"
	if Prefilled_DeiceObject == nil then
		-- DEICING VEHICLE --------------------------------------------------------
		Prefilled_DeiceObject =  SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/De_Icing_Trucks/DeicingTruck_mod.obj" -- Deicing truck
		Prefilled_DeiceObject2 = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/De_Icing_Trucks/DeicingTruck_mod.obj" -- Deicing truck
	end
    if UseXplaneDefaultObject == false then
		-- PRM ---------------------------------------------------------------------
		Prefilled_PRMHighPartObject 	= SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "PRM/Ambulift_high_part.obj"
	end
	-- for a small aircraft, the custom object PRM LOADER is replaced by a small vehicle :
	if  UseXplaneDefaultObject == false and BeltLoaderFwdPosition < 2.5 then
		-- PRM ---------------------------------------------------------------------
		Prefilled_CateringObject =      Prefilled_PRM_carObject
		--~ FollowMe_passat_white
		Prefilled_PRMHighPartObject 	= XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
	elseif  UseXplaneDefaultObject == false and (PLANE_ICAO == "GLF650ER" or PLANE_ICAO == "DH8D" or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L" or string.match(PLANE_ICAO,"AT4") or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)")) then
		-- PRM ---------------------------------------------------------------------
		Prefilled_CateringObject =      Prefilled_PRM_carObject
		Prefilled_PRMHighPartObject 	= XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
	end

	----------------------------------------------------------------------------
	Prefilled_Peugeot308_grey_Object	=	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/308_XPJavelin2.obj"
	Prefilled_Peugeot308_black_Object	=	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/308_XPJavelin3.obj"
	Prefilled_Peugeot308_police_Object	=	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/308_XPJavelin4.obj"

	Native_PushBack_Tug 	= SCRIPT_DIRECTORY   ..  "../../../default scenery/airport scenery/Dynamic_Vehicles/Tug_GT110.obj" --X-Plane stuff
	Prefilled_ULDObject 	= SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/ULD.obj" -- to be updated in load_ULD()

	-- traffic cones have changef in XP12.03

	Legacy_Cones_installed = false
	XP1203_Cones_installed = false
	Legacy_Cones_installed = file_exists(XPlane_Ramp_Equipment_directory   .. "Traffic_Cone_1.obj")
	XP1203_Cones_installed = file_exists(XPlane12_Common_Equipment_directory    .. "traffic_cone_2.obj")
	Bollard_installed = file_exists(XPlane12_Common_Equipment_directory    .. "traffic_pole_1.obj")
	if Legacy_Cones_installed then
		Prefilled_ConeObject = XPlane_Ramp_Equipment_directory   .. "Traffic_Cone_1.obj"
	elseif XP1203_Cones_installed then
		Prefilled_ConeObject = XPlane12_Common_Equipment_directory    .. "traffic_cone_2.obj"
	else
		Prefilled_ConeObject = XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
	end

	if Bollard_installed then
		XP1203_Cone_3_installed = file_exists(XPlane12_Common_Equipment_directory    .. "traffic_cone_3.obj")
		if BeltLoaderFwdPosition < 2 then  --  8th march 2024
			Prefilled_BollardObject = XPlane12_Common_Equipment_directory    .. "traffic_cone_1.obj" -- prefered the more visble Lübeck conus when avail.
		elseif BeltLoaderFwdPosition >= 6 and XP1203_Cone_3_installed then  --  8th march 2024
			Prefilled_BollardObject = XPlane12_Common_Equipment_directory    .. "traffic_cone_3.obj" -- prefered the more visble Lübeck conus when avail.
		else -- before 8 march 2024 only that
			Prefilled_BollardObject = XPlane12_Common_Equipment_directory   .. "traffic_pole_1.obj"
		end
	else
		Prefilled_BollardObject = Prefilled_ConeObject
	end
	-- 14th July 2023 cones with strips :
	Linked_cones = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/XPJ_conus.obj"



	if string.find(Prefilled_CargoDeck_ULDLoaderObject,"cargo_loader_ch70w") then
		CargoDeck_ULDLoaderPlateObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/ULD_plate.obj"
	end



	----------------------------------------------------------------------------
	-- SPECIAL PUSHBACK TRACTOR/HUMAN and special vehicles
	----------------------------------------------------------------------------

	-- Find if the buddy betterpushback is installed
	------------------------------------------------
	betterpushback_installed = false
	--~ function file_exists(name)
		--~ local f=io.open(name,"r")
		--~ if f~=nil then io.close(f) return true else return false end
	--~ end
	--~ betterpushback_truck = SCRIPT_DIRECTORY .. "../../BetterPushback/objects/tugs/AST-3F.tug/AST-3F.obj"
	--~ betterpushback_installed = file_exists(betterpushback_truck)
	--~ if betterpushback_installed then
		--~ Prefilled_PushBack1Object = betterpushback_truck
	--~ end
	 --~ function SGESCopyFile(old_path, new_path)
		--~ print("Ground equipment : copy " .. old_path)
		--~ local old_file = io.open(old_path, "rb")
		--~ local new_file = io.open(new_path, "wb")
		--~ local old_file_sz, new_file_sz = 0, 0
		--~ if not old_file or not new_file then
			--~ print("Ground equipment : didn't copy " .. old_path)
			--~ return false
		--~ end
		--~ while true do
			--~ local block = old_file:read(2^17)
			--~ if not block then
			  --~ old_file_sz = old_file:seek( "end" )
			  --~ break
			--~ end
			--~ new_file:write(block)
		--~ end
		--~ old_file:close()
		--~ new_file_sz = new_file:seek( "end" )
		--~ new_file:close()
		--~ print("Ground equipment : copied " .. new_path)
		--~ return new_file_sz == old_file_sz
	--~ end
	--~ if not file_exists(SCRIPT_DIRECTORY .. "../../BetterPushback/objects/tugs/AST-3F.tug/AST-1X_tex.png") then
		--~ SGESCopyFile(SCRIPT_DIRECTORY .. "../../BetterPushback/objects/tugs/AST-3F.tug/liveries/generic.livery/AST-1X_tex.png", SCRIPT_DIRECTORY .. "../../BetterPushback/objects/tugs/AST-3F.tug/AST-1X_tex.png")
	--~ end

	---------------------------

	-- /////////////////////////////////////////// --
	----------------------------------------------------------------------------
	-- Special FlightFactor 777 V2 objects :
	----------------------------------------------------------------------------
	function load_special_B777v2_objects(test_777v2_a)
		--~ if test_777v2_a and PLANE_ICAO == "B772" and string.find(SGES_Author,"FlightFactor") then
		if test_777v2_a then --and PLANE_ICAO == "B772" and string.find(SGES_Author,"FlightFactor") then
			print("[Ground Equipment " .. version_text_SGES .. "] Loading STS/FF objects found in the Flight Factor Boeing 777 folder.")
			if BeltLoaderFwdPosition >= 7 then
				Prefilled_CateringObject = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/cater.obj"
				if XPLMFindDataRef("1-sim/anim/service/caterigtrucklift") ~= nil then
					if (PLANE_ICAO == "B77L" or PLANE_ICAO == "B772" or PLANE_ICAO == "B773" or PLANE_ICAO == "B77W") and string.find(SGES_Author,"FlightFactor") then set("1-sim/anim/service/caterigtrucklift",1) end
				else
					define_shared_DataRef("1-sim/anim/service/caterigtrucklift", "Float")
					set("1-sim/anim/service/caterigtrucklift",1)
					print("[Ground Equipment " .. version_text_SGES .. "] The dataref 1-sim/anim/service/caterigtrucklift was not found, so I created it on the fly.")
				end
				Prefilled_CateringHighPartObject = 	Prefilled_LightObject
				Prefilled_CateringHighPart_GG_Object = Prefilled_LightObject
				Prefilled_CateringHighPart_NR_Object = Prefilled_LightObject
				Prefilled_CateringHighPart_MI_Object = Prefilled_LightObject
				Prefilled_PRMHighPartObject	=		Prefilled_LightObject
			end
			--~ Prefilled_BusObject_option2 = 		SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/bus.obj"
			Prefilled_FuelObject_option1 = 		SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/fuelL.obj"
			Prefilled_FuelObject_option2 = 		SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/fuelL.obj"
			Prefilled_BollardObject = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/workers/cone.obj"
			Prefilled_PeopleObject1 = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/workers/worker2.obj"
			Prefilled_PeopleObject2 = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/workers/worker6.obj"
			Prefilled_PeopleObject3 = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/workers/worker3.obj"
			Prefilled_PeopleObject4 = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/workers/worker2.obj"
			Prefilled_CleaningTruckObject = 	SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/lsu.obj"
				if XPLMFindDataRef("1-sim/anim/service/lavatoryservicelift") ~= nil then
					if (PLANE_ICAO == "B77L" or PLANE_ICAO == "B772" or PLANE_ICAO == "B773" or PLANE_ICAO == "B77W") and string.find(SGES_Author,"FlightFactor") then set("1-sim/anim/service/lavatoryservicelift",0.9) end
				else
					define_shared_DataRef("1-sim/anim/service/lavatoryservicelift", "Float")
					set("1-sim/anim/service/caterigtrucklift",1)
					print("[Ground Equipment " .. version_text_SGES .. "] The dataref 1-sim/anim/service/lavatoryservicelift was not found, so I created it on the fly.")
				end
			 Original_CleaningTruckObject = Prefilled_CleaningTruckObject
			if (PLANE_ICAO == "B77L" or PLANE_ICAO == "B772" or PLANE_ICAO == "B773" or PLANE_ICAO == "B77W") and string.find(SGES_Author,"FlightFactor") then
				Prefilled_PushBack1Object = 		Prefilled_LightObject
				Prefilled_PushBackObject = 			SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/Tug2.obj"
			end
		end
	end

	function Reuse_special_B777v2_Cargo(option)

		if FFSTS_777v2_Directory ~= nil and file_exists(SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/cLoader.obj") then
			-- only when the B742 in use is a crago variant !
			-- only when the freighter variant is installed of the 777 v2 by FF/STS
			-- change the SGES main deck cargo loader for a FF/STS cargo loader which can reach the 747F deck !
			Prefilled_CargoDeck_ULDLoaderObject = SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/cLoader.obj"
			if option == nil then
				Prefilled_ForkliftObject = Prefilled_CargoDeck_ULDLoaderObject
			end
			-- You can create your own DataRefs to share them with other plugins
			-- A string must be created as a "Data" type
			-- When the FF/STS 77 is not loaded, we need to create the dataref !
			--~ mdlmainliftcargo = create_dataref_table("1-sim/anim/service/mdlmainliftcargo", "FloatArray")
			--~ mdlmainliftcargo[0] = 0.9
			define_shared_DataRef("1-sim/anim/service/mdlmainliftcargo", "Float")
			print("[Ground Equipment " .. version_text_SGES .. "] I created the dataref 1-sim/anim/service/mdlmainliftcargo on the fly.")
			set("1-sim/anim/service/mdlmainliftcargo",0.92)
			define_shared_DataRef("1-sim/anim/service/mdlfrontliftcargo", "Float")
			set("1-sim/anim/service/mdlfrontliftcargo",0.90)
			CargoDeck_ULDLoaderObject = "highly_high_variant"
			reuse_lateral_factor = 1.7

		elseif FFSTS_777v2_Directory == nil and TolissWB_Directory ~= nil and file_exists(SCRIPT_DIRECTORY .. TolissWB_Directory .. "/objects/GroundServices/ContainerLoader.obj") then
			-- change the SGES main deck cargo loader for a ToLiss cargo loader which can reach the 747F deck !
			Prefilled_CargoDeck_ULDLoaderObject = SCRIPT_DIRECTORY .. TolissWB_Directory .. "/objects/GroundServices/ContainerLoader.obj"
			if option == nil then -- the input parameter can be used to prevent the change of the forklift into a nose loader (for B747 only)
				Prefilled_ForkliftObject = Prefilled_CargoDeck_ULDLoaderObject
			end
			if XPLMFindDataRef("toliss/anim/container/rearLift") == nil then define_shared_DataRef("toliss/anim/container/rearLift", "Float") end
			print("[Ground Equipment " .. version_text_SGES .. "] I created the dataref toliss/anim/container/rearLift on the fly.")
			set("toliss/anim/container/rearLift",0.92)
			if XPLMFindDataRef("toliss/anim/container/forwardLift") == nil then define_shared_DataRef("toliss/anim/container/forwardLift", "Float") end
			set("toliss/anim/container/forwardLift",0.90)
			CargoDeck_ULDLoaderObject = "highly_high_variant_toliss"
			reuse_lateral_factor = 7.2

		end
	end

    
	----------------------------------------------------------------------------

	-- to allow X-Plane to toggle between bush mode or not, we save the current selection of objects


		Prefilled_BusObject_option1_civ =	Prefilled_BusObject_option1
		Prefilled_BusObject_option2_civ =	Prefilled_BusObject_option2
		Prefilled_ConeObject_civ 		=	Prefilled_ConeObject
		Prefilled_BollardObject_civ 	=	Prefilled_BollardObject
		Prefilled_CateringTruckObject_civ		=	Prefilled_CateringTruckObject
		Prefilled_CateringHighPartObject_civ 	=	Prefilled_CateringHighPartObject
		Prefilled_CateringHighPart_GG_Object_civ = Prefilled_CateringHighPart_GG_Object
		Prefilled_CateringHighPart_NR_Object_civ = Prefilled_CateringHighPart_NR_Object
		Prefilled_CateringHighPart_MI_Object_civ = Prefilled_CateringHighPart_MI_Object
		Prefilled_CleaningTruckObject_civ 		=	Prefilled_CleaningTruckObject
		Prefilled_PushBack1Object_civ 			=	Prefilled_PushBack1Object
		Prefilled_FuelObject_option1_civ 		=	Prefilled_FuelObject_option1
		Prefilled_FuelObject_option2_civ		=	Prefilled_FuelObject_option2
		Prefilled_StairsObject_civ 		=	Prefilled_StairsObject
		Prefilled_PeopleObject1_civ 	=	Prefilled_PeopleObject1
		Prefilled_PeopleObject3_civ 	=	Prefilled_PeopleObject3
		Prefilled_ForkliftObject_civ 	=	Prefilled_ForkliftObject

	function BushObjectsToggle(milStatus)
		if SGES_BushMode and IsXPlane12 then
			--print("[Ground Equipment " .. version_text_SGES .. "] is toggling ground bush objects")
			Prefilled_BusObject_option1 = XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/crew_car.obj"
			Prefilled_BusObject_option2 = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/WillysMB.obj"
			Prefilled_ConeObject = XPlane12_BushObjects_directory   .. "barrel_05.obj"
			Prefilled_BollardObject = XPlane12_BushObjects_directory   .. "barrel_open_05.obj"
			Prefilled_CateringTruckObject = XPlane12_BushObjects_directory   .. "clut_small_5x2_06.obj"
			Prefilled_CateringHighPartObject = Prefilled_LightObject
			Prefilled_CateringHighPart_GG_Object = Prefilled_CateringHighPartObject
			Prefilled_CateringHighPart_NR_Object = Prefilled_CateringHighPartObject
			Prefilled_CateringHighPart_MI_Object = Prefilled_CateringHighPartObject
			Prefilled_CleaningTruckObject = XPlane12_BushObjects_directory   .. "DkGrpMed1.obj"
			Prefilled_PushBack1Object = XPlane12_ford_carrier_accessories_directory .. "Hyster60_Forklift_Loaded.obj"
			Prefilled_FuelObject_option1 = XPlane_Ramp_Equipment_directory .. "../Dynamic_vehicles/Fuel_Truck_Small.obj"
			Prefilled_FuelObject_option2 = XPlane_Ramp_Equipment_directory .. "../Dynamic_vehicles/Fuel_Truck_Small.obj"
			Prefilled_StairsObject = XPlane12_BushObjects_directory   .. "tennis_judge_01.obj"
			Prefilled_PeopleObject1 =   XPlane12_BushObjects_directory   .. "barrel_open_06.obj"
			Prefilled_PeopleObject3 =   XPlane12_BushObjects_directory   .. "goods_various_02.obj"
			Prefilled_ForkliftObject = 	SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Euro_Airports/Vehicles/Forklifts/Forklift_DFG430_yellow_barrel_up.obj"
			if PLANE_ICAO == "DC3" or PLANE_ICAO == "C47" then
				--~ Prefilled_StairsObject =            XPlane_objects_directory .. "../../1000 autogen/global_objects/objects/goods_various_02.obj"
				--~ targetDoorX_alternate = 1.07 targetDoorZ_alternate = -11.95 targetDoorH_alternate = 69
				Prefilled_StairsObject =            XPlane_objects_directory .. "../../airport scenery/Common_Elements/Misc_Buildings/entrance_stairs_3a.obj"
				targetDoorX_alternate = 0.4 targetDoorZ_alternate = -11.7 targetDoorH_alternate = -22
			end
		else
			Prefilled_BusObject_option1 = Prefilled_BusObject_option1_civ
			Prefilled_BusObject_option2 = Prefilled_BusObject_option2_civ
			Prefilled_ConeObject  = Prefilled_ConeObject_civ
			Prefilled_BollardObject = Prefilled_BollardObject_civ
			Prefilled_CateringTruckObject = Prefilled_CateringTruckObject_civ
			Prefilled_CateringHighPartObject = Prefilled_CateringHighPartObject_civ
			Prefilled_CateringHighPart_GG_Object = Prefilled_CateringHighPart_GG_Object_civ
			Prefilled_CateringHighPart_NR_Object = Prefilled_CateringHighPart_NR_Object_civ
			Prefilled_CateringHighPart_MI_Object = Prefilled_CateringHighPart_MI_Object_civ
			Prefilled_CleaningTruckObject = Prefilled_CleaningTruckObject_civ
			Prefilled_PushBack1Object = Prefilled_PushBack1Object_civ
			Prefilled_FuelObject_option1 = Prefilled_FuelObject_option1_civ
			--Prefilled_FuelObject_option2 = Prefilled_FuelObject_option2_civ -- in function
			Prefilled_StairsObject  = Prefilled_StairsObject_civ
			Prefilled_PeopleObject1 = Prefilled_PeopleObject1_civ
			Prefilled_PeopleObject3 = Prefilled_PeopleObject3_civ
			Prefilled_ForkliftObject = Prefilled_ForkliftObject_civ
			Prefilled_ForkliftObject = 	SCRIPT_DIRECTORY .. "../../../default scenery/airport scenery/Euro_Airports/Vehicles/Forklifts/Forklift_DFG430_yellow_barrel_up.obj"
			if PLANE_ICAO == "DC3" or PLANE_ICAO == "C47" then
				Prefilled_StairsObject =            XPlane_objects_directory .. "../../1000 autogen/global_objects/constructions/ramp_2_100cm.obj"
				targetDoorX_alternate = 8.2 targetDoorZ_alternate = -11.7 targetDoorH_alternate = 160
			end
		end
		if SGES_BushMode and IsXPlane12 and milStatus == 1 then
			print("[Ground Equipment " .. version_text_SGES .. "] is activating ground military objects in bush mode")
			Prefilled_StairsObject = XPlane12_ford_carrier_accessories_directory   .. "AS32A-35.obj"
			Prefilled_PeopleObject1 = XPlane12_ford_carrier_accessories_directory   .. "Nitrogen_Unit.obj"
			Prefilled_ConeObject = XPlane12_ford_carrier_accessories_directory   .. "Cartridge_Pallet.obj"
			--Prefilled_CateringHighPartObject = Prefilled_LightObject
			Prefilled_BollardObject = XPlane12_ford_carrier_accessories_directory   .. "GBU-38_Cart_Loaded.obj"
			Prefilled_PushBack1Object = XPlane12_ford_carrier_accessories_directory .. "Hyster60_Forklift_Loaded.obj"
			--Prefilled_FuelObject_option2 = XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj" --in function
		elseif SGES_BushMode and IsXPlane12 and milStatus == 0 then
			print("[Ground Equipment " .. version_text_SGES .. "] is deactivating ground military objects in bush mode")
		end
	end
	BushObjectsToggle(sges_military) -- once

	--Prefilled_PushBack1Object = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/all_named_lights.obj"
	----------------------------------------------------------------------------



	----------------------------------------------------------------------------
	-- INITIALISATION OF ALL WHAT IS REQUIRED
	----------------------------------------------------------------------------
	-- Dataref inits
	----------------------------------------------------------------------------



	if XPLMFindDataRef("AirbusFBW/Chocks") ~= nil and string.find(SGES_Author,"Kiwi") then
		IsToLiSs = true
	else
		IsToLiSs = false
		if not IsXPlane12 then
			Prefilled_ASU_ACU = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/ASU_ACU_generic.obj"
			Prefilled_ASU_duct = nil
		else
			Prefilled_ASU_ACU = User_Custom_Prefilled_ASUObject
			if randomView > 0.25 then
				Prefilled_ASU_duct = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/SGES_ASU_duct.obj"
			else
				Prefilled_ASU_duct = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/SGES_ASU_duct2.obj" -- full orange
			end
		end
	end

	Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
	BulkLoaderObject = Stored_Prefilled_BeltLoaderObject
	Stored_BulkLoaderObject = BulkLoaderObject

	print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " is loading datarefs. ==0==.")

    

	----------------------------------------------------------------------------
-- SGES own datarefs :
	define_shared_DataRef("sges/airstairs/light", "Float")
	set("sges/airstairs/light",1)
	define_shared_DataRef("sges/airstairs/hood", "Float")
	set("sges/airstairs/hood",1)

	----------------------------------------------------------------------------

	if XPLMFindDataRef("sim/graphics/scenery/sun_pitch_degrees") ~= nil then
		sges_sun_pitch 		= dataref_table("sim/graphics/scenery/sun_pitch_degrees")
		--~ print("Sun is " .. sges_sun_pitch[0] .. " degrees above the horizon.")
	end

	SGES_parking_position_cache = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/global_stand_coordinates.cache"
	SGES_parking_position_cache_CST = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/custom_scenery_stand_coordinates.temp"
	SGES_parking_position_cache_CS = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/custom_scenery_stand_coordinates.cache"

	SGES_runway_position_cache = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/global_runway_coordinates.cache"
	SGES_runway_position_cache_CS = SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/custom_scenery_runway_coordinates.cache"
	if IsXPlane12 then
		SGES_IsHelicopter = get("sim/aircraft2/metadata/is_helicopter")

		SGES_IsAirliner= get("sim/aircraft2/metadata/is_airliner")
		print("[Ground Equipment " .. version_text_SGES .. "] sim/aircraft2/metadata/is_helicopter = " .. SGES_IsHelicopter .. ".")
	end
	if SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 then
		SGES_Throttle = dataref_table("sim/flightmodel2/engines/propwash_mtr_sec") --Caution, SGES_Throttle is PROP WASH for an HELICOPTER !

		create_command("Simple_Ground_Equipment_and_Services/Services/Release_slung_load", "Hook or release the slung load (if avail.)", "if get('sim/aircraft/overflow/acf_jett_is_slung') == 1 then set('sim/aircraft/overflow/acf_jett_is_slung',0) else set('sim/aircraft/overflow/acf_jett_is_slung',1) end", "", "")
	else
		SGES_Throttle = dataref_table("sim/cockpit2/engine/actuators/throttle_ratio")
	end
	sges_gs_plane_x			= dataref_table("sim/flightmodel/position/local_x")
	sges_gs_plane_y 		= dataref_table("sim/flightmodel/position/local_y") -- meters !
	sges_gs_plane_y_agl 	= dataref_table("sim/flightmodel/position/y_agl")  -- Altitude above ground level in meter ! /!\
	sges_gs_plane_z 		= dataref_table("sim/flightmodel/position/local_z")
	sges_gs_gnd_spd 		= dataref_table("sim/flightmodel/position/groundspeed")   -- ground speed is in m/sec2
	sges_gs_plane_head 		= dataref_table("sim/flightmodel/position/psi")       -- this is the heading in local coordinate. Note heading in global is different
	sges_gs_ias_spd			= dataref_table("sim/flightmodel/position/indicated_airspeed")
	sges_EngineState 			= dataref_table("sim/flightmodel2/engines/N1_percent")
	sges_StarterState 			= dataref_table("sim/cockpit/engine/ignition_on")
	SGES_vvi_fpm_pilot 	= dataref_table("sim/cockpit2/gauges/indicators/vvi_fpm_pilot")
	sges_nosewheel 			= dataref_table("sim/flightmodel/misc/turnrate_noroll")
	sges_HookDown 				= dataref_table("sim/flightmodel2/misc/tailhook_deploy_ratio")
	targetDoorX 			= get("sim/aircraft/view/acf_door_x")
	targetDoorZ 			= get("sim/aircraft/view/acf_door_z")
	targetDoorAltitude 		= get("sim/aircraft/view/acf_door_y")
	SGES_is_glider 			= get("sim/aircraft2/metadata/is_glider")
	SGES_Author 			= get("sim/aircraft/view/acf_author")
	if XPLMFindDataRef("sim/cockpit/electrical/strobe_lights_on") ~= nil and XPLMFindDataRef("sim/cockpit/electrical/landing_lights_on") ~= nil then
		sges_strobe_lights_on		= dataref_table("sim/cockpit/electrical/strobe_lights_on")
		sges_landing_lights_on		= dataref_table("sim/cockpit/electrical/landing_lights_on")
	end


	--~ SGES_scenery_load 			= dataref_table("sim/graphics/scenery/async_scenery_load_in_progress")
	if XPLMFindDataRef("sim/time/local_date_days") then
		SGES_date_in_simulator = dataref_table("sim/time/local_date_days")
		--~ print("[Ground Equipment " .. version_text_SGES .. "] local_date_days " .. SGES_date_in_simulator[0])
	end
	SGES_local_time_in_simulator_hours = dataref_table("sim/cockpit2/clock_timer/local_time_hours")
	SGES_local_time_in_simulator_mins = dataref_table("sim/cockpit2/clock_timer/local_time_minutes")
	SGES_zulu_time_in_simulator_hours= dataref_table("sim/cockpit2/clock_timer/zulu_time_hours")
	SGES_aircraft_has_crashed= dataref_table("sim/flightmodel2/misc/has_crashed")


	--AircraftPath 			= get("sim/aircraft/view/acf_livery_path") -- this dataref is SLOW !

	 -- force Air-to-Air capabilities for a list of aircraft :
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Refuelable_Aircraft_list.lua")
	--~ if string.match(AIRCRAFT_PATH, "Tornado") or PLANE_ICAO == "A319" or PLANE_ICAO == "C17" or PLANE_ICAO == "C130" or PLANE_ICAO == "L100" or PLANE_ICAO == "M346" then -- force AAR capabilities
		--~ sges_ahr = 1
	--~ end
	if sges_ahr == 0 and (PLANE_ICAO ~= "C170" and PLANE_ICAO ~= "C172") and string.match(AIRCRAFT_PATH, "C-17") then
		sges_ahr = 1
	elseif sges_ahr == 0 then
		sges_ahr = get("sim/aircraft/overflow/acf_has_refuel")
	end


	if outsideAirTemp == nil 	then
		if IsXPlane12 then
			dataref("outsideAirTemp","sim/weather/aircraft/temperature_ambient_deg_c","readonly") -- °C
			sges_wind		 		= dataref_table("sim/weather/aircraft/wind_speed_kts")
				print("[Ground Equipment " .. version_text_SGES .. "] SGES chooses sim/weather/aircraft/temperature_ambient_deg_c (X-Plane 12 updated dataref).")
		else
			dataref("outsideAirTemp","sim/weather/temperature_ambient_c","readonly") -- °C
			sges_wind		 		= dataref_table("sim/weather/wind_speed_kt")
				print("[Ground Equipment " .. version_text_SGES .. "] SGES chooses sim/weather/temperature_ambient_c (X-Plane 11 legacy dataref).")
		end
	end
	if SGES_parkbrake == nil 		then dataref("SGES_parkbrake","sim/cockpit2/controls/parking_brake_ratio") end



	if SGES_XPlaneIsPaused == nil 	then dataref("SGES_XPlaneIsPaused","sim/time/paused","readonly") end
	if SGES_total_flight_time_sec == nil then dataref("SGES_total_flight_time_sec","sim/time/total_flight_time_sec","readonly") end
	-- gear - ground contact altitude datarefs : https://forums.x-plane.org/index.php?/forums/topic/276142-contact-points-altitude/#comment-2438424
	if IsXPlane12 and ref_to_default == nil 						then  dataref("ref_to_default","sim/flightmodel2/misc/cg_offset_z")
	elseif ref_to_default == nil 									then  dataref("ref_to_default","sim/flightmodel/misc/cgz_ref_to_default")  end
		-- "sim/flightmodel/misc/cgz_ref_to_default" is deprecated in XP12
	if SGES_Vertical_position_gear_strut_extended == nil			then SGES_Vertical_position_gear_strut_extended = dataref_table("sim/flightmodel/parts/tire_y_no_deflection") end
	if SGES_strut_compression == nil								then SGES_strut_compression = dataref_table("sim/flightmodel2/gear/tire_vertical_deflection_mtr") end

	--ALIA
	SGES_ELEC = dataref_table("sim/cockpit2/electrical/battery_on")

	--~ sges_WoW = dataref_table("sim/cockpit2/tcas/targets/position/weight_on_wheels")

	function delayed_loading_ships_datarefs()
		print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " looks for some required datarefs (wind direction and speed).")
		if IsXPlane12 and XPLMFindDataRef("sim/weather/aircraft/wind_now_direction_degt")  then
			if SGES_Sim_WindDir == nil then dataref("SGES_Sim_WindDir", "sim/weather/aircraft/wind_now_direction_degt","readonly") end
			if SGES_Sim_WindSpd == nil then SGES_Sim_WindSpd = dataref_table("sim/weather/aircraft/wind_speed_kts") end -- kts has a "s" in X-Plane 12
			print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " has loaded extra X-Plane 12 datarefs.")
		elseif XPLMFindDataRef("sim/weather/wind_speed_kt") then -- it's confirmed to be wind_speed_kt (without final s) in X-Plane 11
			if SGES_Sim_WindDir == nil then dataref("SGES_Sim_WindDir", "sim/weather/wind_direction_degt", "readonly") end
			if SGES_Sim_WindSpd == nil then SGES_Sim_WindSpd = dataref_table("sim/weather/wind_speed_kt") end
			print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " has loaded extra X-Plane 11 datarefs.")
		else
			print("[Ground Equipment " .. version_text_SGES .. "] ======== WARNING : CANNOT FIND the required datarefs ! ========")
			print(string.format("[Ground Equipment " .. version_text_SGES .. "] Debug Info: Modules directory = %s", MODULES_DIRECTORY))
			print("[Ground Equipment " .. version_text_SGES .. "] sim/version/xplane_internal_version " .. SGES_xplane_internal_version .. ".")
		end
	end

	print("[Ground Equipment " .. version_text_SGES .. "] Ground Equipment script " .. version_text_SGES .. " has loaded datarefs. ==0==")
	--print("[Ground Equipment " .. version_text_SGES .. "] Aircraft type is " .. PLANE_ICAO ..", provided by " .. AIRCRAFT_FILENAME .. ".")


	----------------------------------------------------------------------------
	-- Variables inits
	----------------------------------------------------------------------------
	-- |||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||
	--print("[Ground Equipment " .. version_text_SGES .. "] Will read Pushback sub-script")
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Pushback.lua") -- user settings and preferences
	--normally set in Pushback.lua but you never know :
    
	if SGES_pushTurn_ratio == nil 	then dataref("SGES_pushTurn_ratio","sim/joystick/yoke_roll_ratio") print("[Ground Equipment " .. version_text_SGES .. "] SGES backup : sim/joystick/yoke_roll_ratio") end
	if SGES_yoke_pitch_ratio == nil then dataref("SGES_yoke_pitch_ratio","sim/joystick/yoke_pitch_ratio") print("[Ground Equipment " .. version_text_SGES .. "] SGES backup : sim/joystick/yoke_pitch_ratio") end

	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Aircraft_characteristics.lua") -- user settings and preferences
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Ships_and_secondary_functions.lua")
	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Aircraft_specifics.lua")
	-- |||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||||

	SGES_stairs_type = "New_Normal"
	prevent_respawn = false
	GUImilitary_sges = false
	GUImilitary_default_sges = false
	GUImoreShip = false
	sges_military = 0
	sges_military_default = 0
	pushback_manual = false
	custom_scenery_only = true
	NotFirstLoad = 0
	IsPassengerPlane = 1
	GUIIsPassengerPlane = true

	prepare_special_vehicles_for_aircraft() -- once datarefs avec initializations have been loaded
	-- the function is located in ...Aircrat_specifics.lua

	-- The rest is delocated, we will only manage the stairs here in this main script :
	---------------------------------------------------------------------------------------------------------------------------------


	if PLANE_ICAO == "CONC"
		or PLANE_ICAO == "MD11"
		or PLANE_ICAO == "B720"
		or PLANE_ICAO == "B703"
		or string.match(PLANE_ICAO,"B74")
		or string.match(PLANE_ICAO,"B75")
		or string.match(PLANE_ICAO,"B76")
		or string.match(PLANE_ICAO,"B77")
		or string.match(PLANE_ICAO,"B78")
		or string.match(PLANE_ICAO,"A3")
		or string.match(PLANE_ICAO,"A20N")
		or string.match(PLANE_ICAO,"DC")
		or string.match(PLANE_ICAO,"IL96")
		or (string.match(AIRCRAFT_PATH, "A310") and string.match(SGES_Author,"CremonaSoft"))
		--or string.match(AIRCRAFT_PATH, "C-17") or PLANE_ICAO == "C17"
	then SGES_stairs_type = "New_Normal"
	else SGES_stairs_type = "New_Small"
	end

			------------------------------------------
			-- Boarding_without_stairs /
			------------------------------------------
	-- Aircraft with embedded ladder that don't get mobile stairs from me :
	if string.match(PLANE_ICAO,"DH8")
	or string.match(PLANE_ICAO,"CRJ")
	or ((string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and string.match(SGES_Author,"Marko"))
	or (PLANE_ICAO == "C17" or PLANE_ICAO == "3383")
	or PLANE_ICAO == "ch47"
	or string.match(PLANE_ICAO,"CL")
	or string.match(PLANE_ICAO,"MD8")
	or PLANE_ICAO == "MD90"
	or PLANE_ICAO == "DHC6"
	or PLANE_ICAO == "DC3"
	or PLANE_ICAO == "C47"
	or PLANE_ICAO == "E55P"
	or PLANE_ICAO == "C525"
	or PLANE_ICAO == "E19L"
	or PLANE_ICAO == "E19L"
	or PLANE_ICAO == "VF14"
	or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L" -- ERJ Embraer
	or string.match(PLANE_ICAO,"K35")
	or string.match(PLANE_ICAO,"AT4")
	or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)")
	or AIRCRAFT_FILENAME == "AW109SP.acf" and PLANE_AUTHOR == "X-Trident"
	or PLANE_ICAO == "ASB" -- Breguet deux ponts
	or string.match(PLANE_ICAO,"GLF")
	or PLANE_ICAO == "QX" or PLANE_ICAO == "AMF" or PLANE_ICAO == "SW4" -- metroliner
	then
		SGES_stairs_type = "Boarding_without_stairs"
	end
	-- added december 2024 :
	-- for small aircraft, activate the passengers
	if (math.abs(BeltLoaderFwdPosition) < 4.5 and not IsXPlane12) or (IsXPlane12 and SGES_IsAirliner ~= nil and SGES_IsAirliner == 0 and math.abs(BeltLoaderFwdPosition) < 4.5) or (IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1) then
		-- except for military types
		if PLANE_ICAO == "AV8B" or PLANE_ICAO == "F4" or PLANE_ICAO == "F5" or PLANE_ICAO == "F14" or PLANE_ICAO == "F15" or PLANE_ICAO == "F16" or PLANE_ICAO == "F18" or PLANE_ICAO == "F22" or PLANE_ICAO == "F35" or PLANE_ICAO == "F104" or PLANE_ICAO == "F119" or PLANE_ICAO == "F19" or PLANE_ICAO == "HAWK" or PLANE_ICAO == "M346"
		or (string.find(SGES_Author,"Tom Kyler") and AIRCRAFT_FILENAME == "F-4.acf")
		or string.match(AIRCRAFT_PATH, "Tornado")
		or string.match(AIRCRAFT_PATH, "Buckeye")
		or (string.find(SGES_Author,"Alex Unruh") and AIRCRAFT_FILENAME == "F-14D.acf")
		or (string.find(SGES_Author,"Brault") and AIRCRAFT_FILENAME == "F104A.acf")
		or (string.match(AIRCRAFT_PATH, "Military") and math.abs(BeltLoaderFwdPosition) < 4.5)
		then
			-- do nothing
		else
			SGES_stairs_type = "Boarding_without_stairs" -- civilian type : enable pax
		end
	end
	if targetDoorX_alternate == 0 then -- when it wasn't amended by the aircraft profile
		if (math.abs(BeltLoaderFwdPosition) < 4.5 and not IsXPlane12) or (IsXPlane12 and SGES_IsAirliner ~= nil and SGES_IsAirliner == 0 and math.abs(BeltLoaderFwdPosition) < 4.5) or (IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1) then
			targetDoorX_alternate = 0.01
			targetDoorZ_alternate = targetDoorZ
			targetDoorH_alternate = 0.6
		end
	end
			------------------------------------------
			-- / Boarding_without_stairs
			------------------------------------------

	-- when the aircraft is small, our advanced mobile airstairs object wont fit, we revert to our previous smaller object.
	--if (targetDoorAltitude < -0.6) then SGES_stairs_type = "Adaptative" end

	if SGES_stairs_type == "New_Normal" then
		Prefilled_StairsXPJObject 		= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider.obj"
		Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase.obj"
		-- toliss or IniSimulations A300-600
		if string.match(PLANE_ICAO,"A20N") or PLANE_ICAO == "A306" then
		Prefilled_StairsXPJObject 		= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider_Blue.obj"
		end
	elseif SGES_stairs_type == "Boarding_without_stairs" then
		Prefilled_StairsXPJObject 		= Prefilled_LightObject
		Prefilled_StairsXPJObject_base 	= XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
	else
		Prefilled_StairsXPJObject 		= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/small/MobileAirstairsSlider_small.obj"
		Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/small/MobileAirstairsBase_small.obj"
	end

	Prefilled_StairsXPJ2Object = Prefilled_StairsXPJObject
	Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
	---------------------------------------------------------------------------------------------------------------------------------


	sges_big_airport = false
	milheight = 0
	RunwayEnd_name = ""
	aviationweather_source_us = false
	aviationweather_source_eu = true
	aviationweather_source_es = false
	Cones_chg = false
	GPU_chg = false
	ASU_chg = false
	FUEL_chg = false
	ELEC_chg = false
	Cleaning_chg = false
	BeltLoader_chg = false
	RearBeltLoader_chg = false
	Cart_chg = false
	Stairs_chg = false
	StairsH_chg = false  -- remnant from Stairs Mark II (older versions of the script)
	StairsXPJ_chg = false
	StairsXPJ2_chg = false
	StairsXPJ3_chg = false
	Bus_chg = false
	Catering_chg = false
	FM_chg = false
	FireVehicle_chg = false
	FireSmoke_chg = false
	ULDLoader_chg = false
	People2_chg = false
	People1_chg = false
	People4_chg = false
	People3_chg = false
	Pax_chg = false
	PaxR_chg = false
	PB_chg = false
	Ship2_chg = false
	Ship1_chg = false
	Chocks_chg = false
	Deice_chg = false
	Light_chg = false
	TargetSelfPushback_chg = false
	TargetMarker_chg = false
	user_targeting_factor = 0
	show_StopSign = false
	StopSign_chg = true
	guidance_active = false
	ArrestorSystem_chg = false
	PRM_chg = false
	Ponev_chg = false
	XP12Carrier_chg = false
	Forklift_chg = false
	--~ DualBoard = false -- false is important beacause on boarding th animation is less good than on deboarding
	CockpitLight_chg = false
	show_Sam = false
	Sam_chg = false
	AAR_chg = false
	Baggage_chg = false
	CargoULD_chg = false
	Helicopters_chg = false
	BulkLoader_chg = false

	show_CargoULD = false
	Cami_de_Bellis_authorized = true
	scan_third_party_initially = false
	show_Cones_initially = true
	Airstairs_with_lights = true
	show_Cones =  false
	show_ASU =  false
	show_ACU =  false
	show_Helicopters = false
	show_WingWalkers = true --IAS24
	show_Ramp = false
	Ramp_chg = false
	--wingwalkers_chg = false --IAS24

	pax1_disapp = false -- used to circumvent the unability in LUA to test multiple table values at the same time when progressively shutting down the (de)boarding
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

	-- probe toliss state to avoid removing GPU if it is already connected at SGES script launch.
	if XPLMFindDataRef("AirbusFBW/EnableExternalPower") ~= nil then
		EnableExternalPower = dataref_table("AirbusFBW/EnableExternalPower","readonly")
		-- making a temporary access to the ToLiss dataref to reduce the most possible interactions with the ToLiss model.
		if EnableExternalPower[0] == 1 then show_GPU = true else show_GPU = false end
		EnableExternalPower = nil -- unload dataref
		GPU_chg = true
		if show_GPU and not show_ASU and IsToLiSs then -- add ToLiss GPU
			show_ASU =  true -- also prepare the Low pressure and High pressure object depiction, but then their appearance is 3D animation driven.
			ASU_chg = true
		end
	else
		show_GPU =  false -- <- regular init when no ToLiSs
		IsToLiSs = false -- safety net :-)
	end
	show_FUEL =  false
	show_Pump = false
	if show_ELEC == nil then show_ELEC =  false end
	show_Cleaning =  false
	show_BeltLoader =  false
	show_RearBeltLoader = false
	show_BulkLoader = false
	show_Cart =  false
	hide_temporarily_cart = false
	show_Stairs =  false
	show_StairsH =  false -- remnant from Stairs Mark II (older versions of the script)
	show_StairsXPJ =  false
	show_StairsXPJ2 =  false
	show_StairsXPJ3 =  false
	show_Bus =  false
	boarding_from_the_terminal = false
	terminate_passenger_action = false
	show_Catering =  false
	show_FM =  false
	show_FireVehicle = false
	show_FireSmoke = false
	show_ULDLoader = false
	show_People4 = false
	show_People3 = false
	show_People2 = false
	show_People1 = false
	show_Ship2 = false
	show_Ship1 = false
	show_Chocks = false
	show_PB = false
	show_Deice = false
	show_Light = false
	show_TargetMarker = false
	show_TargetSelfPushback = false
	show_ArrestorSystem = false
	show_Pax = false   
	
	show_PRM = false
	show_DoorOpen = false
	show_Ponev = false
	show_XP12Carrier = false
	show_Forklift = false
	adjust_StairsXPJ = false
	option_StairsXPJ = false
	protect_the_aircraft = false
	stairs_authorized = true
	option_StairsXPJ_override = false
	adjust_BeltLoader = false
	force_factor_forced = -0.02
	adjust_Strength = false
	show_CockpitLight = false
	read_the_SGES_startup_options = false
	stand_searched_flag = false
	direct_Marshaller = false
	show_ColimataFUEL = false
	show_AAR = false
	show_Baggage = false
	show_VDGS = false

	automatic_display_EMS_acceptable = false

	user_boat_lat = nil
	user_boat_lon = nil

	SelfPushback_requested = false
	TargetSelfPushbackH_stored = -999
	SPB_distance = 38 -- minimal pushback to take into account the braking radius
	turn_flag = false
	SPB_orientation = 0
	SGES_HandlingSpeeds = false
	VDGS_time = "local"

    Force_show_only_once = true

    UseCustomProggyClean = false

	VDGS_manual = false
	boat_manual_control = false
	heading_flag_selected = 0

	center_line_sticky_heading_threshold = 10
	reduced_custom_scenery_folder_name = "no scenery explored yet"
	carrier_rank = 1 -- carrier group, index of the list
	DistanceToShipWreckSite_initial = DistanceToShipWreckSite

	Passenger_step_t = {Pax1=-1,Pax2=-1,Pax3=-1,Pax4=-1,Pax5=-1,Pax6=-1,Pax7=-1,Pax8=-1,Pax9=-1,Pax10=-1,Pax11=-1,Pax12=-1}

	Threat_module_loaded = false
	VDGS_module_loaded = false
	--~ VDGS_suitable_airport = false
	sges_respawn_loaded = false

	FrontLoader_x = 0
	FrontLoader_z = 0

	longitudinal_factor3_ULDLoader = 0
	lateral_factor_ULDLoader = 0

	sges_menu_width = 237
	groundservices_float_wnd = nil
    loadOptions = false

	--~ DualBoard = true
	BoardStairsXPJ2 = false
	ladder_state = 0
	GUIcoordinates = false
	show_FireVehicleAhead = false
	show_samFM = false
	show_Pelicandrome = false

	-- prepare loading of optional aircraft profile :
	SGES_CONFIG_PLANE_ICAO = "none"
	SGES_CONFIG_SGES_Author = "none"
	SGES_CONFIG_AIRCRAFT_FILENAME = "none"

    Update_backup = false

	function developer_change()
		FireVehicle_chg = true
		GPU_chg = true
		ASU_chg = true
		RearBeltLoader_chg = true
		FUEL_chg = true
		Cleaning_chg = true
		PRM_chg = true
		BeltLoader_chg = true
		Cart_chg = true
		ULDLoader_chg = true
		Stairs_chg = true
		StairsH_chg = true
		Catering_chg = true
		Cones_chg = true
		People1_chg = true
		People2_chg = true
		People3_chg = true
		People4_chg = true
		Bus_chg = true
		Pax_chg = true
		PaxR_chg = true
		Deice_chg = true
		Light_chg = true
		StairsXPJ_chg = true
		StairsXPJ2_chg = true
		StairsXPJ3_chg = true
		Forklift_chg = true
		PRM_chg = true
		Ponev_chg = true
		AAR_chg = true
		BulkLoader_chg = true
	end

	--~ function SGES_mouse_wheel_action(value_by_wheel)
		--~ if MOUSE_WHEEL_CLICKS ~= nil then
			--~ value_by_wheel = tonumber(value_by_wheel) + MOUSE_WHEEL_CLICKS / 10
			--~ RESUME_MOUSE_WHEEL = true
		--~ end
		--~ return value_by_wheel
	--~ end


	-- replace those values with the user values :
	--print("[Ground Equipment " .. version_text_SGES .. "] Will read user configuration from Simple_Ground_Equipment_and_Services_CONFIG_default_options")


	function startup_options__delayed()

		------------------------------------------------------------------------
		------------------------------------------------------------------------
		if PLANE_AUTHOR == nil then
			print("[Ground Equipment " .. version_text_SGES .. "] PLANE_AUTHOR == nil")
			PLANE_AUTHOR = "SGES_temporary_value_null"
		elseif PLANE_AUTHOR == "" then
			print("[Ground Equipment " .. version_text_SGES .. "] PLANE_AUTHOR == empty")
			PLANE_AUTHOR = "SGES_temporary_value_empty"
		--~ else
			--~ print("[Ground Equipment " .. version_text_SGES .. "] PLANE_AUTHOR loaded.")
		end

		if PLANE_ICAO == nil then
			print("[Ground Equipment " .. version_text_SGES .. "] PLANE_ICAO == nil")
			PLANE_ICAO = "ZZZZ"
		elseif PLANE_ICAO == "" then
			print("[Ground Equipment " .. version_text_SGES .. "] PLANE_ICAO == empty")
			PLANE_ICAO = "ZZZZ"
		--~ else
			--~ print("[Ground Equipment " .. version_text_SGES .. "] PLANE_ICAO loaded.")
		end

		if AIRCRAFT_PATH == nil then
			print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_PATH == nil")
			AIRCRAFT_PATH = "ZZZZ"
		elseif PLANE_ICAO == "" then
			print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_PATH == empty")
			AIRCRAFT_PATH = "ZZZZ"
		--~ else
			--~ print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_PATH loaded.")
		end


		if AIRCRAFT_FILENAME == nil then
			print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_FILENAME == nil")
			AIRCRAFT_FILENAME = "ZZZZ.acf"
		elseif AIRCRAFT_FILENAME == "" then
			print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_FILENAME == empty")
			AIRCRAFT_FILENAME = "ZZZZ.acf"
		--~ else
			--~ print("[Ground Equipment " .. version_text_SGES .. "] AIRCRAFT_FILENAME loaded.")
		end
		------------------------------------------------------------------------
		------------------------------------------------------------------------


		if sges_EngineState[0] < 5 and sges_StarterState[0] == 0 and SGES_is_glider == 0 and sges_gs_plane_y_agl[0] < 2 then
			read_the_SGES_startup_options = true
			dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_options.lua") -- user settings and preferences

            if SGES_start_delay == 0 then
				print("[Ground Equipment " .. version_text_SGES .. "] Applying startup options from Simple_Ground_Equipment_and_Services_CONFIG_options.lua without delay.")
			else
				print("[Ground Equipment " .. version_text_SGES .. "] Applying startup options from Simple_Ground_Equipment_and_Services_CONFIG_options.lua with a " .. SGES_start_delay .." a.u. delay.")
			end

			-- MODULATE FORWARD AIRSTAIRS
			-- forward STAIRS set to TRUE isn't recommended because is compatible with a few aircraft
			-- so let allow that for airliners only :
			if show_StairsXPJ == true and SecondStairsFwdPosition == -30 then
				-- I know that aircraft with the parameter "SecondStairsFwdPosition" ~= than "-30" are airliners that I tuned particularly well, it's safe to go.
				show_StairsXPJ = false -- otherwise I kill the stairs no matter what the user wrote.
			end

			-- allow the change in case selected by the user :
			Chocks_chg = true -- reset chocks to avoid drifting
			  --~ On 1/4/2024 at 10:24 PM, l_bratch said: --~ when they are enabled *at startup* using SGES this rotation happens.
			-- Retain "show_Chocks = false" by default.
			-- This setting is deactivated because if set to true, this has detrimental effects
			-- such as having the plane slide or change its heading after the initial X-Plane
			-- session load.  A long discussion occured between me and users and in the end, it's
			-- better to always have show_Chocks = false at X-Plane startup.
			-- My explanation is that the chocks are generated too early at X-Plane startup while
			-- we need to allow the situation to load completely and the plane to settle in a
			-- "comfortable attitude" first.
			Cones_chg =  	true	-- Cones around the aircraft
			FUEL_chg =  	true	-- Fuel truck
			Cleaning_chg =  true -- AFT van or vehicule
			BeltLoader_chg =  true	-- Forward beltloader or ULD
			RearBeltLoader_chg = true -- Aft baggage conveyor
			Cart_chg =  	true	-- Baggage cart
			Catering_chg =  true	-- Catering vehicle
			FireVehicle_chg = true	-- Emergency vehicule
			PRM_chg = 		true -- People with reduced mobility
			Bus_chg =  		true	-- passengers bus (for pax aircraft)
			ULDLoader_chg = true	-- CARGO loader (for freighters)
			StairsXPJ_chg =  true		-- forward STAIRS
			--~ VDGS_chg = true

			-- also open the aircraft door when defined in the aircraft set
			if show_DoorOpen and dataref_to_open_the_door ~= nil and target_to_open_the_door ~= nil then
				if PaxDoor1Left == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil and PLANE_ICAO ~= "MD88"  and PLANE_ICAO ~= "MD11" and not string.find(PLANE_ICAO,"B73") then
					dataref("PaxDoor1Left",dataref_to_open_the_door,"writable",index_to_open_the_door)
				end
				if index_to_open_the_second_door ~= nil and PaxDoorRearLeft == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil then
					dataref("PaxDoorRearLeft",dataref_to_open_the_door,"writable",index_to_open_the_second_door)
					print("[Ground Equipment " .. version_text_SGES .. "]  PaxDoorRearLeft dataref is loaded from Simple Ground Equipment, via a second index (same dataref)")
				elseif dataref_to_open_the_second_door ~= nil and PaxDoorRearLeft == nil and XPLMFindDataRef(dataref_to_open_the_second_door) ~= nil then
					dataref("PaxDoorRearLeft",dataref_to_open_the_second_door,"writable",index_to_open_the_door)
					print("[Ground Equipment " .. version_text_SGES .. "]  PaxDoorRearLeft dataref is loaded from Simple Ground Equipment, via a second dataref.")
				end
				if show_DoorOpen and PaxDoor1Left ~= nil and PaxDoor1Left ~= target_to_open_the_door then
					PaxDoor1Left = target_to_open_the_door
				end
			end
        else
            print("[Ground Equipment " .. version_text_SGES .. "] Skip startup options (engine starter is on, or aircraft is in flight or engine is running, or is a glider.")
		end

		if sges_airport_ID == nil then sges_airport_ID = "ZZZZ" end
		sges_big_airport,sges_airport_ID = sges_nearest_airport_type(sges_big_airport,sges_current_time,sges_airport_ID)
		if BeltLoaderFwdPosition > 8 and sges_big_airport then show_Pump = sges_big_airport end

		--------------------------------------------------------------------
		--Read the aircraft profile if any.
		-- This profile is optional, lots of aircraft are already defined in
		-- the general file /Scripts/Simple_Ground_Equipment_and_
		-- Services_CONFIG_aircraft.lua. This profile allows personnalisation
		-- only. You can remove any custom profile safely.
		--~ print("[Ground Equipment " .. version_text_SGES .. "] Checking if aircraft_optional_profiles/SGES_CONFIG_" .. AIRCRAFT_FILENAME ..".lua exists...")
		Read_the_aircraft_profile_if_any()

		--~ print("[Ground Equipment " .. version_text_SGES .. "] Checking if aircraft_optional_profiles/SGES_USER_CONFIG.lua exists...")
		if file_exists(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/aircraft_optional_profiles/SGES_USER_CONFIG.lua") then -- this file isn't distributed by XPJavelin
			-- users can make their own settings file
			dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/aircraft_optional_profiles/SGES_USER_CONFIG.lua")
			print("[Ground Equipment " .. version_text_SGES .. "] Reading user settings inside aircraft_optional_profiles/SGES_USER_CONFIG.lua")

			if not show_Cones_initially and show_Cones then
				show_Cones = false
				Cones_chg =  true
			end

			if Airstairs_with_lights ~= nil and not Airstairs_with_lights then
				set("sges/airstairs/light",0)
			else
				set("sges/airstairs/light",1)
			end

		end

		if sges_ahr ~= nil then print("[Ground Equipment " .. version_text_SGES .. "] Aircraft has in-flight refueling capabilities. 	sges_ahr = " .. sges_ahr) end
		if sges_ahr ~= nil and sges_ahr == 1 then
			create_command("Simple_Ground_Equipment_and_Services/AAR/Display_Tanker", "Refuel from the tanker (if avail.)", "if not show_AAR and show_Sam == false then show_AAR = true AAR_chg = true else show_AAR = false  AAR_chg = true end", "", "")
		end


		-- detect external assert from third party.
		if scan_third_party_initially ~= nil and scan_third_party_initially then
			-- we do this delayed, because we need to interrogate USER_CONFIG.lua first
			if XTrident_Chinook_Directory == nil then XTrident_Chinook_Directory = scan_for_external_asset("CH47 v2.0","CH47-D Chinook v1.0",0)
			else
				print("[Ground Equipment " .. version_text_SGES .. "] X-Trident Chinook path is already referenced in the local user settings (no new scan done).")
			end -- 0 is not verbose
			if XTrident_NaveCavour_Directory == nil then XTrident_NaveCavour_Directory = scan_for_external_asset("AV-8B v2","AV-8B v3",0)
			else
				print("[Ground Equipment " .. version_text_SGES .. "] X-Trident Cavour aircraft carrier path is already referenced in the local user settings (no new scan done).")
			end -- 0 is not verbose
			if XTrident_NaveCavour_Directory ~= nil then XTrident_NaveCavour_Object =  SCRIPT_DIRECTORY .. XTrident_NaveCavour_Directory .. "/extra/Nave Cavour/Nimitz.obj" end
			if FFSTS_777v2_Directory == nil then
				FFSTS_777v2_Directory= scan_for_external_asset("Boeing777-200ER","Boeing777-200ER",0)
				if FFSTS_777v2_Directory == nil then
					FFSTS_777v2_Directory= scan_for_external_asset("Boeing777-300ER","Boeing777-300ER",0)
				end
			else
				print("[Ground Equipment " .. version_text_SGES .. "] FlightFactor/StepToSky Boeing777-200 path is already referenced in the local user settings (no new scan done).")
			end
			if Cami_de_Bellis_Directory == nil then
				Cami_de_Bellis_Directory= scan_for_external_asset("is in custom scenery folder","CDB-Library",0)
			else
				print("[Ground Equipment " .. version_text_SGES .. "] Cami de Bellis library is already referenced in the local user settings (no new scan done).")
			end
		end
		-- When the Boeing 777 from Flight Factor and STS, load their own objects instead.
		if FFSTS_777v2_Directory ~= nil and (PLANE_ICAO ~= "B77L" or PLANE_ICAO ~= "B772" or PLANE_ICAO ~= "B773" or PLANE_ICAO ~= "B77W"   ) and string.find(SGES_Author,"FlightFactor") then
		 	load_special_B777v2_objects(FFSTS_777v2_Directory)
		 end
		-- When the Felis 742 Freighter, then use the FF/STS 777F Cargo loader also :
		if AIRCRAFT_FILENAME == "B742_Cargo_Felis_XP12.acf" then
			Reuse_special_B777v2_Cargo() -- this function safely does nothing if the 777 folder is not found, so it's secure to use like that
		end
		if ((PLANE_ICAO == "A321" or PLANE_ICAO == "A21N" or PLANE_ICAO == "A320" or PLANE_ICAO == "A20N") and SGES_Author == "Gliding Kiwi")
			or (PLANE_ICAO == "B461" or PLANE_ICAO == "B462" or PLANE_ICAO == "B463")
			or ((PLANE_ICAO == "B752" or PLANE_ICAO == "B753") and string.find(SGES_Author,"FlightFactor"))
			or ((PLANE_ICAO == "B762" or PLANE_ICAO == "B763" or PLANE_ICAO == "B764") and string.find(SGES_Author,"FlightFactor"))
			then
			Reuse_special_B777v2_Cargo("keep_forklift") -- this function safely does nothing if the 777 folder is not found, so it's secure to use like that

		end

		if XTrident_NaveCavour_Directory ~= nil then XTrident_NaveCavour_Object =  SCRIPT_DIRECTORY .. XTrident_NaveCavour_Directory .. "/extra/Nave Cavour/Nimitz.obj" end

		dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/SGES_Toggle_Commands_by_RackhamRPL.lua")
		register_SGES_toggle_commands() -- By RackhamRPL 31/05/2026

		if sges_EngineState[0] < 5 and SGES_is_glider == 0 and sges_gs_plane_y_agl[0] < 1 then
			-- only ring SGES ready when aircraft is parked.
			if play_sound_SGES_is_available then
				SGES_is_available_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/SGES_is_available.wav") -- -- sound number 2
				set_sound_gain(SGES_is_available_sound, 0.25)
				play_sound(SGES_is_available_sound)
				SGES_is_available_sound = nil
				--~ print("[Ground Equipment " .. version_text_SGES .. "] Good to go, sound up.")
			end
			print("[Ground Equipment " .. version_text_SGES .. "] Good to go, we should have loaded everything by now.")
		else
			print("[Ground Equipment " .. version_text_SGES .. "] Good, we have loaded everything by now (with aircraft already running).") -- make a viual differenciation in the log for the dev.
		end

		automatic_display_EMS_acceptable = true --enabling the EMS upon crash only once the situation is stable and loaded. Important.


		--------------------------------------------------------------------

		read_the_SGES_startup_options = false -- permit that only once
	end

automatic_marshaller_requested = false
automatic_marshaller_already_requested_once = false
approaching_TargetMarker = 0

TargetMarkerX = sges_gs_plane_x[0]
TargetMarkerZ = sges_gs_plane_z[0]
TargetMarkerH = sges_gs_plane_head[0]
TargetMarkerY = sges_gs_plane_y[0]
--~ TargetMarkerX_stored = sges_gs_plane_x[0] + 10
--~ TargetMarkerZ_stored = sges_gs_plane_z[0] + 10

TargetMarkerX_backup = TargetMarkerX
TargetMarkerZ_backup = TargetMarkerZ -- tempo value

follow_me_x = sges_gs_plane_x[0]
follow_me_z = sges_gs_plane_z[0]
follow_me_y = sges_gs_plane_y[0]
follow_me_h = 180
targetX = 0
targetZ = 0
outHeading = 0

target_boat_course = 180
target_rudder_course = 0
target_boat_speed = 11
target_boat_knots = 21

StairFinalY_stairIII = 0
StairFinalH_stairIII = 0
StairFinalX_stairIII = 0
StairFinalX_stairIII = 0
InitialPaxHeight_stairIII = 0
StairFinalY_stairIV =  SecondStairsFwdPosition - 0.15
StairFinalH_stairIV = 0
StairFinalX_stairIV = 0
StairFinalX_stairIV = 0
InitialPaxHeight_stairIV = 0
        --
approaching_TargetMarker = 0
stand_found_flag = 0


FrontCount = 0

Busobject = XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_01.obj"
CatObject = XPlane_Ramp_Equipment_directory   .. "../../1000 roads/objects/cars_EU/dynamic/d_busIC_01.obj"
--targetDoorX = 0
--targetDoorZ = 0
--targetDoorAltitude = 0
radioaltFM = 0
g_shifted_x = sges_gs_plane_x[0]
g_shifted_z = sges_gs_plane_z[0]
aircraftPositionSaved = false
parking_position_heading = 0
retained_parking_position_heading = 0

stairs_LEFT_RIGHT = 10
stairs_AFT_FWD = 10
plate_vert = 0

starting_deice_time = -9999
if airstart_unit_factor == nil then airstart_unit_factor = 16.4 end


-- SETTINGS FOR PASSENGERS BOARDING
walking_direction = "boarding"

StopZoneX = -1
StopZoneZ = -1
StopzoneY = -1
syspath = ""
BUFSIZE = 102400  -- read in blocks of 100Kb
groundservices_float_wnd = nil
holder_wnd = nil
screen_width = 1920
Holder_len = 30
prev_mouse_Y = 0
holder_drag = 0
toggle_windoz = false
windoz_is_open = false
prepare_show_objects = false
prepare_kill_objects = false
init_load = 0
windoz_first_access = false
Win_Y = 500
rampservice_chg = false           -- to draw the new service location whenever a chg to the arrival or depart gate is detected
rampserviceD_chg = false           -- to draw the new service location whenever a chg to the arrival or depart gate is detected

fuel_show_only_once = true
bus_show_only_once = true
cart_show_only_once = true
FM_show_only_once = true
PB_show_only_once = true
Ponev_show_only_once = true
baggage_show_only_once = true
baggage1_show_only_once = true
baggageRear_show_only_once = true
baggageRear1_show_only_once = true
baggage2_show_only_once = true
baggage3_show_only_once = true
baggage4_show_only_once = true
baggage5_show_only_once = false
passenger1_show_only_once = true
passenger2_show_only_once = true
passenger3_show_only_once = true
passenger4_show_only_once = true
passenger5_show_only_once = true
passenger6_show_only_once = true

passenger7_show_only_once = true
passenger8_show_only_once = true
passenger9_show_only_once = true
passenger10_show_only_once = true
passenger11_show_only_once = true
passenger12_show_only_once = true

StopSign_show_only_once = true
TargetMarker_show_only_once = true
TargetSelfPushback_show_only_once = true
CockpitLight_show_only_once = true

StairsXPJ2_0_show_only_once = true
StairsXPJ2_1_show_only_once = true
StairsXPJ_0_show_only_once = true
StairsXPJ_1_show_only_once = true
StairsXPJ3_0_show_only_once = true
StairsXPJ3_1_show_only_once = true
StairsXPJ_2_show_only_once = true
Deice_0_show_only_once = true
Deice_1_show_only_once = true
Deice_2_show_only_once = true
People1_show_only_once = true
People2_show_only_once = true
People3_show_only_once = true
People4_show_only_once = true
ULDLoader_show_only_once = true
ULD_show_only_once = true
PRM_0_show_only_once = true
PRM_1_show_only_once = true
stairs_LR_show_only_once = true
RearBeltLoader_show_only_once = true
BeltLoader_show_only_once = true
Cleaning_show_only_once = true
Catering_show_only_once = true
ASU_show_only_once = true
Forklift_show_only_once = true

Helicopters_draw_only_once = true

Submarine_draw_only_once = true

show_Watersalute = false
final_heading = false
ATIS_window_requested = false

distance_to_fuselage = 0.5 -- belt loader
TargetSelfPushbackX_stored = 0
TargetSelfPushbackZ_stored = 0
CargoDeck_ULDLoaderObject = "high_variant" -- regular variant
--------------------------------------------------------------------------------

	function Support_Arrestor_Heading_With_ILS(searchX,searchZ,runwayBearing)

		ILS_Heading_support = nil
		outName = nil
		outX = nil
		outZ = nil
		heading = nil
        local outX = ffi.new("double[1]")
        local outY = ffi.new("double[1]")
        local outZ = ffi.new("double[1]")
		local inAltitudeW = 0

        XPLM.XPLMLocalToWorld(
            searchX, 0, searchZ,
            outX, outY, outZ
        )
        
		--~ print("X " .. searchX .. " out X : " .. outX[0])
		--~ print("Z " .. searchZ .. " out Z : " .. outZ[0])
		Idling_airport_index = XPLMFindNavAid( nil, nil, outX[0], outY[0], nil, xplm_Nav_ILS) --xplm_Nav_ILS xplm_Nav_Localizer

		-- all output we are not interested in can be send to variable _ (a dummy variable)
		_, ilsX, ilsY, _, _, ILS_Heading_support, _, outName = XPLMGetNavAidInfo( Idling_airport_index )
        

		-- FILTER ILS BYT PROXIMITY AND ANGLE

		local Tolerance = 0.008 -- LLOV carring ILS info from LLER is a problem which led to carefull calibration to 0.001
        --but at the same time catching ILS at LLER runway end is 0.004. Tradeoff.
        -- 2026 : required 0.008 at PGUM...
		local angleTolerance = 6
		local keeper = false
		--~ print("runway end X " .. outX[0] .. " nearest ILS X : " .. ilsX .. " (" .. outName .. ") difference is " .. math.abs(ilsX - outX[0]) )
		--~ print("runway end Z " .. outY[0] .. " nearest ILS Y : " .. ilsY .. " (" .. outName .. ") difference is " .. math.abs(ilsY - outY[0]) )
		-- second filtering of the use (or not) of the ILS : by the Long and Lat
		if ILS_Heading_support ~= nil and ((ilsX - Tolerance < outX[0] and  outX[0] < ilsX + Tolerance ) and (ilsY - Tolerance < outY[0] and  outY[0] < ilsY + Tolerance ))	 then
			-- second filtering of the use (or not) of the ILS : by the angle


            --~ print("[ILS DEBUG] Runway bearing =", runwayBearing)
            --~ print("[ILS DEBUG] ILS heading =", ILS_Heading_support)
            --~ print("[ILS DEBUG] Angular difference =", angleDifference)
            local angleDifference = math.abs(
                (ILS_Heading_support - runwayBearing + 180) % 360 - 180
            )

            if angleDifference < angleTolerance then
                keeper = true
				print("[Ground Equipment " .. version_text_SGES .. "] Nearby ILS : " .. outName .. " at heading " .. ILS_Heading_support .. "°.")
            else
                keeper = false
				print("[Ground Equipment " .. version_text_SGES .. "] Nearby ILS : " .. outName .. " ruled out based on angle diff : " .. angleDifference)
            end
		end

		return ILS_Heading_support,outName,keeper
	end

	retained_RunwayEnd_lat = 0
	retained_RunwayEnd_lon = 0
	--RunwayEnd_name = 0

	function inverse_runway_name(inbound)
			if inbound ~= nil then

				if previous_Runway_numbers == nil then previous_Runway_numbers = "null" end
				if count_runways == nil then count_runways = 1 end
				if runways_t == nil then runways_t = {} end

				RunwayEnd_chiffre = tonumber(string.match(inbound, "(%d*%d)%u-"))
				if RunwayEnd_chiffre ~= nil and RunwayEnd_chiffre > 18 then Runway_numbers = RunwayEnd_chiffre - 18 else Runway_numbers = RunwayEnd_chiffre + 18 end
				local RunwayEnd_letter = string.match(inbound, "%d*%d(%u*)")
				if RunwayEnd_letter ~= nil and string.find(RunwayEnd_letter,"R") then Runway_letter = "L"
				elseif RunwayEnd_letter ~= nil and  string.find(RunwayEnd_letter,"L") then Runway_letter = "R" end




				if Runway_letter ~= nil then
					RunwayName = Runway_numbers .. Runway_letter
				else
					RunwayName = Runway_numbers
				end

				-- two different buttons cannot share the same name, so several runways from diff airport in the vicinity must be differenciated in the GUI :
				for index,previous_name in pairs(runways_t) do
					local previous_name = 	tostring(runways_t[index])
					if previous_name ~= nil and string.match(previous_name,RunwayName) then
						-- differenciate the name by adding a wee something to it.
						RunwayName = RunwayName .. "."
						break
					end
				end

				-- store the current name in the table :
				runways_t[count_runways] = RunwayName

				--~ print("New runway name   " .. RunwayName .. " from " .. RunwayEnd_chiffre)
				Runway_letter = nil
				RunwayEnd_chiffre = nil
				count_runways = count_runways + 1
				return RunwayName
			end
	end

	function ObtainArrestorCoordinates(i)
	-- to be stored into TargerMarker
		if Runway[i].Name ~= nil then

            --~ XPLM_API void       XPLMWorldToLocal(
                                     --~ double               inLatitude,
                                     --~ double               inLongitude,
                                     --~ double               inAltitude,
                                     --~ double *             outX,
                                     --~ double *             outY,
                                     --~ double *             outZ);        

            --~ XPLM_API void       XPLMLocalToWorld(
                                     --~ double               inX,
                                     --~ double               inY,
                                     --~ double               inZ,
                                     --~ double *             outLatitude,
                                     --~ double *             outLongitude,
                                     --~ double *             outAltitude);

                                     --~ outX[0] = latitude
                                    --~ outY[0] = longitude
                                    --~ outZ[0] = altitude
        
            local inAltitudeW = 0
			print("Arrestor at the end of RWY" .. Runway[i].Name .. ": WORLD lat " .. Runway[i].RunwayEnd_lat .. ", Lon " .. Runway[i].RunwayEnd_lon)
            ArrestorX, ArrestorY, ArrestorZ = latlon_to_local(Runway[i].RunwayEnd_lat, Runway[i].RunwayEnd_lon, inAltitudeW)
			print("Arrestor at the end of RWY" .. Runway[i].Name .. ": LOCAL X " .. ArrestorX .. ", local Y " .. ArrestorY)
            Accident_x,Accident_y,Accident_z=local_to_latlon(ArrestorX,ArrestorY,ArrestorZ)
			print("Arrestor at the end of RWY" .. Runway[i].Name .. ": WORLD lat " .. Accident_x .. ", local lon " .. Accident_y .. "(reversed crossheck)")
			outHeight = 0
            return ArrestorX, ArrestorY, ArrestorZ
		end
	end


	function ArrestorSystemAirportRWY()
		local runway_found_flag = 0

		io.input(SGES_runway_position_cache)
		local count = 1
		while true do
			local apt_content = io.read()
			if apt_content == nil then break end -- when the file is finished
			local RunwayEnd_lat = string.match(apt_content, "%d*%d%u-%s+(%--%d+%.%d+)%s+%--%d+%.%d")
			local RunwayEnd_lon = string.match(apt_content, "%d*%d%u-%s+%--%d+%.%d+%s+(%--%d+%.%d+)")
			local RunwayEnd_heading = string.match(apt_content, "(%d*%d)%u-%s+%--%d+%.%d+%s+%--%d+%.%d+")

			-- ADD HERE THE RWY BEARING
			local RunwayEnd_calculated_bearing = string.match(apt_content, ";(%d+);")

			if RunwayEnd_lat == nil then RunwayEnd_lat = 0 end
			if RunwayEnd_lon == nil then RunwayEnd_lon = 0 end
			if RunwayEnd_heading == nil then RunwayEnd_heading = sges_gs_plane_head[0] end

			RunwayEnd_lat = tonumber(RunwayEnd_lat)
			RunwayEnd_lon = tonumber(RunwayEnd_lon)
			--RunwayEnd_heading = tonumber(RunwayEnd_heading)*10
			RunwayEnd_heading = tonumber(RunwayEnd_calculated_bearing)
			if RunwayEnd_heading ~= nil and RunwayEnd_heading > 0 and RunwayEnd_heading < 361 and RunwayEnd_lon ~= nil and RunwayEnd_lat ~= nil then
				--print("Runway " .. RunwayEnd_name)
				--print(RunwayEnd_lat)
				--print(RunwayEnd_lon)
				--print(RunwayEnd_heading)

				difference_lat = 0
				difference_lon = 0

				difference_lat = math.abs(RunwayEnd_lat - LATITUDE)
				difference_lon = math.abs(RunwayEnd_lon - LONGITUDE)

				--print(RunwayEnd_lat)
				--print(RunwayEnd_lon)
				--print(difference_lat)
				--print(difference_lon)
				local capture_threshold_lat = RunwayEnd_capture_position_threshold
				local capture_threshold_lon = RunwayEnd_capture_position_threshold


				if difference_lat < capture_threshold_lat and difference_lon < capture_threshold_lon then
					runway_found_flag = runway_found_flag + 1   -- we display an arrestor system no matter if the user made a runway selecion

					--~ Runway[5].Name = 			RunwayName -- inversed for the GUI
					--~ Runway[5].EndName = 		RunwayEnd_name
					--~ Runway[5].RunwayEnd_lat = 	RunwayEnd_lat
					--~ Runway[5].RunwayEnd_lon = 	RunwayEnd_lon
					--~ Runway[5].RunwayEnd_hdg = 	RunwayEnd_heading
					--~ Runway[5].outHeading = RunwayEnd_heading - 180

					RunwayEnd_name = string.match(apt_content, "(%d*%d%u-)%s+%--%d+%.%d+%s+%--%d+%.%d+")
					--inverse runway name

					-- ie when landing on runway 22L at KJFK, the actual system was intended for the runway end 4R
					RunwayName = inverse_runway_name(RunwayEnd_name)
					--~ print("RunwayEnd_name : " .. RunwayEnd_name .. " and RunwayName : " .. RunwayName)

					for i=1,12 do							-- prepares the user runway selection
						if runway_found_flag == i then
							Runway[i].Name = 			RunwayName -- inversed for the GUI
							Runway[i].EndName = 		RunwayEnd_name
							Runway[i].RunwayEnd_lat = 	RunwayEnd_lat
							Runway[i].RunwayEnd_lon = 	RunwayEnd_lon
							Runway[i].RunwayEnd_hdg = 	RunwayEnd_heading
							Runway[i].outHeading = 		RunwayEnd_heading - 180
							if RunwayEnd_heading - 180 < 0 then Runway[i].outHeading = 		RunwayEnd_heading + 180 end
							--print("[Ground Equipment " .. version_text_SGES .. "] runway avail. :   " .. RunwayName .. " /" .. i)
							--print(Runway[i].outHeading)
						end
					end
				end
				count = count + 1
				if runway_found_flag == 13 then break end
			end
		end

		--if runway_autoselected then
		--	ObtainArrestorCoordinates(5)
		--end
	end


	-- -----------------------------------------------------------------------------



	-- documentation :
	-- draw_static_object(target X, target Z, object heading correction, instance, object informatic name)
	-- X is controlling left / right axis
	-- Z is controllong forward / aft axis
	latcone = 8 -- for passengers walk to the aft stairs
	loncone = 0 -- for passengers walk to the aft stairs

	function service_object_physics_Cones()

	  if Cones_chg == true then

            if show_Cones and PLANE_ICAO == "M346" and PLANE_AUTHOR == "Kostas Koronakis Dimitris Koronakis Andrzej Borysewicz" then -- toggle M346 Remove before flight ON
                set("DWSim/m346/external/rbf",0)
            elseif not show_Cones and PLANE_ICAO == "M346" and PLANE_AUTHOR == "Kostas Koronakis Dimitris Koronakis Andrzej Borysewicz" then -- toggle M346 Remove before flight OFF
                set("DWSim/m346/external/rbf",1)
            end


		  if show_Cones == true then
			load_Cones()
			if IsXPlane12 and SGES_IsHelicopter == 1 and AIRCRAFT_FILENAME == "Bell412.acf" and sges_gs_plane_y_agl[0] < 1 and sges_gs_gnd_spd[0] < 1 then
				command_once("412/buttons/remove_before_flight_on")
				command_once("412/buttons/PATIENT_off")
			end
            if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") then
				--~ command_once("DWSim/ATR_Series/commands/ground/equipment/cones/set")
				command_once("DWSim/ATR_Series/commands/ground/equipment/cones/clear") -- SGES cones and DWS cones : making that mutually exclusive for more clarity
            end
            
			if (string.match(PLANE_ICAO,"E4") or string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13") or string.match(PLANE_ICAO,"E3")) and string.match(SGES_Author,"Marko") then
				set("XCrafts/other/ground_objects",1)
			end
		  else
			if IsXPlane12 and SGES_IsHelicopter == 1 and AIRCRAFT_FILENAME == "Bell412.acf" and sges_gs_plane_y_agl[0] < 1 and sges_gs_gnd_spd[0] < 1 then
				command_once("412/buttons/remove_before_flight_off")
			end
            if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") then
				command_once("DWSim/ATR_Series/commands/ground/equipment/cones/clear")
            end
			if (string.match(PLANE_ICAO,"E4") or string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13") or string.match(PLANE_ICAO,"E3")) and string.match(SGES_Author,"Marko") then
				set("XCrafts/other/ground_objects",1)
				set("XCrafts/other/remove_before_flight",1)
			end
			 -- unload_Cones()
			 Cones_chg,Cones_instance[0],rampserviceref0 = common_unload("Cones",Cones_instance[0],rampserviceref0)
			 Cones_chg,Cones_instance[1],rampserviceref3 = common_unload("Cones",Cones_instance[1],rampserviceref3)
			 Cones_chg,Cones_instance[2],rampserviceref010 = common_unload("Cones",Cones_instance[2],rampserviceref010)
			 Cones_chg,Cones_instance[3],rampservicerefBo = common_unload("Cones",Cones_instance[3],rampservicerefBo)
			 Cones_chg,Cones_instance[4],rampservicerefBo4 = common_unload("Cones",Cones_instance[4],rampservicerefBo4)
		  end

		  if Cones_instance[0] ~= nil and Cones_instance[1] ~= nil and Cones_instance[2] ~= nil and Cones_instance[3] ~= nil and Cones_instance[4] ~= nil then
			-- FIRST cone (for the engine supposely)
			local x = 5
			local z = 5.5
			if BeltLoaderFwdPosition >= 14 then -- bigger wingspan supposed
				x = 10
				z = 10
			elseif string.match(PLANE_ICAO,"CRJ")  then -- away
				x = 5
				z = 3
			elseif PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- away
				x = 5
				z = 1
			end
			draw_static_object(x,z,15,Cones_instance[0],"Cones") -- FIRST cone (for the engine supposely)

			 -- Right Engine cone
			x = -x
			-- or use it on the left hand side if conditions apply :
			if PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- away
				x = -0.15
				z = 10.5
			elseif math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5  then  -- on the left hand side only
				x = 15.5
				z = -3.2
			elseif string.match(PLANE_ICAO,"CRJ")  then -- away
				x = 0.25
				z = -16
			end
			Cones_chg = draw_static_object(x,z,35,Cones_instance[2],"Cones") -- Right Wing cone

			 -- Left Wing cone
			x = 15
			z= -3
			if PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- away
				x = 4.5
				z = -3.5
			elseif math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5  then
				x = 9
				z = 0

			elseif BeltLoaderFwdPosition >= 19 then
				-- B748, A330, A340
				x = 24
				z = -2
			elseif BeltLoaderFwdPosition >= 14 then -- bigger wingspan supposed
				x = 22
				z = -2
			elseif string.match(PLANE_ICAO,"CRJ") then -- away
				x = 13
				z = -5
			elseif string.match(AIRCRAFT_PATH,"146")  then -- away
				x = 13
				z = -1
			end
			draw_static_object(x,z,-5,Cones_instance[1],"Cones") -- Left Wing cone
			latcone = x -- export for passenger path
			loncone = z -- export for passenger path

			-- X is controlling left / right axis
			-- Z is controllong forward / aft axis
			--~ -- Right Wingtip cone (added 15-07-2023)
			--~ draw_static_object(-x-0.5,z-0.8,-10,Cones_instance[3],"Cones") -- Right Wingtip cone (added 15-07-2023)

			--~ if math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5  then
				--~ draw_static_object(-x-0.5,z-0.8,-10,Cones_instance[4],"Cones") -- Right Wingtip cone 3 (added 15-07-2023)
				--~ -- draw only one cone for small airplanes bu superposition
			--~ else
				--~ draw_static_object(-x-0.8,z+0.8,15,Cones_instance[4],"Cones") -- Right Wingtip cone 3 (added 15-07-2023)
			--~ end

			-- Right Wingtip cone (added 15-07-2023, mod 02-03-2024, for a fire extinguisher in XP12)
			draw_static_object(-x-0.5,z-0.8,-10,Cones_instance[3],"Cones") -- Right Wingtip cone (added 15-07-2023)

			if (math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5) and not IsXPlane12 then
				--draw_static_object(-x-0.5,z-0.8,-10,Cones_instance[4],"Cones") -- Right Wingtip cone 3 (added 15-07-2023)
				-- draw only one cone for small airplanes by superposition in XP11
			elseif (math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5) and IsXPlane12 and sges_military ~= 1 and sges_military_default ~= 1 then
				--~ -- change for fire extinguisher in XP12 for small airplanes
				draw_static_object(-x-0.35,z+0.5,85,Cones_instance[4],"Extinguisher")
				--~ print("exting")
			elseif (math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5) and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then
				--draw_static_object(-x-0.5,z-0.8,-10,Cones_instance[4],"Cones")
				-- Here draw only one cone for small airplanes by superposition in XP12
			else
				draw_static_object(-x-0.8,z+0.8,15,Cones_instance[4],"Cones") -- Right Wingtip cone 3 (added 15-07-2023)
			end
		  end
	  end
	end

	function service_object_physics_Fuel()

	  if FUEL_chg == true then
		  if active_fueling_is_possible then active_fueling_is_possible = false end  			-- in every case as soon as the fuel is touched, active fueling will be stopped.
		  if show_FUEL then
			  load_FUEL()
			  hide_temporarily_cart = false
				if (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) and Prefilled_FuelObject == XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" and Linked_cones ~= Prefilled_ConeObject then
					-- definitively change linked cones for a single cone to not disturb the ULD loader on main cargo deck
					Cones_chg,Cones_instance[1],rampserviceref3 = common_unload("BAe146QTCones",Cones_instance[1],rampserviceref3)
					Linked_cones = Prefilled_ConeObject
					Cones_chg =  true
				elseif (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) and Prefilled_FuelObject ~= XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" and Linked_cones == Prefilled_ConeObject and not show_CargoULD then
					-- restore true linked cones with strip for next manual round of laying cones.
					Linked_cones = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/XPJ_conus.obj"
					-- only manual is important, or we have to test the ground denivelation
				end
		  elseif FUEL_instance[0] ~= nil and FuelFinalY ~= nil and FuelFinalX ~= nil then
				if Fuel_heading_correcting_factor == nil then Fuel_heading_correcting_factor = -27 end

				if Prefilled_FuelObject == XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" then
					-- Watch your steps in load_FUEL() !
					FUEL_chg,FUEL_instance[0],rampserviceref2,FuelFinalX,FuelFinalY = Common_draw_departing_vehicles(FuelFinalX,FuelFinalY,FUEL_instance[0],"Hydrant",rampserviceref2,Fuel_heading_correcting_factor)

					if show_Cart and Fuel_heading_correcting_factor > 8 and hide_temporarily_cart == false then -- if on the starboard side :
						print("[Ground Equipment " .. version_text_SGES .. "]  Hydrant dispenser : \"move the baggage cart out of the way please !\"")
						-- need to remove temporarily the bagage cart :
						show_Cart = false
						Cart_chg = true
						hide_temporarily_cart = true
					elseif show_Bus and Fuel_heading_correcting_factor < -8 and hide_temporarily_cart == false then -- if on the port side :
						print("[Ground Equipment " .. version_text_SGES .. "]  Hydrant dispenser : \"move the port side vehicles out of the way please !\"")
						-- need to remove temporarily the bus :
						show_Bus = false
						Bus_chg = true
						show_Pax = false   
						Pax_chg = true
						hide_temporarily_cart = true
						walking_direction_changed_armed = false -- VERY important FALSE
					end

				else
					if FUEL_instance[1] ~= nil then
						_,FUEL_instance[1],rampserviceref2FK,_,_ = Common_draw_departing_vehicles(FuelFinalX,FuelFinalY,FUEL_instance[1],"FUELKIT",rampserviceref2FK,Fuel_heading_correcting_factor)
					end
					FUEL_chg,FUEL_instance[0],rampserviceref2,FuelFinalX,FuelFinalY = Common_draw_departing_vehicles(FuelFinalX,FuelFinalY,FUEL_instance[0],"FUEL",rampserviceref2,Fuel_heading_correcting_factor)
				end

				-- reset
				fuel_currentX = nil
				fuel_currentY = nil
		  else
				if FUEL_instance[1] ~= nil then
					_,FUEL_instance[1],rampserviceref2FK = common_unload("FUELKIT",FUEL_instance[1],rampserviceref2FK)
				end
				_,FUEL_instance[0],rampserviceref2 = common_unload("FUEL",FUEL_instance[0],rampserviceref2)
				FUEL_chg = false
				fuel_currentX = nil
				fuel_currentY = nil
		  end
		  if FUEL_instance[0] ~= nil and show_FUEL  then
			  draw_FUEL()
		  end
		  if FUEL_instance[0] ~= nil and FuelTruck_is_deer and SGES_deer_run_cycle ~= nil then
				if SGES_deer_run_cycle[0] < 1 then
					SGES_deer_run_cycle[0] = SGES_deer_run_cycle[0] + 0.02
				elseif SGES_deer_run_cycle[0] >= 1 then
					SGES_deer_run_cycle[0] = -1
				end
		  end
	  end
	end

	function service_object_physics_Beltloader()

    if not show_BeltLoader and PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") ~= nil and SGES_ATR_Series_cargo_door_closing_time ~= nil then
        --~ print(get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement"))
        if get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") == 1 and os.clock() < SGES_ATR_Series_cargo_door_closing_time + 40 then
            command_end("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/right")
            command_once("DWSim/ATR_Series/commands/misc/cargo/door/unlock")
            command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/movement/toggle")
        end
    elseif show_BeltLoader and PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") ~= nil and SGES_ATR_Series_cargo_door_closing_time ~= nil then
        if get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") == 2 and os.clock() < SGES_ATR_Series_cargo_door_closing_time + 40 then
            command_end("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/left")
        end
    end
    
	  if BeltLoader_chg == true then
			if show_BeltLoader then
				load_BeltLoader()
                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") == 0 then
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/movement/toggle")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/cargoLight/toggle")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/unlock")
                        command_begin("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/left")
                        set("DWSim/ATR_Series/datarefs/misc/tailStrike/prop/toggle",1)
                    end
                    SGES_ATR_Series_cargo_door_closing_time = os.clock()
                end  
			else
                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") > 1 then
                        command_end("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/left")
                        command_begin("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/right")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/cargoLight/toggle")
                        set("DWSim/ATR_Series/datarefs/misc/tailStrike/prop/toggle",0)
                    end
                    SGES_ATR_Series_cargo_door_closing_time = os.clock()
                end                
				BeltLoader_chg,BeltLoader_instance[0],rampserviceref5 =  common_unload("BeltLoader",BeltLoader_instance[0],rampserviceref5)

                --~ -- force to remove the bagage (DIRECT PATCH!!)
				_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
				_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
				_,Baggage_instance[2],rampservicerefBaggage2 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
				_,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
				_,Baggage_instance[4],rampservicerefBaggage4 = common_unload("Baggage4",Baggage_instance[4],rampservicerefBaggage4)
				ULDLoader_chg,ULDLoader_instance[1],rampserviceref722 = common_unload("ULDLoader",ULDLoader_instance[1],rampserviceref722)
                if not show_BeltLoader  and not show_RearBeltLoader then
                    show_Baggage = false
                    Baggage_chg = true
                end
			end

            


			if BeltLoader_instance[0] ~= nil then
				--draw_BeltLoader()
				local x = -1.3*(targetDoorX + 6.6)
				local z = BeltLoaderFwdPosition
				local h = -90


				-- special handling
				if PLANE_ICAO == "A306" then 		x = -1.3*(targetDoorX + 6.6)	z = BeltLoaderFwdPosition
				elseif PLANE_ICAO == "A310" then	x = -1.9*(targetDoorX + 6.6)	z = -0.55*BeltLoaderFwdPosition end
				if BeltLoaderFwdPosition >= ULDthresholdx and UseXplaneDefaultObject == true then
					x= -1.9*(targetDoorX + 8.6)
					z = BeltLoaderFwdPosition
					-- modifiers
					if targetDoorX == 0 then x = x + 3 - 1.5 * targetDoorX_alternate end-- alternate should stay zero unless modified in GUI on the go
				elseif BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
					x = -1.9*(targetDoorX + 6.6)
					z = BeltLoaderFwdPosition
					-- modifiers
					if targetDoorX == 0 then x = x + 3 - 1.5 * targetDoorX_alternate end-- alternate should stay zero unless modified in GUI on the go
				end

				-- regional turboprops
				if PLANE_ICAO == "SF34" or string.match(PLANE_ICAO,"CRJ") or ((string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and string.match(SGES_Author,"Marko")) then
					ULDLoaderFwdPositionFactor = -1.12
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+6	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.8	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif string.match(PLANE_ICAO,"DH8A") or PLANE_ICAO == "DH8D" or PLANE_ICAO == "DH8C" then
					ULDLoaderFwdPositionFactor = -1.4
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+5.2	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.5	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif string.match(PLANE_ICAO,"AT4") then
					-- ATR 42 and ATR 72
					ULDLoaderFwdPositionFactor = 2.6 -- positivive !
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+5.2	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.5	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)") then
					-- ATR 42 and ATR 72
					ULDLoaderFwdPositionFactor = 2.9 -- positivive !
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+5.2	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+5.0	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif PLANE_ICAO == "QX" or PLANE_ICAO == "AMF" or PLANE_ICAO == "SW4" then
					ULDLoaderFwdPositionFactor = -1.6
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+4.6	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif PLANE_ICAO == "ASB" then -- Breguet deux pont Provence
					ULDLoaderFwdPositionFactor = -1.1
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+5.2	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.5	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif string.match(PLANE_ICAO,"GLF") then
					ULDLoaderFwdPositionFactor = -1.4
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+5.2	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.5	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				elseif plane_has_cargo_hold_on_the_left_hand_side then
					ULDLoaderFwdPositionFactor = -1.12
					h = 90
					if UseXplaneDefaultObject == true then
						x = targetDoorX+6	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					else
						x = targetDoorX+6.8	z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
					end
				end

				-- if special distance to the fuselage was required :
				if distance_to_fuselage ~= 0 then x = x + distance_to_fuselage end


			   if PLANE_ICAO == "B742" and SGES_Author == "Felis Leopard" and sges_military_default == 1 then
					-- This 747 is for the White House (E4B modification)
					x = x + 1.4
			   end



				-- modifier apply after new cargo loader in X-Plane 12.1 :
				if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
					x = x - 3.5
					-- The engine is obstructing for the A319 case when containerized cargo is in used
					if PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" then
						z = BeltLoaderFwdPosition + 0.45
						show_PRM = false -- there is no room for the PRM truck in this case
						PRM_chg = true
					end
					Cones_chg,Cones_instance[0],rampserviceref0 = common_unload("Cones",Cones_instance[0],rampserviceref0)
					print("[Ground Equipment " .. version_text_SGES .. "] Loading the X-Plane 12.1 ULD loader object into position with geometry modifier (FWD).")
				end

				-- send it :
				if BeltLoaderFwdPosition > 2 then
					BeltLoader_chg 		= draw_static_object(x,z,h,BeltLoader_instance[0],"BeltLoader")
					FrontLoader_x = x
					FrontLoader_z = z
					-- Now for the A319 case when containerized cargo is in use, set the ULD location on the ULD loader :
					if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and (PLANE_ICAO == "A319" or PLANE_ICAO == "A19N") then z = BeltLoaderFwdPosition - 0.50 end
					if x < 0 then -- cargo hold on the right hand side
						if walking_direction == "boarding" then
							baggage_x = x - 4.2
							baggage_x_stored = baggage_x
							baggage_z = z + 0.2
							baggage_z_stored = baggage_z
							baggage_vert = 0.9
							if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vert = 0.37 end -- when those are LD3 and not baggages, the path is different

							-- modifier applies after new cargo loader in X-Plane 12.1 :
							if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
								baggage_x = baggage_x_stored + 3.5
								baggage_x_stored = baggage_x
								baggage_vert = 0.52 -- moving_deck_altitude
							end
							baggage_vert_stored = baggage_vert
							baggage_x6 = baggage_x + 0.5
							--~ baggage_z6 = baggage_z
							baggage_x6_stored = baggage_x6
							--~ baggage_z6_stored = baggage_z6
							baggage_vert6 = baggage_vert
							baggage_vert6_stored = baggage_vert
						else
							baggage_x = x + 4.2 --
							baggage_x_stored = baggage_x --
							baggage_z = z + 0.2 --
							baggage_z_stored = baggage_z --
							baggage_vert = 1.30 --
							if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vert = 1.74 end -- when those are LD3 and not baggages, the path is different

							--~ -- modifier applies after new cargo loader in X-Plane 12.1 :
							if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
								baggage_x = baggage_x_stored + 3.5
								baggage_x_stored = baggage_x
								baggage_vert = 1.79
							end

							baggage_vert_stored = baggage_vert --
							baggage_x6 = baggage_x
							--~ baggage_z6 = baggage_z
							baggage_x6_stored = baggage_x6
							--~ baggage_z6_stored = baggage_z6
							baggage_vert6 = baggage_vert
							baggage_vert6_stored = baggage_vert
						end
					else -- cargo hold on the left hand side
						if walking_direction == "boarding" then
							baggage_x = x + 4.2
							baggage_x_stored = baggage_x
							baggage_z = z - 0.2
							baggage_z_stored = baggage_z
							baggage_vert = 0.8
							baggage_vert_stored = baggage_vert
						else
							baggage_x = x - 4.2 --
							baggage_x_stored = baggage_x --
							baggage_z = z - 0.2 --
							baggage_z_stored = baggage_z --
							baggage_vert = 1.20 --
							baggage_vert_stored = baggage_vert --
						end
					end
				end
			end
	  end
	  if RearBeltLoader_chg == true then
		  if show_RearBeltLoader then
			if PLANE_ICAO ~= "SF34" and not string.match(PLANE_ICAO,"CRJ") and not string.match(PLANE_ICAO,"DH8A")  and PLANE_ICAO ~= "DH8D" and PLANE_ICAO ~= "DH8C" and PLANE_ICAO ~= "QX" and  PLANE_ICAO ~= "AMF"  and  PLANE_ICAO ~= "GLF650ER" and not plane_has_cargo_hold_on_the_left_hand_side then
				load_RearBeltLoader()
			else
				show_RearBeltLoader = false -- for airplanes with special handlling (loader on the left side)


			end
		  else
			 RearBeltLoader_chg,BeltLoader_instance[2],rampservicerefRBL =  common_unload("RearBeltLoader",BeltLoader_instance[2],rampservicerefRBL)

        --~ -- force to remove the bagage (DIRECT PATCH!!)
            _,Baggage_instance[6],rampservicerefBaggageRear =  common_unload("BaggageRear", Baggage_instance[6],rampservicerefBaggageRear)
            _,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
            _,ULDLoader_instance[2],rampserviceref7222 = common_unload("ULDLoaderplateRear",ULDLoader_instance[2],rampserviceref7222)
            if not show_BeltLoader  and not show_RearBeltLoader then
                show_Baggage = false
                Baggage_chg = true
            end
		  end
			if BeltLoader_instance[2] ~= nil then
				local x = -1.4*(targetDoorX + 8.6)
				local z = -0.9*BeltLoaderFwdPosition
				local h = -77



				if BeltLoaderFwdPosition >= ULDthresholdx  then
					z = -0.65*BeltLoaderFwdPosition
					h = -82
				end
				-- following massive user request, that was added december 2023 :
				-- allowing definition in the aircraft profile of the rear belt loader position
				if BeltLoaderRearPosition ~= nil then
					x = -1.3*(targetDoorX + 6.6)
					if BeltLoaderFwdPosition >= ULDthresholdx then x = -1.9*(targetDoorX + 7) end
					z = BeltLoaderRearPosition
					h = -88
				end


				-- if special distance to the fuselage was required :
				if distance_to_fuselage ~= 0 and BeltLoaderRearPosition == nil  then
					x = x + (0.4 * distance_to_fuselage)
					h = h - (5 * distance_to_fuselage)
				elseif distance_to_fuselage ~= 0 then
					x = x + distance_to_fuselage
					h = h - (2 * distance_to_fuselage)
					if h < -90 then h = -90 end
				end -- mod 12/2023

				-- modifier apply after new cargo loader in X-Plane 12.1 :
				if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
					x = x - 3.5
					print("[Ground Equipment " .. version_text_SGES .. "] Loading the X-Plane 12.1 ULD loader object into position with geometry modifier (REAR).")
				end

				if BeltLoaderFwdPosition > 6 then
					RearBeltLoader_chg 	= draw_static_object(x,z,h,BeltLoader_instance[2],"RearBeltLoader")
					if x < 0 then
						baggage_x2 = x - 6
						-- modifier apply after new cargo loader in X-Plane 12.1 :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
							baggage_x2 = x - 2
						end
					else
						baggage_x2 = x + 6
						-- modifier apply after new cargo loader in X-Plane 12.1 :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
							baggage_x2 = x + 2
						end
					end
					baggage_z2 = z
				end
				RearLoader_x = x
				RearLoader_z = z
				if walking_direction == "boarding" then
					baggage_x6 = x - 4.2
					baggage_x6_stored = baggage_x6
					baggage_z6 = z + 0.2
					baggage_z6_stored = baggage_z6
					baggage_vert6 = 0.9
					if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vert6 = 0.37 end -- when those are LD3 and not baggages, the path is different

					-- modifier applies after new cargo loader in X-Plane 12.1 :
					if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
						baggage_x6 = baggage_x6_stored + 3.5
						baggage_x6_stored = baggage_x6
						baggage_vert6 = 0.52 -- moving_deck_altitude
					end

					baggage_vert6_stored = baggage_vert6
				else
					baggage_x6 = x + 4.2 --
					baggage_x6_stored = baggage_x6 --
					baggage_z6 = z + 0.2 --
					baggage_z6_stored = baggage_z6 --
					baggage_vert6 = 1.30 --
					if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vert6 = 1.74 end -- when those are LD3 and not baggages, the path is different

					--~ -- modifier applies after new cargo loader in X-Plane 12.1 :
					if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
						baggage_x6 = baggage_x6_stored + 3.5
						baggage_x6_stored = baggage_x6
						baggage_vert6 = 1.79
					end

					baggage_vert6_stored = baggage_vert6 --
				end
			end
	  end


	  if BulkLoader_chg == true and (BeltLoaderRearPosition ~= nil or (heliDollyObject ~= nil and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1)) then
			if show_BulkLoader then
				load_BulkLoader()
				if show_Catering then
					show_Catering = false
					Catering_chg = true
				end
				if config_helper then print("[Ground Equipment " .. version_text_SGES .. "] SGES has loaded the bulk loader.") end
			else
				BulkLoader_chg,BeltLoader_instance[3],rampservicerefBulk =  common_unload("BulkLoader",BeltLoader_instance[3],rampservicerefBulk)
				if config_helper then print("[Ground Equipment " .. version_text_SGES .. "] SGES has unloaded the bulk loader.") end
			end

			if BeltLoader_instance[3] ~= nil then
				--draw_BeltLoader()
				local x = (-0.8*(targetDoorX + 8.6)) -- tempo; updated below
				local z = -10 -- tempo
				local h = -83 -- tempo
				local nature = "BulkLoader"
				if bulkloader_longitudinal_factor == nil then bulkloader_longitudinal_factor = 0 end

				if BulkLoaderObject == XPlane_Ramp_Equipment_directory   .. "Tug660_Up_1.obj" then
					h= 97
					x = (-0.55*(targetDoorX + 8.6))
				    z = BeltLoaderRearPosition - 3.60
				elseif BulkLoaderObject == heliDollyObject then -- when this object is used as heli dolly under helicopters conditions
					h= 97
				    z = 150 -- watch it ! terrain is probed there, do not change that value !
					x = 0
					nature = "heliDolly"
				elseif BeltLoaderRearPosition ~= nil then
					x = (-0.8*(targetDoorX + 8.6))
					z = BeltLoaderRearPosition - 4
					h = -83
				end

				if config_helper then print("[Ground Equipment " .. version_text_SGES .. "] Drawing for the bulk loader.") end

				if distance_to_fuselage ~= 0 then x = x + 0.5 * distance_to_fuselage end

				BulkLoader_chg 		= draw_static_object(x,z + bulkloader_longitudinal_factor,h,BeltLoader_instance[3],nature)
				--~ BulkLoader_chg =  false
			end
		end
	  if ULDLoader_chg == true then
		  if show_ULDLoader then
			load_ULDLoader()
			if PLANE_ICAO == "B77L" and string.find(SGES_Author,"FlightFactor") and sges_EngineState[0] < 10 then
				if XPLMFindDataRef("1-sim/anim/doorCargo") ~= nil  then set("1-sim/anim/doorCargo",0.85) end
				if XPLMFindDataRef("1-sim/anim/cargoDoorBar") ~= nil  then set("1-sim/anim/cargoDoorBar",1) end -- 1 removes it ! 0 displays the barrier !
				if XPLMFindDataRef("1-sim/anim/doorFwd") ~= nil  then set("1-sim/anim/doorFwd",1) end
				if XPLMFindDataRef("1-sim/anim/doorAft") ~= nil  then set("1-sim/anim/doorAft",1) end
			end
		  else
			if PLANE_ICAO == "B77L" and string.find(SGES_Author,"FlightFactor") then
				if XPLMFindDataRef("1-sim/anim/doorCargo") ~= nil  then set("1-sim/anim/doorCargo",0) end
				if XPLMFindDataRef("1-sim/anim/cargoDoorBar") ~= nil  then set("1-sim/anim/cargoDoorBar",0) end -- 1 removes it ! 0 displays the barrier !
				if XPLMFindDataRef("1-sim/anim/doorFwd") ~= nil  then set("1-sim/anim/doorFwd",0) end
				if XPLMFindDataRef("1-sim/anim/doorAft") ~= nil  then set("1-sim/anim/doorAft",0) end
			end
			show_CargoULD = false
			CargoULD_chg = true
			-- apply this directly :
			CargoULD_chg,Baggage_instance[5],rampservicerefBaggage5 = common_unload("CargoULD",Baggage_instance[5],rampservicerefBaggage5)

			-- then
			ULDLoader_chg,ULDLoader_instance[0],rampserviceref72 = common_unload("ULDLoader",ULDLoader_instance[0],rampserviceref72)

			--unload_ULDLoader()
		  end


		  if ULDLoader_instance[0] ~= nil then
			if ULDLoaderFwdPositionFactor == nil then ULDLoaderFwdPositionFactor = 1.1 end
			-- then :
			if ULDLoaderLateralPositionFactor == nil then ULDLoaderLateralPositionFactor = 10 end
			local x = targetDoorX + ULDLoaderLateralPositionFactor
			if string.match(AIRCRAFT_PATH, "A310") and string.match(SGES_Author,"CremonaSoft") then x = targetDoorX+11 end
			local z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition
			local h = 90
			if UseXplaneDefaultObject == true then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], targetDoorX+15, ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition, sges_gs_plane_head[0] )
				if PLANE_ICAO == "A310" then			x = targetDoorX-7.5				y = 11				h = -90
				elseif PLANE_ICAO == "A3ST" then			x = targetDoorX-7.5				y = -12.8			h = -90
				end
			else
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], targetDoorX+10, ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition, sges_gs_plane_head[0] )
				if PLANE_ICAO == "A310" then			x = targetDoorX-3.5				y = 11				h = -90
				elseif PLANE_ICAO == "A3ST" then			x = targetDoorX-3.5				y = -11.8			h = -90
				end

				if string.find(Prefilled_CargoDeck_ULDLoaderObject,"cargo_loader_ch70w") then
					x = x + 3
				end
				-- doesn't work for big airplanes so I add :
				if  BeltLoaderFwdPosition >= ULDthresholdx  and string.find(Prefilled_CargoDeck_ULDLoaderObject,"cargo_loader_ch70w") then
					x = x + 3
				end

				if string.find(Prefilled_CargoDeck_ULDLoaderObject,"cLoader.obj") or string.find(Prefilled_CargoDeck_ULDLoaderObject,"ContainerLoader.obj") then --77F FF/STS
					if reuse_lateral_factor == nil then reuse_lateral_factor = 1.7 end
					x = x + reuse_lateral_factor
					print("[Ground Equipment " .. version_text_SGES .. "] Adjusting the location of the special animated cargo loader : " .. reuse_lateral_factor .. " for the " .. PLANE_ICAO ..".")
				end

			end

			if (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) and IsPassengerPlane == 0 then
				x = x - 0.9
				-- definitively change linked cones for a single cone to not disturb the ULD loader on main cargo deck
				if Linked_cones ~= Prefilled_ConeObject then
					Cones_chg,Cones_instance[1],rampserviceref3 = common_unload("BAe146QTCones",Cones_instance[1],rampserviceref3)
					Linked_cones = Prefilled_ConeObject
					Cones_chg =  true
				end
			end
			x = x + lateral_factor_ULDLoader
			z = z + longitudinal_factor3_ULDLoader
			uld_x = x
			if CargoDeck_ULDLoaderObject == "highly_high_variant" and string.find(Prefilled_CargoDeck_ULDLoaderObject,"cLoader.obj") then --77F FF/STS
				uld_x = x + 4.5
			elseif CargoDeck_ULDLoaderObject == "highly_high_variant_toliss" and string.find(Prefilled_CargoDeck_ULDLoaderObject,"ContainerLoader.obj") then -- Toliss cargo loader
				uld_x = x + 1
				h = h + 180
			end
			uld_x_stored = uld_x
			uld_z = z
			ULDLoader_chg = draw_static_object(x,z,h,ULDLoader_instance[0],"ULD Loader")
		  end
	  end
	end


	function service_object_physics_XPlane_stairs()
	  if Stairs_chg == true then
		  if show_Stairs then
			  load_Stairs()
		  else
			Stairs_chg,Stairs_instance[0],rampserviceref6 = common_unload("Stairs",Stairs_instance[0],rampserviceref6)
			--unload_Stairs()
		  end
		  if Stairs_instance[0] ~= nil then
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
			-- if UseXplaneDefaultObject then DeltaX = 3 else DeltaX = 6.5 end
			local DeltaX = 9 -- tempo, made the object away, interest is ambiance
			if BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then DeltaX = 10 end
			local x = targetDoorX + DeltaX
			local z = -1 * targetDoorZ
			local h = 90 + 180
			if UseXplaneDefaultObject then h = 90+180	end
			-- specific airplane adaptations for Mark I stairs : ------------ --
			if PLANE_ICAO == "C47" or PLANE_ICAO == "DC3" then
				x = targetDoorX + 3.5
				z = targetDoorZ + 0.5
				--
				x = targetDoorX + 0.6
				z = targetDoorZ + 2.3
				h = 90 + 201
			end
			-- -------------------------------------------------------------- --
			if BeltLoaderFwdPosition >= 14 and show_StopSign and not show_VDGS then
				x = 0
				z = 16.6
				h = 270 -- for the fun
				-- when the follow me is visible, move the marshaller a bit to the side :
				if show_FM then x = 1.2 end

				Stairs_chg = draw_static_object(x, z, h,Stairs_instance[0],"MarshallerStairs")
			else
				Stairs_chg = draw_static_object(x+ targetDoorX_alternate, z+ targetDoorZ_alternate, h+ targetDoorH_alternate,Stairs_instance[0],"Stairs")
			end

		  end
	  end
	end


	function service_object_physics_Bus()
	  if Bus_chg == true then
		  if stairs_authorized and not option_StairsXPJ_override and sges_openSAM ~= nil and sges_openSAM[0] == 2 then show_Bus = false end -- patch to prevent bus with an Open SAM jetway when stairs are authorized

		  if show_Bus and (stairs_authorized or option_StairsXPJ_override) then
			load_Bus()

			--print("[Ground Equipment " .. version_text_SGES .. "]  load_Bus")
		  elseif Bus_instance[0] ~= nil and BusFinalX ~= nil and BusFinalY ~= nil then

			if boarding_from_the_terminal then
				if Bus_instance [1] ~= nil then _,Bus_instance[1],rampserviceref7L = common_unload("BusLight",Bus_instance[1],rampserviceref7L) end -- there is no real bus here, so remove the aiming cue immediately
				Bus_chg,Bus_instance[0],rampserviceref7 = common_unload("Bus",Bus_instance[0],rampserviceref7) -- there is no real bus here, so remove the aiming cue immediately
				print("REMOVING TERMINAL DESTINATION")
				boarding_from_the_terminal = false
				if SGES_mirror then BusFinalX = -1 * BusFinalX end
			else
				if Bus_instance [1] ~= nil then _,Bus_instance[1],rampserviceref7L,_,_ = Common_draw_departing_vehicles(BusFinalX,BusFinalY,Bus_instance[1],"BusLight",rampserviceref7L,15) end -- flag bus to allow the lights to turn with the 3D model
				Bus_chg,Bus_instance[0],rampserviceref7,BusFinalX,BusFinalY = Common_draw_departing_vehicles(BusFinalX,BusFinalY,Bus_instance[0],"Bus",rampserviceref7,15)
			end
			-- reset
			currentXbus = nil
			currentYbus = nil
			currentX = nil
			currentY = nil
		  else
			Bus_chg,Bus_instance[0],rampserviceref7 = common_unload("Bus",Bus_instance[0],rampserviceref7)
			_,Bus_instance[1],rampserviceref7L = common_unload("BusLight",Bus_instance[1],rampserviceref7L)
			-- reset
			currentXbus = nil
			currentYbus = nil
			currentX = nil
			currentY = nil
			if config_helper ~= nil and config_helper then print("[Ground Equipment " .. version_text_SGES .. "] Bus object unloaded.") end
		  end
		  if show_Bus and Bus_instance[0] ~= nil then
			  draw_Bus()
		  end
	  end

	end


	function service_object_physics_Catering_Cleaning()
		if Cleaning_chg == true then -- also used in flight as accidented vehicle
			  if show_Cleaning then
				  load_Cleaning()
                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") == 0 then
                        command_once("DWSim/ATR_Series/commands/misc/cabin/doors/catering/door/toggle")
                    end
                end
			  --~ elseif Cleaning_instance[0] ~= nil and CleaningFinalX ~= nil then
					--~ Cleaning_chg,Cleaning_instance[0],rampserviceref4,CleaningFinalX,CleaningFinalX = Common_draw_departing_vehicles(CleaningFinalX,CleaningFinalX,Cleaning_instance[0],"Cleaning",rampserviceref4,10)
					--~ -- reset
					--~ CleaningFinalX = nil
					--~ CleaningFinalX = nil
			  else
                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") == 1 then
                        command_once("DWSim/ATR_Series/commands/misc/cabin/doors/catering/door/toggle")
                    end
                end
				 Cleaning_chg,Cleaning_instance[0],rampserviceref4 = common_unload("Cleaning",Cleaning_instance[0],rampserviceref4)
				 _,Cleaning_instance[1],rampserviceref4L = common_unload("CleaningLight",Cleaning_instance[1],rampserviceref4L)
				 --unload_Cleaning()
			  end
			  if Cleaning_instance[0] ~= nil and show_Cleaning then
				local x = 8
				local z = -2.35*math.abs(BeltLoaderFwdPosition)
				if show_FireVehicleAhead == false then -- normal use of the truck on parking stand
					objpos_value[0].roll = 0
					objpos_value[0].pitch = 0
					if SecondStairsFwdPosition ~= - 30 and SecondStairsFwdPosition < -12 then -- if SecondStairsFwdPosition is defined in the aircraft config
						z = SecondStairsFwdPosition - 9
					end
					-- then peculiarities :
					if PLANE_ICAO == "QX" or PLANE_ICAO == "AMF" or PLANE_ICAO == "SW4" then
						x = -4.5*math.abs(BeltLoaderFwdPosition)
					elseif PLANE_ICAO == "A346" then
						x = 10
						z = -0.5*math.abs(BeltLoaderFwdPosition)
					elseif PLANE_ICAO == "AT76" then
						x = 2
						z = -6.5*math.abs(BeltLoaderFwdPosition)
					end
					-- with an X-Plane 12.1.4 vehicle, I need to back it a little bit
					if string.find(Prefilled_CleaningTruckObject,"airsideops")	then
						z = z - 5
					end

				else -- use the object as if on the crash site, usefull for me as a simmer helicopter flyer
					x = -1
					z = DistanceToCrashSite+20
					objpos_value[0].roll = 20
					objpos_value[0].pitch = -5
				end
				-- send it :
				Cleaning_chg = draw_static_object(x,z,15,Cleaning_instance[0],"Cleaning")
				if Cleaning_instance[1] ~= nil then _ = draw_static_object(x,z,15,Cleaning_instance[1],"CleaningLight") end
			end
		end
		-----------------------------------------------------------------------
		if sges_gs_gnd_spd[0] < 4 and Catering_chg == true then
			  if show_Catering then
				if show_Chocks and PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104 chocks
					set("Colimata/F104_A_SW_DOORS_gun_front_i",1)
					set("Colimata/F104_A_SW_DOORS_avionics_i",1)
					set("Colimata/F104_A_SW_DOORS_electrics_i",1)
					set("Colimata/F104_A_SW_GROUND_pins_i",1)
				end
				if Catering_instance[0] == nil and PLANE_ICAO == "DH8D" and AIRCRAFT_FILENAME == "Q4XP.acf" then				command_once("FJS/Q4XP/Animation/Toggle_Rear_Right_Cabin_Door")				end

                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") == 0 then
                        command_once("DWSim/ATR_Series/commands/misc/cabin/doors/catering/door/toggle")
                    end
                end

				if dataref_to_open_the_door ~= nil then
					if dataref_to_open_the_door == "XCrafts/doors/front_main" and string.match(PLANE_ICAO,"E") then			-- Eùmbraer ERJ
						if XPLMFindDataRef("XCrafts/doors/front_service") ~= nil then
							if get("XCrafts/doors/front_service") == 0 then -- open the door if closed
								command_once("XCrafts/ERJ/service_door")
							end
						end
					elseif dataref_to_open_the_door == "AirbusFBW/PaxDoorModeArray" then -- toliss
						if PLANE_ICAO == "A319" then set_array(dataref_to_open_the_door,3,target_to_open_the_door) end
						if PLANE_ICAO == "A320" or PLANE_ICAO == "A20N" then set_array(dataref_to_open_the_door,3,target_to_open_the_door) end
						if PLANE_ICAO == "A321" or PLANE_ICAO == "A21N" then set_array(dataref_to_open_the_door,7,target_to_open_the_door) end
						if PLANE_ICAO == "A339" then set_array(dataref_to_open_the_door,7,target_to_open_the_door) end
						if PLANE_ICAO == "A346" then set_array(dataref_to_open_the_door,7,target_to_open_the_door) end
					end
				end


				load_Catering()

				-- remove bulk loader, 3D conflict !
				if show_BulkLoader and SGES_IsHelicopter ~= nil and SGES_IsHelicopter ~= 1  then
					show_BulkLoader = false
					BulkLoader_chg = true
				end
			  else

				if Catering_instance[0] ~= nil and PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104 chocks
					set("Colimata/F104_A_SW_DOORS_gun_front_i",0)
					set("Colimata/F104_A_SW_DOORS_gun_rear_i",0)
					set("Colimata/F104_A_SW_DOORS_avionics_i",0)
					set("Colimata/F104_A_SW_DOORS_electrics_i",0)
				end
				if Catering_instance[0] ~= nil and PLANE_ICAO == "DH8D" and AIRCRAFT_FILENAME == "Q4XP.acf" then				command_once("FJS/Q4XP/Animation/Toggle_Rear_Right_Cabin_Door")				end


                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    if get("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") == 1 then
                        command_once("DWSim/ATR_Series/commands/misc/cabin/doors/catering/door/toggle")
                    end
                end
                
				if dataref_to_open_the_door ~= nil then
					if dataref_to_open_the_door == "XCrafts/doors/front_main" and string.match(PLANE_ICAO,"E") then			-- Eùmbraer ERJ
						if XPLMFindDataRef("XCrafts/doors/front_service") ~= nil then
							if get("XCrafts/doors/front_service") == 1 then -- close the door if open
								command_once("XCrafts/ERJ/service_door")
							end
						end
					elseif dataref_to_open_the_door == "AirbusFBW/PaxDoorModeArray" then -- toliss
						if PLANE_ICAO == "A319" then set_array(dataref_to_open_the_door,3,target_to_open_the_door-1) end
						if PLANE_ICAO == "A320" or PLANE_ICAO == "A20N" then set_array(dataref_to_open_the_door,3,target_to_open_the_door-1) end
						if PLANE_ICAO == "A321" or PLANE_ICAO == "A21N" then set_array(dataref_to_open_the_door,7,target_to_open_the_door-1) end
						if PLANE_ICAO == "A339" then set_array(dataref_to_open_the_door,7,target_to_open_the_door-1) end
						if PLANE_ICAO == "A346" then set_array(dataref_to_open_the_door,7,target_to_open_the_door-1) end
					end
				end

				Catering_chg,Catering_instance[0],rampserviceref8 = common_unload("Catering",Catering_instance[0],rampserviceref8)
				Catering_chg,Catering_instance[1],rampserviceref8h = common_unload("CateringHighPart",Catering_instance[1],rampserviceref8h)
				Catering_chg,Catering_instance[2],rampserviceref8hE = common_unload("CateringElevator",Catering_instance[2],rampserviceref8hE)
				--unload_Catering()
				CatObject = nil
				if CateringHighPart_is_night_lighting ~= nil then CateringHighPart_is_night_lighting = nil end
			  end
			  if Catering_instance[0] ~= nil then
				local x = -targetDoorX-deltaDoorX-1
				local z = -1.35*math.abs(BeltLoaderFwdPosition)

				if SecondStairsFwdPosition ~= - 30 and SecondStairsFwdPosition < -6 then -- if SecondStairsFwdPosition is defined in the aircraft config
					z = SecondStairsFwdPosition
				end

				if SGES_Embraer_catering_is_small == nil then SGES_Embraer_catering_is_small = true end
				if PLANE_ICAO == "A306" then
					z = -1.25*math.abs(BeltLoaderFwdPosition)
				elseif string.match(AIRCRAFT_PATH,"146") then
					z = -1.70*math.abs(BeltLoaderFwdPosition)
				elseif PLANE_ICAO == "SF34" or PLANE_ICAO == "QX" or PLANE_ICAO == "AMF" or PLANE_ICAO == "SW4" then
					z = -2*math.abs(BeltLoaderFwdPosition)
                elseif PLANE_ICAO == "AT76" then
					x = -4.4
                    if string.find(CatObject,"airside") then x = -2.5 end
					z = -8.9
				elseif PLANE_ICAO == "B742" then
					z = -23.5
				elseif PLANE_ICAO == "A346" then
					z = -0.85*math.abs(BeltLoaderFwdPosition)
				elseif PLANE_ICAO == "MD11" and IsPassengerPlane == 0 then
					z = -1.20*math.abs(BeltLoaderFwdPosition)
				elseif string.match(PLANE_ICAO,"CRJ") then
					x = -targetDoorX-8
					z = 2*math.abs(BeltLoaderFwdPosition)
				elseif (string.match(PLANE_ICAO,"E4") or string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13") or string.match(PLANE_ICAO,"E3")) and string.match(SGES_Author,"Marko") then
					x = -targetDoorX-3.75
					if targetDoorZ ~= nil then
						z = -targetDoorZ - 1.30
					else
						z = 2*math.abs(BeltLoaderFwdPosition)
					end
				elseif PLANE_ICAO == "MD88" then
					x = 2
					z = - (BeltLoaderFwdPosition + 5.5)
				elseif PLANE_ICAO == "E170" and SGES_Embraer_catering_is_small then
					x = 9
					z = BeltLoaderFwdPosition - 1
				elseif PLANE_ICAO == "E175" and SGES_Embraer_catering_is_small then
					x = 10
					z = BeltLoaderFwdPosition - 1
				elseif PLANE_ICAO == "E19L" and SGES_Embraer_catering_is_small then
					x = 7
					z = BeltLoaderFwdPosition - 2
				elseif PLANE_ICAO == "MD82" or PLANE_ICAO == "MD90" then
					x = -targetDoorX-9
					z = BeltLoaderFwdPosition + 5.5
				elseif PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then
					x = -targetDoorX - 7
					z = 1.40*math.abs(BeltLoaderFwdPosition)
				end
				local object_hdg_correction= - 85
				if SGES_Embraer_catering_is_small and (string.match(PLANE_ICAO,"B46") or PLANE_ICAO == "RJ70" or PLANE_ICAO == "RJ85" or PLANE_ICAO == "RJ1H" or string.match(PLANE_ICAO,"DH8A") or PLANE_ICAO == "DH8C" or PLANE_ICAO == "DH8D" or string.match(PLANE_ICAO,"AT4") or string.match(PLANE_ICAO,"GLF650ER") or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)")) then
                    if SGES_Author ~= "Kostas Koronakis, Dimitris Koronakis, Andrzej Borysewicz" then
                        z = -2.25*math.abs(BeltLoaderFwdPosition)
                        object_hdg_correction = 150 -- make room for the baggage cart
                    end
                end
                if PLANE_ICAO == "AT76" then
                    object_hdg_correction = 101
				end
				-- At the White House
				if CatObject == SAM_object_3 or CatObject == SAM_object_1 or CatObject == SAM_object_2 then
					x = 7*x
					object_hdg_correction = 150
				end
				if (string.match(PLANE_ICAO,"E4") or string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13") or string.match(PLANE_ICAO,"E3")) and string.match(SGES_Author,"Marko") then
					object_hdg_correction = 90
				end
				if CatObject == Dayonly_truck_flatbed_01 then
					object_hdg_correction = 90
				end
				local x_higher_part = x
				local z_higher_part = z

				-- When this is an X-Plane 12.4.1 object, allow more space with the fuselage
				if CatObject ~= nil and string.find(CatObject,"Common_Elements/Vehicles") and User_Custom_Prefilled_CateringObject_1241 then
					x = 1.267 * x
					x_higher_part = x * 0.79
				-- When this is an X-Plane 12.1.4 object, allow more room toward the fuselage
				elseif CatObject ~= nil and string.find(CatObject,"Common_Elements/Vehicles") then
					x = 1.25 * x
				end

				if protect_the_aircraft then
					x = x - 20
					x_higher_part = x_higher_part - 20
					z = z - 3
					z_higher_part = z_higher_part - 3
				end

				draw_static_object(x,z,object_hdg_correction,Catering_instance[0],"Catering")
				--"CateringHighPart" is only a good keyword here for the elevated vehicles, otherwise trouble trouble :
				if CateringHighPart_is_night_lighting ~= nil and CateringHighPart_is_night_lighting then
					Catering_chg = draw_static_object(x,z,object_hdg_correction,Catering_instance[1],"CateringLight") -- when it's the night lighting of X-Plane 12.1.4 van
				else
					Catering_chg = draw_static_object(x_higher_part,z_higher_part,object_hdg_correction,Catering_instance[1],"CateringHighPart") -- otherwise use CateringHighPart to affect the elevation
				end

				if Catering_instance[2] ~= nil then
					Catering_chg = draw_static_object(x,z,object_hdg_correction,Catering_instance[2],"CateringElevator") -- when it's the night lighting of X-Plane 12.1.4 van
				end
		  end
	  end
	end

	function service_object_physics_PRM()
	  if PRM_chg == true then
		  if show_PRM then
			  load_PRM()
			  -- make more space :
			  show_Cart = false
			  Cart_chg = true -- reset the baggage cart to the new positions
		  else
			PRM_chg,PRM_instance[0],rampservicerefPRM  = common_unload("PRM",PRM_instance[0],rampservicerefPRM)
			PRM_chg,PRM_instance[1],rampservicerefPRM2 = common_unload("PRMHighPart",PRM_instance[1],rampservicerefPRM2)
			--unload_PRM()
			if ServiceDoor1R ~= nil and ServiceDoor1R == target_to_open_the_door then
				ServiceDoor1R = target_to_open_the_door-1

			end
			if dataref_to_open_the_door ~= nil then
				if dataref_to_open_the_door == "XCrafts/doors/front_main" and string.match(PLANE_ICAO,"E") then			-- Eùmbraer ERJ
					if XPLMFindDataRef("XCrafts/doors/front_service") ~= nil then
						if get("XCrafts/doors/front_service") == 1 then -- close the door if open
							command_once("XCrafts/ERJ/service_door")
						end
					end
				end
			end
			if PRMHighPart_is_night_lighting ~= nil then PRMHighPart_is_night_lighting = nil end
		  end

		  if PRM_instance[0] ~= nil then
			local x = -targetDoorX-deltaDoorX-1.3-targetDoorX_alternate
			local z = -targetDoorZ+targetDoorZ_alternate
			local PRM_heading = -94



			if string.match(PLANE_ICAO,"B46") or PLANE_ICAO == "RJ70" or PLANE_ICAO == "RJ85" or PLANE_ICAO == "RJ1H" then
				object_hdg_correction = 150 -- make room for the baggage cart
				x = -targetDoorX-deltaDoorX-2+targetDoorX_alternate
			end

			-- when we use the X-Plane 12 ambulance_us object, we need to back it a little bit
			if (string.find(Prefilled_CateringObject,"ambulance_us") or string.find(Prefilled_CateringObject,"ambulance_eu"))
			or (PRMHighPart_is_night_lighting ~= nil and PRMHighPart_is_night_lighting)
			then
				z = z + 16 + math.abs(BeltLoaderFwdPosition)
				x = 0
				PRM_heading = 120
				if SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 and get_hospital_ambulance then
					z = targetDoorZ
					x = -10
					PRM_heading = 87
				end
			end

			if (PLANE_ICAO == "A319" or PLANE_ICAO == "A19N") and Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and show_BeltLoader then
				x = x - 15
				z = z + 5
				PRM_heading = -74
			end

			-- alternate variables should stay zero if untouched in the GUI
                      draw_static_object(x,z,PRM_heading,PRM_instance[0],"PRM")
			PRM_chg = draw_static_object(x,z,PRM_heading,PRM_instance[1],"CateringHighPart") -- flag is important
			--"CateringHighPart" is only a good keyword here for the elevated vehicles, otherwise trouble trouble :
			if (string.find(Prefilled_CateringObject,"ambulance_us") or string.find(Prefilled_CateringObject,"ambulance_eu")) or (PRMHighPart_is_night_lighting ~= nil and PRMHighPart_is_night_lighting) then
				PRM_chg = draw_static_object(x,z,PRM_heading,PRM_instance[1],"PRMLight") -- when it's the night lighting of X-Plane 12.1.4 van
			else
				PRM_chg = draw_static_object(x,z,PRM_heading,PRM_instance[1],"CateringHighPart") -- otherwise use CateringHighPart to affect the elevation
			end


			if index_to_open_the_door ~= nil then
				local index_to_open_the_service_door = index_to_open_the_door + 1
				if string.match(AIRCRAFT_PATH,"146") then index_to_open_the_service_door = index_to_open_the_door + 2 end
				if dataref_to_open_the_door ~= nil and index_to_open_the_service_door ~= nil then
					if dataref_to_open_the_door == "laminar/B738/door/fwd_L_toggle" and string.match(PLANE_ICAO,"B73") then			-- ZIBO / LevelUp
						command_once("laminar/B738/door/fwd_R_toggle")
					elseif dataref_to_open_the_door == "XCrafts/doors/front_main" and string.match(PLANE_ICAO,"E") then			-- Eùmbraer ERJ
						command_once("XCrafts/ERJ/service_door")
					elseif PLANE_ICAO ~= "MD88" and PLANE_ICAO ~= "MD11" then -- those ones have commands, not datarefs
						if ServiceDoor1R == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil then
							dataref("ServiceDoor1R",dataref_to_open_the_door,"writable",index_to_open_the_service_door)
						end
						if show_PRM and ServiceDoor1R ~= nil and ServiceDoor1R < target_to_open_the_door then
							ServiceDoor1R = target_to_open_the_door
							print("[Ground Equipment " .. version_text_SGES .. "] open the service door with " .. dataref_to_open_the_door .. ":" .. index_to_open_the_service_door)
						end
					end
				--~ elseif dataref_table_to_open_the_door ~= nil then -- second case when the dataref is a table !
					--~ if ServiceDoor1R == nil and XPLMFindDataRef(dataref_table_to_open_the_door_table) ~= nil then
						--~ ServiceDoors = dataref_table(dataref_table_to_open_the_door_table,"writable")
						--~ ServiceDoor1R = ServiceDoors[index_to_open_the_service_door]
						--~ print("[Ground Equipment " .. version_text_SGES .. "] open the door with dataref table " .. dataref_table_to_open_the_door_table .. ":" .. index_to_open_the_door)
					--~ end
					--~ if show_PRM and ServiceDoor1R ~= nil and ServiceDoor1R < target_to_open_the_door then
						--~ ServiceDoor1R = target_to_open_the_door
						--~ print("[Ground Equipment " .. version_text_SGES .. "] open the door with dataref table " .. dataref_table_to_open_the_door_table .. ":" .. index_to_open_the_door+1)
					--~ end
				end
			end


		  end
	  end

	end

	function service_object_physics_Follow_me()
		if math.abs(sges_gs_gnd_spd[0]) > 0.08 and show_FM and approaching_TargetMarker <= 2 then
			FM_chg = true               -- dynamic vehicle
		end
	  if FM_chg == true then
		  if show_FM then
			  load_FM()
		  else
			FM_chg,FM_instance[0],rampserviceref53 = common_unload("FM",FM_instance[0],rampserviceref53)
			--unload_FM()
			parameter_TM = nil
		  end
		  if FM_instance[0] ~= nil then
			  draw_FM()
			if approaching_TargetMarker > 2 then FM_chg = false parameter_TM = nil end  -- locking position of car

			--auto hide when in runway configuration :
			if show_FM and sges_strobe_lights_on ~= nil and sges_landing_lights_on ~= nil and sges_strobe_lights_on[0] == 1 and sges_landing_lights_on[0] == 1 and sges_gs_gnd_spd[0] > 1 then
				show_FM = false
				FM_chg = true
				print("[Ground Equipment " .. version_text_SGES .. "] Approaching the runway perhaps ? Auto-hide the follow-me with landing lights and strobe both ON.")
			end
		  end
	  end

	end


	function service_object_physics_EMS()
		if math.abs(sges_gs_gnd_spd[0]) > 0.2 and show_FireVehicleAhead == false and show_Watersalute == false and show_FireVehicle and show_Pelicandrome == false then
			FireVehicle_chg = true               -- dynamic vehicle
		end
		if FireVehicle_chg == true then
			if show_FireVehicle then
				if not show_Pelicandrome and FireVehicle_instance[3] ~= nil then
					_,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
				end
				load_FireVehicle()
			else
                _,Force_instance[12],rampservicerefForce12 = common_unload("ForceVehicle",Force_instance[12],rampservicerefForce12)
                _,Force_instance[11],rampservicerefForce11 = common_unload("ForceVehicle",Force_instance[11],rampservicerefForce11)
                _,Force_instance[10],rampservicerefForce10 = common_unload("ForceVehicle",Force_instance[10],rampservicerefForce10)
                _,Force_instance[9],rampservicerefForce9 = common_unload("ForceVehicle",Force_instance[9],rampservicerefForce9)
                _,Force_instance[8],rampservicerefForce8 = common_unload("ForceVehicle",Force_instance[8],rampservicerefForce8)
                _,Force_instance[7],rampservicerefForce7 = common_unload("ForceVehicle",Force_instance[7],rampservicerefForce7)
                _,Force_instance[6],rampservicerefForce6 = common_unload("ForceVehicle",Force_instance[6],rampservicerefForce6)
                _,Force_instance[5],rampservicerefForce5 = common_unload("ForceVehicle",Force_instance[5],rampservicerefForce5)
                _,Force_instance[4],rampservicerefForce4 = common_unload("ForceVehicle",Force_instance[4],rampservicerefForce4)
                _,Force_instance[3],rampservicerefForce3 = common_unload("ForceVehicle",Force_instance[3],rampservicerefForce3)
                _,Force_instance[2],rampservicerefForce2 = common_unload("ForceVehicle",Force_instance[2],rampservicerefForce2)
                _,Force_instance[1],rampservicerefForce1 = common_unload("ForceVehicle",Force_instance[1],rampservicerefForce1)

				_,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
				_,FireVehicle_instance[2],rampserviceref71b = common_unload("FireVehicle",FireVehicle_instance[2],rampserviceref71b)
				_,FireVehicle_instance[1],rampserviceref71L = common_unload("FireVehicle",FireVehicle_instance[1],rampserviceref71L)
				FireVehicle_chg,FireVehicle_instance[0],rampserviceref71 = common_unload("FireVehicle",FireVehicle_instance[0],rampserviceref71)
				--unload_FireVehicle()
			end
			if FireVehicle_instance[0] ~= nil then
				draw_FireVehicle()
				if math.abs(sges_gs_gnd_spd[0]) <= 0.2 or show_Watersalute or show_FireVehicleAhead or show_Pelicandrome then
					FireVehicle_chg = false               -- stop drawing dynamic vehicle
				end
			end
			if Force_instance[1] ~= nil then
				draw_Force()
			end
		end

	end

	function service_object_physics_ArrestorSystem()

	  if ArrestorSystem_chg == true then
		  if show_ArrestorSystem then
                print("Load ArrestorSystem")
			  load_ArrestorSystem()
		  elseif ArrestorSystem_instance[0] ~= nil then
                print("Remove ArrestorSystem")
			ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
			--unload_ArrestorSystem()
                ArrestorSystem_chg = false   
		  elseif ArrestorSystem_instance[0] ~= nil then
                print("Nothing to remove for the ArrestorSystem")
                ArrestorSystem_chg = false   
		  end
		  if ArrestorSystem_instance[0] ~= nil then
                print("Draw ArrestorSystem")
			draw_ArrestorSystem()
			ArrestorSystem_chg = false      
		  end
	   end

	end


	function service_object_physics_WildFire()
		if FireSmoke_chg == true then
			if show_FireSmoke then
				load_FireSmoke()
				if sges_fire_retardant_m == nil then dataref("sges_fire_retardant_m","sim/flightmodel/weight/m_jettison",readonly) end
			else
				FireSmoke_chg,FireSmoke_instance[0],rampserviceref710 = common_unload("FireSmoke",FireSmoke_instance[0],rampserviceref710)
				sges_fire_retardant_m = nil
				sges_fire_retardant_m_stored = nil
				--unload_FireSmoke()
			end
			if FireSmoke_instance[0] ~= nil then
				if show_Ship2 then
					FireSmoke_chg = draw_static_object(-100, DistanceToCrashSite+20,7,FireSmoke_instance[0],"FireSmoke")
				else
					FireSmoke_chg = draw_static_object(0, DistanceToCrashSite+20,2,FireSmoke_instance[0],"FireSmoke")
				end
			end
		end
		if show_FireSmoke and sges_fire_retardant_m ~= nil and sges_fire_retardant_m > 0 and sges_gs_plane_y_agl[0] > 10 and sges_gs_plane_y_agl[0] <= 200 then
			if sges_fire_retardant_m_stored == nil then sges_fire_retardant_m_stored = sges_fire_retardant_m end
			if sges_fire_retardant_m < sges_fire_retardant_m_stored then
				print("[Ground Equipment " .. version_text_SGES .. "] Monitoring fire retardant jettison... " .. sges_fire_retardant_m)
				service_Waterbomber_drop(40)
			end
		end
	end

	function service_Waterbomber_drop(sges_circular_error)
		-- If the payload is jettison on trop of the wildfire coordinates, then remove the fire
		-- we dont have the water coordinates as a weapon. So we will just analyses a decreasing fire retardant quantity
		if wildfire_x ~= nil and wildfire_z ~= nil and sges_fire_retardant_m ~= nil
		and	sges_gs_plane_x[0] < wildfire_x + sges_circular_error
		and	sges_gs_plane_x[0] > wildfire_x - sges_circular_error
		and	sges_gs_plane_z[0] < wildfire_z + sges_circular_error
		and	sges_gs_plane_z[0] > wildfire_z - sges_circular_error
		--~ and sges_fire_retardant_m < sges_fire_retardant_m_stored
		then
			print("[Ground Equipment " .. version_text_SGES .. "] Extinguising the fire...")
			show_FireSmoke = false
			FireSmoke_chg = true
			sges_fire_retardant_m_stored = nil
		end
	end



	function service_object_physics_People1()
	  if People1_chg == true then
			  if show_People1 then
				if PLANE_ICAO ~= "DC3" and PLANE_ICAO ~= "DC3" then
				  Load_Cami_de_Bellis_Objects()
				  if Clairmarais_Aerodrome_directory ~= nil then Clairmarais_Aerodrome_lib() end
				  load_People1()
				end
			  else
				People1_chg,People1_instance[0],rampserviceref73 = common_unload("People1",People1_instance[0],rampserviceref73)
				--unload_People1()
			  end
			  if People1_instance[0] ~= nil then
				if show_PB then
				  People1_chg = draw_static_object(targetDoorX+4,-targetDoorZ+5,310,People1_instance[0],"People1")
				else
				  People1_chg = draw_static_object(targetDoorX+3,-targetDoorZ+5,310,People1_instance[0],"People1")
				end
			  end
	  end
		------------------------------------------------------------------------
	  if People2_chg == true then
			  if show_People2 then
				  load_People2()
			  else
				People2_chg,People2_instance[0],rampserviceref74 = common_unload("People2",People2_instance[0],rampserviceref74)
				--unload_People2()
			  end
			  if People2_instance[0] ~= nil then
				local x = targetDoorX+4
				local z = BeltLoaderFwdPosition+2
				if PLANE_ICAO == "E195" then
					x = targetDoorX+9
					z = BeltLoaderFwdPosition
				elseif PLANE_ICAO == "A346" then
					x = 9
					z = 0.57*math.abs(BeltLoaderFwdPosition)
				end
				People2_chg = draw_static_object(x,z,80,People2_instance[0],"People2")
			  end
	  end
		------------------------------------------------------------------------
	  if People3_chg == true then
			  if show_People3 then
				 load_People3()
			  else
				People3_chg,People3_instance[0],rampserviceref75 = common_unload("People3",People3_instance[0],rampserviceref75)
				--unload_People3()
			  end
			  if People3_instance[0] ~= nil then
				local x = 11
				local z = -2.1*math.abs(BeltLoaderFwdPosition)


				if SecondStairsFwdPosition ~= - 30 and SecondStairsFwdPosition < -12 then -- if SecondStairsFwdPosition is defined in the aircraft config
					z = SecondStairsFwdPosition - 6
				end

				-- then peculiarities :
				if PLANE_ICAO == "E195" then
					x = targetDoorX+8
					z = BeltLoaderFwdPosition
				elseif PLANE_ICAO == "A346" then
					x = 8
					z = -0.5*math.abs(BeltLoaderFwdPosition)
				end
				People3_chg = draw_static_object(x,z,-160,People3_instance[0],"People3")
			  end
	  end
		------------------------------------------------------------------------
	  if People4_chg == true then
		  if show_People4 then
			  load_People4()
		  else
			People4_chg,People4_instance[0],rampserviceref76 = common_unload("People4",People4_instance[0],rampserviceref76)
			--unload_People4()
		  end
		  if People4_instance[0] ~= nil then
			local x = targetDoorX+4
			local z = 4
			if PLANE_ICAO == "E195" then
				y = 5.5
			end
			People4_chg = draw_static_object(targetDoorX+5, 4,50,People4_instance[0],"People4")
		  end
	  end
	end


	function service_object_physics_smallShip()
	  if Ship1_chg == true then
		  if show_Ship1 then
			  load_Ship1()
		  else
			        _,Ship1_instance[1],rampserviceref81F = common_unload("Ship1",Ship1_instance[1],rampserviceref81F)
			Ship1_chg,Ship1_instance[0],rampserviceref81 = common_unload("Ship1",Ship1_instance[0],rampserviceref81)
			--unload_Ship1()
		  end
		  if Ship1_instance[0] ~= nil then
			local x = -1
			local z = DistanceToShipWreckSite - 60
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT


			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
			_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)

			if wetness == 0 then
				-- expand until the sea
				local j=0
				for j=1,10 do -- abandon quickly if dry terrain cannot be easily found
					z = z + 900 -- at each iteration
					coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
					_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
					if wetness == 1 then
						print("[Ground Equipment " .. version_text_SGES .. "] Moved the static ships to reach a more humid terrain. Step " .. j .. " wetness " .. wetness .. " - forward_increment " .. z)
						break
					end
				end
			end
			if Ship1_instance[1] ~= nil then
				    _ = draw_static_object(x,z,169,Ship1_instance[1],"Ship1") -- final wetness test performed here - on fire
			end
			Ship1_chg = draw_static_object(x,z,169,Ship1_instance[0],"Ship1") -- final wetness test performed here
		  end
	  end
	end

	function service_object_physics_largeShip()
		if Ship2_chg == true then
		  if show_Ship2 then
			  load_Ship2()
		  else
			        _,Ship2_instance[1],rampserviceref82F = common_unload("Ship2",Ship2_instance[1],rampserviceref82F)
			Ship2_chg,Ship2_instance[0],rampserviceref82 = common_unload("Ship2",Ship2_instance[0],rampserviceref82)
			--unload_Ship2()
		  end
		  if Ship2_instance[0] ~= nil then
			local x = -1
			local z = DistanceToShipWreckSite + 20
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT


			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
			_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)

			if wetness == 0 then
				-- expand until the sea
				local j=0
				for j=1,10 do -- abandon quickly if dry terrain cannot be easily found
					z = z + 900 -- at each iteration
					coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
					_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
					if wetness == 1 then
						break
					end
				end
			end

			if Ship2_instance[1] ~= nil then
				    _ = draw_static_object(x,z,169,Ship2_instance[1],"Ship2") -- final wetness test performed here - on fire
			end
			Ship2_chg = draw_static_object(x,z,49,Ship2_instance[0],"Ship2")  -- final wetness test performed here
		  end
		end
	end

	show_XP12Carrier = false

	if IsXPlane12 then


		function service_object_physicsXP12Helicopters()
			if x_hel == nil then
				x_hel = 0
				z_hel = -800
			end
		  if Helicopters_chg == true then
			  if show_Helicopters then
				  load_Helicopters()
			  else
				_,Helicopters_instance[0],rampservicerefXP12Helicopter0 = common_unload("Helicopter",Helicopters_instance[0],rampservicerefXP12Helicopter0)
				Helicopters_chg,Helicopters_instance[1],rampservicerefXP12Helicopter1 = common_unload("Helicopter",Helicopters_instance[1],rampservicerefXP12Helicopter1)
				Helicopters_chg,Helicopters_instance[2],rampservicerefXP12Helicopter2 = common_unload("Helicopter",Helicopters_instance[2],rampservicerefXP12Helicopter2)
				Helicopters_chg,Helicopters_instance[3],rampservicerefXP12Helicopter3 = common_unload("Helicopter",Helicopters_instance[3],rampservicerefXP12Helicopter3)
				x_hel = nil
				z_hel = nil
				--~ init_x_hel = nil
				--~ init_z_hel = nil
				init_SGES_Sim_WindDir = nil
				Helicopters_draw_only_once = true
			  end
			  if Helicopters_instance[0] ~= nil then
				if SGES_Sim_WindDir == nil then
					delayed_loading_ships_datarefs()
				end
				if init_SGES_Sim_WindDir == nil  then
					init_SGES_Sim_WindDir = SGES_Sim_WindDir
				end
				if patrol_spacing == nil then
					patrol_spacing = 800
					patrol_spacing = math.random(200, 800)
				end
				if show_FireVehicle then
					-- decrease the speed when an helicopter requested by the fire brigade
					z_hel = z_hel + 0.2
					pitch_hel = -2
				elseif XP12Helicopter ~= nil and XP12Helicopter == XPlane12_ford_carrier_accessories_directory .. "FA-18E_static_spreadedwings.obj" then
					z_hel = z_hel + 2 -- increase speed when not the Sea Hawk
					pitch_hel = 0
				else
					z_hel = z_hel + 0.9 pitch_hel = -8
				end


				Helicopters_chg,_,_ = draw_static_object(x_hel,z_hel,init_SGES_Sim_WindDir,Helicopters_instance[0],"Helicopter") -- no heading corr required, the ref HDG with be the wind direction but we will specialy use the object corr factor as object heading in this case in the draw_static_function
				if Helicopters_instance[1] ~= nil then
					_,_,_ = draw_static_object(x_hel+45,z_hel-45,init_SGES_Sim_WindDir,Helicopters_instance[1],"Helicopter1")
				end
				if Helicopters_instance[2] ~= nil then
					_,_,_ = draw_static_object(x_hel-20,z_hel-patrol_spacing,init_SGES_Sim_WindDir,Helicopters_instance[2],"Helicopter")
				end
				if Helicopters_instance[3] ~= nil then
					Helicopters_chg,_,_ = draw_static_object(x_hel-65,z_hel-patrol_spacing-45,init_SGES_Sim_WindDir,Helicopters_instance[3],"Helicopter1")
				end
				if z_hel > 10000 then show_Helicopters = false print("[Ground Equipment " .. version_text_SGES .. "] Helicopters disappeared far far way.") end -- remove the helicopters when they reached the infiny
				Helicopters_chg = true
			  end
		  end
		end

		function service_object_physicsSubmarine()
			-- save performance
			if frame_counter_perf_saver == nil then frame_counter_perf_saver = 0 end
			frame_counter_perf_saver = frame_counter_perf_saver + 1
			if frame_counter_perf_saver >= 5 or  sges_gs_plane_y_agl[0] < 500  then --save FPS when user aircraft is not near the surface

				if x_sub == nil then
				x_sub = 0
				z_sub = 400
				end
				if Submarine_chg == true then
					  if show_Submarine then
						if reference_x_sub == nil then
							-- 72.1 and aboce, move the ship ahead of the aircraft, more convenient after all

						coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 0, 2000, sges_gs_plane_head[0])
						reference_x_sub = g_shifted_x
						reference_z_sub = g_shifted_z
							--print("[Ground Equipment " .. version_text_SGES .. "] Trying to load the submarine (or surface vessel). Will only appear over some water !")
						end
						load_Submarine()

					  else
						Submarine_chg,Submarine_instance[0],rampservicerefSubmarine = common_unload("Submarine",Submarine_instance[0],rampservicerefSubmarine)
						--print("[Ground Equipment " .. version_text_SGES .. "] Unloading the submarine (or surface vessel).") --IAS24
						x_sub = nil
						z_sub = nil
						reference_x_sub = nil
						reference_z_sub = nil
						submarine_x = nil-- IAS24, from drawing
						submarine_z = nil -- IAS24, from drawing
						init_SGES_Sim_WindDir = nil
						Submarine_draw_only_once = true
					  end
					  if Submarine_instance[0] ~= nil then
						if SGES_Sim_WindDir == nil then
							delayed_loading_ships_datarefs()
						end
						if init_SGES_Sim_WindDir == nil then
							init_SGES_Sim_WindDir = SGES_Sim_WindDir
						end
						z_sub = z_sub + 0.03 -- speed for all
						-- I contourned the use of this funciton initialy reserved for submarine to also display mobing boats, so I'll adapt the speed for surface vessels if they are not a sub.
						if not (string.find(User_Custom_Prefilled_SubmarineObject,"Akula") or string.find(User_Custom_Prefilled_SubmarineObject,"Virginia") or string.find(User_Custom_Prefilled_SubmarineObject,"581") or string.find(User_Custom_Prefilled_SubmarineObject,"Barbel") or string.find(User_Custom_Prefilled_SubmarineObject,"Blueback") or string.find(User_Custom_Prefilled_SubmarineObject,"Sub")) then
							z_sub = z_sub + 0.09	-- additive to the previous speed for all
						end
						-- if is an akula soviet submarine, increase the speed. --IAS24
						--if string.find(User_Custom_Prefilled_SubmarineObject,"Akula") then z_sub = z_sub + 0.02 end
						--~ if string.find(User_Custom_Prefilled_SubmarineObject,"Akula") then z_sub = z_sub -0.06 end --TEMPO
						Submarine_chg,_,_ = draw_static_object(x_sub,z_sub,init_SGES_Sim_WindDir,Submarine_instance[0],"Submarine") -- no heading corr required, the ref HDG with be the wind direction but we will specialy use the object corr factor as object heading in this case in the draw_static_function
						--~ if z_sub > 10000 then show_Submarine = false print("[Ground Equipment " .. version_text_SGES .. "] show_Submarine disappeared far far way.") end -- remove the show_Submarine when it reached the infinity
						Submarine_chg = true
					  end
				end
				frame_counter_perf_saver = 0
			end
		end







		function service_object_physicsXP12Carrier()
			local x = 100
			local z = DistanceToShipWreckSite  + 300
		  if XP12Carrier_chg == true then
			  if show_XP12Carrier then
				  load_XP12Carrier()
			  else
				if Prefilled_XP12Boat == Prefilled_XP12Carrier then
					_,XP12Carrier_instance[6],rampservicerefXP12CarrierP7 = common_unload("XP12Carrier",XP12Carrier_instance[6],rampservicerefXP12CarrierP7)
					_,XP12Carrier_instance[5],rampservicerefXP12CarrierP6 = common_unload("XP12Carrier",XP12Carrier_instance[5],rampservicerefXP12CarrierP6)
					_,XP12Carrier_instance[4],rampservicerefXP12CarrierP5 = common_unload("XP12Carrier",XP12Carrier_instance[4],rampservicerefXP12CarrierP5)
					_,XP12Carrier_instance[3],rampservicerefXP12CarrierP4 = common_unload("XP12Carrier",XP12Carrier_instance[3],rampservicerefXP12CarrierP4)
					_,XP12Carrier_instance[2],rampservicerefXP12CarrierP3 = common_unload("XP12Carrier",XP12Carrier_instance[2],rampservicerefXP12CarrierP3)
					_,XP12Carrier_instance[1],rampservicerefXP12CarrierP2 = common_unload("XP12Carrier",XP12Carrier_instance[1],rampservicerefXP12CarrierP2)
				end
				XP12Carrier_chg,XP12Carrier_instance[0],rampservicerefXP12Carrier = common_unload("XP12Carrier",XP12Carrier_instance[0],rampservicerefXP12Carrier)
				show_XP12Carrier = false
			  end
			  if XP12Carrier_instance[0] ~= nil then
				x = -100
				z = DistanceToShipWreckSite  + 300

				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
				_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
				-- In X-Plane 12 advance the carrier to the shore
				if wetness == 0 and GUIcoordinates == false then
					-- expand until the sea
					local j=0
					for j=1,60 do -- abandon quickly if dry terrain cannot be easily found
						z = z + 670 -- at each iteration
						if selected_boat == 0 then z = z + 680 end -- avoid superpositions
						coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x, z, sges_gs_plane_head[0] )
						_,wetness = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
						if wetness == 1 then
							print("[Ground Equipment " .. version_text_SGES .. "] Moved the static boat to reach a more humid terrain. Step " .. j .. " wetness " .. wetness .. " - forward_increment " .. z)
							break
						end
					end
				end

				if wetness == 1 or GUIcoordinates then
					-- POSITIVE LEFT < x > NEGATIVE RIGHT
					-- POSITIVE FWD < z > NEGATIVE AFT
					if SGES_Sim_WindDir == nil then
						delayed_loading_ships_datarefs()
					end

					if Prefilled_XP12Boat == Prefilled_XP12Carrier then
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[6],"XP12Carrier")
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[5],"XP12Carrier")
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[4],"XP12Carrier")
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[3],"XP12Carrier")
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[2],"XP12Carrier")
						_ = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[1],"XP12Carrier")
					end
					XP12Carrier_chg,XP12boat_location_x,XP12boat_location_z = draw_static_object(x,z,SGES_Sim_WindDir,XP12Carrier_instance[0],"XP12Carrier")
					show_XP12Carrier = true
				end
			  end
		  end
		  return XP12boat_location_x,XP12boat_location_z
		end
	end

	function service_object_physicsTargetMarker() -- The Aiming arrow
		if TargetMarker_chg == true then
		  if show_TargetMarker then

			 load_TargetMarker()
		  else
			TargetMarkerX_backup = TargetMarkerX_stored
			TargetMarkerZ_backup = TargetMarkerZ_stored
			retained_parking_position_heading_backup = retained_parking_position_heading

			TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker)
			--unload_TargetMarker()
			TargetMarkerH = sges_gs_plane_head[0]
			TargetMarkerY = sges_gs_plane_y[0]
			TargetMarkerX_stored = nil
			TargetMarkerZ_stored = nil
		  end
		  if TargetMarker_instance[0] ~= nil then
				if automatic_marshaller_requested then
					-- we need to cycle through 4 saved positions
					--~ retained_parkings_position_local_Z
					--~ retained_parkings_position_local_X
					--~ retained_parkings_position_heading
					--~ Park1, Park2, Park3, Park4
					-- if value different than zero
					TargetMarkerX_stored = retained_parkings_position_local_X[park] -- park is manually selected by button to browse the spots
					TargetMarkerZ_stored = retained_parkings_position_local_Z[park]
					retained_parking_position_heading = retained_parkings_position_heading[park]

					TargetMarker_chg = draw_from_simulator_coordinates(TargetMarkerX_stored,TargetMarkerZ_stored,retained_parking_position_heading,TargetMarker_instance[0],"TargetMarker")
					--print("Draw arrow for " .. park .. " at X=" .. retained_parkings_position_local_X[park] .. " and Z=" .. retained_parkings_position_local_Z[park] .. "    for " .. retained_parkings_position_lon[park] .. " ; " .. retained_parkings_position_lat[park])
				else
					local x = 0
					local z = 4*math.abs(BeltLoaderFwdPosition)+user_targeting_factor
					local h = TargetMarkerH
					TargetMarker_chg = draw_static_object(x,z,h-sges_gs_plane_head[0],TargetMarker_instance[0],"TargetMarker")
					-- save marker position
					TargetMarkerX_stored = g_shifted_x
					TargetMarkerZ_stored = g_shifted_z
					--print("Draw arrow for " .. TargetMarkerH .. "° at X=" .. TargetMarkerX_stored.. " and Z=" .. TargetMarkerZ_stored)
				end
		  end
		end
		--IAS24 start
		-- replace the big noticeable arrow which is used during the selection to a discrete arrow
		if show_TargetMarker and SGES_park_designation_flight_time_sec ~= nil and SGES_total_flight_time_sec >= SGES_park_designation_flight_time_sec + 20 then
				if Prefilled_TargetMarkerObject ~=  SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" and TargetMarker_instance[0] ~= nil then --IAS24
					TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) --IAS24
					Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" --IAS24
					TargetMarker_show_only_once = true
					TargetMarker_chg = true
				end
		end  --IAS24 end
	end

	function service_object_physics_AllCHOCKS()
		if Chocks_chg == true then
			--~ print("[Ground Equipment " .. version_text_SGES .. "] CHG chocks.")
			if show_Chocks == true then
				-- don't put the chocks when spawned on the aircraft carrier at sea.
				_,wetness = probe_y(sges_gs_plane_x[0], 0, sges_gs_plane_z[0])
				--~ if wetness == 1 then
					--~ show_Chocks = false
				--~ end
				if sges_fire_retardant_m_stored ~= nil then sges_fire_retardant_m_stored = nil end -- allow water replenishing
			end
			-- for a few seconds the aircraft will stabilize on the deck, because it's
			-- applying the physical blocage first at line 9440+ of this script
			-- but that's an improvement over the previous situation
			-- and I don't want to probe for wetness on a per second fashion there.

			if IsXPlane1220 and UseXplane1220Chocks then
				Chocks_chg = false
				print("[Ground Equipment " .. version_text_SGES .. "] X-Plane 12.2 and above chocks.")
			end
			if show_Chocks then
				-- this section as aircrfat specific stuff so we keep it active even with UseXplane1220Chocks == false

				--~ if PLANE_ICAO == "CL60" and string.find(PLANE_AUTHOR,"Hot") then command_once("CL650/hand_signals/chocks_in") end
				if string.match(AIRCRAFT_PATH,"146") then if XPLMFindDataRef("thranda/views/chocks") ~= nil then set("thranda/views/chocks",1) end end
				if PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104 chocks
					set("Colimata/F104_A_SW_GROUND_chocks_i",1)
					set("Colimata/F104_A_SW_GROUND_pins_i",1)
					set("Colimata/F104_A_SW_GROUND_ladder_i",1)
					--~ set("Colimata/F104_A_SW_canopy_i",1)
				end

                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    command_once("DWSim/ATR_Series/commands/ground/services/chocks/set")
                end

				if PLANE_ICAO == "VF14" and string.find(PLANE_AUTHOR,"Hager") and IsXPlane12 then -- toggle F104 chocks
					set("com/petersaircraft/airbus/cabin_door_pos",1)
					set("com/petersaircraft/airbus/ckpt_door_pos",1)
					set("com/petersaircraft/airbus/lava_door_pos",0.05)
					set("com/petersaircraft/airbus/main_door_handle_pos",0)
					set("com/petersaircraft/airbus/main_door_pos",0)
					set("com/petersaircraft/VFW614/inner_door_pos",0)
					if get("sim/cockpit2/electrical/GPU_generator_volts") == 0 then
						command_once("sim/ground_ops/toggle_gpu_request")
					end
				end

				if AIRCRAFT_FILENAME == "AW109SP.acf" and PLANE_AUTHOR == "X-Trident" then set("aw109/servicing/wheel_chocks",1) end


				if (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175") and string.match(SGES_Author,"Marko") and XPLMFindDataRef("XCrafts/other/ground_objects") ~= nil then set("XCrafts/other/ground_objects",0) end

				if PLANE_ICAO == "M346" and PLANE_AUTHOR == "Kostas Koronakis Dimitris Koronakis Andrzej Borysewicz" then -- toggle M346 chocks
					set("DWSim/m346/external/ladder",0)
					set("DWSim/m346/external/choks",0)
				end

				--~ if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and sges_EngineState[2] < 5 then
					--~ print("[Ground Equipment " .. version_text_SGES .. "] B747-200, calling the GPU along with chocks.")
					--~ set("B742/INT_PA/connect_gpu",1)
				--~ end


				if (string.match(PLANE_ICAO,"P28") and PLANE_AUTHOR == "JustFlight") or (string.match(PLANE_AUTHOR,"Thranda") and not string.match(AIRCRAFT_PATH,"146")) then -- toggle Jusflight Piper
					print("[Ground Equipment " .. version_text_SGES .. "] Applying Thranda animations along with SGES chocks.")
					if XPLMFindDataRef("thranda/covers/TieDownR") ~= nil then	set("thranda/covers/TieDownR",1) end
					if XPLMFindDataRef("thranda/covers/TieDownL") ~= nil then	set("thranda/covers/TieDownL",1) end
					if XPLMFindDataRef("thranda/covers/TieDownT") ~= nil then	set("thranda/covers/TieDownT",1) end
					if XPLMFindDataRef("thranda/views/chockR") ~= nil then	set("thranda/views/chockR",1) end
					if XPLMFindDataRef("thranda/views/chockL") ~= nil then	set("thranda/views/chockL",1) end
					if XPLMFindDataRef("thranda/views/chockN") ~= nil then	set("thranda/views/chockN",1) end
					if XPLMFindDataRef("thranda/views/chocks") ~= nil then	set("thranda/views/chocks",1) end
					if XPLMFindDataRef("thranda/cockpit/animations/door") ~= nil then
						set_array("thranda/cockpit/animations/doormanip",0,1)
						set_array("thranda/cockpit/animations/door",0,1)
						-- if door 2 :
						--~ set_array("thranda/cockpit/animations/door",1,1)
						--~ set_array("thranda/cockpit/animations/doormanip",1,1)
						if not string.match(PLANE_ICAO,"PC12") then -- do not open the door for the Pilatus
							set_array("thranda/cockpit/animations/door",2,1)
							set_array("thranda/cockpit/animations/doormanip",2,1)
						end
						set_array("thranda/cockpit/animations/door",3,1)
						set_array("thranda/cockpit/animations/doormanip",3,1)
					end


					-- xplane 11 versions :
					if XPLMFindDataRef("thranda/views/staticelements") ~= nil then
						set("thranda/views/staticelements",1)
					end
				end

				if UseXplane1220Chocks == false and wetness == 0  then
					load_Chocks() -- don't draw the chocks over water
				end

			elseif not show_Chocks then
				-- this section as aircrfat specific stuff so we keep it active even with UseXplane1220Chocks == false
				----------------------------------------------------------------
				-- debugging
				if PLANE_ICAO == nil then
					print("[Debug] PLANE_ICAO is nil!")
				end
				if PLANE_AUTHOR == nil then
					print("[Debug] PLANE_AUTHOR is nil!")
				end
				----------------------------------------------------------------
				--~ if PLANE_ICAO == "CL60" and string.find(PLANE_AUTHOR,"Hot") then command_once("CL650/hand_signals/chocks_out") end
				if PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104 chocks
					set("Colimata/F104_A_SW_GROUND_chocks_i",0)
					set("Colimata/F104_A_SW_GROUND_pins_i",0)
					set("Colimata/F104_A_SW_GROUND_ladder_i",0)
				end
                
                if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                    command_once("DWSim/ATR_Series/commands/ground/services/chocks/clear")
                    command_once("DWSim/ATR_Series/commands/ground/equipment/rbf/removeAll")
                end

				if PLANE_ICAO == "VF14" and string.find(PLANE_AUTHOR,"Hager") and IsXPlane12 then -- toggle F104 chocks
					set("com/petersaircraft/airbus/cabin_door_pos",0)
					set("com/petersaircraft/airbus/ckpt_door_pos",0)
					set("com/petersaircraft/airbus/lava_door_pos",0.7)
					set("com/petersaircraft/airbus/main_door_handle_pos",1)
					set("com/petersaircraft/airbus/main_door_pos",1)
					set("com/petersaircraft/VFW614/inner_door_pos",2)
					if get("sim/cockpit2/electrical/GPU_generator_volts") > 0 then
						command_once("sim/ground_ops/toggle_gpu_request") -- remove the x-plane GPU
					end
					distance_to_fuselage = 2.7
				end

				if AIRCRAFT_FILENAME == "AW109SP.acf" and PLANE_AUTHOR == "X-Trident" then set("aw109/servicing/wheel_chocks",0) end

				if (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175") and string.match(SGES_Author,"Marko") and XPLMFindDataRef("XCrafts/other/ground_objects") ~= nil then
					set("XCrafts/other/ground_objects",1)
					--~ set("XCrafts/other/remove_before_flight",1)
				end

				if PLANE_ICAO == "M346" and PLANE_AUTHOR == "Kostas Koronakis Dimitris Koronakis Andrzej Borysewicz" then -- toggle M346 chocks
					set("DWSim/m346/external/ladder",1)
					set("DWSim/m346/external/choks",1)
				end

				if not string.match(AIRCRAFT_PATH,"146") and ((PLANE_ICAO and string.match(PLANE_ICAO, "P28") and PLANE_AUTHOR == "JustFlight")
					or (PLANE_AUTHOR and string.match(PLANE_AUTHOR, "Thranda"))) then 					-- toggle JustFlight Piper

					print("[Ground Equipment " .. version_text_SGES .. "] Removing Thranda animations along with SGES chocks.")
					if XPLMFindDataRef("thranda/covers/TieDownR") ~= nil then	set("thranda/covers/TieDownR",0) end
					if XPLMFindDataRef("thranda/covers/TieDownL") ~= nil then	set("thranda/covers/TieDownL",0) end
					if XPLMFindDataRef("thranda/covers/TieDownT") ~= nil then	set("thranda/covers/TieDownT",0) end
					if XPLMFindDataRef("thranda/views/chockR") ~= nil then	set("thranda/views/chockR",0) end
					if XPLMFindDataRef("thranda/views/chockL") ~= nil then	set("thranda/views/chockL",0) end
					if XPLMFindDataRef("thranda/views/chockN") ~= nil then	set("thranda/views/chockN",0) end
					if XPLMFindDataRef("thranda/views/chocks") ~= nil then	set("thranda/views/chocks",0) end
					-- doors
					if XPLMFindDataRef("thranda/cockpit/animations/door") ~= nil then
						set_array("thranda/cockpit/animations/door",0,0)
						set_array("thranda/cockpit/animations/doormanip",0,0)
						-- if door 2 :
						set_array("thranda/cockpit/animations/door",1,0)
						set_array("thranda/cockpit/animations/doormanip",1,0)
						set_array("thranda/cockpit/animations/door",2,0)
						set_array("thranda/cockpit/animations/doormanip",2,0)
						set_array("thranda/cockpit/animations/door",3,0)
						set_array("thranda/cockpit/animations/doormanip",3,0)
					end
					-- remove covers if not initial SGES loading :
					if os.clock() > SGES_start_time + 30 then
						if XPLMFindDataRef("thranda/covers/PitotCoverR") ~= nil then	set("thranda/covers/PitotCoverR",0) end
						if XPLMFindDataRef("thranda/covers/PitotCoverL") ~= nil then	set("thranda/covers/PitotCoverL",0) end
						if XPLMFindDataRef("thranda/covers/IntakeCoverR") ~= nil then	set("thranda/covers/IntakeCoverR",0) end
						if XPLMFindDataRef("thranda/covers/IntakeCoverL") ~= nil then	set("thranda/covers/IntakeCoverL",0) end
						if XPLMFindDataRef("thranda/covers/IntakeCover") ~= nil then	set("thranda/covers/IntakeCover",0) end
						if XPLMFindDataRef("thranda/covers/ExhaustCoverL") ~= nil then	set("thranda/covers/ExhaustCoverL",0) end
						if XPLMFindDataRef("thranda/covers/ExhaustCoverR") ~= nil then	set("thranda/covers/ExhaustCoverR",0) end
						if XPLMFindDataRef("thranda/covers/ElevatorCoverR") ~= nil then	set("thranda/covers/ElevatorCoverR",0) end
						if XPLMFindDataRef("thranda/covers/ElevatorCoverL") ~= nil then	set("thranda/covers/ElevatorCoverL",0) end
						--~ if XPLMFindDataRef("thranda/views/hidepilot") ~= nil then		set("thranda/views/hidepilot",0) end
						--~ if XPLMFindDataRef("thranda/views/hidecopilot") ~= nil then		set("thranda/views/hidecopilot",0) end
						-- metal tail support :
						if PLANE_ICAO == "KODI" and XPLMFindDataRef("sim/aircraft/parts/acf_gear_leglen") ~= nil then	set_array("sim/aircraft/parts/acf_gear_leglen",5,0) end
						if PLANE_ICAO == "PC12" and XPLMFindDataRef("sim/aircraft/parts/acf_gear_leglen") ~= nil then	set_array("sim/aircraft/parts/acf_gear_leglen",3,0) end
					end
					-- xplane 11 versions :
					if XPLMFindDataRef("thranda/views/staticelements") ~= nil then
						set("thranda/views/staticelements",0)
					end

				end

				if Chocks_instance[1]~= nil then _,Chocks_instance[1],rampserviceref92 = common_unload("Chock2",Chocks_instance[1],rampserviceref92) end
				if Chocks_instance[2]~= nil then _,Chocks_instance[2],rampserviceref93 = common_unload("Chock3",Chocks_instance[2],rampserviceref93) end
				if Chocks_instance[0]~= nil then Chocks_chg,Chocks_instance[0],rampserviceref91 = common_unload("Chocks",Chocks_instance[0],rampserviceref91) end

				--~ unload_Chocks()
				sges_position_static_psi 	= nil
				sges_position_static_z 		= nil
				sges_position_static_x 		= nil
				sges_position_static_y 		= nil
				Chocks_chg = false -- whatever happens :-)
			end

			-- here only applicable when not UseXplane1220Chocks, we draw the chocks :
			-- Chocks_instance[0] is not loaded in load_Chocks() when UseXplane1220Chocks == true
			if Chocks_instance[0] ~= nil then
				if Chocks_instance[2] ~= nil then draw_static_object(gear2X,gear2Z+0.08,180,Chocks_instance[2],"RightChock") end
				if Chocks_instance[1] ~= nil  and BeltLoaderFwdPosition > 5 then
					draw_static_object(-1*gear2X,gear2Z+0.08,180,Chocks_instance[1],"LeftChock")
				end
				-- front chock :
				Chocks_chg = draw_static_object(gear1X,gear1Z+0.08,0,Chocks_instance[0],"Chocks")
				--~ print("[Ground Equipment " .. version_text_SGES .. "] Draw chocks")
				-- MEMO :
				--dataref("gear1X",   "sim/aircraft/parts/acf_gear_xnodef[0]",   "readonly")
				--dataref("gear1Y",   "sim/aircraft/parts/acf_gear_ynodef[0]",   "readonly")
				--dataref("gear1Z",   "sim/aircraft/parts/acf_gear_znodef[0]",   "readonly")
				--dataref("gear2X",   "sim/aircraft/parts/acf_gear_xnodef[1]",   "readonly")
				--dataref("gear2Y",   "sim/aircraft/parts/acf_gear_ynodef[1]",   "readonly")
				--dataref("gear2Z",   "sim/aircraft/parts/acf_gear_znodef[1]",   "readonly")
			end
		end
	end

	Cart_heading_correcting_factor = 0

	Intervention_on_walking_direction_only_once = false
	function service_object_physics_Cart()
		if Cart_chg == true then
		  if show_Cart then
			  load_Cart()
		  elseif BeltLoader_instance[1] ~= nil and CartFinalX ~= nil then
					-- POSITIVE LEFT < x > NEGATIVE RIGHT
					-- POSITIVE FWD < z > NEGATIVE AFT
				--~ if CartFinalX > gear1X then
					--~ print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name .. " is on the left")
				--~ end
				if Cart_heading_correcting_factor == 180 then
					Cart_chg,BeltLoader_instance[1],rampserviceref9,CartFinalX,CartFinalY = Common_draw_departing_vehicles(CartFinalX,CartFinalY,BeltLoader_instance[1],"Cart",rampserviceref9,5)	-- UGLY PATCH
				else
					Cart_chg,BeltLoader_instance[1],rampserviceref9,CartFinalX,CartFinalY = Common_draw_departing_vehicles(CartFinalX,CartFinalY,BeltLoader_instance[1],"Cart",rampserviceref9,-10)
				end
				-- reset
				if Baggage_instance[3] ~= nil then _,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3) end
				if Baggage_instance[4] ~= nil then _,Baggage_instance[4],rampservicerefBaggage4 = common_unload("Baggage4",Baggage_instance[4],rampservicerefBaggage4) end
				Cart_currentX = nil
				Cart_currentY = nil
		  else
			  Cart_chg,BeltLoader_instance[1],rampserviceref9 = common_unload("Cart",BeltLoader_instance[1],rampserviceref9)
				show_Baggage = false
				Baggage_chg = true
			  --unload_Cart()
				-- reset
				Cart_currentX = nil
				Cart_currentY = nil
		  end
		  if BeltLoader_instance[1] ~= nil and show_Cart then
			  draw_Cart()
		  end

		end
	end

	function service_object_physics_Baggage() --actuated in Simple_Ground_Equipment_and_Services_Ships_functions

		local baggage_vertical_step = 0.0003 -- by belt loader slope and baggage speed
		local baggage_vertical_step_down = 0.0004

		-- when those are LD3, not baggage, the slope is 0, because we dont have a belt conveyer but a flat Cargo laoder :
		if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vertical_step = 0 baggage_vertical_step_down = 0 end



		if baggage1_angle == nil then
			baggage1_angle = -80
			-- also make the  ** initial ** direction to be compatible will the last step of bus drawing, when the direction is applied by the bus :
			--~ if SGES_total_flight_time_sec < 3600 then
				--~ walking_direction = "boarding" -- the same direction as what will set the bus
				--~ print("Intervention on walking_direction " .. walking_direction)
			--~ elseif SGES_total_flight_time_sec >= 3600 then
				--~ walking_direction = "deboarding"  -- the same direction as what will set the bus
				--~ print("Intervention on walking_direction " .. walking_direction)
			--~ end -- so there will be no visual disruption
		end


		if BeltLoader_instance[0] == nil and show_Baggage then -- when only the rear is removed or absent
				_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
				_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
				_,Baggage_instance[2],rampservicerefBaggage2 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
		end

		if Baggage_chg == true then
			if show_Baggage then
			--~ if show_Baggage and show_Cart then
			  load_Baggage()
			  if baggage_pass == nil then baggage_pass = 0 end -- init
			else
				_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
				_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
				_,Baggage_instance[2],rampservicerefBaggage2 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
				_,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
				Baggage_chg,Baggage_instance[4],rampservicerefBaggage4 = common_unload("Baggage4",Baggage_instance[4],rampservicerefBaggage4)
				ULDLoader_chg,ULDLoader_instance[1],rampserviceref722 = common_unload("ULDLoader",ULDLoader_instance[1],rampserviceref722)
			end

			-- animated baggage are present only during a limited period of time:
			if baggage_pass ~= nil then
				if (baggage_pass > 30 and BeltLoaderFwdPosition > 7) or baggage_pass > 15 then
					show_Baggage = false
					Baggage_chg = true
					baggage_pass = 0
					show_Cart = false
					Cart_chg = true
					if baggage_x > 0 then -- remove the cones to allow the cart departure
						_,Cones_instance[1],rampserviceref3 = common_unload("Cones",Cones_instance[1],rampserviceref3)
					end
				end
			end

			-- rear static baggages deposit near the rear belt loader when it is available
		  if Baggage_instance[2] ~= nil and show_Cart and show_RearBeltLoader and baggage_x2 ~= nil then
			if IsPassengerPlane == 0  or Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
				draw_static_object(baggage_x2-1.5,baggage_z2+3,-175,Baggage_instance[2],"Baggage2") -- the dolly is a wide 3D object, we don't want it to intersect with the human handler
			else
				draw_static_object(baggage_x2,baggage_z2,-175,Baggage_instance[2],"Baggage2") -- normal baggages
			end
		  end




		  -- forward baggages
		  if  show_Cart and baggage_x ~= nil then
				--~ print("LOAD function service_object_physics_Baggage")
				if Baggage_instance[0] ~= nil then
					Baggage_chg = draw_static_object(baggage_x,baggage_z,-92,Baggage_instance[0],"Baggage")
				end
				if baggage_x1 == nil then baggage_x1 = baggage_x-1.5 end
				if baggage_vert1 == nil then baggage_vert1 = baggage_vert end
				if Baggage_instance[1] ~= nil  and ((baggage_x1 >= baggage_x_stored and walking_direction == "boarding") or walking_direction == "deboarding") then
					Baggage_chg = draw_static_object(baggage_x1,baggage_z,baggage1_angle,Baggage_instance[1],"Baggage1")
				end

				  -- forward baggages ULD plate
				local moving_deck_altitude = 0.52
				if CargoDeck_ULDLoaderPlateObject ~= nil then

					if walking_direction == "boarding" and baggage_vert >= moving_deck_altitude and baggage_x > baggage_x_stored + 6.1 then
						plate_vert = plate_vert - 0.0075
						if plate_vert < moving_deck_altitude then plate_vert = moving_deck_altitude end
					elseif walking_direction == "deboarding" and baggage_x_stored - baggage_x < 1 then
						plate_vert = moving_deck_altitude
					elseif walking_direction == "deboarding" and baggage_vert > 1.78 and plate_vert <= 1.79 and baggage_x_stored - baggage_x >= 1 then
						plate_vert = plate_vert + 0.015
						if plate_vert > 1.79 then plate_vert = 1.79 end
					else
						plate_vert = baggage_vert
					end

					if ULDLoader_instance[1] ~= nil then draw_static_object(FrontLoader_x,FrontLoader_z,-90,ULDLoader_instance[1],"ULDLoaderplate") end
					-- I needed to merge the moving plate and the fixed ULD loader base

				end

				if Baggage_chg == false then
					Baggage_chg = true -- draw only once
				end


				if baggage_x < 0 then -- cargo hold on the right hand side

					if sges_local_rain_ratio == nil and XPLMFindDataRef("sim/weather/view/rain_ratio") ~= nil then
						sges_local_rain_ratio		= dataref_table("sim/weather/view/rain_ratio")
						print("[Ground Equipment " .. version_text_SGES .. "] Loading an extra dataref: sim/weather/view/rain_ratio.")
					end

					local scaling_factor = 2
					if sges_local_rain_ratio ~= nil and sges_local_rain_ratio[0] >= 0.2 then scaling_factor = 5.2 end
					if walking_direction == "boarding" then
						--~ baggage_x = baggage_x + (0.005 * 1.5) -- animate the baggage
						baggage_x1 = baggage_x1 + (0.005 * scaling_factor) -- animate the baggage
						baggage_vert = baggage_vert + (baggage_vertical_step * scaling_factor)
						baggage_vert1 = baggage_vert1 + (baggage_vertical_step * scaling_factor)

						-- the case of the LD3 altitude :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x > baggage_x_stored + 6 then
							baggage_x = baggage_x + 0.004  -- very slowly
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x > baggage_x_stored + 4 then

							if string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert <= 1.79 then
								baggage_vert = baggage_vert + 0.008 -- climbing
								baggage_x = baggage_x  -- waiting
								--~ print(baggage_vert)
							elseif not string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert <= 1.73 then
								baggage_vert = baggage_vert + 0.02 -- climbing
								baggage_x = baggage_x  -- waiting
							else
								baggage_x = baggage_x + (0.005 * scaling_factor) -- animate the baggage
							end
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
							baggage_vert = baggage_vert_stored
							baggage_x = baggage_x + (0.005 * scaling_factor) -- animate the baggage
						else
							baggage_x = baggage_x + (0.005 * scaling_factor) -- animate the baggage
						end
						-- ULD loader step, one time


						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x > baggage_x_stored + 7  then   -- once the LD3 as reached the fuselage, restart
							if Baggage_instance[0] ~= nil then
								_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
							end
							baggage_x 	= baggage_x_stored + 0.5
							baggage_vert = baggage_vert_stored
							--~ load_Baggage()
							baggage_pass = baggage_pass + 0.5 -- make it twice as long as passenger luggage
						elseif baggage_x > - 2 then -- once the baggage as reached the fuselage, restart
							if Baggage_instance[0] ~= nil then
								_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
							end
							baggage_x 	= baggage_x_stored
							baggage_vert = baggage_vert_stored
							--~ load_Baggage()
							baggage_pass = baggage_pass + 1
						end

						if baggage_x1 > - 2 then -- once the baggage as reached the fuselage, restart
							if Baggage_instance[1] ~= nil then
								_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
							end
							baggage_x1 	= baggage_x_stored
							baggage_vert1 = baggage_vert_stored
							randomView = math.random()
							if randomView > 0.50 then baggage1_angle = -80 else	baggage1_angle = 100 end
						end
					else -- deboarding situation
						--~ baggage_x = baggage_x - 0.01 -- animate the baggage --
						baggage_x1 = baggage_x1 - 0.01 -- animate the baggage --
						baggage_vert = baggage_vert - baggage_vertical_step_down --
						baggage_vert1 = baggage_vert1 - baggage_vertical_step_down --

						-- the case of the LD3 altitude :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x < baggage_x_stored - 4.5 then

														--~ -- modifier applies after new cargo loader in X-Plane 12.1 :
							if string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert >= moving_deck_altitude then
								baggage_vert = baggage_vert - 0.01 -- descending
								baggage_x = baggage_x - 0.0001 -- waiting
								--~ print(baggage_vert)
							elseif not string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert >= 0.37 then -- MisterX ULD, before XP 12.1
								baggage_vert = baggage_vert - 0.02 -- descending
								baggage_x = baggage_x - 0.0001 -- waiting
							else
								baggage_x = baggage_x - 0.005 -- slowly animate the baggage --
							end
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
							baggage_vert = baggage_vert_stored
							baggage_x = baggage_x - 0.01 -- animate the baggage --
						else
							baggage_x = baggage_x - 0.01 -- animate the baggage --
						end
						-- ULD loader step, one time


						if baggage_x < - 10 then --
							if Baggage_instance[0] ~= nil then
								_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
							end
							baggage_x 	= baggage_x_stored --
							baggage_vert = baggage_vert_stored --
							--~ load_Baggage() -- change the luggage
							baggage_pass = baggage_pass + 1
							--~ print("baggage_pass + 1 D")
						end -- once the baggage as reached the fuselage, restart
						if baggage_x1 < - 10 then --
							if Baggage_instance[1] ~= nil then
								_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
							end
							baggage_x1	= baggage_x_stored --
							baggage_vert1 = baggage_vert_stored
							randomView = math.random()
							if randomView > 0.50 then
								baggage1_angle = -80
							else
								baggage1_angle = 100
							end
						end -- once the baggage as reached the fuselage, restart
					end
					-- independantly of the boarding of deboarding situation, manage the human :
					if Baggage_instance[4] ~= nil then

						if SGES_handler4_timer == nil then SGES_handler4_timer = SGES_total_flight_time_sec end

						if baggage_x4 == nil then baggage_x4 = baggage_x-1 end
						if baggage4_angle == nil then baggage4_angle = 90 end
						if baggage_z4 == nil and IsPassengerPlane == 0 then baggage_z4 = baggage_z + 2.5
						elseif baggage_z4 == nil then baggage_z4 = baggage_z - 2.5 end -- the ULD loader is wider, so make the man farther

						if baggage4_angle > 0 then baggage_x4 = baggage_x4 + (0.007) baggage_z4 = baggage_z4 - 0.0002 else baggage_x4 = baggage_x4 - (0.008) baggage_z4 = baggage_z4 + 0.0002 end
						draw_static_object(baggage_x4,baggage_z4,baggage4_angle,Baggage_instance[4],"Baggage4")

						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x4 > - 3 then -- once the human handler as reached the fuselage, switch direction for the human
							baggage4_angle = -95
							SGES_handler4_timer = SGES_total_flight_time_sec
						elseif Prefilled_BeltLoaderObject ~= Prefilled_ULDLoaderObject  and baggage_x4 > baggage_x or baggage_x4 > -4 or baggage_x4 > baggage_x_stored + 2 then -- once the human handler as reached the fuselage, switch direction for the human
						--~ if baggage_x4 > -8 then -- once the human handler as reached the fuselage, switch direction for the human
							baggage4_angle = -95
							SGES_handler4_timer = SGES_total_flight_time_sec
						elseif Prefilled_BeltLoaderObject ~= Prefilled_ULDLoaderObject  and baggage_x4 < baggage_x_stored - 0.5 and SGES_total_flight_time_sec > SGES_handler4_timer + 5 then -- once the human handler as reached the cart, switch direction for the human
							baggage4_angle = 85
						elseif baggage_x4 < - 10 and SGES_total_flight_time_sec > SGES_handler4_timer + 5  then
							baggage4_angle = 85
						end
						--
						--~ SGES_total_flight_time_sec > SGES_handler4_timer + 5
						-- this timer avoids frenetic changes of direction as it sometimes - rarely - happened before this patch. Found on the A340-600.
					end
					-- rear human :
					if Baggage_instance[3] ~= nil and baggage_x2 ~= nil and show_RearBeltLoader then
						if baggage_x3 == nil then baggage_x3 = baggage_x2 end
						if baggage3_angle == nil then baggage3_angle = 80 end
						if baggage_z3 == nil then baggage_z3 = baggage_z2 - 2 end
						if baggage3_angle > 0 then baggage_x3 = baggage_x3 + (0.0075) baggage_z3 = baggage_z3 - 0.0002 else baggage_x3 = baggage_x3 - (0.0085) baggage_z3 = baggage_z3 + 0.0002 end


						_ = draw_static_object(baggage_x3,baggage_z3,baggage3_angle,Baggage_instance[3],"Baggage3")

						if IsPassengerPlane then
							if baggage_x3 > baggage_x2 + 12 or baggage_x3 > -2.5 then -- once the human handler as reached the fuselage, switch direction for the human
								baggage3_angle = -95
							elseif baggage_x3 < baggage_x2 + 0.5 then -- once the human handler as reached the cart, switch direction for the human
								baggage3_angle = 85
							end
						else -- the cargo don't have all the objects and it apparently cause a different situaiton in the animation where the man never turns 180°.'
							if baggage_x3 > -1 then -- once the human handler as reached the fuselage, switch direction for the human
								baggage3_angle = -95
							elseif baggage_x3 < -20 then -- once the human handler as reached the cart, switch direction for the human
								baggage3_angle = 85
							end
						end
					elseif not show_RearBeltLoader and Baggage_instance[3] ~= nil then
						--~ print("unload baggage3 = rear handler")
						_,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)

					end



				else -- cargo hold on the left hand side




					if Baggage_instance[0] ~= nil and Baggage_instance[1] ~= nil then
						if walking_direction == "boarding" then
							baggage_x = baggage_x - (0.005 * 1.5) -- animate the baggage
							baggage_x1 = baggage_x1 - (0.005 * 1.5) -- animate the baggage
							baggage_vert = baggage_vert + (baggage_vertical_step * 1.5)
							baggage_vert1 = baggage_vert1 + (baggage_vertical_step * 1.5)
							if baggage_x < 1.7 then
								_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
								baggage_x 	= baggage_x_stored
								baggage_vert = baggage_vert_stored
								--~ load_Baggage()
								baggage_pass = baggage_pass + 1
							end -- once the baggage as reached the fuselage, restart
							if baggage_x1 < 1.7 then
								_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
								baggage_x1 	= baggage_x_stored
								baggage_vert1 = baggage_vert_stored
								randomView = math.random()
								if randomView > 0.10 then
									baggage1_angle = -80
								else
									baggage1_angle = 100
								end
							end -- once the baggage as reached the fuselage, restart
						else -- deboarding situation
							baggage_x = baggage_x + 0.01 -- animate the baggage --
							baggage_x1 = baggage_x1 + 0.01 -- animate the baggage --
							baggage_vert = baggage_vert - baggage_vertical_step_down --
							baggage_vert1 = baggage_vert1 - baggage_vertical_step_down --
							if baggage_x > 10 then --
								_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
								baggage_x 	= baggage_x_stored --
								baggage_vert = baggage_vert_stored
								--~ load_Baggage() -- change the luggage
								baggage_pass = baggage_pass + 1
							end -- once the baggage as reached the fuselage, restart
							if baggage_x1 > 10 then --
								_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
								baggage_x1 	= baggage_x_stored --
								baggage_vert1 = baggage_vert_stored
								randomView = math.random()
								if randomView > 0.10 then
									baggage1_angle = -80
								else
									baggage1_angle = 100
								end
							end -- once the baggage as reached the fuselage, restart
						end
					end
					-- independantly of the boarding of deboarding situation, manage the human :
					if Baggage_instance[4] ~= nil then
						if baggage_x4 == nil then baggage_x4 = baggage_x + 3 end
						if baggage4_angle == nil then baggage4_angle = -90 end
						if baggage_z4 == nil then baggage_z4 = baggage_z - 1.3 end
						if baggage4_angle < 0 then baggage_x4 = baggage_x4 - (0.007) else baggage_x4 = baggage_x4 + (0.008) end
						draw_static_object(baggage_x4,baggage_z4,baggage4_angle,Baggage_instance[4],"Baggage4")
						if baggage_x4 < 10.5 then -- once the human handler as reached the fuselage, switch direction for the human
							baggage4_angle = 90
						elseif walking_direction == "boarding" and baggage_x4 > baggage_x_stored + 4.5 then -- once the human handler as reached the cart, switch direction for the human
							baggage4_angle = -90
						elseif walking_direction == "deboarding" and baggage_x4 > 14 then -- once the human handler as reached the cart, switch direction for the human
							baggage4_angle = -90
						end
					end
				end
		  end
		end


	end



	function service_object_physics_BaggageRear() --actuated in Simple_Ground_Equipment_and_Services_Ships_functions

		local baggage_vertical_step = 0.0003 -- by belt loader slope and baggage speed
		local baggage_vertical_step_down = 0.0004

		-- when those are LD3, not baggage, the slope is 0, because we dont have a belt conveyer but a flat Cargo laoder :
		if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then baggage_vertical_step = 0 baggage_vertical_step_down = 0 end

		if baggageR_angle == nil then
			baggageR_angle = -80
		end

		if BeltLoader_instance[2] == nil and show_Baggage then -- when only the rear is removed or absent
			_,Baggage_instance[6],rampservicerefBaggageRear =  common_unload("BaggageRear", Baggage_instance[6],rampservicerefBaggageRear)
			Baggage_chg,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
		end

		if Baggage_chg == true then
			if show_Baggage and BeltLoader_instance[2] ~= nil then
			--~ if show_Baggage and show_Cart then
				if Baggage_instance[6] == nil or Baggage_instance[7] == nil then
					load_BaggageRear()
				end
			else
				ULDLoader_chg,ULDLoader_instance[2],rampserviceref7222 = common_unload("ULDLoaderplateRear",ULDLoader_instance[2],rampserviceref7222)
				_,Baggage_instance[6],rampservicerefBaggageRear =  common_unload("BaggageRear", Baggage_instance[6],rampservicerefBaggageRear)
				Baggage_chg,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
			end

		  -- rear baggages
			if  show_Cart and baggage_x6 ~= nil then
				--~ print("LOAD function service_object_physics_Baggage")
				if Baggage_instance[6] ~= nil then
					_ = draw_static_object(baggage_x6,baggage_z6,-92,Baggage_instance[6],"BaggageRear")
				end
				if (baggage_x7 == nil or baggage_x7 == baggage_x6+4) and walking_direction == "boarding" then
					baggage_x7 = baggage_x6-4
					baggage_vert7 = baggage_vert6-0.25
				elseif (baggage_x7 == nil or baggage_x7 == baggage_x6-4) and walking_direction == "deboarding" then
					baggage_x7 = baggage_x6+4
					baggage_vert7 = baggage_vert6+0.3
				end -- increase the space
				if baggage_vert7 == nil and walking_direction == "boarding"  then baggage_vert7 = baggage_vert6-0.25
				elseif baggage_vert7 == nil and walking_direction == "deboarding"  then baggage_vert7 = baggage_vert6+0.3
				end -- take into account the departure

				if Baggage_instance[7] ~= nil and
				((baggage_x7 >= baggage_x6_stored and walking_direction == "boarding")
				or (baggage_x7 < -1 and walking_direction == "deboarding")) then
					_ = draw_static_object(baggage_x7,baggage_z6,baggageR_angle,Baggage_instance[7],"BaggageRear1")
				end

				  -- aft baggages ULD plate
				local moving_deck_altitude = 0.52
				if CargoDeck_ULDLoaderPlateObject ~= nil then

					if walking_direction == "boarding" and baggage_vert6 >= moving_deck_altitude and baggage_x6 > baggage_x6_stored + 5.9 then
						plate_vert_rear = plate_vert_rear - 0.005
						if plate_vert_rear < moving_deck_altitude then plate_vert6 = moving_deck_altitude end
					elseif walking_direction == "deboarding" and baggage_x6_stored - baggage_x6 < 1 then
						plate_vert_rear = moving_deck_altitude
					elseif walking_direction == "deboarding" and baggage_vert6 > 1.78 and plate_vert_rear <= 1.79 and baggage_x6_stored - baggage_x6 >= 1 then
						plate_vert_rear = plate_vert_rear + 0.015
						if plate_vert_rear > 1.79 then plate_vert_rear = 1.79 end
					else
						plate_vert_rear = baggage_vert6
					end

					if ULDLoader_instance[2] ~= nil and RearLoader_x ~= nil and RearLoader_z ~= nil then
						draw_static_object(RearLoader_x,RearLoader_z,-90,ULDLoader_instance[2],"ULDLoaderplateRear")
					end

				end

				if Baggage_chg == false then
					Baggage_chg = true -- draw only once compensates
				end

				if baggage_x6 < 0 then -- cargo hold on the right hand side

					if sges_local_rain_ratio == nil and XPLMFindDataRef("sim/weather/view/rain_ratio") ~= nil then
						sges_local_rain_ratio		= dataref_table("sim/weather/view/rain_ratio")
						print("[Ground Equipment " .. version_text_SGES .. "] Loading an extra dataref: sim/weather/view/rain_ratio.")
					end

					local scaling_factor = 3.3
					if sges_local_rain_ratio[0] ~= nil and sges_local_rain_ratio[0] >= 0.2 then scaling_factor = 4.5 end
					if walking_direction == "boarding" then
						--~ baggage_x6 = baggage_x6 + (0.005 * 1.5) -- animate the baggage
						baggage_x7 = baggage_x7 + (0.005 * scaling_factor) -- animate the baggage
						baggage_vert6 = baggage_vert6 + (baggage_vertical_step * scaling_factor)
						baggage_vert7 = baggage_vert7 + (baggage_vertical_step * scaling_factor)

						-- the case of the LD3 altitude :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x6 > baggage_x6_stored + 6 then
							baggage_x6 = baggage_x6 + 0.004  -- very slowly
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x6 > baggage_x6_stored + 3 then

							if string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert6 <= 1.79 then
								baggage_vert6 = baggage_vert6 + 0.008 -- climbing
								baggage_x6 = baggage_x6 + 0.004  -- waiting
							elseif not string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert6 <= 1.73 then
								baggage_vert6 = baggage_vert6 + 0.02 -- climbing
								baggage_x6 = baggage_x6  -- waiting
							else
								baggage_x6 = baggage_x6 + (0.004 * scaling_factor) -- animate the baggage
							end
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
							baggage_vert6 = baggage_vert6_stored
							baggage_x6 = baggage_x6 + (0.006 * scaling_factor) -- animate the baggage
						else
							baggage_x6 = baggage_x6 + (0.005 * scaling_factor) -- animate the baggage
						end
						-- ULD loader step, one time

						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x6 > baggage_x6_stored + 7  then   -- once the LD3 as reached the fuselage, restart
							if Baggage_instance[6] ~= nil then
								_,Baggage_instance[6],rampservicerefBaggageRear = common_unload("BaggageRear",Baggage_instance[6],rampservicerefBaggageRear)
							end
							baggage_x6 	= baggage_x6_stored + 0.5
							baggage_vert6 = baggage_vert6_stored
						elseif baggage_x6 > - 2 then -- once the baggage as reached the fuselage, restart
							if Baggage_instance[6] ~= nil then
								_,Baggage_instance[6],rampservicerefBaggageRear = common_unload("BaggageRear",Baggage_instance[6],rampservicerefBaggageRear)
							end
							baggage_x6 	= baggage_x6_stored
							baggage_vert6 = baggage_vert6_stored
							--~ print("it's me!")
						end
						if baggage_x7 > - 2 then -- once the baggage as reached the fuselage, restart
							if Baggage_instance[7] ~= nil then
								_,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
							end
							baggage_x7 	= baggage_x6_stored
							baggage_vert7 = baggage_vert6_stored
						end



					else -- deboarding situation
						--~ baggage_x6 = baggage_x6 - 0.01 -- animate the baggage --
						baggage_x7 = baggage_x7 - (0.005 * scaling_factor) -- animate the baggage --
						baggage_vert6 = baggage_vert6 - (baggage_vertical_step * scaling_factor)
						baggage_vert7 = baggage_vert7 - (baggage_vertical_step * scaling_factor)

						-- the case of the LD3 altitude :
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and baggage_x6 < baggage_x6_stored - 4.5 then

														--~ -- modifier applies after new cargo loader in X-Plane 12.1 :
							if string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert6 >= moving_deck_altitude then
								baggage_vert6 = baggage_vert6 - 0.01 -- descending
								baggage_x6 = baggage_x6 - (0.0001 * scaling_factor) -- animate the baggage
								--~ print(baggage_vert)
							elseif not string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and baggage_vert6 >= 0.37 then -- MisterX ULD, before XP 12.1
								baggage_vert6 = baggage_vert6 - 0.02 -- descending
								baggage_x6 = baggage_x6 - (0.0001 * scaling_factor) -- animate the baggage
							else
								baggage_x6 = baggage_x6 - (0.005 * scaling_factor) -- animate the baggage
							end
						elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
							baggage_vert6 = baggage_vert6_stored
							baggage_x6 = baggage_x6 - (0.005 * scaling_factor) -- animate the baggage
						else
							baggage_x6 = baggage_x6 - (0.005 * scaling_factor) -- animate the baggage
						end
						-- ULD loader step, one time
						local bag_destination_distance = -10
						if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then bag_destination_distance = -9 end

						if baggage_x6 < bag_destination_distance then --
							if Baggage_instance[6] ~= nil then
								_,Baggage_instance[6],rampservicerefBaggageRear = common_unload("BaggageRear",Baggage_instance[6],rampservicerefBaggageRear)
							end
							baggage_x6 	= baggage_x6_stored --
							baggage_vert6 = baggage_vert6_stored + 0.08 --
						end -- once the baggage as reached the fuselage, restart
						if baggage_x7 < bag_destination_distance then --
							if Baggage_instance[7] ~= nil then
								_,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
							end
							baggage_x7	= baggage_x6_stored --
							baggage_vert7 = baggage_vert6_stored + 0.08
						end -- once the baggage as reached the fuselage, restart
					end
				end
			end
		end
	end

	baggage_heading_swap = 0
	left_ULD_heading = math.random(-3,3)
	function service_object_physics_ULD() -- left hand side cargo pallet

		local baggage_vertical_step = 0 --.0003
		local baggage_vertical_step_down = 0 --.0004

		if CargoULD_chg == true then
			if show_CargoULD and show_ULDLoader and uld_x ~= nil and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
				load_ULD()
			else
				CargoULD_chg,Baggage_instance[5],rampservicerefBaggage5 = common_unload("CargoULD",Baggage_instance[5],rampservicerefBaggage5)
			end

		  if show_Bus and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") and uld_x ~= nil and uld_x > -2  and Baggage_instance[5] ~= nil  then
			if uld_z == nil then uld_z = ULDLoaderFwdPositionFactor*BeltLoaderFwdPosition end

				CargoULD_chg = draw_static_object(uld_x,uld_z,left_ULD_heading + baggage_heading_swap,Baggage_instance[5],"CargoULD")

				if CargoULD_chg == false and show_Bus then
					CargoULD_chg = true -- draw only once
				end

				if walking_direction == "boarding" then
					--~ uld_x = uld_x - 0.0025	 -- animate the baggage
					if ((string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or CargoDeck_ULDLoaderObject == "low_variant") then
						uld_x = uld_x - 0.0050
					else
						uld_x = uld_x - 0.0030
					end
					if debugging_passengers then uld_x = uld_x - 0.5 end

					-- when using a low ULD Loader, we cannot start the cargo pallet far away from the fuselage, because it would be on the empty.
					if ((string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or
					CargoDeck_ULDLoaderObject == "low_variant") and uld_x > 6 then
						uld_x = 5.9 -- raccourcir la branche juste sur la partie haute
						if uld_x_stored > 6 then uld_x_stored = 6 end
					end
					if string.find(PLANE_ICAO,"B73") and uld_x < 2 then
						uld_x 	= uld_x_stored - 0.8
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						--~ print("B73")
					elseif BeltLoaderFwdPosition >= ULDthresholdx and uld_x < 4 then
						uld_x 	= uld_x_stored - 0.8
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-3,3)
					elseif uld_x < 0 then
						uld_x 	= uld_x_stored - 0.8
						-- when using a low ULD Loader, we cannot REstart the cargo pallet far away from the fuselage
						if ((string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or CargoDeck_ULDLoaderObject == "low_variant") and uld_x > 4 then
							uld_x = 4.25
						end
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-3,3)
					end -- once the baggage as reached the fuselage, restart
				else -- deboarding situation
					uld_x = uld_x + 0.0025 -- animate the baggage --
					if debugging_passengers then uld_x = uld_x + 0.5 end
					if (PLANE_ICAO == "B722" or string.find(PLANE_ICAO,"B73")) and uld_x >= uld_x_stored - 0.75 then
						uld_x = 4 --
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-3,3)
					elseif BeltLoaderFwdPosition >= ULDthresholdx  and uld_x >= uld_x_stored - 0.75 then --
						uld_x = 4 --
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-3,3)
					-- when using a low ULD Loader, we cannot move the cargo pallet far away from the fuselage
					elseif ((string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or CargoDeck_ULDLoaderObject == "low_variant") and uld_x > 4.5 then
						uld_x = 0.5
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-5,5)
					elseif uld_x >= uld_x_stored - 0.75 then --
						uld_x = 0 --
						if baggage_heading_swap == 0 then baggage_heading_swap = 180
						elseif baggage_heading_swap== 180 then baggage_heading_swap = 0 end
						left_ULD_heading = math.random(-3,3)
					end -- once the baggage as reached the fuselage, restart
				end
		  end
		end
	end

	function service_object_physics_AllDeicing()
		if Deice_chg == true then
		  if show_Deice then
			  load_Deice()
		  else
			 -- unload_Deice()
			Deice_chg,Deice_instance[0],rampserviceref100 = common_unload("Deice",Deice_instance[0],rampserviceref100)
			Deice_chg,Deice_instance[1],rampserviceref101 = common_unload("Deice1",Deice_instance[1],rampserviceref101)
			Deice_chg,Deice_instance[2],rampserviceref102 = common_unload("Deice2",Deice_instance[2],rampserviceref102)
		  end
		  if Deice_instance[0] ~= nil then
                local lateral_ice = 15
                local longitudinal_ice = 1.7
                local angle_ice2 = -15
                if BeltLoaderFwdPosition < 6 then lateral_ice = 9 longitudinal_ice = 3.5 angle_ice2 = 25 end
				Deice_chg = draw_static_object(-lateral_ice,-longitudinal_ice*math.abs(BeltLoaderFwdPosition),-30,Deice_instance[0],"Deice")
				-- for some big planes, put the second deice truck
				if (BeltLoaderFwdPosition > 5 or PLANE_ICAO == "CL60" or PLANE_ICAO == "AT76" ) and show_Deice and Deice_instance[1] ~= nil then
					draw_static_object(targetDoorX+lateral_ice+3,-longitudinal_ice*math.abs(BeltLoaderFwdPosition),angle_ice2,Deice_instance[1],"Deice1")
				end
				if Dayonly_deicing_truck_01 ~= nil and BeltLoaderFwdPosition > ULDthresholdx and show_Deice and Deice_instance[2] ~= nil then
					draw_static_object(targetDoorX+43,1.2*math.abs(BeltLoaderFwdPosition),145,Deice_instance[2],"Deice2")
				end
		  end
		end
	end


	function service_object_physics_EnvLight()
		if Light_chg == true then
		  if show_Light then
			  load_Light()
		  else
			Light_chg,Light_instance[0],rampserviceref200 = common_unload("Light",Light_instance[0],rampserviceref200)
			 --unload_Light()
		  end
		  if Light_instance[0] ~= nil then
			local x = -0
			local z = gear1Z + 0.7*gear1Z
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
			Light_chg = draw_static_object(x,z,180,Light_instance[0],"Light")
		  end
		end
	end


	function CockpitLight_physics()
		if show_CockpitLight and (math.abs(sges_gs_gnd_spd[0]) >= 1 or Go_PB) then
			show_CockpitLight = false
			CockpitLight_chg = true
		end
		if CockpitLight_chg == true  then
			  if show_CockpitLight then
				  load_CockpitLight()
				  if CockpitLight_instance[0] ~= nil then
					local x =  0 -- -1* get("sim/graphics/view/pilots_head_x") -- lateralness
					local z =  -1 * get("sim/graphics/view/pilots_head_z") -- forwardness
					CockpitLight_chg = draw_static_object(x,z,0,CockpitLight_instance[0],"CockpitLight")
				  end
			  else
				CockpitLight_chg,CockpitLight_instance[0],rampservicerefCockpitLight = common_unload("CockpitLight",CockpitLight_instance[0],rampservicerefCockpitLight)
			  end
		end
	end



	function service_object_physics_stairsXPJ()
		if StairsXPJ_chg == true then

			if stairs_authorized and sges_openSAM ~= nil and sges_openSAM[0] == 2 then show_StairsXPJ = false option_StairsXPJ_override = false end -- patch to prevent stairs with an Open SAM jetway when stairs are authorized

			  if show_StairsXPJ and (stairs_authorized or option_StairsXPJ_override) then
				  load_StairsXPJ()
			  else
				--unload_StairsXPJ()
				StairsXPJ_chg,StairsXPJ_instance[0],rampserviceref300 = common_unload("StairsXPJ",StairsXPJ_instance[0],rampserviceref300)
				StairsXPJ_chg,StairsXPJ_instance[1],rampserviceref301 = common_unload("StairsXPJ1",StairsXPJ_instance[1],rampserviceref301)
			  end
			  if StairsXPJ_instance[0] ~= nil and StairsXPJ_instance[1] ~= nil then
				  draw_StairsXPJ()
			  end
		end
		------------------------------------------------------------------------
		if Ramp_chg == true then
			  if show_Ramp then
					load_StairsXPJ()
					show_StairsXPJ = false
					StairsXPJ_chg = true
			  else
					Ramp_chg,StairsXPJ_instance[2],rampserviceref301b = common_unload("Ramp",StairsXPJ_instance[2],rampserviceref301b)
			  end
			  if StairsXPJ_instance[2] ~= nil then
				local x = targetDoorX+deltaDoorX + 4.6 + targetDoorX_alternate -- lateral
				local z = -targetDoorZ + 1 + targetDoorZ_alternate				-- longitudinal
				if protect_the_aircraft then x = x + 14 end
				Ramp_chg = draw_static_object(x,z,94,StairsXPJ_instance[2],"Ramp")
			  end
		end
		------------------------------------------------------------------------
		if StairsXPJ2_chg == true then
			  if show_StairsXPJ2 then
				  load_StairsXPJ2()
			  else
				--unload_StairsXPJ2()
				StairsXPJ2_chg,StairsXPJ2_instance[0],rampserviceref302 = common_unload("StairsXPJ2",StairsXPJ2_instance[0],rampserviceref302)
				StairsXPJ2_chg,StairsXPJ2_instance[1],rampserviceref303 = common_unload("StairsXPJ21",StairsXPJ2_instance[1],rampserviceref303)
			  end
			  if StairsXPJ2_instance[0] ~= nil and StairsXPJ2_instance[1] ~= nil then
				  draw_StairsXPJ2()
			  end
		end
		------------------------------------------------------------------------
		if StairsXPJ3_chg == true then
			  if show_StairsXPJ3 then
				if sign3 == nil then
					_,Cones_instance[0],rampserviceref0 = common_unload("Cones",Cones_instance[0],rampserviceref0) -- remove engine left conus, to make rooms for stairs
				elseif sign3 > 0 then -- when stairs is on the left hand sie
					_,Cones_instance[0],rampserviceref0 = common_unload("Cones",Cones_instance[0],rampserviceref0) -- remove engine left conus, to make rooms for stairs
				else -- when stairs is on the left hand side
					_,Cones_instance[2],rampserviceref010 = common_unload("Cones",Cones_instance[2],rampserviceref010) -- remove engine right conus, to make rooms for stairs
				end

				load_StairsXPJ3()

			  else
				StairsXPJ3_chg,StairsXPJ3_instance[0],rampserviceref302 = common_unload("StairsXPJ3",StairsXPJ3_instance[0],rampserviceref304)
				StairsXPJ3_chg,StairsXPJ3_instance[1],rampserviceref303 = common_unload("StairsXPJ31",StairsXPJ3_instance[1],rampserviceref305)
				Cones_chg = true -- put back cones to their anterior status
			  end
			  if StairsXPJ3_instance[0] ~= nil and StairsXPJ3_instance[1] ~= nil then
				  draw_StairsXPJ3()
			  end
		end
		------------------------------------------------------------------------
	end


	function service_object_physics_Ponev() -- dynamic (for carrier)
	  if Ponev_chg == true then
		  if show_Ponev then
			  Load_Cami_de_Bellis_Objects()
			  load_Ponev()
		  else
				Ponev_chg,Ponev_instance[0],rampservicerefPonev = common_unload("Ponev",Ponev_instance[0],rampservicerefPonev)
		  end
		  if Ponev_instance[0] ~= nil then
			  draw_Ponev()
		  end
	  end
	end

	function service_object_physics_ASU_GPU_Forklift()

	  if GPU_chg == true then
		  if show_GPU then
			if string.match(PLANE_AUTHOR,"Thranda") and XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil then
				print("[Ground Equipment " .. version_text_SGES .. "] Displaying only the Thranda external power unit, not SGES GPU.")
				GPU_chg = false
			else-- load the visual GPU only when not already the Thranda planes GPU (XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil)
			  load_GPU()
			 end
		  else
			  GPU_chg,GPU_instance[0],rampserviceref1 = common_unload("GPU",GPU_instance[0],rampserviceref1)
			  --unload_GPU()
		  end
		  if GPU_instance[0] ~= nil then
			local x = math.random(-4.7, -5.3)
			local z = BeltLoaderFwdPosition + 10
			if (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) then
				GPU_chg = false
			elseif string.find(PLANE_AUTHOR,"Koronakis") and PLANE_ICAO == "AT76" then
				GPU_chg = false
			else
				-- send it :
				local gpu_angle = math.random(-60, -50)
				if GPUObject == Linked_cones then gpu_angle = math.random(100, 110) x =x -1 end
				GPU_chg = draw_static_object(x,z,gpu_angle,GPU_instance[0],"GPU")
			end
		  end
	  end
	  --------------------------------------------------------------------------
		if ASU_chg then
		  if show_ASU or show_ACU then
			  load_ASU_ACU()
		  else
			ASU_chg,ASU_ACU_instance[0],rampservicerefASU_ACU = common_unload("ASU",ASU_ACU_instance[0],rampservicerefASU_ACU)
			ASU_chg,ASU_ACU_instance[1],rampservicerefASU_ACU1 = common_unload("duct",ASU_ACU_instance[1],rampservicerefASU_ACU1)
			--unload_ASU_ACU()
		  end
		-- POSITIVE LEFT < x > NEGATIVE RIGHT
		-- POSITIVE FWD < z > NEGATIVE AFT
		  if ASU_ACU_instance[0] ~= nil then
			if airstart_unit_factor == nil then airstart_unit_factor = 0 end
			local x = 0
			local z = airstart_unit_factor-6.4
			if PLANE_ICAO == "A346" then
				x = 10
			elseif PLANE_ICAO == "B720" or PLANE_ICAO == "B707" then
				z = airstart_unit_factor-2.4
			end

			if Prefilled_ASU_ACU == User_Custom_Prefilled_ASUObject then
				x = x + 9
				if BeltLoaderFwdPosition > ULDthresholdx then x = x + 3 end -- for large airliners, make it farther
				z = z - 5.85
			end

			ASU_chg = draw_static_object(x,z,1,ASU_ACU_instance[0],"ASU_ACU")
			if Prefilled_ASU_duct ~= nil then ASU_chg = draw_static_object(x,z,1,ASU_ACU_instance[1],"ASU_ACU") end
		  end
		end
	  --------------------------------------------------------------------------
		if Forklift_chg == true then
		  if show_Forklift then
			  load_Forklift()
		  else
			Forklift_chg,Forklift_instance[0],rampservicerefForklift = common_unload("Forklift",Forklift_instance[0],rampservicerefForklift)
			 --unload_Light()
		  end
		  if Forklift_instance[0] ~= nil then
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT

			if Prefilled_ForkliftObject == 	Prefilled_ULDLoaderObject or
			Prefilled_ForkliftObject == Prefilled_CargoDeck_ULDLoaderObject then
				if PLANE_ICAO == "B742" then
					if string.find(Prefilled_ForkliftObject,"cLoader.obj")  then -- when using the FF/STS 777F nose loader, reduce the distance
						Forklift_chg = draw_static_object(0,1.38 * gear1Z,181,Forklift_instance[0],"Forklift")
					elseif string.find(Prefilled_ForkliftObject,"ContainerLoader.obj") then
						Forklift_chg = draw_static_object(0,1.5975 * gear1Z,1,Forklift_instance[0],"Forklift")
					else -- when using SGES nose loader :
						Forklift_chg = draw_static_object(0,1.56 * gear1Z,181,Forklift_instance[0],"Forklift")
					end

				elseif PLANE_ICAO == "A3ST" then
					Forklift_chg = draw_static_object(0,2.1 * gear1Z,179,Forklift_instance[0],"Forklift") -- Beluga
				else
					Forklift_chg = draw_static_object(0,1.35 * gear1Z,179,Forklift_instance[0],"Forklift") -- B748
				end
			elseif SGES_BushMode and IsXPlane12 then
				Forklift_chg = draw_static_object(5,-1.85 * gear1Z,70,Forklift_instance[0],"Forklift") -- checked with Thranda Cessna 337
			else
				Forklift_chg = draw_static_object(0,-1.75 * gear1Z,350,Forklift_instance[0],"Forklift") -- checked with default Laminar C-130
			end
		  end
		end
	end

	if sges_ahr == 1 then
		if config_helper ~= nil then config_helper = false end
		function service_object_physicsAAR()
			if (math.abs(sges_gs_gnd_spd[0]) >= 0 or config_helper) and show_AAR then
				AAR_chg = true               -- dynamic vehicle
			end
			if delta_refuel_x ~= nil then
				if math.abs(delta_refuel_x) > 8000 or math.abs(delta_refuel_z) > 8000 then -- or sges_gs_ias_spd[0] < 105 or sges_gs_ias_spd[0] > 595 then
					-- to avoid an FMOD sound error, kill the refuler when it is becomming to be very far
					show_AAR = false
					play_sound(AAR_Clear_to_disco_sound)
				end
			end
			if AAR_chg == true then
				if show_AAR then
					if Prefilled_AAR_object == nil then --safety
						Prefilled_AAR_object =  SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/In_flight_refueler/Refueler.obj"
						print("Switching to default AAR aircraft. Simple_Ground_Equipment_and_Services/In_flight_refueler/Refueler.obj")
					end

					if sges_tank_to_refuel > 9 then sges_tank_to_refuel = 9 end -- dataref is max = 9
					if sges_tank_full_flag == nil then
						sges_tank_full_flag = {}
							--declaring tank as not full
						local i = 0
						for i=0,sges_tank_to_refuel-1 do
							sges_tank_full_flag[i] = false
						end
						--declaring unused tank as full = true
						local o=0
						for o=sges_tank_to_refuel,8 do
							sges_tank_full_flag[o] = true
						end
						if not config_helper then play_sound(AAR_Clear_contact_sound) end
					end
					if captured_tanker == nil then captured_tanker = false end
					load_AAR()
				else
					AAR_chg,AAR_instance[0],rampservicerefAAR = common_unload("AAR",AAR_instance[0],rampservicerefAAR)
					delta_RefuelerX_stored = nil
					delta_RefuelerZ_stored = nil
					saved_refuel_alt = nil
					SplaceToBeX = nil
					Sreference_heading = nil
					Sreference_x = nil
					Sreference_z = nil
					delta_refuel_altitude = nil
					delta_refuel_x = nil
					delta_refuel_z = nil
					frame = nil
					sges_plane17_nav_lights_on = nil
					sges_plane18_nav_lights_on = nil
					sges_plane19_nav_lights_on = nil
					sges_framerate_period = nil
					sges_tank_ = nil
					sges_tank_full_flag = nil
					sges_tank_to_refuel = get("sim/aircraft/overflow/acf_num_tanks")
					sges_tank_to_refuel = user_sges_tank_to_refuel
					captured_tanker = false
					--~ play_sound(AAR_Clear_to_disco_sound)
				end
				if AAR_instance[0] ~= nil then
					if sges_refuel_port_lateral == nil then sges_refuel_port_lateral = 0 end
					if sges_refuel_port_longitudinal == nil then sges_refuel_port_longitudinal = 20 end
					AAR_chg = draw_AAR_object(sges_refuel_port_lateral,sges_refuel_port_longitudinal,0,AAR_instance[0],"AAR")
				end
			end
		end
		do_every_frame("if (SGES_XPlaneIsPaused == 0 and (sges_gs_ias_spd[0] >= 100) and sges_gs_ias_spd[0] < 600) or config_helper then service_object_physicsAAR() end")
	end



    if UseXplaneDefaultObject == false then -- do not arm passengers
        print("Looking for Simple_Ground_Equipment_and_Services_Animated_passengers.lua")
        dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Animated_passengers.lua")
        print("Done loading Simple_Ground_Equipment_and_Services_Animated_passengers.lua")
    end

	-- ////////////////////////////////// GROUND SERVICE /////////////////////////////////////////////////////////



	--print("[Ground Equipment " .. version_text_SGES .. "] Preparing GROUNDSERVICE")
	function load_Cones()

		-- Having busmode enabled but still cones activated as cones, and not barrels, is an indication that the barel is not ready, so we patch
		-- this to enforce barrels instead of traffic cones
		-- This is only triggered when Cones are preloaded while Barrels are requested :
		if SGES_BushMode and (sges_military == 1 or sges_military_default == 1) and string.find(Prefilled_ConeObject,"traffic") then
			BushObjectsToggle(1)
		elseif SGES_BushMode and string.find(Prefilled_ConeObject,"traffic") then
			BushObjectsToggle(0)
		end

		if Cones_instance[0] == nil and show_Cones then
		-- note that when there is only one instance, the instance array index must be 0, NOT 1.
		-- otherwise, xplane will crash --> hey that looks pretty normal since 0 is the first case. GF
			--print("load_rampservice")
			--- GROUND HANDLING

			   XPLM.XPLMLoadObjectAsync(Prefilled_ConeObject,
						function(inObject, inRefcon)
						Cones_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref0 = inObject
						end,
						inRefcon )
		end
		if Cones_instance[1] == nil then -- left wing cone
				local ConeObject1 = Prefilled_ConeObject -- default proposition, a single cone object provided by X-Plane

				-- let us see if we can now update ConeObject1 with a wider cones set --

				-- probing terrain in front and behind the cones to see if the terrain is flat enough to receive the wide set of cones
				-- X is controlling left / right axis
				-- Z is controllong forward / aft axis
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, 5, sges_gs_plane_head[0] )
				local y_forward,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, -5, sges_gs_plane_head[0] )
				local y_aft,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference = math.abs(y_forward-y_aft)*100


				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 5, -3, sges_gs_plane_head[0] )
				local y_R,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, -3, sges_gs_plane_head[0] )
				local y_L,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference_LR = math.abs(y_R-y_L)*100

				-- can be a set of three cones linked by a strip
				if (
				   string.match(PLANE_ICAO,"B7")
				or string.match(PLANE_ICAO,"A3") -- Airbus
				or string.match(PLANE_ICAO,"A2") -- Airbus
				or string.match(PLANE_ICAO,"B4") -- BAe 146
				or string.match(PLANE_ICAO,"RJ") -- avro RJ
				or string.match(PLANE_ICAO,"E1") -- embraers
				or string.match(PLANE_ICAO,"MD")
				or string.match(PLANE_ICAO,"CL")
				or string.match(PLANE_ICAO,"CR")
				or string.match(PLANE_ICAO,"DH")
				or string.match(PLANE_ICAO,"EVIC")
				or string.match(PLANE_ICAO,"BN")
				or string.match(PLANE_ICAO,"ch47")
				or string.match(PLANE_ICAO,"ALIA")
				or string.match(PLANE_ICAO,"VULC")
				or string.match(PLANE_ICAO,"CL650") --CL650
				)
				--and IsPassengerPlane == 1 -- only pax planes -- removed because the ground flat is already a big constraint
				-- calibration at LPPS apron (light slope), OJAI (flat), GMMX is decisive
				-- as the object is wide, we only display it if the terrain if flat in the wing area, we have to avoid slopes.
				and ground_level_difference < 11 	-- takes into account the pitch of the terrain slope in the acft axis
				and ground_level_difference_LR < 11 -- takes into account the roll of the terrain slope in the acft axis
				then

				randomView = math.random()
				if randomView < 0.25 then
					Linked_cones = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/XPJ_conus_2.obj"
					else
					Linked_cones = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/XPJ_conus.obj"
				end
				ConeObject1 = Linked_cones

					--~ print("[Ground Equipment " .. version_text_SGES .. "] OGL_plane_pitch " .. math.abs(OGL_plane_pitch) .. "°. OGL_plane_roll " .. math.abs(OGL_plane_roll) .. "°. The wide set of cones can be used.")
					--print("[Ground Equipment " .. version_text_SGES .. "] ground_level_difference= " .. ground_level_difference .. ".")
					--print("[Ground Equipment " .. version_text_SGES .. "] ground_level_difference_LR= " .. ground_level_difference_LR .. ". The wide set of cones with a fabric strip is used.")
					--~ print("[Ground Equipment " .. version_text_SGES .. "] The enhanced set of cones with a fabric strip is used.")
				--~ else -- (COMMENTED OUT TO SAVE SOME CONSOLE WRITTING - JANUARY 2025)
					--~ print("[Ground Equipment " .. version_text_SGES .. "] OGL_plane_pitch " .. math.abs(OGL_plane_pitch) .. "°. OGL_plane_roll " .. math.abs(OGL_plane_roll) .. "°. The wide set of cones cannot be used.")
					--~ print(string.format("[Ground Equipment %s] ground_level_difference= %.2f.", version_text_SGES, ground_level_difference))
					--~ print(string.format("[Ground Equipment %s] ground_level_difference_LR = %.2f (threshold is 11). The enhanced cones won't be used because of slope and/or aircraft type. (It's fine).", version_text_SGES, ground_level_difference_LR))
				end

				-- We load the selected cones, by default it stays the single Prefilled_ConeObject :
			   XPLM.XPLMLoadObjectAsync(ConeObject1,
						function(inObject, inRefcon)
						Cones_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref3 = inObject
						end,
						inRefcon )
		end

		if Cones_instance[2] == nil then
			   XPLM.XPLMLoadObjectAsync(Prefilled_ConeObject,
						function(inObject, inRefcon)
						Cones_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref010 = inObject
						end,
						inRefcon )
		end

		if Cones_instance[3] == nil then --15-7-23
			   XPLM.XPLMLoadObjectAsync(Prefilled_BollardObject,
						function(inObject, inRefcon)
						Cones_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefBo = inObject
						end,
						inRefcon )
		end

		if Cones_instance[4] == nil then --15-7-23

			if (math.abs(BeltLoaderFwdPosition) <= 4 or BeltLoaderFwdPosition == -5) and IsXPlane12 and sges_military ~= 1 and sges_military_default ~= 1 and not SGES_BushMode then
			   XPLM.XPLMLoadObjectAsync(XPlane12_Common_Equipment_directory   .. "fire_extinguisher_1.obj",
						function(inObject, inRefcon)
						Cones_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefBo4 = inObject
						end,
						inRefcon )
			else
			   XPLM.XPLMLoadObjectAsync(Prefilled_BollardObject,
						function(inObject, inRefcon)
						Cones_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefBo4 = inObject
						end,
						inRefcon )
			end
		end

	end

	function load_GPU()

		if GPU_instance[0] == nil then

			GPUObject = Prefilled_GPUObject
			if IsXPlane12 and math.abs(BeltLoaderFwdPosition) <= 4 or PLANE_ICAO == "DH8D" then GPUObject = Prefilled_GA_GPUObject end

			if UseXplaneDefaultObject == false and (sges_military == 1 or sges_military_default == 1) and User_Custom_Prefilled_MilGPUObject ~= nil then
				GPUObject = User_Custom_Prefilled_MilGPUObject
			end

			if IsXPlane12 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then GPUObject = Linked_cones end


			--------------------- aircraft specifics ------------------------
			if string.match(AIRCRAFT_PATH,"146") and XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil then set("thranda/electrical/ExtPwrGPUAvailable",1) end
			if AIRCRAFT_FILENAME == "Bell412.acf" then command_once("412/buttons/GPU_on")  command_once("412/buttons/remove_before_flight_off") end
			if AIRCRAFT_FILENAME == "CH47.acf" then set("ch47/other/GPU",1) set("ch47/weapons/remove_before_flight",0) end
			if AIRCRAFT_FILENAME == "AW109SP.acf" then set("sim/cockpit/electrical/gpu_on",1) end
			if (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L") and string.match(SGES_Author,"Marko") and XPLMFindDataRef("XCrafts/other/GPU") ~= nil then set("XCrafts/other/GPU",0) end -- zero, for ON
			if (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175") and string.match(SGES_Author,"Marko") then
				set("XCrafts/other/remove_before_flight",1) -- on for OFF
			end

            --~ if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc") ~= nil then
                --~ command_once("DWSim/ATR_Series/commands/misc/extPwr/dc/cover/toggle")
                --~ set("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc",1)
                --~ set("DWSim/ATR_Series/datarefs/ground/services/gpu/groundOffset",1)
            --~ end
			--------------------- aircraft specifics ------------------------

			if not ((PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L") and string.match(SGES_Author,"Marko"))  then
			-- load the GPU 3D unit, except for E-Jets which already have a 3D object and we don't want two objects
			   XPLM.XPLMLoadObjectAsync(GPUObject,
						function(inObject, inRefcon)
							GPU_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref1 = inObject
						end,
						inRefcon )
			end
		end
	end

	function load_FUEL()
		if FUEL_instance[0] == nil and fuel_show_only_once then

            if Clairmarais_Aerodrome_directory ~= nil and Use_Clairmarais ~= nil and Use_Clairmarais then
                Clairmarais_Aerodrome_lib() Prefilled_FuelObject = Prefilled_FuelObject_option1
			elseif FuelTruck_is_deer then
				math.randomseed(os.time())
				randomView = math.random()
				if randomView > 0.2 then
					Prefilled_FuelObject = DeerF
				else
					Prefilled_FuelObject = DeerM
				end
			elseif IsXPlane12 and show_Pump then-- fuel pump choice activated and forced
				Prefilled_FuelObject = XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj"
				-- watch your steps ! in service_object_physics_Fuel()
			elseif PLANE_ICAO == "SR71" then -- special JP-7 fuel for the SR-71 means a special truck everywhere :-)
				Prefilled_FuelObject = User_Custom_Prefilled_FuelObject_USA_2
			elseif IsXPlane1241 and UseXplane1214DefaultObject and not SGES_BushMode and sges_military == 0 and sges_military_default == 0 and Clairmarais_Aerodrome_directory == nil and not string.find(Prefilled_FuelObject_option2,"/objects/service/fuelL.obj") then -- FF777v2 then
				math.randomseed(os.time())
				randomView = math.random()
				XP1241_FuelKit = XP1241_FuelKit_EU
				if randomView > 0.3 then
					Prefilled_FuelObject = XP1241_EuropeanFuelTruck_white
				else
					Prefilled_FuelObject = XP1241_EuropeanFuelTruck_blue
				end

				-- but update that to the USA cistern truck as required :
				if sges_airport_ID ~= nil and
				( (string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1) or
				(string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1) or
				(string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1) )
				and IsXPlane1214 and Dayonly_truck_tanker_01 ~= nil  -- limit the big fuel truck to big aircraft
						then
							-- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)
							Prefilled_FuelObject = Dayonly_truck_tanker_01
							XP1241_FuelKit = XP1241_FuelKit_USA
				end

			else
				math.randomseed(os.time())
				randomView = math.random()
				if randomView > 0.4 then
					Prefilled_FuelObject = Prefilled_FuelObject_option1
					-- but update that to the USA cistern truck as required :
					if sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1 then
						Prefilled_FuelObject = User_Custom_Prefilled_FuelObject_USA_2
						print("[Ground Equipment " .. version_text_SGES .. "] Fuel truck for the USA.")

						------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
						if (IsXPlane1214 and Dayonly_truck_tanker_01 ~= nil) -- make safety code verifications and version check
							and sges_sun_pitch[0] > 5 and UseXplane1214DefaultObject  -- restrict replacement by an X-Plane 12.1.4 vehicule to day
							and math.abs(BeltLoaderFwdPosition) > ULDthresholdx -- limit the big fuel truck to big aircraft
							then
								-- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)
								Prefilled_FuelObject = Dayonly_truck_tanker_01
								print("[Ground Equipment " .. version_text_SGES .. "] Large aircraft + In the USA + X-Plane 12.1.4+ : selecting an X-Plane 12.1.4+ truck tank.")
						end
						------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
					end
				else
					Prefilled_FuelObject = Prefilled_FuelObject_option2
					-- but update that to the USA cistern truck as required :
					if sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1 and math.abs(BeltLoaderFwdPosition) > 6 then
						Prefilled_FuelObject = User_Custom_Prefilled_FuelObject_USA
						print("[Ground Equipment " .. version_text_SGES .. "] Fuel truck for the USA and airliners.")
					end
				end
				if sges_military == 1 and XTrident_Chinook_Directory ~= nil then Prefilled_FuelObject = SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/misc/M978.obj" end
				if sges_military_default == 1 and User_Custom_Prefilled_FuelObject_Mil ~= nil then Prefilled_FuelObject = User_Custom_Prefilled_FuelObject_Mil end
				if SGES_BushMode and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then

					if randomView > 0.20 then Prefilled_FuelObject = Prefilled_FuelObject_option1 else
						Prefilled_FuelObject_option2=XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"
						Prefilled_FuelObject = Prefilled_FuelObject_option2
					end
				end


			end



			XPLM.XPLMLoadObjectAsync(Prefilled_FuelObject,
					function(inObject, inRefcon)
						FUEL_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref2 = inObject
					end,
					inRefcon )

			if IsXPlane1241 and (Prefilled_FuelObject == XP1241_EuropeanFuelTruck_white or Prefilled_FuelObject == XP1241_EuropeanFuelTruck_blue or Prefilled_FuelObject == Dayonly_truck_tanker_01) then
				XPLM.XPLMLoadObjectAsync(XP1241_FuelKit,
						function(inObject, inRefcon)
							FUEL_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref2FK = inObject
						end,
						inRefcon )
			end




			fuel_show_only_once = false
		end
	end

	function load_Cleaning()
		if Cleaning_instance[0] == nil and Cleaning_show_only_once then
			   --print("[Ground Equipment " .. version_text_SGES .. "] 4 load_rampservice Prefilled_CleaningTruckObject")


			if (sges_military_default == 1 or string.find(PLANE_ICAO,"F")) and sges_airport_ID ~= nil and string.find(sges_airport_ID,"LG") then
				Prefilled_CleaningTruckObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "Cleaning/Van_Mil_b.obj"
			elseif sges_military_default == 1 then
				Prefilled_CleaningTruckObject = Prefilled_Mil_Van
				if SecondStairsFwdPosition <= 4 and SGES_BushMode and IsXPlane12 then
					Prefilled_CleaningTruckObject = Prefilled_Peugeot308_black_Object
					------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
					if (IsXPlane1214 and Dayonly_airsideops_SUV_white ~= nil) -- make safety code verifications and version check
						--and sges_sun_pitch[0] > 5 -- restrict replacement by an X-Plane 12.1.4 vehicule to day
						and string.find(Prefilled_CleaningTruckObject,"308_XPJavelin") -- this check restrict the replacement only when using this original library object, like in normal, civilian configuration and without user mods.
						then
							-- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)
							Prefilled_CleaningTruckObject = Dayonly_airsideops_SUV_white
						   XPLM.XPLMLoadObjectAsync(SUV_light_addonObject,
							function(inObject, inRefcon)
								Cleaning_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref4L = inObject
							end,
							inRefcon )
							--~ print("[Ground Equipment " .. version_text_SGES .. "] Bush mode + sges_military mode + X-Plane 12.1.4+ : changing the Peugeot car for an X-Plane 12.1.4+ SUV.")
					end
					------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
				end
			elseif sges_military == 1 and XTrident_Chinook_Directory ~= nil then Prefilled_CleaningTruckObject = SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj"
			elseif SGES_BushMode and IsXPlane1240 and outsideAirTemp < 14 and sges_big_airport ~= nil and not sges_big_airport then
				Prefilled_CleaningTruckObject = XPlane_objects_directory .. "../../airport scenery/Common_Elements/camping/tent_04_orange_open.obj" -- Tent XP 12.4
			elseif SGES_BushMode and IsXPlane12 then
				Prefilled_CleaningTruckObject = XPlane12_BushObjects_directory   .. "DkGrpMed1.obj" -- table and chairs X-Plane 11
			else
				Prefilled_CleaningTruckObject = Original_CleaningTruckObject
				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
				if (IsXPlane1214 and Dayonly_airsideops_van_white ~= nil) -- make safety code verifications and version check
					--and sges_sun_pitch[0] > 5 -- restrict replacement by an X-Plane 12.1.4 vehicule to day
					and UseXplane1214DefaultObject
					and not SGES_BushMode -- restrict it to normal mode
					and ( string.find(Prefilled_CleaningTruckObject,"Van_White") or  string.find(Prefilled_CleaningTruckObject,"airsideops")) -- this check restrict the replacement only when using this original library object, like in normal, civilian configuration and without user mods.
					then
						--~ -- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)
						Prefilled_CleaningTruckObject = Dayonly_airsideops_van_white
						if IsPassengerPlane == 0 then Prefilled_CleaningTruckObject = Dayonly_airsideops_van_yellow end -- diversity + no true cleaning with a cargo plane !
						if sges_airport_ID ~= nil and string.find(sges_airport_ID,"E") ~= nil and string.find(sges_airport_ID,"E") == 1 then

							randomView = math.random()
							if randomView > 0.30 then
								Prefilled_CleaningTruckObject = Dayonly_airsideops_van_checkerboard
							else
								Prefilled_CleaningTruckObject = Dayonly_airsideops_SUV_checkerboard
							end


						elseif ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canada
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"LLBG") ~= nil )	-- LLBG (like in the US)
						 then
							Prefilled_CleaningTruckObject = Dayonly_airsideops_pickup_white
						end
						local Night_lighting_for_xplane_trucks = Van_light_addonObject
						if string.find(Prefilled_CleaningTruckObject,"airsideops_pickup") then
							randomView = math.random()
							if randomView <= 0.20 then
								Night_lighting_for_xplane_trucks = Pickup_light_flashing_lights_addonObject
							else
								Night_lighting_for_xplane_trucks = Pickup_light_addonObject
							end
						end
						if string.find(Prefilled_CleaningTruckObject,"airsideops_vw2_01") then
							Night_lighting_for_xplane_trucks = SUV_light_flashing_lights_addonObject
						end


					   XPLM.XPLMLoadObjectAsync(Night_lighting_for_xplane_trucks,
						function(inObject, inRefcon)
							Cleaning_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref4L = inObject
						end,
						inRefcon )

						--~ print("[Ground Equipment " .. version_text_SGES .. "] Regular civilian mode + X-Plane 12.1.4+ : changing the cleaning van for an X-Plane 12.1.4+ van.")
				end
				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
			end
			if Clairmarais_Aerodrome_directory ~= nil then Clairmarais_Aerodrome_lib() end

			   --XPLM.XPLMLoadObjectAsync( Custom_Scenery_root2 .. "tech_2/gazel.obj",
			   XPLM.XPLMLoadObjectAsync(Prefilled_CleaningTruckObject,
						function(inObject, inRefcon)
							Cleaning_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref4 = inObject
						end,
						inRefcon )

			 -- Wherever I make a change here, that will then crash XpLane then. To repair, empty function draw_rampservice() and repopulate
			 Cleaning_show_only_once = false
		end
	end
	function load_BeltLoader()
		if BeltLoader_instance[0] == nil and BeltLoader_show_only_once then
		-- note that when there is only one instance, the instance array index must be 0, NOT 1.
		-- otherwise, xplane will crash --> hey that looks pretty normal since 0 is the first case. GF

			-- B742 option to board via the Cargo door (White House)  (E4B modification)
		   if PLANE_ICAO == "B742" and SGES_Author == "Felis Leopard" and sges_military_default == 1 then
				print("[Ground Equipment " .. version_text_SGES .. "] This B747 is for the White House : stairs to the right cargo hole.")
				Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
				Prefilled_BeltLoaderObject = Prefilled_StairsXPJObject
		   elseif BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
			-- in case of very large aircraft, we don't want a belt loader, rather an ULD loader
				Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
				Prefilled_BeltLoaderObject = Prefilled_ULDLoaderObject
		   elseif ((PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and IsPassengerPlane == 0) or
		   ((PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and User_prefers_containerized_freight) then
				Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
				Prefilled_BeltLoaderObject = Prefilled_ULDLoaderObject
		   elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and IsPassengerPlane == 1 and not User_prefers_containerized_freight and
		   ((PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N")) then
				Prefilled_BeltLoaderObject = User_Custom_Prefilled_BeltLoaderObject
				Stored_Prefilled_BeltLoaderObject = User_Custom_Prefilled_BeltLoaderObject
		   else Prefilled_BeltLoaderObject = Stored_Prefilled_BeltLoaderObject end

		   --print("[Ground Equipment " .. version_text_SGES .. "] 5 load_rampserviceD _loader01")
		   XPLM.XPLMLoadObjectAsync(Prefilled_BeltLoaderObject,
					function(inObject, inRefcon)
						BeltLoader_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref5 = inObject
					end,
					inRefcon )

			BeltLoader_show_only_once = false
		end
	end

	function load_RearBeltLoader()
		if BeltLoader_instance[2] == nil and RearBeltLoader_show_only_once then
			-- in case of very large aircraft, we don't want a belt loader, rather an ULD loader
		   if BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
				Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
				Prefilled_BeltLoaderObject = Prefilled_ULDLoaderObject
		   elseif ((PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and IsPassengerPlane == 0) or
		   ((PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and User_prefers_containerized_freight) then
				Stored_Prefilled_BeltLoaderObject = Prefilled_BeltLoaderObject
				Prefilled_BeltLoaderObject = Prefilled_ULDLoaderObject
		   elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and IsPassengerPlane == 1 and not User_prefers_containerized_freight and
		   ((PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N")) then
				Prefilled_BeltLoaderObject = User_Custom_Prefilled_BeltLoaderObject
				Stored_Prefilled_BeltLoaderObject = User_Custom_Prefilled_BeltLoaderObject
		   else Prefilled_BeltLoaderObject = Stored_Prefilled_BeltLoaderObject end
			--print("rearbeltloader")
		   XPLM.XPLMLoadObjectAsync(Prefilled_BeltLoaderObject,
					function(inObject, inRefcon)
						BeltLoader_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefRBL = inObject
					end,
					inRefcon )
			RearBeltLoader_show_only_once = false
		end
	end


	function load_BulkLoader()
		if BeltLoader_instance[3] == nil then

			if heliDollyObject ~= nil and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 then -- we will use this object for an helicopter dolly to avoid create snother one
				BulkLoaderObject = heliDollyObject
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, 155, sges_gs_plane_head[0] )
				local y_forward,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, 145, sges_gs_plane_head[0] )
				local y_aft,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference = math.abs(y_forward-y_aft)*100


				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 5, 150, sges_gs_plane_head[0] )
				local y_R,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, 150, sges_gs_plane_head[0] )
				local y_L,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference_LR = math.abs(y_R-y_L)*100

				if  ground_level_difference > 11 or ground_level_difference_LR > 11 then
					print("[Ground Equipment " .. version_text_SGES .. "] SGES would like to suggest the terrain is not flat enough for an heli dolly...")
					show_BulkLoader = false -- put it to false : cancels the heli dolly
					BulkLoader_chg = true
				end
			elseif BeltLoaderFwdPosition > 13 and file_exists(XPlane_Ramp_Equipment_directory   .. "Tug660_Up_1.obj") then
				BulkLoaderObject = XPlane_Ramp_Equipment_directory   .. "Tug660_Up_1.obj"
			else
				BulkLoaderObject = Stored_BulkLoaderObject
			end

			if show_BulkLoader then -- if still true
			   XPLM.XPLMLoadObjectAsync(BulkLoaderObject,
						function(inObject, inRefcon)
							BeltLoader_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefBulk = inObject
						end,
						inRefcon )
			else
				print("[Ground Equipment " .. version_text_SGES .. "] SGES cancels this item.")
			end
		end
	end

	function load_Cart()
			   --print("[Ground Equipment " .. version_text_SGES .. "] Do we load the cart ?")
		if BeltLoader_instance[1] == nil and cart_show_only_once then
			   --print("[Ground Equipment " .. version_text_SGES .. "] 9 load_rampserviceD _cart")
			   -- selection of equipment depending on aircraft size


				local local_time_in_simulator = get("sim/cockpit2/clock_timer/local_time_hours")

				CartObject = Prefilled_CartObject

			   if BeltLoaderFwdPosition <= 7 then
				if IsXPlane12 then
					-- if it is X-Plane 12, we can use the new luggage train also to bring diversity
					-- the X-Plane cart hasn't lights, so restrict that to the day

					if sges_local_rain_ratio == nil and XPLMFindDataRef("sim/weather/view/rain_ratio") ~= nil then
						sges_local_rain_ratio		= dataref_table("sim/weather/view/rain_ratio")
						print("[Ground Equipment " .. version_text_SGES .. "] Loading an extra dataref: sim/weather/view/rain_ratio.")
					end

					randomView = math.random()
					if (randomView <= 0.65 or (sges_local_rain_ratio[0] ~= nil and sges_local_rain_ratio[0] > 0.2)) and (local_time_in_simulator >= 7 and local_time_in_simulator < 19) then
						CartObject = XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str2.obj"
					else
						CartObject = Prefilled_2CartObject
					end
				else
					CartObject = Prefilled_2CartObject
				end

				-- LD3 train instead, for cargo ops :
			   elseif BeltLoaderFwdPosition >= ULDthresholdx or PLANE_ICAO == "IL96" or PLANE_ICAO == "A306" or PLANE_ICAO == "A3ST" or PLANE_ICAO == "A310" then
				CartObject = Prefilled_LD3CartObject

			   elseif PLANE_ICAO == "B720" or PLANE_ICAO == "B707" then
				CartObject = Prefilled_2CartObject

			   elseif BeltLoaderFwdPosition > 13 then -- not seen if ULDthresholdx = 13 :-)
				if IsXPlane12 then
					-- if it is X-Plane 12, we can use the new luggage train also to bring diversity
					randomView = math.random()
					if randomView <= 0.25 and (local_time_in_simulator >= 7 and local_time_in_simulator < 19) then
						CartObject = XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str4.obj"
					else
						CartObject = Prefilled_5CartObject
					end
				else CartObject = Prefilled_5CartObject end

			   elseif BeltLoaderFwdPosition > 10 then
				if IsXPlane12 then
					-- if it is X-Plane 12, we can use the new luggage train also to bring diversity
					randomView = math.random()
					if randomView <= 0.25 and (local_time_in_simulator >= 7 and local_time_in_simulator < 19) then
						CartObject = XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str4.obj"
					else
						CartObject = Prefilled_5CartObject
					end
				else CartObject = Prefilled_5CartObject end
			   end

			   -- in case this is an A321 P2F/PCF/SDF/CCF
				if ((PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and IsPassengerPlane == 0) or ((PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and User_prefers_containerized_freight) then
				--CartObject = XPlane_Ramp_Equipment_directory   .. "Cargo_Dolly_1.obj"
				   -- Cargo_Dolly_1
				   CartObject = Prefilled_LD3CartObject
			   end
                if Clairmarais_Aerodrome_directory ~= nil and Use_Clairmarais ~= nil and Use_Clairmarais then
                    Clairmarais_Aerodrome_lib() CartObject = Prefilled_2CartObject
                end


               
				if wetness == 1 then
					CartObject = Prefilled_CanoeObject
				end

			   XPLM.XPLMLoadObjectAsync(CartObject,
						function(inObject, inRefcon)
							BeltLoader_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref9 = inObject
						end,
						inRefcon )
				cart_show_only_once = false


		end
	end

	function load_Stairs()
		if Stairs_instance[0] == nil and stairs_LR_show_only_once then
			   XPLM.XPLMLoadObjectAsync(Prefilled_StairsObject,
						function(inObject, inRefcon)
							Stairs_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref6 = inObject
						end,
						inRefcon )
		stairs_LR_show_only_once = false
		end
	end


	function load_Bus()
		if Bus_instance[0] == nil and bus_show_only_once then
			math.randomseed(os.time())
			randomView = math.random()
            

                
			if SGES_date_in_simulator ~= nil and
			((SGES_date_in_simulator[0] >= 350 and SGES_date_in_simulator[0] <= 360) or
			(SGES_date_in_simulator[0] >= 0 and SGES_date_in_simulator[0] <= 2))
			and string.find(Prefilled_BusObject_option1,"bus") and string.find(Prefilled_BusObject_option2,"bus")
			then
				-- Winter bus from 17th of december to 26th of december
				local MisterX_Lib =   SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"
				Prefilled_BusObject = MisterX_Lib   .. "Cobus/Cobus_2700_doublet_red.obj"
			elseif (IsXPlane1212 and Dayonly_BusObject_option ~= nil)
			and sges_sun_pitch[0] > -45
			and UseXplane1214DefaultObject
			and not SGES_BushMode
			and string.find(Prefilled_BusObject_option1,"bus") and string.find(Prefilled_BusObject_option2,"bus")
			then
				-- Native X-Plane day hours bus
				Prefilled_BusObject = Dayonly_BusObject_option
				-- but
				--for bigger airplanes when dual bus are allowed, still allow dual bus :
				if Prefilled_BusObject_option1 == Prefilled_BusObject_doublet then
					if randomView > 0.4 then -- randomly
						Prefilled_BusObject = Prefilled_BusObject_option1 -- allow dual MisterX Bus for marge airliners
					else
						Prefilled_BusObject = Dayonly_BusObject_option -- or provide the new X-Plane 12.1 single bus
					end
				end

			elseif randomView > 0.4 then
				Prefilled_BusObject = Prefilled_BusObject_option1
			else
				Prefilled_BusObject = Prefilled_BusObject_option2
			end

			if IsPassengerPlane == 1 then
				--nothing
			if (sges_military_default == 1 or string.find(PLANE_ICAO,"F")) and sges_airport_ID ~= nil and string.find(sges_airport_ID,"LG") then
				Prefilled_BusObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "Cobus/Van_Mil_b_pax.obj"
			elseif sges_military_default == 1 and not SGES_BushMode and User_Custom_Prefilled_BusObject_military_large ~= nil and User_Custom_Prefilled_BusObject_military_small ~= nil then
				if BeltLoaderFwdPosition > 3 then Prefilled_BusObject = User_Custom_Prefilled_BusObject_military_large else Prefilled_BusObject = User_Custom_Prefilled_BusObject_military_small end
			elseif sges_military == 1 and XTrident_Chinook_Directory ~= nil then Prefilled_BusObject = SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" end
			elseif UseXplaneDefaultObject == false then
				Prefilled_BusObject = Prefilled_ULDTrainObject
			else
				Prefilled_BusObject = Prefilled_AlternativeBusObject
			end


			-- At the White House
			-- Andrews is LATITUDE 38.8108 LONGITUDE -76.8755
			-- White House is LATITUDE 38.896 LONGITUDE -77.036
			if LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) ) then
				Prefilled_BusObject = XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/Limo.obj"
			end

			if boarding_from_the_terminal then
				-- if the user doesn't want a vehcile to bring tyhe passenger, we will keep the framework, but use an idle oject instead.
				--Prefilled_BusObject = User_Custom_Prefilled_PeopleObject5
				Prefilled_BusObject = Prefilled_ConeObject
			end

			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
			-- ALTERNATIVES TO BUS, LIKE VAN, WITH CUSTOM NIGHT LIGHTING ON TOP
			if (IsXPlane1214 and Dayonly_airsideops_van_white ~= nil)
			--and sges_sun_pitch[0] > 5
			and UseXplane1214DefaultObject
			and (string.find(Prefilled_BusObject,"Van_White") or  string.find(Prefilled_BusObject,"airsideops"))
			then
				-- Native X-Plane day hours mini bus
				Prefilled_BusObject = Dayonly_airsideops_van_white
				if sges_airport_ID ~= nil and string.find(sges_airport_ID,"E") ~= nil and string.find(sges_airport_ID,"E") == 1 then
					Prefilled_BusObject = Dayonly_airsideops_van_checkerboard
				elseif ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"LLBG") ~= nil)		-- LLBG - keep the white van for the US
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1)		-- Canada
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"O") ~= nil and string.find(sges_airport_ID,"O") == 1)		-- Middle East
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"H") ~= nil and string.find(sges_airport_ID,"H") == 1))	-- Egypt
				then
					Prefilled_BusObject = Dayonly_airsideops_van_yellow
				end
				local Bus_Van_ligthing = Van_light_flashing_lights_addonObject
				if string.find(Prefilled_BusObject,"airsideops_vw_01") then
					Bus_Van_ligthing = Van_light_addonObject -- the checkerboard van hasn't the same top lights !
				end
				if Bus_instance[1] == nil then -- add custom night lighting to the day-only x-plane native vehicle
					XPLM.XPLMLoadObjectAsync(Bus_Van_ligthing,
						function(inObject, inRefcon)
							Bus_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref7L = inObject
						end,
						inRefcon )
				end
				--~ print("[Ground Equipment " .. version_text_SGES .. "] Regular civilian mode + X-Plane 12.1.4+ : changing the minibus for an X-Plane 12.1.4+ van.")
			end
			if (IsXPlane1214 and Dayonly_truck_flatbed_01 ~= nil) and sges_sun_pitch[0] > 3 and UseXplane1214DefaultObject
			and Prefilled_BusObject == Prefilled_ULDTrainObject and (SGES_BushMode or (math.abs(BeltLoaderFwdPosition) < 5 and not string.match(AIRCRAFT_PATH,"146")))
			then
				-- Native X-Plane truck
				Prefilled_BusObject = Dayonly_truck_flatbed_01
				--~ print("[Ground Equipment " .. version_text_SGES .. "] Bush mode + small aircraft + X-Plane 12.1.4+ : changing the ULD train for an X-Plane 12.1.4+ truck.")
			end
			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------

			---------------- KAI TAK YELLOW BLUE BUS ---------------------------
			if IsPassengerPlane == 1 and sges_military_default == 0 and sges_airport_ID ~= nil and (sges_airport_ID == "VHHX" or sges_airport_ID == "VHHH") then
				Prefilled_BusObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "Cobus/Cobus_2700_VHHX.obj"
			end

			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
			-- CASE OF THE REGULAR DAY ONLY BUS WITH ENHANCED CUSTOM LIGHTS
			if (IsXPlane1214 and Cobus_light_flashing_lights_addonObject ~= nil)
			--and sges_sun_pitch[0] > 5
			and UseXplane1214DefaultObject
			--~ and Prefilled_BusObject == Dayonly_BusObject_option -- inoperant to discriminate the LImo !
			and string.find(Prefilled_BusObject,"pax_bus")
			then
				if Bus_instance[1] == nil then -- add custom night lighting to the day-only x-plane native vehicle
					local Cobus_light_addonObject = Cobus_light_turning_lights_addonObject
					randomView = math.random()
					if randomView >= 0.5 then
						Cobus_light_addonObject = Cobus_light_flashing_lights_addonObject
						--~ print("[Ground Equipment " .. version_text_SGES .. "] X-Plane 12.1.4+ : loading custom flashing night lighting for the X-Plane 12 native Cobus.")
					else
						--~ print("[Ground Equipment " .. version_text_SGES .. "] X-Plane 12.1.4+ : loading custom night lighting for the X-Plane 12 native Cobus.")
					end
					XPLM.XPLMLoadObjectAsync(Cobus_light_addonObject,
						function(inObject, inRefcon)
							Bus_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref7L = inObject
						end,
						inRefcon )
				end
				print("[Ground Equipment " .. version_text_SGES .. "] X-Plane 12.1.4+ : loading custom night lighting for the X-Plane 12 native Cobus. " .. Prefilled_BusObject)
			end
			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------

            if Clairmarais_Aerodrome_directory ~= nil and Use_Clairmarais ~= nil and Use_Clairmarais then
                Clairmarais_Aerodrome_lib() Prefilled_BusObject = Prefilled_FMObject
            end

			--print("[Ground Equipment " .. version_text_SGES .. "] load Bus Object : " .. Prefilled_BusObject)
			XPLM.XPLMLoadObjectAsync(Prefilled_BusObject,
				function(inObject, inRefcon)
					Bus_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
					rampserviceref7 = inObject
				end,
				inRefcon )

			bus_show_only_once = false
		end
	end
	FMonce = 0
	function load_FM()
		if FM_instance[0] == nil and FMonce == 0  and FM_show_only_once then

			if XTrident_Chinook_Directory ~= nil then
				if sges_military == 1 then Prefilled_FMObject = SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" end

				 if sges_military == 0 and XTrident_Chinook_Directory ~= nil and Prefilled_FMObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" then
						-- FOLLOW ME VEHICLE --RESET----------------------------------------------------
						if BeltLoaderFwdPosition < 4 and (not string.match(PLANE_ICAO,"B46") and not string.match(PLANE_ICAO,"RJ") ) then
							-- for the smaller aircraft, use the smallest follow-me we provide
							Prefilled_FMObject = User_Custom_Prefilled_FMObject
						else
							if User_Custom_Prefilled_FMObject_2 == nil then User_Custom_Prefilled_FMObject_2 = User_Custom_Prefilled_FMObject end
							Prefilled_FMObject = User_Custom_Prefilled_FMObject_2 -- the yellow
						end
				 end
			end

			FMonce = 1
		   XPLM.XPLMLoadObjectAsync(Prefilled_FMObject,
					function(inObject, inRefcon)
						FM_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref53 = inObject
					end,
					inRefcon )
			FM_show_only_once = false
		end
	end

	function load_Catering()
		if Catering_instance[0] == nil and Catering_show_only_once then
				-- At the White House
				-- Andrews is LATITUDE 38.8108 LONGITUDE -76.8755
				-- White House is LATITUDE 38.896 LONGITUDE -79.036
				if LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) ) then
					math.randomseed(os.time())
					randomView = math.random()
					if randomView > 0.3 then
						CatObject = SAM_object_3
					else
						CatObject = SAM_object_1
					end
					CateringHighPartObject =  Prefilled_LightObject				-- no second part

				elseif (sges_military_default == 1 or string.find(PLANE_ICAO,"F")) and sges_airport_ID ~= nil and string.find(sges_airport_ID,"LG") then
					CatObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/Van_Camo_b.obj"
					CateringHighPartObject = Prefilled_LightObject

				elseif ( sges_military_default == 1 or sges_military == 1 ) and Prefilled_Mil_Van ~= nil then
					CatObject = Prefilled_Mil_Van
					CateringHighPartObject = Prefilled_LightObject				-- no second part
				elseif IsPassengerPlane == 0 and not SGES_BushMode then
					CatObject = Prefilled_CleaningTruckObject
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				elseif (PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "E19L") and SGES_Embraer_catering_is_small then
					CatObject = Prefilled_AlternativeCateringObject
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				elseif IsXPlane1214 and UseXplane1214DefaultObject and Dayonly_truck_flatbed_01 ~= nil and (PLANE_ICAO == "DH8D" or PLANE_ICAO == "AT76") and not SGES_Embraer_catering_is_small then
					CatObject = Dayonly_truck_flatbed_01
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				elseif string.match(PLANE_ICAO,"BN2") or PLANE_ICAO == "MD88" or string.match(PLANE_ICAO,"B46") or PLANE_ICAO == "RJ70" or PLANE_ICAO == "RJ85" or PLANE_ICAO == "RJ1H" or string.match(PLANE_ICAO,"DH8A") or PLANE_ICAO == "DH8C" or PLANE_ICAO == "DH8D" or string.match(PLANE_ICAO,"AT4") or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)") or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L" then
					CatObject = Prefilled_AlternativeCateringObject
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				elseif SGES_BushMode and IsXPlane12 then
					CatObject = XPlane12_BushObjects_directory   .. "clut_small_5x2_06.obj"
					CateringHighPartObject = Prefilled_LightObject
				elseif BeltLoaderFwdPosition <= 5 then
					CatObject = Prefilled_CleaningTruckObject
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				elseif BeltLoaderFwdPosition < 6 then
					CatObject = Prefilled_AlternativeCateringObject
					CateringHighPartObject =  Prefilled_LightObject				-- no second part
				else
					-- normal catering for airliners
					if IsXPlane1241 and UseXplane1214DefaultObject and not SGES_BushMode and sges_military == 0 and sges_military_default == 0 and  Clairmarais_Aerodrome_directory == nil
					and not string.find(Prefilled_CateringObject,"cater.obj")
					then
						if ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
						--~ or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"W") ~= nil and string.find(sges_airport_ID,"W") == 1)		-- South America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canada
						or string.find(PLANE_ICAO,"B73")
						then
							CatObject = Prefilled_CateringObject
						else
							CatObject = User_Custom_Prefilled_CateringObject_1241
						end

					else
						CatObject = Prefilled_CateringObject						-- first  part of the normal catering object
					end

					-- comes in several flavors
					CateringHighPartObject = Prefilled_CateringHighPartObject	-- second part of the normal catering object

					if sges_airport_ID == nil then
						sges_big_airport,sges_airport_ID = sges_nearest_airport_type(sges_big_airport,sges_current_time,sges_airport_ID)
					end

					if not string.find(CatObject,"cater.obj") then
						if ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canada
						 then
							-- US Airports : LSG skychef
							CateringHighPartObject = Prefilled_CateringHighPartObject
						elseif sges_big_airport ~= nil and sges_big_airport and sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") == nil then
							-- big airports outside the USA : newrest or Gate Gourmet
							math.randomseed(os.time())
							randomView = math.random()
							if randomView > 0.6 then
								CateringHighPartObject = Prefilled_CateringHighPart_NR_Object -- Newrest
							else
								CateringHighPartObject = Prefilled_CateringHighPart_GG_Object -- Gate Gourmet
							end
						elseif string.find(AircraftPath,"minoan") or string.find(AircraftPath,"Minoan") then
							CateringHighPartObject = Prefilled_CateringHighPart_MI_Object -- MINOAN gourmet
						end
					else
						CateringHighPartObject = Prefilled_LightObject -- FF 777
					end
				end


				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
				if (IsXPlane1214 and Dayonly_airsideops_van_yellow ~= nil) -- make safety code verifications and version check
					--~ and sges_sun_pitch[0] > 5 and UseXplane1214DefaultObject  -- restrict replacement by an X-Plane 12.1.4 vehicule to day
					and UseXplane1214DefaultObject  -- less restricted replacement
					and not SGES_BushMode -- restrict it to normal mode
					and (string.find(CatObject,"Van_White") or string.find(CatObject,"Van_Catering")  or string.find(CatObject,"airsideops")) -- this check restricts the replacement only when using this original library object, like in normal, passenger, civilian SGES in-game configuration
					and not string.find(Prefilled_CateringObject,"/objects/service/cater.obj") -- FF777v2
					then
						-- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)
						CatObject = Dayonly_airsideops_van_yellow
						CateringHighPartObject =  Prefilled_LightObject	 -- defaulting

						if sges_airport_ID ~= nil and string.find(sges_airport_ID,"E") ~= nil and string.find(sges_airport_ID,"E") == 1 then
							CatObject = Dayonly_airsideops_van_checkerboard
						end
						if ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canadapickup_yellow
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"LLBG") ~= nil )	-- LLBG (like in the US)
						 then
							CatObject = Dayonly_airsideops_pickup_white
						end
						-- then ADD the night lighting to the x-Plane 12 van or X-Plane 12 pickup
						math.randomseed(os.time())
						randomView = math.random()
						CateringHighPart_is_night_lighting = true
						-- Allow a small variation in the night lighting carried by the vehicle.
						if randomView < 0.8 then
							CateringHighPartObject = Van_light_turning_lights_addonObject -- majority has turning lights and no flashing lights active
						else
							CateringHighPartObject = Van_light_flashing_lights_addonObject
							if string.find(CatObject,"airsideops_vw_01") then
								CateringHighPartObject = Van_light_addonObject -- the checkerboard van hasn't the same top lights !
							end
						end

						if string.find(CatObject,"pickup") then
							if randomView > 0.20 then
								CateringHighPartObject = Pickup_light_flashing_lights_addonObject
							else
								CateringHighPartObject = Pickup_light_addonObject
							end
						end
						--~ print("[Ground Equipment " .. version_text_SGES .. "] Small catering + X-Plane 12.1.4+ : changing the catering car for an X-Plane 12.1.4+ van.")
				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.4.1 ----------------
				--~ elseif IsXPlane1241 -- make safety code verifications and version check -- ERRONEOUS CODE
					--~ and sges_sun_pitch[0] > 5 and UseXplane1214DefaultObject  -- restrict replacement by an X-Plane 12.1.4 vehicule to day -- ERRONEOUS CODE
					--~ and UseXplane1214DefaultObject  -- less restricted replacement -- ERRONEOUS CODE
					--~ and not SGES_BushMode -- restrict it to normal mode -- ERRONEOUS CODE
					--~ and sges_military == 0 and sges_military_default == 0 -- ERRONEOUS CODE
					--~ and not string.find(Prefilled_CateringObject,"/objects/service/cater.obj") -- FF777v2 -- ERRONEOUS CODE
					--~ and Clairmarais_Aerodrome_directory == nil -- ERRONEOUS CODE
					--~ then -- ERRONEOUS CODE
						--~ CatObject = User_Custom_Prefilled_CateringObject_1241 -- ERRONEOUS CODE
				end
				------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.4.1 ----------------


				if Clairmarais_Aerodrome_directory ~= nil then Clairmarais_Aerodrome_lib() CatObject = Prefilled_CateringObject end

				--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Catering Object ")
			   XPLM.XPLMLoadObjectAsync(CatObject,
						function(inObject, inRefcon)
							Catering_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref8 = inObject
						end,
						inRefcon )
		end


		if Catering_instance[2] == nil and Catering_show_only_once and CatObject == User_Custom_Prefilled_CateringObject_1241 then -- then an instance is called to be drawn but is missing !
            if Use_Clairmarais ~= nil and Use_Clairmarais then
                print("Skipped part of the Catering for the current setting. It's normal.")
            else
			   XPLM.XPLMLoadObjectAsync(User_Custom_Prefilled_CateringObject_elevator,
						function(inObject, inRefcon)
							Catering_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref8hE = inObject
						end,
						inRefcon )
            end
		end

		if Catering_instance[1] == nil and Catering_show_only_once then -- then an instance is called to be drawn but is missing !
            if Use_Clairmarais ~= nil and Use_Clairmarais then
                print("Skipped part of the Catering for the current setting. It's fine.")
            else
			   XPLM.XPLMLoadObjectAsync(CateringHighPartObject,
						function(inObject, inRefcon)
							Catering_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref8h = inObject
						end,
						inRefcon )
            end
			Catering_show_only_once = false
		end
	end


	function load_PRM()
		if PRM_instance[0] == nil and PRM_0_show_only_once then


			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------
			if IsXPlane1221 -- make safety code verifications and version check
				and UseXplane1214DefaultObject  -- restrict replacement by an X-Plane 12.1.4 vehicule to day
				and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1
				and get_hospital_ambulance -- restrict replacement to the PRM_passat_white
				then
					Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_us_02.obj" -- US and default ambulance. Always true.
					-- then look for regional variants if applicable :
					if IsXPlane1230 then
						if (LATITUDE > 43 and LATITUDE < 50) and (LONGITUDE > -5 and LONGITUDE < 8) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_02.obj" -- French ambulance squared
							if PLANE_ICAO == "Alouette" then
								Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_05.obj" -- French ambulance rounded
							end
						elseif (LATITUDE > 41 and LATITUDE < 43) and (LONGITUDE > 8.5 and LONGITUDE < 9.5) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_05.obj" -- French ambulance rounded
						elseif (LATITUDE > 29 and LATITUDE < 43) and (LONGITUDE > -10 and LONGITUDE < 49) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_07.obj" -- Mediterranean ambulance
						elseif (LATITUDE >= 48 and LATITUDE < 72) and (LONGITUDE > -10 and LONGITUDE < 28) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_06.obj" -- Nordic EU ambulance
						elseif (LATITUDE >= 43 and LATITUDE < 48) and (LONGITUDE > 8 and LONGITUDE < 28) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_eu_01.obj" -- Eastern Eu ambulance
						elseif  (LATITUDE > 24 and LATITUDE < 44) and (LONGITUDE > -84 and LONGITUDE < -69) then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "ambulance_us_04.obj" -- -- East Coast USA FDNY-like
						end
						randomView = math.random()
						if randomView < 0.1 then
							Prefilled_CateringObject = XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj"
						end
					end
					PREMHighPart_is_night_lighting = false
					Prefilled_PRMHighPartObject = Prefilled_LightObject

			elseif (IsXPlane1214 and Dayonly_airsideops_Ambulance_yellow ~= nil) -- make safety code verifications and version check
				and UseXplane1214DefaultObject  -- restrict replacement by an X-Plane 12.1.4 vehicule to day
				and not SGES_BushMode
				and (string.find(Prefilled_CateringObject,"PRM_passat_white") ~= nil or string.find(Prefilled_CateringObject,"crew_car") ~= nil or string.find(Prefilled_CateringObject,"ambulance_us") ~= nil) -- restrict replacement to the PRM_passat_white
				and ((sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canada
				or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"LLBG") ~= nil )	-- LLBG (like in the US)
				then
					Prefilled_CateringObject = Dayonly_airsideops_Ambulance_yellow
					-- Native X-Plane 12.1.4 day hours Common Equipment Vehicle (has no lights ! Use day only !)

					PREMHighPart_is_night_lighting = true
					randomView = math.random()
					if randomView > 0.20 then
						Prefilled_PRMHighPartObject = Ambulance_light_turning_lights_addonObject
					else
						Prefilled_PRMHighPartObject = Ambulance_light_flashing_lights_addonObject
					end
			elseif IsXPlane1214 and Prefilled_CateringObject == Dayonly_airsideops_Ambulance_yellow and PREMHighPart_is_night_lighting == nil then -- revert
					Prefilled_CateringObject = Prefilled_PRM_carObject
					Prefilled_PRMHighPartObject = Prefilled_LightObject
			end
			------------------ VEHICLE REPLACEMENT AFTER X-PLANE 12.1.4 ----------------


			   XPLM.XPLMLoadObjectAsync(Prefilled_CateringObject,
						function(inObject, inRefcon)
							PRM_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefPRM = inObject
						end,
						inRefcon )
			PRM_0_show_only_once = false
		end

		if PRM_instance[1] == nil and PRM_1_show_only_once then
				PRMHighPartObject = Prefilled_PRMHighPartObject
				if PRM_is_catering and CateringHighPartObject ~= nil then
					PRMHighPartObject = CateringHighPartObject
				elseif PRM_is_catering then
					PRMHighPartObject = Prefilled_CateringHighPartObject
				else
					PRMHighPartObject = Prefilled_PRMHighPartObject
			    end
                if PRM_is_catering then print("PRM_is_catering = true") end
                --~ if not PRM_is_catering then print("PRM_is_catering = false") end
                --~ print("PRMHighPartObject = " .. PRMHighPartObject)
				XPLM.XPLMLoadObjectAsync(PRMHighPartObject,
						function(inObject, inRefcon)
							PRM_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefPRM2 = inObject
						end,
						inRefcon )
			--~ PRM_1_show_only_once = false
		end
	end

	FireObject = Prefilled_FireObject
	 FVonce = 0
	function load_FireVehicle()


		if FireVehicle_instance[0] == nil and FVonce == 0 then
			FVonce = 0.5
			if IsXPlane1221 and show_Watersalute  and UseXplane1214DefaultObject and not show_FireVehicleAhead then
				FireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_2.obj"

				if (         (sges_airport_ID ~= nil and string.find(sges_airport_ID,"K") ~= nil and string.find(sges_airport_ID,"K") == 1)		-- USA
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"M") ~= nil and string.find(sges_airport_ID,"M") == 1)		-- Central America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"S") ~= nil and string.find(sges_airport_ID,"S") == 1)		-- South America
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"C") ~= nil and string.find(sges_airport_ID,"C") == 1))	-- Canada
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"LLBG") ~= nil )	-- LLBG (like in the US)
						or   (sges_airport_ID ~= nil and string.find(sges_airport_ID,"LGTL") ~= nil )	-- New Iraklio airport at Kastelli
				then
					FireObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/striker_6x6_1.obj"
				end
			elseif  (LATITUDE > 24 and LATITUDE < 71) and (LONGITUDE > -157 and LONGITUDE < -51) then -- USA
				FireObject = Prefilled_AlternativeFireObject -- yellow Striker
			elseif  (LATITUDE > 29 and LATITUDE < 34) and (LONGITUDE > 33 and LONGITUDE < 34.8) then -- ISR
				FireObject = Prefilled_AlternativeFireObject -- yellow Striker
			elseif  (LATITUDE > -40 and LATITUDE < 7) and (LONGITUDE > 102 and LONGITUDE < 154) then -- Asia (Singapour, Java), Australia
				FireObject = Prefilled_AlternativeFireObject -- yellow Striker
			else -- Everywhere else
				FireObject = Prefilled_FireObject --red Striker
			end

            if Clairmarais_Aerodrome_directory ~= nil and Use_Clairmarais ~= nil and Use_Clairmarais then
                Clairmarais_Aerodrome_lib() FireObject = Prefilled_FireObject Prefilled_FireCommandObject = Prefilled_AlternativeFireObject
            end

		    XPLM.XPLMLoadObjectAsync(FireObject,
				function(inObject, inRefcon)
					FireVehicle_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
					rampserviceref71 = inObject
				end,
				inRefcon )
		end
		if FireVehicle_instance[1] == nil and FVonce == 0.5 and IsXPlane1221 and UseXplane1214DefaultObject and string.match(FireObject,"striker") then
			FVonce = 0.75
			if FireObject == Prefilled_FireObject then
				FireObject_lights = Prefilled_FireObject_lights
			else
				FireObject_lights = Prefilled_AlternativeFireObject_lights -- the same at the moment as Prefilled_FireObject_lights
			end

			if show_Watersalute then
				FireObject_lights = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "Fire/Striker_watersalute.obj"
			end
            
            

			XPLM.XPLMLoadObjectAsync(FireObject_lights,
				function(inObject, inRefcon)
					FireVehicle_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
					rampserviceref71L = inObject
				end,
				inRefcon )
		end


		if FireVehicle_instance[2] == nil and FVonce <= 0.75 and IsXPlane1221 and UseXplane1214DefaultObject and string.match(FireObject,"striker") and not show_Watersalute then
			FVonce = 1
			if IsPassengerPlane == 1 then
				Prefilled_FireCommandObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/fire_command_2.obj"
			else
				Prefilled_FireCommandObject = XPlane_Ramp_Equipment_directory .. "../Common_Elements/fire_department/fire_command_1.obj"
			end

			--~ if not show_FireVehicleAhead then
			XPLM.XPLMLoadObjectAsync(Prefilled_FireCommandObject,
				function(inObject, inRefcon)
					FireVehicle_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
					rampserviceref71b = inObject
				end,
				inRefcon )
			--~ end
		end
		if show_Pelicandrome and FireVehicle_instance[3] == nil then
			--~ print("Loading hose")
			XPLM.XPLMLoadObjectAsync(SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/SGES_ASU_duct2.obj",
				function(inObject, inRefcon)
					FireVehicle_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
					rampserviceref71d = inObject
				end,
				inRefcon )
		end

        if Force_instance[1] == nil and IsXPlane1221 and Prefilled_FireObject ~= nil and Force_show_only_once and  sges_big_airport ~= nil and sges_big_airport then

            math.randomseed(os.time())
            randomView = math.random()

            if randomView > 0.60 then
                Force_show_only_once = false -- will not be reinitialized : it's a one thing event

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce1 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce2 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce3 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce4 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[5] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce5 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[6] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce6 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[7] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce7 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[8] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce8 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[9] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce9 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[10] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce10 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[11] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce11 = inObject
                    end,
                    inRefcon)

                XPLM.XPLMLoadObjectAsync(XPlane12_Common_Vehicules_directory  .. "police_suv_2.obj",
                    function(inObject, inRefcon)
                        Force_instance[12] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                        rampservicerefForce12 = inObject
                    end,
                    inRefcon)

            end
        end
        
		if FVonce <= 0.75 then
			FVonce = 1
		end

	end

	IsEMAS = true -- the most common arresting system in the 21th century will be EMAS. Let's make it default.
	IsNet = false
	function load_ArrestorSystem()
		if IsCable then
			IsNet = false
			Prefilled_ArrestorSystem = Prefilled_ArrestorCable
		elseif IsEMAS then
			IsNet = false
			Prefilled_ArrestorSystem = Prefilled_EMAS
		else
			IsNet = true
			Prefilled_ArrestorSystem = Prefilled_ArrestorNet
		end
		if ArrestorSystem_instance[0] == nil then
			print("[Ground Equipment " .. version_text_SGES .. "] load arrestor system " .. Prefilled_ArrestorSystem)
			--print(string.format("Arrestor location : %s (%s ft, HDG %s °) ", outName, outHeight,outHeading))
			ASObject = Prefilled_ArrestorSystem

			   XPLM.XPLMLoadObjectAsync(ASObject,
						function(inObject, inRefcon)
							ArrestorSystem_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefAS = inObject
						end,
						inRefcon )
                        
			print("[Ground Equipment " .. version_text_SGES .. "] loaded arrestor system ")
		end
	end

    function load_FireSmoke()
		if FireSmoke_instance[0] == nil then


			if IsXPlane12 then
				math.randomseed(os.time())
				if outsideAirTemp >= temperature_below_which_we_display_the_active_deicing_service + 10 and not show_FireVehicleAhead then
					Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12_extended.obj"
				else -- back to normal
					Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12.obj"
				end
			end

			   XPLM.XPLMLoadObjectAsync(Prefilled_FireAndSmokeObject,
						function(inObject, inRefcon)
							FireSmoke_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref710 = inObject
						end,
						inRefcon )
		end
	end


	function load_ULDLoader()
		if ULDLoader_instance[0] == nil and ULDLoader_show_only_once then
			if CargoDeck_ULDLoaderObject ~= "highly_high_variant" and CargoDeck_ULDLoaderObject ~= "highly_high_variant_toliss"  then --- 777F height !
			   if PLANE_ICAO == "A346" then Prefilled_CargoDeck_ULDLoaderObject = XPlane_Ramp_Equipment_directory   .. "Belt_Loader.obj" end
				if (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or string.match(PLANE_ICAO,"B73") or string.match(PLANE_ICAO,"B72") or string.match(PLANE_ICAO,"MD8") or string.match(PLANE_ICAO,"MD9") or string.match(PLANE_ICAO,"E19") or string.match(PLANE_ICAO,"E17") then
					-- The ULD Loader from Laminar Research is too high for the BAe-146 QT Main cargo door.
					if IsXPlane1211 then
						Prefilled_CargoDeck_ULDLoaderObject = XPlane_Ramp_Equipment_directory .. "cargo_loader_ch70w.obj"
					else
						Prefilled_CargoDeck_ULDLoaderObject = SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/"   .. "ULDLoader/Generic.obj"
					end
					print("The ULD Loader from Laminar Research is too high for the BAe-146 Quiet trader or the " .. PLANE_ICAO .. ". Let's change it.")
					CargoDeck_ULDLoaderObject = "low_variant" -- used to trigger othr animations
				elseif PLANE_ICAO == "B77L" and AIRCRAFT_FILENAME == "777-F_xp12.acf" and string.find(PLANE_AUTHOR,"StepToSky") then
					CargoDeck_ULDLoaderObject = "highly_high_variant"
				else
					CargoDeck_ULDLoaderObject = "high_variant" --normal
				end
			elseif CargoDeck_ULDLoaderObject == "highly_high_variant" and PLANE_ICAO ~= "B77L" and PLANE_ICAO ~= "B772" and PLANE_ICAO ~= "B773" and PLANE_ICAO ~= "B77W"   and XPLMFindDataRef("1-sim/anim/service/mdlmainliftcargo") ~= nil and XPLMFindDataRef("1-sim/anim/service/mdlfrontliftcargo") ~= nil then
				if PLANE_ICAO == "B742" then
					height_value_cargo_uld_display = 0.92
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display) -- Felis cargo deck 742F
					set("1-sim/anim/service/mdlfrontliftcargo",0.90)
				elseif PLANE_ICAO == "A321" or PLANE_ICAO == "A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A21N" then
					reuse_lateral_factor = - 1.8
					height_value_cargo_uld_display = 0.539
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)
					set("1-sim/anim/service/mdlfrontliftcargo",0.357)
				elseif PLANE_ICAO == "B461" or PLANE_ICAO == "B462" or PLANE_ICAO == "B463" then
					reuse_lateral_factor = - 1.1
					height_value_cargo_uld_display = 0.29
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)
					set("1-sim/anim/service/mdlfrontliftcargo",0.025)
				elseif (PLANE_ICAO == "B752" or PLANE_ICAO == "B753") then
					reuse_lateral_factor = - 1.45
					height_value_cargo_uld_display = 0.666
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)
					set("1-sim/anim/service/mdlfrontliftcargo",0.54)
				elseif PLANE_ICAO == "B762" then
					reuse_lateral_factor = -0.55
					height_value_cargo_uld_display = 0.729
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)
					set("1-sim/anim/service/mdlfrontliftcargo",0.628)
				elseif (PLANE_ICAO == "B763" or PLANE_ICAO == "B764") then
					reuse_lateral_factor = 1.3
					height_value_cargo_uld_display = 0.729
					set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)
					set("1-sim/anim/service/mdlfrontliftcargo",0.628)
				else
					if height_value_cargo_uld_display ~= nil then height_value_cargo_uld_display = nil end
					set("1-sim/anim/service/mdlmainliftcargo",0.90) -- Room for future expansions
					set("1-sim/anim/service/mdlfrontliftcargo",0.88)
				end
			elseif CargoDeck_ULDLoaderObject == "highly_high_variant_toliss"  and XPLMFindDataRef("toliss/anim/container/rearLift") ~= nil and XPLMFindDataRef("toliss/anim/container/forwardLift") ~= nil then
				if PLANE_ICAO == "B742" then
					height_value_cargo_uld_display = 0.92
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display) -- Felis cargo deck 742F
					set("toliss/anim/container/forwardLift",0.875)
				elseif PLANE_ICAO == "A321" or PLANE_ICAO == "A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A21N" then
					reuse_lateral_factor = 3.7
					height_value_cargo_uld_display = 0.539
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					set("toliss/anim/container/forwardLift",0.276) --0.357
				elseif PLANE_ICAO == "B461" or PLANE_ICAO == "B462" or PLANE_ICAO == "B463" then
					reuse_lateral_factor = 4.4
					height_value_cargo_uld_display = 0.295
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					set("toliss/anim/container/forwardLift",-0.1)
				elseif (PLANE_ICAO == "B752" or PLANE_ICAO == "B753") then
					reuse_lateral_factor = 4.05
					height_value_cargo_uld_display = 0.666
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					set("toliss/anim/container/forwardLift",0.47)
				elseif PLANE_ICAO == "B762" then
					reuse_lateral_factor = 4.95
					height_value_cargo_uld_display = 0.729
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					set("toliss/anim/container/forwardLift",0.628)
				elseif (PLANE_ICAO == "B763" or PLANE_ICAO == "B764") then
					reuse_lateral_factor = 6.8
					height_value_cargo_uld_display = 0.729
					set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					set("toliss/anim/container/forwardLift",0.628)
				else
					if height_value_cargo_uld_display ~= nil then height_value_cargo_uld_display = nil end
					set("toliss/anim/container/rearLift",0.90) -- Room for future expansions
					set("toliss/anim/container/forwardLift",0.88)
				end
			end
		   XPLM.XPLMLoadObjectAsync(Prefilled_CargoDeck_ULDLoaderObject,
					function(inObject, inRefcon)
						ULDLoader_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref72 = inObject
					end,
					inRefcon )
			ULDLoader_show_only_once = false
		end
	end
	function load_People1()
		if People1_instance[0] == nil and People1_show_only_once then
		   XPLM.XPLMLoadObjectAsync(Prefilled_PeopleObject1,
					function(inObject, inRefcon)
						People1_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref73 = inObject
					end,
					inRefcon )
			People1_show_only_once = false
		end
	end
	function load_People2()
		if People2_instance[0] == nil and People2_show_only_once then
		   XPLM.XPLMLoadObjectAsync(Prefilled_PeopleObject2,
					function(inObject, inRefcon)
						People2_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref74 = inObject
					end,
					inRefcon )
			People2_show_only_once = false
		end
	end
	function load_People3()
		if People3_instance[0] == nil and People3_show_only_once then
			if sges_military == 1 or sges_military_default == 1 then PeopleObject3 = Prefilled_PassengerMilObject
			elseif LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) ) then
			 PeopleObject3 = User_Custom_Prefilled_Passenger4Object -- USSS at the White House
			else PeopleObject3 = Prefilled_PeopleObject3
			end
		   XPLM.XPLMLoadObjectAsync(PeopleObject3,
					function(inObject, inRefcon)
						People3_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref75 = inObject
					end,
					inRefcon )
			People3_show_only_once = false
		end
	end
	function load_People4()
		if People4_instance[0] == nil and People4_show_only_once then
			if LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) ) then
			PeopleObject4 = User_Custom_Prefilled_Passenger7Object  -- USSS at the White House
			else PeopleObject4 = Prefilled_PeopleObject4
			end
		   XPLM.XPLMLoadObjectAsync(PeopleObject4,
					function(inObject, inRefcon)
						People4_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref76 = inObject
					end,
					inRefcon )
			People4_show_only_once = false
		end
	end


    function control_the_doors()
        if dataref_to_open_the_door ~= nil and index_to_open_the_door ~= nil then
            if dataref_to_open_the_door == "laminar/B738/door/fwd_L_toggle" and string.match(PLANE_ICAO,"B73") then			-- ZIBO / LevelUp
                if PaxDoor1Left == nil and XPLMFindDataRef("laminar/B738/doors/status") ~= nil then								-- ZIBO / LevelUp
                        dataref("PaxDoor1Left","laminar/B738/doors/status","readonly",index_to_open_the_door)						-- ZIBO / LevelUp
                end																												-- ZIBO / LevelUp
                if show_Pax and PaxDoor1Left ~= nil and PaxDoor1Left == 2 then														-- ZIBO / LevelUp
                    command_once("laminar/B738/door/fwd_L_toggle")
                    --print("[Ground Equipment " .. version_text_SGES .. "] open the laminar/B738 door via toggle command.")
                end
            elseif string.find(dataref_to_open_the_door,"md80") then			-- Rotate MD80

                if PaxDoor1Left == nil and XPLMFindDataRef("Rotate/md80/doors/main_cabin_door_ratio") ~= nil then
                    print("[Ground Equipment " .. version_text_SGES .. "] The door has the command " .. dataref_to_open_the_door)
                    dataref("PaxDoor1Left","Rotate/md80/doors/main_cabin_door_ratio","readonly",index_to_open_the_door)
                end
                if show_Pax and PaxDoor1Left ~= nil and PaxDoor1Left == 0 then
                    command_once("Rotate/md80/doors/main_cabin_door_open")
                    print("[Ground Equipment " .. version_text_SGES .. "] Opening the Rotate MD-88 door via command.")
                    PaxDoor1Left = nil
                end

            elseif dataref_to_open_the_door == "DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door" and PLANE_ICAO == "AT76" then
                if show_Pax and get("DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door") == 0 then
                    command_once("DWSim/ATR_Series/commands/misc/cabin/doors/passenger/door/toggle")
                end
                --~ if not show_Pax and get("DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door") ~= 0 then
                    --~ command_once("DWSim/ATR_Series/commands/misc/cabin/doors/passenger/door/toggle")
                --~ end
                    
            else
                if PaxDoor1Left == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil then
                    print("[Ground Equipment " .. version_text_SGES .. "] The door has the dataref " .. dataref_to_open_the_door .. ":" .. index_to_open_the_door)
                    dataref("PaxDoor1Left",dataref_to_open_the_door,"writable",index_to_open_the_door)
                end
                if show_StairsXPJ and show_Pax and PaxDoor1Left ~= nil and PaxDoor1Left ~= target_to_open_the_door then
                    PaxDoor1Left = target_to_open_the_door
                    --print("[Ground Equipment " .. version_text_SGES .. "] open the door with dataref " .. dataref_to_open_the_door .. ":" .. index_to_open_the_door)
                end
                -- Peculiar case of Embraer Lineage stairs :
                if PaxLineageStairs == nil and PLANE_ICAO == "E19L" and SGES_Author == "Marko Mamula" and dataref_to_open_the_second_door ~= nil and XPLMFindDataRef(dataref_to_open_the_second_door) ~= nil then
                    dataref("PaxLineageStairs",dataref_to_open_the_second_door,"writable",index_to_open_the_second_door)
                    print("[Ground Equipment " .. version_text_SGES .. "] The Embraer Lineage stairs have the dataref " .. dataref_to_open_the_second_door .. ":" .. index_to_open_the_door)
                end
                if PLANE_ICAO == "E19L" and show_Pax and PaxLineageStairs ~= nil and PaxLineageStairs ~= target_to_open_the_door then
                    PaxLineageStairs = target_to_open_the_door
                end
            end
        end

        if dataref_to_open_the_door ~= nil and (index_to_open_the_second_door ~= nil or dataref_to_open_the_second_door ~= nil) then

            if dataref_to_open_the_door == "laminar/B738/door/fwd_L_toggle" and string.match(PLANE_ICAO,"B73") then				-- ZIBO / LevelUp
                if index_to_open_the_second_door ~= nil and  PaxDoorRearLeft == nil and XPLMFindDataRef("laminar/B738/doors/status") ~= nil then								-- ZIBO / LevelUp
                        dataref("PaxDoorRearLeft","laminar/B738/doors/status","readonly",index_to_open_the_second_door)				-- ZIBO / LevelUp
                end																												-- ZIBO / LevelUp
                if show_Pax and PaxDoorRearLeft ~= nil and PaxDoorRearLeft == 2 then														-- ZIBO / LevelUp
                    command_once("laminar/B738/door/aft_L_toggle")																-- ZIBO / LevelUp
                end

            else
                if index_to_open_the_second_door ~= nil and PaxDoorRearLeft == nil and (PLANE_ICAO ~= "B77L" or PLANE_ICAO ~= "B772" or PLANE_ICAO ~= "B773" or PLANE_ICAO ~= "B77W"   ) and string.find(SGES_Author,"FlightFactor") and XPLMFindDataRef("1-sim/anim/doorL5") ~= nil then
                    dataref("PaxDoorRearLeft","1-sim/anim/doorL5","writable",index_to_open_the_second_door)
                elseif index_to_open_the_second_door ~= nil and  PaxDoorRearLeft == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil then
                    dataref("PaxDoorRearLeft",dataref_to_open_the_door,"writable",index_to_open_the_second_door)
                    print("[Ground Equipment " .. version_text_SGES .. "]  PaxDoorRearLeft dataref is loaded via a second index for the door dataref.")
                elseif dataref_to_open_the_second_door ~= nil and PaxDoorRearLeft == nil and XPLMFindDataRef(dataref_to_open_the_second_door) ~= nil then
                    dataref("PaxDoorRearLeft",dataref_to_open_the_second_door,"writable",index_to_open_the_door)
                    print("[Ground Equipment " .. version_text_SGES .. "]  PaxDoorRearLeft dataref is loaded via a second dataref.")
                end

                if show_StairsXPJ2 and show_Pax and PaxDoorRearLeft ~= nil and PaxDoorRearLeft ~= target_to_open_the_door then
                    PaxDoorRearLeft = target_to_open_the_door
                end
            end

        end
    end
    control_the_doors() -- once

    
	if UseXplaneDefaultObject == false then -- do not arm passengers
		function load_Passengers() -- this part crashes
			-- open the ToLiSs A319/A321 door

            control_the_doors()
			if walking_direction_changed_armed
			--~ and passenger1_show_only_once and passenger2_show_only_once and passenger3_show_only_once and passenger4_show_only_once and passenger5_show_only_once and passenger6_show_only_once
			--~ and passenger7_show_only_once and passenger8_show_only_once and passenger9_show_only_once and passenger10_show_only_once and passenger11_show_only_once and passenger12_show_only_once
			then
				-- revert boarding and deboarding for upcoming pax cycle
				if walking_direction == "deboarding" then walking_direction = "boarding" else walking_direction = "deboarding" end
				print("[Ground Equipment " .. version_text_SGES .. "] Walking direction change executed after walking_direction_changed_armed = true. Pax are " .. walking_direction .. ".")
				-------- PATCH TO SECURE DEBOARDING AFTER A FLIGHT -------------
				if Intervention_on_walking_direction_only_once == false and SGES_total_flight_time_sec >= 3600 then
					walking_direction = "deboarding"  -- upon arrival at gate, calling this service will ensure everything is set for deboarding
					print("[Ground Equipment " .. version_text_SGES .. "] Intervention on walking_direction (once) : now " .. walking_direction .. " direction is enforced.")
					Intervention_on_walking_direction_only_once = true -- do this intervention only once, to allow manual cycling boarding/deboarding by the user
				end
				----------------------------------------------------------------


				BeltLoader_chg = true -- this steps allow the inversion of the animated baggages
				walking_direction_changed_armed = false
			end

			--print("[Ground Equipment " .. version_text_SGES .. "] Passenger is " .. Prefilled_Passenger1Object)
			if Passenger_instance[0] == nil and passenger1_show_only_once and terminate_passenger_action == false then

				if outsideAirTemp < 10 then
						Passenger1Object = Prefilled_Passenger13Object
				elseif sges_military == 1 or sges_military_default == 1 then
						Passenger1Object = Prefilled_PassengerMilObject
				else Passenger1Object = Prefilled_Passenger1Object end

				--print("[Ground Equipment " .. version_text_SGES .. "] Passenger_instance[0] == nil, load_Passengers ")
				XPLM.XPLMLoadObjectAsync(Passenger1Object,
					function(inObject, inRefcon)
						Passenger_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						Paxref0 = inObject
					end,
					inRefcon )
				passenger1_show_only_once = false
			end
			if IsPassengerPlane == 1 then

				if Passenger_instance[1] == nil and passenger2_show_only_once and terminate_passenger_action == false then
					if sges_military == 1 or sges_military_default == 1 then Passenger2Object = Prefilled_PassengerMilObject  else Passenger2Object = Prefilled_Passenger2Object  end
					XPLM.XPLMLoadObjectAsync(Passenger2Object,
						function(inObject, inRefcon)
							Passenger_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref1 = inObject
						end,
						inRefcon )
					passenger2_show_only_once = false
				end
				if Passenger_instance[2] == nil and passenger3_show_only_once and terminate_passenger_action == false then

					if sges_military == 1 or sges_military_default == 1 then Passenger3Object = Prefilled_PassengerMilObject else Passenger3Object = Prefilled_Passenger3Object  end

					XPLM.XPLMLoadObjectAsync(Passenger3Object,
						function(inObject, inRefcon)
							Passenger_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref2 = inObject
						end,
						inRefcon )
					passenger3_show_only_once = false
				end

				if Passenger_instance[3] == nil and passenger4_show_only_once and terminate_passenger_action == false then
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger4Object,
						function(inObject, inRefcon)
							Passenger_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref3 = inObject
						end,
						inRefcon )
					passenger4_show_only_once = false
				end

				if Passenger_instance[4] == nil and passenger5_show_only_once and terminate_passenger_action == false then
					if sges_military == 1 or sges_military_default == 1 then Passenger6Object = Prefilled_PassengerMilObject else Passenger6Object = Prefilled_Passenger8Object  end
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger6Object,
						function(inObject, inRefcon)
							Passenger_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref4 = inObject
						end,
						inRefcon )
					passenger5_show_only_once = false
				end


				if Passenger_instance[5] == nil and passenger6_show_only_once and terminate_passenger_action == false then --
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger7Object,
						function(inObject, inRefcon)
							Passenger_instance[5] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref5 = inObject
						end,
						inRefcon )
					passenger6_show_only_once = false
				end


				-- added 12-2022 :


				if Passenger_instance[6] == nil and passenger7_show_only_once and terminate_passenger_action == false then --
					if sges_military == 1 or sges_military_default == 1 then Passenger8Object = Prefilled_PassengerMilObject else Passenger3Object = Prefilled_Passenger8Object  end
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger8Object,
						function(inObject, inRefcon)
							Passenger_instance[6] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref6 = inObject
						end,
						inRefcon )
					passenger7_show_only_once = false
				end
				if Passenger_instance[7] == nil and passenger8_show_only_once and terminate_passenger_action == false then
					if sges_military == 1 or sges_military_default == 1 then Passenger9Object = Prefilled_PassengerMilObject else Passenger9Object = Prefilled_Passenger9Object end
					XPLM.XPLMLoadObjectAsync(Passenger9Object,
						function(inObject, inRefcon)
							Passenger_instance[7] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref7 = inObject
						end,
						inRefcon )
					passenger8_show_only_once = false
				end
				if Passenger_instance[8] == nil and passenger9_show_only_once and terminate_passenger_action == false then --

					if sges_military == 1 or sges_military_default == 1 then Passenger10Object = Prefilled_PassengerMilObject else Passenger10Object = Prefilled_Passenger10Object end
					XPLM.XPLMLoadObjectAsync(Passenger10Object,
						function(inObject, inRefcon)
							Passenger_instance[8] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref8 = inObject
						end,
						inRefcon )
					passenger9_show_only_once = false
				end
				if Passenger_instance[9] == nil and passenger10_show_only_once and terminate_passenger_action == false then --
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger11Object,
						function(inObject, inRefcon)
							Passenger_instance[9] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref9 = inObject
						end,
						inRefcon )
					passenger10_show_only_once = false
				end
				if Passenger_instance[10] == nil and passenger11_show_only_once and terminate_passenger_action == false then --
					if sges_military == 1 or sges_military_default == 1 then Passenger12Object = Prefilled_PassengerMilObject else Passenger12Object = Prefilled_Passenger8Object  end
					XPLM.XPLMLoadObjectAsync(Prefilled_Passenger12Object,
						function(inObject, inRefcon)
							Passenger_instance[10] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref10 = inObject
						end,
						inRefcon )
					passenger11_show_only_once = false
				end
				if Passenger_instance[11] == nil and passenger12_show_only_once and terminate_passenger_action == false then -- MIL
					XPLM.XPLMLoadObjectAsync(Prefilled_PassengerMilObject,
						function(inObject, inRefcon)
							Passenger_instance[11] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							Paxref11 = inObject
						end,
						inRefcon )
					passenger12_show_only_once = false
				end
			end
		end
	end

	function load_Ship1()
		if Ship1_instance[0] == nil then
				--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Small Ship Object " .. Prefilled_SmallShipObject)
			   XPLM.XPLMLoadObjectAsync(Prefilled_SmallShipObject,
						function(inObject, inRefcon)
							Ship1_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref81 = inObject
						end,
						inRefcon )
		end
		math.randomseed(os.time())
		randomView = math.random()
		if Ship1_instance[1] == nil and randomView > 0.5 then -- on fire
				--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Small Ship Object " .. Prefilled_SmallShipObject)
				Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround.obj"
				if IsXPlane12 then
					Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12.obj"
				end
			   XPLM.XPLMLoadObjectAsync(Prefilled_FireAndSmokeObject,
						function(inObject, inRefcon)
							Ship1_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref81F = inObject
						end,
						inRefcon )
		end
	end

	function load_Ship2()
		if Ship2_instance[0] == nil then
				--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Large Ship Object " .. Prefilled_LargeShipObject)
			   XPLM.XPLMLoadObjectAsync(Prefilled_LargeShipObject,
						function(inObject, inRefcon)
							Ship2_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref82 = inObject
						end,
						inRefcon )
		end
		if IsXPlane12 and Ship2_instance[1] == nil and Prefilled_LargeShipObject == Prefilled_XP12_LargeShip_3 then -- on fire
				--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Small Ship Object " .. Prefilled_SmallShipObject)
				Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround.obj"
				if IsXPlane12 then
					randomView = math.random()
					if randomView > 0.5 then
						Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12_extended.obj"
					else
						Prefilled_FireAndSmokeObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/FlameGround_XP12.obj"
					end
				end
			   XPLM.XPLMLoadObjectAsync(Prefilled_FireAndSmokeObject,
						function(inObject, inRefcon)
							Ship2_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref82F = inObject
						end,
						inRefcon )
		end
	end

	if IsXPlane12 then


		function load_Helicopters()
			if Helicopters_draw_only_once then

			--~ if show_FireVehicle then
				--~ XP12Helicopter = XPlane12_ford_carrier_accessories_directory .. "FA-18E_static_spreadedwings.obj"
			--~ else
				XP12Helicopter = Prefilled_XP12Helicopter
			--~ end

				if Helicopters_instance[0] == nil then
					   XPLM.XPLMLoadObjectAsync(XP12Helicopter,
								function(inObject, inRefcon)
									Helicopters_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
									rampservicerefXP12Helicopter0 = inObject
								end,
								inRefcon )
				end
				if not show_FireVehicle then -- when the helicopters are requested automatically by the fire brigade, it's not a fly-by, it's a unique helicopter for rescue
					-- therefore we don't load the 3 extras helos -- changed 9-nov-2025
					if Helicopters_instance[1] == nil then
						   XPLM.XPLMLoadObjectAsync(Prefilled_XP12Helicopter,
									function(inObject, inRefcon)
										Helicopters_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										rampservicerefXP12Helicopter1 = inObject
									end,
									inRefcon )
					end
					if Helicopters_instance[2] == nil then
						   XPLM.XPLMLoadObjectAsync(Prefilled_XP12Helicopter,
									function(inObject, inRefcon)
										Helicopters_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										rampservicerefXP12Helicopter2 = inObject
									end,
									inRefcon )
					end
					if Helicopters_instance[3] == nil then
						   XPLM.XPLMLoadObjectAsync(Prefilled_XP12Helicopter,
									function(inObject, inRefcon)
										Helicopters_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
										rampservicerefXP12Helicopter3 = inObject
									end,
									inRefcon )
					end
				end
				Helicopters_draw_only_once = false
			end
		end


		function load_Submarine()
			if Submarine_draw_only_once then
				if Submarine_instance[0] == nil and User_Custom_Prefilled_SubmarineObject ~= nil then
					   XPLM.XPLMLoadObjectAsync(User_Custom_Prefilled_SubmarineObject,
								function(inObject, inRefcon)
									Submarine_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
									rampservicerefSubmarine = inObject
								end,
								inRefcon )
				end
				Submarine_draw_only_once = false
			end
		end

		function load_XP12Carrier()
			if XP12Carrier_instance[0] == nil then
					--print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_Small Ship Object " .. Prefilled_SmallShipObject)
				if Prefilled_XP12Boat == nil then Prefilled_XP12Boat = Prefilled_XP12Frigate end
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12Boat,
							function(inObject, inRefcon)
								XP12Carrier_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12Carrier = inObject
							end,
							inRefcon )

				if Prefilled_XP12Boat == Prefilled_XP12Carrier then
				-- draw the other parts of the CVN 78 Gerald Ford

				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP2,
							function(inObject, inRefcon)
								XP12Carrier_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP2 = inObject
							end,
							inRefcon )
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP3,
							function(inObject, inRefcon)
								XP12Carrier_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP3 = inObject
							end,
							inRefcon )
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP4,
							function(inObject, inRefcon)
								XP12Carrier_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP4 = inObject
							end,
							inRefcon )
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP5,
							function(inObject, inRefcon)
								XP12Carrier_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP5 = inObject
							end,
							inRefcon )
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP6,
							function(inObject, inRefcon)
								XP12Carrier_instance[5] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP6 = inObject
							end,
							inRefcon )
				   XPLM.XPLMLoadObjectAsync(Prefilled_XP12CarrierP7,
							function(inObject, inRefcon)
								XP12Carrier_instance[6] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefXP12CarrierP7 = inObject
							end,
							inRefcon )

				end
			end
		end
	end

	function load_Chocks()

		Chocks_91=XPlane_Ramp_Equipment_directory   .. "Chocks_3.obj"
		Chocks_92=XPlane_Ramp_Equipment_directory   .. "Chocks_2.obj"
		Chocks_93=XPlane_Ramp_Equipment_directory   .. "Chocks_1.obj"

		Chocks_91= SCRIPT_DIRECTORY    .. "/Simple_Ground_Equipment_and_Services/Ground_carts/SGES_chocks_small.obj"
		Chocks_92= SCRIPT_DIRECTORY    .. "/Simple_Ground_Equipment_and_Services/Ground_carts/SGES_chocks_small_back.obj"
		if math.abs(BeltLoaderFwdPosition) > 6 then
			Chocks_91= SCRIPT_DIRECTORY    .. "/Simple_Ground_Equipment_and_Services/Ground_carts/SGES_chocks_large.obj"
			Chocks_92= SCRIPT_DIRECTORY    .. "/Simple_Ground_Equipment_and_Services/Ground_carts/SGES_chocks_large.obj"
		end
		--~ if SGES_BushMode and IsXPlane12 then
			--~ Chocks_91=XPlane12_BushObjects_directory   .. "../natural/emb_stones1m_01.obj"
			--~ Chocks_92=XPlane12_BushObjects_directory   .. "../natural/emb_stones1m_02.obj"
			--~ Chocks_93=XPlane12_BushObjects_directory   .. "../natural/emb_stones1m_03.obj"
		--~ end


	  if Clairmarais_Aerodrome_directory ~= nil then Clairmarais_Aerodrome_lib() end

		if Chocks_instance[0] == nil then
		-- note that when there is only one instance, the instance array index must be 0, NOT 1.
		-- otherwise, xplane will crash --> hey that looks pretty normal since 0 is the first case. GF
			--print("load_chocks")
			--- GROUND HANDLING

			   --print("[Ground Equipment " .. version_text_SGES .. "] load_Chocks 1")
			   XPLM.XPLMLoadObjectAsync(Chocks_91,
						function(inObject, inRefcon)
						Chocks_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref91 = inObject
						end,
						inRefcon )
		end
        if PLANE_ICAO ~= "AT76" then
            if Chocks_instance[1] == nil then
                   --print("[Ground Equipment " .. version_text_SGES .. "] load_Chocks 2")
                   XPLM.XPLMLoadObjectAsync(Chocks_92,
                            function(inObject, inRefcon)
                            Chocks_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            rampserviceref92 = inObject
                            end,
                            inRefcon )
            end
            if Chocks_instance[2] == nil then
                   --print("[Ground Equipment " .. version_text_SGES .. "] load_Chocks 3")
                   XPLM.XPLMLoadObjectAsync(Chocks_92,
                            function(inObject, inRefcon)
                            Chocks_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
                            rampserviceref93 = inObject
                            end,
                            inRefcon )
            end
        end
	end

	function load_Deice()
		if Deice_instance[0] == nil and Deice_0_show_only_once then
		   --print("[Ground Equipment " .. version_text_SGES .. "] load Deicing service Object " .. Prefilled_DeiceObject)
		   XPLM.XPLMLoadObjectAsync(Prefilled_DeiceObject,
					function(inObject, inRefcon)
						Deice_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref100 = inObject
					end,
					inRefcon )
			Deice_0_show_only_once = false
		end
		if Deice_instance[1] == nil and Deice_1_show_only_once then
		   --print("[Ground Equipment " .. version_text_SGES .. "] load Deicing service Object " .. Prefilled_DeiceObject2)
		   XPLM.XPLMLoadObjectAsync(Prefilled_DeiceObject2,
					function(inObject, inRefcon)
						Deice_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref101 = inObject
					end,
					inRefcon )
			Deice_1_show_only_once = false
		end

		if Dayonly_deicing_truck_01 ~= nil and BeltLoaderFwdPosition > ULDthresholdx and Deice_instance[2] == nil and Deice_2_show_only_once then
		   --print("[Ground Equipment " .. version_text_SGES .. "] load Deicing service Object " .. Prefilled_DeiceObject2)
		   XPLM.XPLMLoadObjectAsync(Dayonly_deicing_truck_01,
					function(inObject, inRefcon)
						Deice_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref102 = inObject
					end,
					inRefcon )
			Deice_2_show_only_once = false
		end

	end

	function load_Baggage()
		if show_BeltLoader then
			math.randomseed(os.time())

			if Baggage_instance[0] == nil and baggage_show_only_once then
				randomView = math.random()
				if randomView > 0.7 then
					BaggageObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_07.obj" -- the red anbd brown
				elseif randomView < 0.2 then
					BaggageObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_01.obj" -- the grey
				else
					BaggageObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_02.obj" -- the black
				end

				-- LD3 loading instead of baggage
				if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
					randomView = math.random()
					if BeltLoaderFwdPosition > 12 then
						if randomView > 0.4 then
							BaggageObject=XPlane_Ramp_Equipment_directory   .. "container_LD3_01.obj" -- the metalic LD3
						else
							BaggageObject=XPlane_Ramp_Equipment_directory   .. "container_LD3_03.obj" -- the orange LD3
						end
					else -- narrow body airliners permit only small containers
						if randomView > 0.4 then
							BaggageObject=XPlane_Ramp_Equipment_directory   .. "container_LD3-45_01.obj" -- the metalic LD3-45
						else
							BaggageObject=XPlane_Ramp_Equipment_directory   .. "container_LD3-45_02.obj" -- the white LD3-45
						end

					end
				end

				XPLM.XPLMLoadObjectAsync(BaggageObject,
							function(inObject, inRefcon)
								Baggage_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefBaggage = inObject
							end,
							inRefcon )



				if ULDLoader_instance[1] == nil and CargoDeck_ULDLoaderPlateObject ~= nil and Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
				   XPLM.XPLMLoadObjectAsync(CargoDeck_ULDLoaderPlateObject,
							function(inObject, inRefcon)
								ULDLoader_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref722 = inObject
							end,
							inRefcon )
				end


				baggage_show_only_once = false
			end
		end

		if Prefilled_BeltLoaderObject ~= Prefilled_ULDLoaderObject and Baggage_instance[1] == nil and baggage1_show_only_once then
			-- that should not be changed by the other bagagge disappearance, but I can see that, strange
			randomView = math.random()
			if randomView > 0.8 then
				Baggage1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_08.obj" -- the 3 luggages
			elseif randomView < 0.3 then
				Baggage1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_01.obj" -- the grey
			else
				Baggage1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_02.obj" -- the black
			end
		    XPLM.XPLMLoadObjectAsync(Baggage1Object,
						function(inObject, inRefcon)
							Baggage_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefBaggage1 = inObject
						end,
						inRefcon )
			baggage1_show_only_once = false
		end

		if Baggage_instance[2] == nil and baggage2_show_only_once then

			if IsPassengerPlane == 0 or Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
				randomView = math.random()
				if randomView > 0.5 then
					Baggage2Object=XPlane_Ramp_Equipment_directory   .. "cont_dolly_LD3_1.obj"
				elseif randomView < 0.2 then
					Baggage2Object=XPlane_Ramp_Equipment_directory   .. "cont_dolly_LD3_2.obj"
				else
					Baggage2Object=XPlane_Ramp_Equipment_directory   .. "pallet_01.obj"
				end
			elseif sges_military == 1 or sges_military_default == 1 then
				Baggage2Object=XPlane_Ramp_Equipment_directory   .. "pallet_04.obj"
			else
				randomView = math.random()
				if randomView > 0.5 then
					Baggage2Object=XPlane_Ramp_Equipment_directory   .. "baggage_8f_6.obj"
				else
					Baggage2Object=XPlane_Ramp_Equipment_directory   .. "baggage_8f_2.obj"
				end
			end
		    XPLM.XPLMLoadObjectAsync(Baggage2Object,
						function(inObject, inRefcon)
							Baggage_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefBaggage2 = inObject
						end,
						inRefcon )
			baggage2_show_only_once = false
		end

		------ human handlers :
		if show_RearBeltLoader  then
			if Baggage_instance[3] == nil and baggage3_show_only_once and not UseXplaneDefaultObject then
				if IsPassengerPlane == 0 then
					Baggage3Object = Prefilled_GenericDriverObject_anim
				elseif sges_military == 1 or sges_military_default == 1 then
					Baggage3Object = Prefilled_PassengerMilObject
				else
					randomView = math.random()
					if randomView > 0.5 then
						Baggage3Object = Prefilled_GenericDriverObject_anim
					else
						Baggage3Object = Prefilled_GenericDriverObject_anim
					end
				end
				--~ print("LOAD baggage3 = rear handler")
				XPLM.XPLMLoadObjectAsync(Baggage3Object,
							function(inObject, inRefcon)
								Baggage_instance[3] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefBaggage3 = inObject
							end,
							inRefcon )
				baggage3_show_only_once = false
			end
		end

		-- front handler
		if Baggage_instance[4] == nil and baggage4_show_only_once and not UseXplaneDefaultObject   then
			Baggage4Object = Prefilled_GenericDriverObject_anim
		    XPLM.XPLMLoadObjectAsync(Baggage4Object,
						function(inObject, inRefcon)
							Baggage_instance[4] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefBaggage4 = inObject
						end,
						inRefcon )
			baggage4_show_only_once = false
		end


	end


	function load_BaggageRear()
		if show_RearBeltLoader then
			local BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_08.obj" -- placeholder
			local BaggageRear1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_07.obj" -- the 3 luggages
			if Baggage_instance[6] == nil and baggageRear_show_only_once then
				randomView = math.random()
				if randomView > 0.7 then
					BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_03.obj" -- the red and brown
				elseif randomView < 0.2 then
					BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_01.obj" -- the grey
				else
					BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "baggage_troll_04.obj" -- the black
				end

				-- LD3 loading instead of baggage
				if Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject then
					randomView = math.random()
					if BeltLoaderFwdPosition > 12 then
						if randomView < 0.6 then
							BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "container_LD3_01.obj" -- the metalic LD3
						else
							BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "container_LD3_02.obj" -- the white LD3
						end
					else -- narrow body airliners permit only small containers
						if randomView < 0.75 then
							BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "container_LD3-45_01.obj" -- the metalic LD3-45
						else
							BaggageRearObject=XPlane_Ramp_Equipment_directory   .. "container_LD3-45_02.obj" -- the white LD3-45
						end

					end
				end

				XPLM.XPLMLoadObjectAsync(BaggageRearObject,
							function(inObject, inRefcon)
								Baggage_instance[6] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefBaggageRear = inObject
							end,
							inRefcon )

				if ULDLoader_instance[2] == nil and CargoDeck_ULDLoaderPlateObject ~= nil and Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject and string.find(Prefilled_ULDLoaderObject,"cargo_loader_ch70w") then
				   XPLM.XPLMLoadObjectAsync(CargoDeck_ULDLoaderPlateObject,
							function(inObject, inRefcon)
								ULDLoader_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref7222 = inObject
							end,
							inRefcon )
				end
				baggageRear_show_only_once = false
			end

			if Prefilled_BeltLoaderObject ~= Prefilled_ULDLoaderObject and Baggage_instance[7] == nil and baggageRear1_show_only_once then
				-- that should not be changed by the other bagagge disappearance, but I can see that, strange
				randomView = math.random()
				if randomView > 0.8 then
					BaggageRear1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_07.obj" -- the 3 luggages
				elseif randomView < 0.3 then
					BaggageRear1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_01.obj" -- the grey
				else
					BaggageRear1Object=XPlane_Ramp_Equipment_directory   .. "baggage_troll_02.obj" -- the black
				end
				XPLM.XPLMLoadObjectAsync(BaggageRear1Object,
							function(inObject, inRefcon)
								Baggage_instance[7] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefBaggageRear1 = inObject
							end,
							inRefcon )
				baggageRear1_show_only_once = false
			end
		end
	end

	function load_ULD()
		if Baggage_instance[5] == nil and baggage5_show_only_once and not UseXplaneDefaultObject then

			if IsXPlane12 and (sges_military_default == 1 or sges_military == 1) then
				Prefilled_ULDObject = XPlane12_ford_carrier_accessories_directory   .. "Cartridge_Pallet.obj"
			--~ elseif BeltLoaderFwdPosition >= ULDthresholdx then
				--~ Prefilled_ULDObject 	= SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/ULD.obj"
			--~ else
				--~ Prefilled_ULDObject 	= SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/ULD_halfsized.obj"
			--~ end
			else
				Prefilled_ULDObject 	= SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/MisterX_Lib/ULDLoader/ULD.obj"
			end
			   print("[Ground Equipment " .. version_text_SGES .. "]  Load the Cargo ULD once.")
			   XPLM.XPLMLoadObjectAsync(Prefilled_ULDObject,
						function(inObject, inRefcon)
							Baggage_instance[5] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefBaggage5 = inObject
						end,
						inRefcon )
			baggage5_show_only_once = false
		end
	end

	function load_Light()
		if Light_instance[0] == nil then
			   --print("[Ground Equipment " .. version_text_SGES .. "] load Light Object " .. Prefilled_LightObject)
			   XPLM.XPLMLoadObjectAsync(Prefilled_LightObject,
						function(inObject, inRefcon)
							Light_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampserviceref200 = inObject
						end,
						inRefcon )
		end
	end

	function load_CockpitLight()
		--if CockpitLight_show_only_once then
			if CockpitLight_instance[0] == nil then
				   --print("[Ground Equipment " .. version_text_SGES .. "] load Cockpit Light Object " .. Prefilled_LightObject)
				   XPLM.XPLMLoadObjectAsync(Prefilled_CockpitLightObject,
							function(inObject, inRefcon)
								CockpitLight_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefCockpitLight = inObject
							end,
							inRefcon )
				   print("[Ground Equipment " .. version_text_SGES .. "] loaded Cockpit night ambiance.")
			end
		    CockpitLight_show_only_once = false
		--end
	end

	function load_AAR()
		if AAR_instance[0] == nil then
				-- FMOD Crash
				show_SAM = false
				SAM_chg = true
			   --~ print("[Ground Equipment " .. version_text_SGES .. "] load AAR " .. Prefilled_AAR_object)
			   XPLM.XPLMLoadObjectAsync(Prefilled_AAR_object,
						function(inObject, inRefcon)
							AAR_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefAAR = inObject
						end,
						inRefcon )
		end
	end

	function determine_airstairtype()
		if SGES_stairs_type == "New_Small" then
			Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/small/MobileAirstairsBase_small.obj"
			Prefilled_StairsXPJObject 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/small/MobileAirstairsSlider_small.obj"
			Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
			Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base

			--~ if IsXPlane1244 and AccessiblePassengerBoardingRampsObject ~= nil and (show_Ramp or show_PRM) then
				--~ Prefilled_StairsXPJObject 		= Prefilled_LightObject
				--~ Prefilled_StairsXPJObject_base 	=  AccessiblePassengerBoardingRampsObject
				--~ print("[Ground Equipment " .. version_text_SGES .. "] loading stairs and adding Accessible Passenger Boarding Ramp")
			--~ end
		elseif SGES_stairs_type == "Boarding_without_stairs" then -- I have decided to make that transparent, no stairs, as if the aircraft ladder was used.
			Prefilled_StairsXPJObject 		= Prefilled_LightObject
			Prefilled_StairsXPJObject_base 	= XPlane_objects_directory   .. "../apt_lights/slow/inset_edge_rwy_WW.obj"
			-- display a red carpet for VIP, when not in the bush, when a small aircraft, and only in certain geograpical areas. And when the airport apro nis flat (ConeObject1 == Linked_cones)
			if not SGES_BushMode and Transporting_Jetsetpeople ~= nil and Transporting_Jetsetpeople and show_Cones then
				if (LATITUDE > 36 and LATITUDE < 55) and (LONGITUDE > -5 and LONGITUDE < 19) then -- Occidental Europe
					Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/Red_carpet.obj"
				    print("[Ground Equipment " .. version_text_SGES .. "] Red carpet for VIP (Europe).")
				elseif  (LATITUDE > 24 and LATITUDE < 44) and (LONGITUDE > -84 and LONGITUDE < -69) then -- East Coast USA
					Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/Red_carpet.obj"
				    print("[Ground Equipment " .. version_text_SGES .. "] Red carpet for VIP (USA).")
				end
			end
			Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
			Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
		else
			if show_FireVehicle then
				Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase_EMS.obj"
				Prefilled_StairsXPJObject 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider_EMS.obj"
				Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
				Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
			elseif sges_military == 1 or sges_military_default == 1 then
				Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase_Mil.obj"
				Prefilled_StairsXPJObject 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider_Mil.obj"
				Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
				Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
			--~ elseif IsXPlane1244 and AccessiblePassengerBoardingRampsObject ~= nil and (show_Ramp or show_PRM) then
				--~ Prefilled_StairsXPJObject 		= Prefilled_LightObject
				--~ Prefilled_StairsXPJObject_base 	=  AccessiblePassengerBoardingRampsObject
				--~ Prefilled_StairsXPJ2Object_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase.obj"
				--~ Prefilled_StairsXPJ2Object 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider.obj"
				--~ print("[Ground Equipment " .. version_text_SGES .. "] loading stairs and adding Accessible Passenger Boarding Ramp")
			else
				Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase.obj"
				Prefilled_StairsXPJObject 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider.obj"
				if string.match(PLANE_ICAO,"A20N") or PLANE_ICAO == "A306" or string.match(PLANE_ICAO,"A33") then
					Prefilled_StairsXPJObject 		= SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider_Blue.obj"
				end
				Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
				Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
			end
			if sges_big_airport and not show_FireVehicle then -- front stairs only
				Prefilled_StairsXPJObject_base 	= SCRIPT_DIRECTORY  ..  "Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsBase_Servisair.obj"
				Prefilled_StairsXPJObject 	= SCRIPT_DIRECTORY   	.. 	"Simple_Ground_Equipment_and_Services/Airstairs/new/normal/MobileAirstairsSlider_Servisair_rain.obj"
				Prefilled_StairsXPJ2Object 		= Prefilled_StairsXPJObject
				Prefilled_StairsXPJ2Object_base = Prefilled_StairsXPJObject_base
			end

		end
		--~ print("[Ground Equipment " .. version_text_SGES .. "] loading stairs and selecting stairs model " .. SGES_stairs_type)
	end


	function load_StairsXPJ()
		if 	StairsXPJ_0_show_only_once then
			if StairsXPJ_instance[0] == nil then
				   determine_airstairtype()
				   --print("[Ground Equipment " .. version_text_SGES .. "] load custom stairs Object " .. Prefilled_StairsXPJObject)
				   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJObject,
							function(inObject, inRefcon)
								StairsXPJ_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref300 = inObject
							end,
							inRefcon )
			end
			StairsXPJ_0_show_only_once = false
		end
		if StairsXPJ_1_show_only_once then
			if StairsXPJ_instance[1] == nil then
				   --print("[Ground Equipment " .. version_text_SGES .. "] load custom stairs base Object " .. Prefilled_StairsXPJObject_base)
				   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJObject_base,
							function(inObject, inRefcon)
								StairsXPJ_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref301 = inObject
							end,
							inRefcon )
			end
			StairsXPJ_1_show_only_once = false
		end
		if StairsXPJ_2_show_only_once then

			if StairsXPJ_instance[2] == nil and AccessiblePassengerBoardingRampsObject ~= nil then
					randomView = math.random()
					if randomView > 0.20 and outsideAirTemp > 10 then
						AccessiblePassengerBoardingRampsObject =        XPlane_Ramp_Equipment_directory .. "boarding_ramp_2.obj"
					else
						AccessiblePassengerBoardingRampsObject =        XPlane_Ramp_Equipment_directory .. "boarding_ramp_2_canopy.obj"
					end
				   print("[Ground Equipment " .. version_text_SGES .. "] load accessible stairs " .. AccessiblePassengerBoardingRampsObject)
				   XPLM.XPLMLoadObjectAsync(AccessiblePassengerBoardingRampsObject,
							function(inObject, inRefcon)
								StairsXPJ_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampserviceref301b = inObject
							end,
							inRefcon )
			end
			StairsXPJ_2_show_only_once = false
		end
	end

	function load_StairsXPJ2()
		if StairsXPJ2_instance[0] == nil and StairsXPJ2_0_show_only_once then
		   determine_airstairtype()
		   --print("[Ground Equipment " .. version_text_SGES .. "] load custom stairs 2 Object " .. Prefilled_StairsXPJObject)
		   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJ2Object,
					function(inObject, inRefcon)
						StairsXPJ2_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref302 = inObject
					end,
					inRefcon )
			StairsXPJ2_0_show_only_once = false
		end
		if StairsXPJ2_instance[1] == nil and StairsXPJ2_1_show_only_once then
		   --print("[Ground Equipment " .. version_text_SGES .. "] load custom stairs 2 base Object " .. Prefilled_StairsXPJObject_base)
		   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJ2Object_base,
					function(inObject, inRefcon)
						StairsXPJ2_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref303 = inObject
					end,
					inRefcon )
			StairsXPJ2_1_show_only_once = false
		end
	end


	function load_StairsXPJ3()
		if StairsXPJ3_instance[0] == nil and StairsXPJ3_0_show_only_once then
		   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJ2Object,
					function(inObject, inRefcon)
						StairsXPJ3_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref304 = inObject
					end,
					inRefcon )
			StairsXPJ3_0_show_only_once = false
		end
		if StairsXPJ3_instance[1] == nil and StairsXPJ3_1_show_only_once then
		   XPLM.XPLMLoadObjectAsync(Prefilled_StairsXPJ2Object_base,
					function(inObject, inRefcon)
						StairsXPJ3_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampserviceref305 = inObject
					end,
					inRefcon )
			StairsXPJ3_1_show_only_once = false
		end
	end


	function load_TargetMarker()
		if TargetMarker_show_only_once then
			if TargetMarker_instance[0] == nil then
				   --print("[Ground Equipment " .. version_text_SGES .. "] load Prefilled_TargetMarker Object " .. Prefilled_TargetMarkerObject)
				   XPLM.XPLMLoadObjectAsync(Prefilled_TargetMarkerObject,
							function(inObject, inRefcon)
								TargetMarker_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefTargetMarker = inObject
							end,
							inRefcon )
			end
			TargetMarker_show_only_once = false
		end
	end


	function load_Ponev()
		if Ponev_show_only_once then
			if Ponev_instance[0] == nil then
			-- note that when there is only one instance, the instance array index must be 0, NOT 1.
			-- otherwise, xplane will crash --> hey that looks pretty normal since 0 is the first case. GF
				--print("[Ground Equipment " .. version_text_SGES .. "] 5 load_rampserviceD _PushBack")
				   XPLM.XPLMLoadObjectAsync(Prefilled_Ponev,
							function(inObject, inRefcon)
								Ponev_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
								rampservicerefPonev = inObject
							end,
							inRefcon )
			end
			Ponev_show_only_once = false
		end
	end

	function load_ASU_ACU()
		if ASU_ACU_instance[0] == nil and ASU_show_only_once then
		   --print("[Ground Equipment " .. version_text_SGES .. "] load ASU_ACU Object " .. Prefilled_ASU_ACU)
		   XPLM.XPLMLoadObjectAsync(Prefilled_ASU_ACU,
					function(inObject, inRefcon)
						ASU_ACU_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefASU_ACU = inObject
					end,
					inRefcon )
			if Prefilled_ASU_duct ~= nil and ASU_ACU_instance[1] == nil then
			   --print("[Ground Equipment " .. version_text_SGES .. "] load ASU_ACU Object " .. Prefilled_ASU_ACU)
				randomView = math.random()
				if randomView > 0.25 then
					Prefilled_ASU_duct = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/SGES_ASU_duct.obj"
				else
					Prefilled_ASU_duct = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Ground_carts/SGES_ASU_duct2.obj" -- full orange
				end
			   XPLM.XPLMLoadObjectAsync(Prefilled_ASU_duct
,
						function(inObject, inRefcon)
							ASU_ACU_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
							rampservicerefASU_ACU1 = inObject
						end,
						inRefcon )
			end
			ASU_show_only_once = false
		end
	end

	function load_Forklift()
		if Forklift_instance[0] == nil and Forklift_show_only_once then

		if sges_military == 1 or sges_military_default == 1 then ForkliftObject = Prefilled_MilForkliftObject else ForkliftObject = Prefilled_ForkliftObject end
		   XPLM.XPLMLoadObjectAsync(ForkliftObject,
					function(inObject, inRefcon)
						Forklift_instance[0] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefForklift = inObject
					end,
					inRefcon )
			Forklift_show_only_once = false
		end
	end

	----------------- end of Load functions -------------------------------------



	function coordinates_of_adjusted_ref_rampservice(plane_x, plane_z, in_delta_x, in_delta_z, in_heading )
		-- in_delta_x refers to the difference between the x coordinates (left/right) of the ref pt and the shifted position
		-- in_delta_z refers to the difference between the z coordinates (up/down) of the ref pt and the shifted position
		-- If the shifted position is below the ref pt, in_delta_z is negative.
		-- If the shifted position is to the right of the ref pt, in_delta_x is positive
		-- in_heading is the heading that the ref pt is facing
		-- in_ref_x, in_ref_z refers to the ref point which we know the x, z coordinates and we are using that to determine the shifted pos coordinates
		l_dist = math.sqrt ( (in_delta_x ^ 2) + (in_delta_z ^ 2) )
		l_heading = math.fmod ( ( math.deg ( math.atan2 ( in_delta_x , in_delta_z  ) ) + 360 ),  360 )
		g_shifted_x  =  plane_x - math.sin ( math.rad ( in_heading - l_heading) ) * l_dist * -1
		g_shifted_z  =  plane_z -  math.cos ( math.rad ( in_heading - l_heading) ) *  l_dist
		g_shifted_y = sges_gs_plane_y[0]
	end

	function coordinates_of_nose_gear(plane_x, plane_z, in_delta_x, in_delta_z, in_heading )

	  l_dist = math.sqrt ( (in_delta_x ^ 2) + (in_delta_z ^ 2) )
	  l_heading = math.fmod ( ( math.deg ( math.atan2 ( in_delta_x , in_delta_z  ) ) + 360 ),  360 )
	  nose_x  =  plane_x - math.sin ( math.rad ( in_heading - l_heading) ) * l_dist * -1
	  nose_z  =  plane_z  -  math.cos ( math.rad ( in_heading - l_heading) ) *  l_dist

	end
	--local message_time = sges_current_time - 60
	Accident_x = 0
    Accident_y = 0
    Accident_z = 0
	--local message_done = 2

	function Recompute_ref_rampservice(plane_x, plane_z, in_target_x, in_target_z, in_heading, in_target_y )
		if in_target_x ~= nil then
              in_delta_x = plane_x - in_target_x
              in_delta_z = plane_z - in_target_z
              -- in_delta_x refers to the difference between the x coordinates (left/right) of the ref pt and the shifted position
              -- in_delta_z refers to the difference between the z coordinates (up/down) of the ref pt and the shifted position
              -- If the shifted position is below the ref pt, in_delta_z is negative.
              -- If the shifted position is to the right of the ref pt, in_delta_x is positive
              -- in_heading is the heading that the ref pt is facing
              -- in_ref_x, in_ref_z refers to the ref point which we know the x, z coordinates and we are using that to determine the shifted pos coordinates

              AccidentSite_Distance = math.floor(math.sqrt ( (in_delta_x ^ 2) + (in_delta_z ^ 2) ))
              AccidentSite_heading = math.fmod ( ( math.deg ( math.atan2 ( in_delta_x , in_delta_z  ) ) + 360 ),  360 )
              AccidentSite_absolute_heading = math.floor(360-AccidentSite_heading )
              AccidentSite_relative_heading = math.floor(AccidentSite_absolute_heading-in_heading)
              if AccidentSite_relative_heading < 0 then AccidentSite_relative_heading = math.floor(AccidentSite_absolute_heading+360-in_heading) end
              --print("AccidentSite_relative_heading " .. AccidentSite_relative_heading)
              AccidentSite_Delta_altitude = math.floor((sges_gs_plane_y[0]-target_y)*10)/10

              -- corrective factor, because of the height of the aircraft CG in AGL.
              Accident_x,Accident_y,Accident_z=local_to_latlon(in_target_x,in_target_y,in_target_z)
              --print("Target lat " .. math.floor(Accident_x*100)/100 .. " Target Lon " .. math.floor(Accident_z*100)/100 .. " Target altitude " .. math.floor(Accident_y*10)/10 .. " meters (" .. math.floor(Accident_y * 3*10)/10 .. " ft)")
		end
	end

	--------------------------------------------------------------------------------

	function local_to_latlon(l_x, l_y, l_z)

	  x1_value[0] = l_x
	  y1_value[0] = l_y
	  z1_value[0] = l_z

	  -- reuse the same variable for lat and long to receive the local x, y, z coordinates.
	  XPLM.XPLMLocalToWorld(x1_value[0],y1_value[0], z1_value[0], x1_value, y1_value, z1_value )

	  return  x1_value[0], y1_value[0], z1_value[0]    -- y is the elevation from mean sea level which we dont need for the time being

	end


	function latlon_to_local(in_lat, in_lon, in_alt)

	  x1_value[0] = in_lat
	  y1_value[0] = in_lon
	  z1_value[0] = in_alt

	  -- reuse the same variable for lat and long to receive the local x, y, z coordinates.
	  XPLM.XPLMWorldToLocal(x1_value[0],y1_value[0], z1_value[0], x1_value, y1_value, z1_value )

	  return  x1_value[0], y1_value[0], z1_value[0]    -- y is the elevation from mean sea level which we dont need for the time being

	end



	function probe_y(in_x, in_y, in_z)

	  local l_lat, l_on, l_alt = 0, 0, 0

	  x1_value[0] = in_x
	  y1_value[0] = in_y
	  z1_value[0] = in_z
	  --terrain_nature[0] = is_wet
	  XPLM.XPLMProbeTerrainXYZ(proberef, x1_value[0], y1_value[0], z1_value[0], probeinfo_addr)
	  probeinfo_value = probeinfo_addr --XPLMProbeInfo_t
	  l_lat, l_lon, l_alt = local_to_latlon(probeinfo_value[0].locationX, probeinfo_value[0].locationY, probeinfo_value[0].locationZ)
	  in_x, in_y, in_z = latlon_to_local(l_lat, l_lon, l_alt)
	  local wet = probeinfo_value[0].is_wet -- is Wet is a boolean, 0 not over water, 1 over water.  --IAS24 make it local !
	  --~ print("--------- SGES : Probed terrain at height " .. in_y .." and it is wet =" .. wetness)

	  return in_y,wet --IAS24

	end

	function load_probe()

	  probeinfo_value[0].structSize = ffi.sizeof(probeinfo_value[0])
	  probeinfo_addr = probeinfo_value
	  probetype[1] = 0
	  proberef =  XPLM.XPLMCreateProbe(probetype[1])

	end


	function probe_door()
		coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], targetDoorX, -targetDoorZ, sges_gs_plane_head[0])
		return sges_gs_plane_y[0] + vertical_door_position - 2.82
	end

	function OnScenery(x,z,y,hdg,title,flag)
		if title ~= nil then print("[Ground Equipment " .. version_text_SGES .. "] Drawing the " .. title) end
		if y == nil then y = probe_y(x, y, z) end -- altitude
		ground,wetness = probe_y(x, y, z)
		--if wetness ~= nil then print("[Ground Equipment " .. version_text_SGES .. "] Wetness the " .. wetness) end
		objpos_value[0].x = x
		objpos_value[0].z = z
		objpos_value[0].pitch = 0
		if flag ~= nil and (flag == "possible_military") then -- X-Trident objects are low
			objpos_value[0].y = ground + milheight
			-- when using the civilian passenger bus, that makes it float higher than normal, so I make the follwoing PATCH :
		elseif flag ~= nil and flag == "military_Bus"  then
				objpos_value[0].y = ground + 1.1  -- I have fixed the milheight to be able to mix x-trident and non-x-trident assets (BUS)
		elseif flag ~= nil and flag == "military_FM"  then
				objpos_value[0].y = ground + 1.1  -- I have fixed the milheight to be able to mix x-trident and non-x-trident assets (FM)
		elseif flag ~= nil and (flag == "grd2stairs") then -- passenger on ground (with 3D corrective factor)
			objpos_value[0].y = ground - 0.05
		elseif flag ~= nil and (flag == "stairs") then -- climbing passenger NOT on ground
			objpos_value[0].y = y
		elseif flag ~= nil and BeltLoaderFwdPosition >= 14 and show_StopSign and not show_VDGS and flag == "StopSign" then
			-- When the marshaller is on stairs, you want it "on the stairs" not on the ground :
			--~ print("[Ground Equipment " .. version_text_SGES .. "] The marshaller is climbing on stairs because BeltLoaderFwdPosition is above 14 (" .. BeltLoaderFwdPosition .. ")" )
			--~ if object_name == "MarshallerStairs" then
				objpos_value[0].y = ground + 2.3
				if Prefilled_StairsObject == SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Stair_maintenance.obj" then
					objpos_value[0].y = ground + 3.2
				end
		elseif flag ~= nil and (flag == "ASU_ACU") and Prefilled_ASU_ACU ~= User_Custom_Prefilled_ASUObject then -- object not on ground due to 3D
			objpos_value[0].y = ground + 4.28
		--~ elseif flag ~= nil and (flag == "BusLight") then -- object not on ground due to 3D
			--~ objpos_value[0].y = ground - 1
		elseif flag ~= nil and (flag == "PRMLight") then -- object not on ground due to 3D
			objpos_value[0].y = ground - 0.45
		elseif flag ~= nil and (flag == "TargetMarker") and approaching_TargetMarker >= 3 then -- object not on ground due to 3D
				objpos_value[0].y = ground - 1.5 -- burry partially the ramp marker -- this is with MARSHALLER MANUAL MODE ONLY
		elseif  flag ~= nil and (flag == "CateringHighPart") then  -- Catering high at the door level if 3D in range
			local targetAltitudeCatering = ground

			--if StairFinalH_stairIV ~= 0 then targetAltitudeCatering = StairFinalH_stairIV + 2.8 -- no because of PRM
			if StairFinalH_stairIII ~= 0 then targetAltitudeCatering = StairFinalH_stairIII + 2.8
			else  targetAltitudeCatering = probe_door() targetAltitudeCatering = targetAltitudeCatering + 2.8
			end
				--print(targetAltitudeCatering)
			-- the 3D geometry of the catering object is limiting :
			local maxAltitude = ground + 1.6
			local minAltitude = ground - 0.45
			if minAltitude <= targetAltitudeCatering and targetAltitudeCatering <= maxAltitude then targetAltitudeCatering = targetAltitudeCatering
			elseif targetAltitudeCatering > maxAltitude then targetAltitudeCatering = maxAltitude -- keep that in 3D range
			elseif targetAltitudeCatering < minAltitude then targetAltitudeCatering = minAltitude -- keep that in 3D range
			end
			objpos_value[0].y = targetAltitudeCatering

		elseif flag ~= nil and (flag == "Ship1") then -- SMALL FISHING BOAT
			math.randomseed(os.time())
			randomView = math.random()
			if randomView > 0.5 then
				objpos_value[0].roll = 40 + 0.135 * sges_wind[0]
				objpos_value[0].y = ground-3 -- at sea level, always. So it's hidden when triggered over land
			else
				objpos_value[0].roll = 5 + 0.135 * sges_wind[0]
				objpos_value[0].y = ground-1 -- at sea level, always. So it's hidden when triggered over land
			end
			objpos_value[0].pitch = -1
		elseif flag ~= nil and (flag == "Ship2") then
			objpos_value[0].roll = 5
			math.randomseed(os.time())
			randomView = math.random()
			if randomView > 0.75 then
				objpos_value[0].roll = 22
			end
			objpos_value[0].y = ground-5 -- at sea level, always. So it's hidden when triggered over land
			groundPitch[flag] = 2 + 0.25 * math.abs(sges_wind[0])
			randomView = math.random()
			if randomView <= 0.1 then
				groundPitch[flag] = groundPitch[flag] - 10
			end
			objpos_value[0].pitch = groundPitch[flag]
		elseif wetness == 1 then
			objpos_value[0].y = ground - 1.5 -- swimming stuff when over water
		else
			objpos_value[0].y = ground
		end
		if flag ~= nil and (flag == "Pushback") then --bar
			groundPitch[flag] = 5
			if IsXPlane1209 then
				groundPitch[flag] = 7
				objpos_value[0].y = objpos_value[0].y - 0.3
			end

			if (FFSTS_777v2_Directory ~= nil and (PLANE_ICAO ~= "B77L" or PLANE_ICAO ~= "B772" or PLANE_ICAO ~= "B773" or PLANE_ICAO ~= "B77W"   ) and string.find(SGES_Author,"FlightFactor") or Prefilled_PushBackObject == SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/Pushback/Supertug.obj") then

				groundPitch[flag] = 0
				objpos_value[0].y = ground
			end
			objpos_value[0].pitch = groundPitch[flag]
		end

		objpos_value[0].heading = hdg
		if flag ~= nil and (flag == "ASU_ACU") and Prefilled_ASU_ACU == User_Custom_Prefilled_ASUObject then
			objpos_value[0].heading = hdg - 90
		end

		if flag ~= nil and Clairmarais_Aerodrome_directory ~= nil and Prefilled_FMObject == Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" and (flag == "Catering" or flag == "Cleaning" or flag == "PRM" or flag == "Clairmarais")then
			objpos_value[0].heading = hdg + 180
			if flag == "PRM" then objpos_value[0].z = objpos_value[0].z - 5 end
		end

		float_value[0] = 0
		objpos_addr = objpos_value
		float_addr = float_value
		if wetness == 0 and flag ~= nil and string.match(flag,"Ship") then
				show_Ship1 = false
				show_Ship2 = false
				Ship1_chg = true
				Ship2_chg = true
			end
		return objpos_addr, float_addr, wetness
	end
	--------------------------------------------------------------------------------


	--------------------------------------------------------------------------------


	function draw_static_object(placeToBeX,placeToBeZ,object_hdg_corr,Instance,object_name)
		-- MIRROR
		if SGES_mirror == 1 then
			placeToBeX = -1 * placeToBeX
			object_hdg_corr = object_hdg_corr + 180
		end
		--print("[Ground Equipment " .. version_text_SGES .. "]  draw_static_object at " .. placeToBeX .. ", " .. placeToBeZ)
		if object_name ~= nil and Instance ~= nil and placeToBeX ~= nil and placeToBeZ ~= nil  then
			if object_hdg_corr == nil then object_hdg_corr = 0 end
			local reference_x = sges_gs_plane_x[0]
			local reference_z = sges_gs_plane_z[0]
			local reference_heading = sges_gs_plane_head[0]
			if object_name == "StopSign" or object_name == "Arms" or object_name == "MarshallerStairs" and TargetMarkerX_stored ~= nil and TargetMarkerX_stored ~= nil then -- the marshaller is referenced to the final destination (changed for that option 4/11/23)
				reference_x = TargetMarkerX_stored
				reference_z = TargetMarkerZ_stored
				if automatic_marshaller_requested then
					reference_heading = retained_parking_position_heading
				end
				--~ print("[Ground Equipment " .. version_text_SGES .. "] the reference as anchor :  " .. reference_x .. ", " .. reference_z .. ", " .. math.floor(reference_heading)) -- place the static carrier on world coordinates as required
				print("[Ground Equipment " .. version_text_SGES .. "] Placing the Marshaller on " .. TargetMarkerX_stored .. ", " .. TargetMarkerZ_stored .. ", " .. math.floor(reference_heading) .. " " .. object_name) -- place the static carrier on world coordinates as required
			elseif object_name == "StopSign" or object_name == "Arms" or object_name == "MarshallerStairs" and (TargetMarkerX_stored == nil or TargetMarkerX_stored == nil) then
				if automatic_marshaller_requested then
					reference_heading = retained_parking_position_heading_backup
				end
				if TargetMarkerX_backup ~= nil then
					reference_x = TargetMarkerX_backup
					reference_z = TargetMarkerZ_backup
					print("[Ground Equipment " .. version_text_SGES .. "] Drawing a Marshaller object was made with a backup location. " .. object_name)
				else
					reference_x = sges_gs_plane_x[0] + 15 -- dumb
					reference_z = sges_gs_plane_z[0] + 15 -- dumb
					print("[Ground Equipment " .. version_text_SGES .. "] ERROR : drawing a marshaller object is affected by a missing TargetMarkerZ_stored value.")
					print("[Ground Equipment " .. version_text_SGES .. "] Drawing a Marshaller object was made with a temporary unrelated value to avoid a crash.")
					SGES_is_available_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/SGES_is_available.wav") -- -- sound number 2
					set_sound_gain(SGES_is_available_sound, 0.55)
					play_sound(SGES_is_available_sound)
					SGES_is_available_sound = nil
				end
			end

			if object_name == "Arms" then
				if distance_to_sges_stand ~= nil then
					--~ --(1.4 * distance_to_sges_stand) -20 = 12
					--~ --32 = 1.4 * distance_to_sges_stand
					--~ --22,857 = distance_to_sges_stand
					reference_x = reference_x - (((1.4 * distance_to_sges_stand) -20)/22.857)*1.75
					-- lateral correction surprisingly :
					--~ reference_z = reference_z - (((1.4 * distance_to_sges_stand) -20)/22.857)/1.75
					--~ --reference_z = reference_z - (((1.4 * distance_to_sges_stand) -20)/22.857)
				end
			end

			if string.find(object_name,"Helicopter") then
				reference_heading = object_hdg_corr -- here, not a corr factor, but a permanent wind direction
				-- then reset to zero to avoid influence on object heading :
				object_hdg_corr = 0
				-- here this varuiable was only used ot carry the fixed wind direction
			end

			if string.find(object_name,"Submarine") then
				reference_heading = object_hdg_corr -- here, not a corr factor, but a permanent wind direction

				--but sometimes the sub needs to turn to avoid running aground --IAS24
				-- sub_turn is used to carry the information of the need of a turn. == 1 is we need to turn --IAS 24
				if sub_turn ~= nil and sub_turn ~= 0 and submarine_x ~= nil and submarine_z ~= nil and init_SGES_Sim_WindDir ~= nil then
					object_hdg_corr = sub_turn -- return object_hdg_corr to origin function in this case
					init_SGES_Sim_WindDir = init_SGES_Sim_WindDir + object_hdg_corr
					reference_heading = init_SGES_Sim_WindDir
					-- but the center of turn cannot anymore be the generating point (ie user coordinates)
					-- thus we replace the center of turn coordiante by the sub currents
					-- caution : placeToBeZ is used to check wetness !!
					reference_x = submarine_x
					reference_z = submarine_z
				else -- normal conditions
					-- here this variable was only used to carry the fixed wind direction
					-- store and fix the reference starting position
					reference_x = reference_x_sub -- reference_x_sub is initialized upon initial GUI sub request, once.
					reference_z = reference_z_sub
					-- then reset to zero to avoid influence on object heading :
					object_hdg_corr = 0
					--z_sub=z_sub+0.3 --dev
				end

			end

			-- ------------------ ----------------- -------
			coordinates_of_adjusted_ref_rampservice(reference_x, reference_z, placeToBeX, placeToBeZ, reference_heading)

			if IsXPlane12 and string.match(object_name,"XP12Carrier") and user_boat_lon ~= nil and user_boat_lat ~= nil then
				g_shifted_x,_,g_shifted_z = latlon_to_local(tonumber(user_boat_lat),tonumber(user_boat_lon),0)
				print("[Ground Equipment " .. version_text_SGES .. "] placing the boat on " .. g_shifted_x .. ", " .. g_shifted_z)
			end -- place the static carrier on world coordinates as required

			-- store the OGL coordinates of the submarine to allow landing on it. --IAS24
			if string.find(object_name,"Submarine") then
				submarine_x = g_shifted_x
				submarine_z = g_shifted_z
			end

			-- store the OGL coordinates to allow extinguising the fire
			if string.find(object_name,"FireSmoke") then
				wildfire_x = g_shifted_x
				wildfire_z = g_shifted_z
			end


			if string.find(object_name,"PRMHighPart") then
                PRM_1_show_only_once = false
			end

			--------------------------------------------------------

			objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,reference_heading+object_hdg_corr,nil,object_name)
			local 	changed = object_name .. "_chg"
			local  objpos_target_value_y = ground -- default value


			if string.match(object_name,"TargetSelfPushback")   then -- NOP draw_from_simulator_coordinates
				--~ print("[Ground Equipment " .. version_text_SGES .. "] placing the TargetSelfPushback on " .. g_shifted_x .. ", " .. g_shifted_z .. ", wetness is " .. wetness)
				--~ print("[Ground Equipment " .. version_text_SGES .. "] but our aircraft is located on coords " .. reference_x .. ", " .. reference_z)
				objpos_target_value_y = ground + 3.5
				objpos_value[0].y = objpos_target_value_y
				wetness = 0 -- always depict the pushback target
			end


            if object_name == "Cleaning" and string.find(Prefilled_CleaningTruckObject,"humvee") then
				objpos_target_value_y = ground +  1.1
				objpos_value[0].y = objpos_target_value_y
            elseif object_name == "Cleaning" and sges_military == 1 then
				--~ object_hdg_corr = object_hdg_corr - 90
				objpos_target_value_y = ground + milheight
				objpos_value[0].y = objpos_target_value_y
			end
            
			if object_name == "Helicopter" then

				if show_FireVehicle then
					objpos_target_value_y = ground + 30
					else
					objpos_target_value_y = ground + 23  --+ 20 is barely above the aircraft carrier deck
				end
				objpos_value[0].y = objpos_target_value_y
				if wetness == 1 then objpos_target_value_y = ground + 30 end
				objpos_value[0].pitch = pitch_hel
			end
			if object_name == "Helicopter1" then
				objpos_target_value_y = ground + 50
				objpos_value[0].y = objpos_target_value_y
				objpos_value[0].pitch = pitch_hel
			end


			if object_name == "heliDolly" then
				objpos_target_value_y = ground -0.55
				objpos_value[0].y = objpos_target_value_y
			end


			if object_name == "Submarine" then
				if math.abs(sges_gs_gnd_spd[0]) > 20 and (string.find(User_Custom_Prefilled_SubmarineObject,"Akula") or string.find(User_Custom_Prefilled_SubmarineObject,"Virginia") or string.find(User_Custom_Prefilled_SubmarineObject,"581")) then
					-- the submarine is diving with aircaft speed.
					-- we limit that to our sumarine to allow other moving objects
					objpos_target_value_y = ground - math.abs(sges_gs_gnd_spd[0]/20) - 0.8 + 1
				objpos_value[0].y = objpos_target_value_y
				else
					objpos_target_value_y = ground - 0.8
				objpos_value[0].y = objpos_target_value_y
				end
				--~ objpos_target_value_y = ground + 10 -- for DEV
			end
			if object_name == "CockpitLight" then -- the cockpit night ambiance light source is at the head altitude
				objpos_target_value_y = 	g_shifted_y + get("sim/graphics/view/pilots_head_y")
				objpos_value[0].y = objpos_target_value_y
				--objpos_value[0].pitch = get("sim/graphics/view/pilots_head_the") / 1.5
			end

			if object_name == "BeltLoader" and PLANE_ICAO == "B742" and SGES_Author == "Felis Leopard" and sges_military_default == 1 then
				objpos_target_value_y = ground - 2.6 -- (E4B modification)
				objpos_value[0].y = objpos_target_value_y
			end


			if object_name == "ULDLoaderplate" then
				objpos_target_value_y = ground + plate_vert - 3.77
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "ULDLoaderplateRear" and plate_vert_rear ~= nil then
				objpos_target_value_y = ground + plate_vert_rear - 3.77
				objpos_value[0].y = objpos_target_value_y
			end


			if object_name == "Baggage" or object_name == "Baggage1" or object_name == "Baggage6" or object_name == "Baggage7" or object_name == "BaggageRear" or object_name == "BaggageRear1" then -- common
				local baggage_type = "none"
				if BaggageObject ~= nil then baggage_type = BaggageObject
				elseif Prefilled_BeltLoaderObject == Prefilled_ULDLoaderObject   then baggage_type = "LD3" end

				if placeToBeX < 0 and not string.find(baggage_type,"LD") then -- takes only the forward bagage object, when the rear could be different - not that is really the case as of 2026 code
					objpos_value[0].pitch = 15
				elseif not string.find(baggage_type,"LD") then
					objpos_value[0].pitch = 1
				else
					objpos_value[0].pitch = 0
				end
			end
			if object_name == "Baggage" then -- specifics
				objpos_target_value_y = ground + baggage_vert
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "Baggage1" then
				objpos_target_value_y = ground + baggage_vert1 - 0.05
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "BaggageRear" then
				objpos_target_value_y = ground + baggage_vert6 - 0.05
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "BaggageRear1" then
				objpos_target_value_y = ground + baggage_vert7 - 0.05
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "Baggage2" and (Baggage2Object==XPlane_Ramp_Equipment_directory   .. "baggage_8f_6.obj" or Baggage2Object==XPlane_Ramp_Equipment_directory   .. "baggage_8f_2.obj") then
				objpos_target_value_y = ground - 0.6  -- compensate the height of the object above the ground in 3D geometry
				objpos_value[0].y = objpos_target_value_y
			elseif object_name == "Baggage3" or object_name == "Baggage4" then
				objpos_target_value_y = ground -0.05
				objpos_value[0].y = objpos_target_value_y
			end

			if object_name == "CargoULD" then
				objpos_target_value_y = ground + 3.68
				if ((string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) or CargoDeck_ULDLoaderObject == "low_variant") then
					objpos_target_value_y = ground + 1.82
				elseif string.find(Prefilled_CargoDeck_ULDLoaderObject,"cLoader.obj") and PLANE_ICAO == "B77L" then
					objpos_target_value_y = ground + 5.54
				elseif string.find(Prefilled_CargoDeck_ULDLoaderObject,"cLoader.obj") and height_value_cargo_uld_display ~= nil then
					objpos_target_value_y = ground + (5.7 * height_value_cargo_uld_display)
				elseif string.find(Prefilled_CargoDeck_ULDLoaderObject,"ContainerLoader.obj") and height_value_cargo_uld_display ~= nil then
					objpos_target_value_y = ground + (5.7 * height_value_cargo_uld_display)
				end
				objpos_value[0].y = objpos_target_value_y
			end


			--~ if object_name == "Chocks" and SGES_Author == "Gliding Kiwi" then
				--~ objpos_target_value_y = ground -0.035 -- we want a visual clue chocks are set but at the same time the orignial toliss chocks must be the sole visible
			if (object_name == "LeftChock" or object_name == "RightChock" ) and (SGES_Author == "Gliding Kiwi" or (AIRCRAFT_FILENAME == "AW109SP.acf" and PLANE_AUTHOR == "X-Trident")) then
				objpos_target_value_y = ground -2 --  the orignial toliss chocks must be the sole visible
				objpos_value[0].y = objpos_target_value_y
			end

			if object_name == "VDGSFixed" then
				objpos_target_value_y = ground - SGES_VDGS_object_geometry_factor
				objpos_value[0].y = objpos_target_value_y
			end



			------------------------------------------------
			-- apply the y target value.
			changed = false
			------------------------------------------------


			if object_name == "Arms" then
				print("arms z = " .. reference_z)
				if distance_to_sges_stand == nil then
					objpos_value[0].pitch = 0
					--~ --objpos_value[0].roll = 0
				else
					objpos_value[0].pitch = 0 -- TEMPO
					--~ --objpos_value[0].roll = distance_to_sges_stand / 2
				end
			end


			if (wetness == 0 and not string.match(object_name,"Ship") and not string.match(object_name,"XP12Carrier") and not string.find(object_name,"Submarine") ) or
			(wetness == 1 and (string.match(object_name,"Ship") or string.match(object_name,"XP12Carrier") or object_name == "AAR" or string.find(object_name,"Helicopter"))) or
			--~ ((wetness == 1 or sub_turn ~= 0) and string.find(object_name,"Submarine"))
			(wetness == 1 and string.find(object_name,"Submarine"))
			then
				XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)

				--~ if frame_counter_FPS_saver ~= nil and frame_counter_FPS_saver >= 99 and sub_turn ~= 0 then sub_turn = 0 end
			elseif not string.find(object_name,"Submarine") then
				print("[Ground Equipment " .. version_text_SGES .. "] Placing the part on scenery was prevented because terrain is water. That's desirable. (".. object_name .. ").")
			elseif string.find(object_name,"Submarine") then
				show_Submarine = false
				Submarine_chg = true
				sges_ship_cancelled_cause_land = true
				print("[Ground Equipment " .. version_text_SGES .. "] Tried to load a submarine or a surface vessel but there wasn't water ! I cancelled that action.")
			end
			objpos_value[0].roll = 0
			objpos_value[0].pitch = 0



			-- CLOSING ACTIONS --
			------------------------------------------------------------
			-- at the end to avoid interferences with objpos_addr
			if string.find(object_name,"Submarine") then --IAS24
				if frame_counter_FPS_saver == nil then frame_counter_FPS_saver = 9 end
				frame_counter_FPS_saver = frame_counter_FPS_saver + 1
				-- also probe ahead the terrain for water
				-- find the ahead coordinates where to probe :
				if frame_counter_FPS_saver >= 10 then
					-- on the left, probe port side
					--~ coordinates_of_adjusted_ref_rampservice(submarine_x, submarine_z, -100, 300, init_SGES_Sim_WindDir)
					coordinates_of_adjusted_ref_rampservice(submarine_x, submarine_z, 0, 600, init_SGES_Sim_WindDir)
					_,wetness_ahead = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
					if wetness_ahead == 0 then
						-- arm a turn :
						--~ sub_turn = 0.0075
						sub_turn = 0.5 -- I finally cancelled the fine tuned appraoch for more coarese attitude, but it's saving performance and my testing time aldo, I perform only one terrain check ahead instrad of port / starboard checks
						reference_x_sub = submarine_x --critical to update the initial submarine reference point to the new center of turn
						reference_z_sub = submarine_z --critical to update the initial submarine reference point to the new center of turn
						z_sub = 0 						 --critical to update the initial submarine reference point to the new center of turn
					end
						-- on the right, probe if the left probe return there is still sea head., Now check starboard.
					--~ if wetness_ahead == 1 then
						--~ coordinates_of_adjusted_ref_rampservice(submarine_x, submarine_z, 100, 300, init_SGES_Sim_WindDir)
						--~ _,wetness_ahead = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
						--~ if wetness_ahead == 0 then
							--~ -- arm a turn :
							--~ sub_turn = -0.0075
							--~ reference_x_sub = submarine_x --critical to update the initial submarine reference point to the new center of turn
							--~ reference_z_sub = submarine_z --critical to update the initial submarine reference point to the new center of turn
							--~ z_sub = 0 						 --critical to update the initial submarine reference point to the new center of turn
						--~ end
					--~ end
					-- fine tune the sub behaviour :
					if wetness_ahead == 0 then
						--print(sub_turn .. " " .. math.floor(init_SGES_Sim_WindDir)) --dev
						-- when approaching the coastline, test if the sub runs ashore
						coordinates_of_adjusted_ref_rampservice(submarine_x, submarine_z, 0, 60, init_SGES_Sim_WindDir)
						_,sub_bow_is_at_sea = probe_y(g_shifted_x, g_shifted_y, g_shifted_z)
						--if sub_bow_is_at_sea == 0 then sub_turn = sub_turn * 500 end --increase the turn, back to see FINE
						if sub_bow_is_at_sea == 0 then sub_turn = sub_turn * 10 end --increase the turn, back to see COARSE
					elseif sub_bow_is_at_sea ~= 1 then
						sub_bow_is_at_sea = 1
					end
					if wetness_ahead == 1 then
						sub_turn = 0
					end
					-- eats 10 FPS
					frame_counter_FPS_saver = 0
				end
			end --IAS24
			------------------------------------------------------------

			if string.match(object_name,"XP12Carrier") then
				return changed,g_shifted_x,g_shifted_z

			else
				return changed
			end
		elseif placeToBeZ == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a static object but couldn't, due to a missing z coordinate.")
		elseif placeToBeX == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a static object but couldn't, due to a missing x coordinate.")
		elseif object_name == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a static object but couldn't, due to a missing name.")
		elseif (object_name == "StopSign" or object_name == "Arms" or object_name == "MarshallerStairs") and TargetMarkerZ_stored == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a static object but couldn't (missing TargetMarkerZ_stored for " .. object_name .. ").")
		else
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a static object but couldn't (missing instance for " .. object_name .. ").")
		end

				--~ if object_name ~= nil and Instance ~= nil and placeToBeX ~= nil and placeToBeZ ~= nil and  TargetMarkerZ_stored ~= nil and TargetMarkerZ_stored ~= nil then
	end

	function draw_AAR_object(placeToBeX,placeToBeZ,object_hdg_corr,Instance,object_name)
		--print("[Ground Equipment " .. version_text_SGES .. "]  draw_static_object at " .. placeToBeX .. ", " .. placeToBeZ)
		if object_name ~= nil and Instance ~= nil and placeToBeX ~= nil and placeToBeZ ~= nil then
			SavedplaceToBeZ = placeToBeZ + 2 -- TEMPO
			SavedplaceToBeX = placeToBeX -- TEMPO

			-- airplane configuration
			local effective_refuel_range = 25
			local effective_vertical_range = 0 -- here it is a corrective parameter
			if sges_refuel_port_elev == nil then sges_refuel_port_elev = 0.8 end
			if math.abs(BeltLoaderFwdPosition) > 6 then effective_refuel_range = 40 effective_vertical_range = 5 end

			-- variable definitions
			local 	changed = object_name .. "_chg"
			if object_hdg_corr == nil then object_hdg_corr = 0 end
			local reference_x = sges_gs_plane_x[0]
			local reference_z = sges_gs_plane_z[0]
			if sges_framerate_period == nil then dataref("sges_framerate_period","sim/time/framerate_period") end
			sges_fps = 1/sges_framerate_period
			local reference_heading = sges_gs_plane_head[0]
			if delta_refuel_altitude == nil then delta_refuel_altitude = 60 end
			if delta_refuel_x == nil then delta_refuel_x = 60 end
			if delta_refuel_z == nil then delta_refuel_z = 60 end
			local number_of_frame_to_count = 200
			if config_helper then number_of_frame_to_count = 5 end
			if frame == nil then frame = 0 end
			-- counting the frames
			frame = frame + 1
			-- mesure the displacement in frames
			if frame == 1 then
				reference_x_frame1 = reference_x
				reference_z_frame1 = reference_z
				fps_frame1= 1/sges_framerate_period
				print("[Ground Equipment " .. version_text_SGES .. "] Saving aircraft position to display the tanker in the vicinity : frame 1 z=" .. reference_z_frame1)
			elseif reference_x_frame1 ~= nil and frame == number_of_frame_to_count then
				reference_x_frame2 = reference_x
				reference_z_frame2 = reference_z
				fps_frame2= 1/sges_framerate_period
				-- difference of displacement in time, an average :
				delta_RefuelerX_stored = (reference_x_frame2 - reference_x_frame1)/number_of_frame_to_count
				delta_RefuelerZ_stored = (reference_z_frame2 - reference_z_frame1)/number_of_frame_to_count
				init_fps = (fps_frame1 + fps_frame2) /2
				print("[Ground Equipment " .. version_text_SGES .. "] Saving aircraft position to display the tanker in the vicinity : frame 2 z=" .. reference_z_frame2)
				print("[Ground Equipment " .. version_text_SGES .. "] dX " .. delta_RefuelerX_stored .. "  dZ " .. delta_RefuelerZ_stored)
			end



			-- commanding the KC767 refueling lights ---------------------------
			if sges_plane19_nav_lights_on == nil then sges_plane19_nav_lights_on = dataref_table("sim/multiplayer/position/plane19_nav_lights_on","writable") end
			if sges_plane18_nav_lights_on == nil then sges_plane18_nav_lights_on = dataref_table("sim/multiplayer/position/plane18_nav_lights_on","writable") end
			if sges_plane17_nav_lights_on == nil then sges_plane17_nav_lights_on = dataref_table("sim/multiplayer/position/plane17_nav_lights_on","writable") end
			if delta_refuel_altitude <= 0.2 and delta_refuel_altitude >= -1.5 then -- connected
				-- ALTITUDE INDICATION
				sges_plane19_nav_lights_on[0] = 1
			elseif sges_plane19_nav_lights_on[0] == 1 then
				sges_plane19_nav_lights_on[0] = 0
			end
			if math.abs(delta_refuel_x) <= 100 and math.abs(delta_refuel_z) <= 100 then
				-- LATERAL OK INDICATION
				sges_plane17_nav_lights_on[0] = 1
			elseif sges_plane17_nav_lights_on[0] == 1 then
				sges_plane17_nav_lights_on[0] = 0
			end
			if delta_refuel_altitude > -2 and delta_refuel_altitude < 5 - effective_vertical_range and math.abs(delta_refuel_x) <= effective_refuel_range and math.abs(delta_refuel_z) <= effective_refuel_range and sges_tank_to_refuel > 0 then
				-- INSIDE REFUELING AREA OK INDICATION, ACTIVE REFUELING
				sges_plane18_nav_lights_on[0] = 1
			elseif sges_plane18_nav_lights_on[0] == 1 then
				sges_plane18_nav_lights_on[0] = 0
			end
			-- commanding the KC767 refueling lights ---------------------------
			-- using AI lights dataref, sorry for hijacking





			--drawing functions
			-- start to place the tanker only when the object displacement was already calculated
			if delta_RefuelerX_stored ~= nil and delta_RefuelerX_stored ~= nil then

				-- commanding the KC767 attitude, among it the lateral displacement
				if delta_refuel_altitude >= -3 then
					-- normal refueling attitude
					--~ placeToBeZ = placeToBeZ + 2 + math.abs(1 * delta_refuel_altitude)
					--~ object_hdg_corr = object_hdg_corr
					--~ reference_heading =  sges_gs_plane_head[0]
					if SplaceToBeX == nil then
						-- init.
						SplaceToBeX = placeToBeX
						Sreference_heading = reference_heading
					end
					if SplaceToBeX > placeToBeX and not captured_tanker then
						SplaceToBeX = SplaceToBeX - 0.1
					end -- tanker replacement

					-- ROLL (below tanker)
					if math.abs(SplaceToBeX - placeToBeX) > 10 and SGES_vvi_fpm_pilot[0] > -200 then
						if objpos_value[0].roll < 8 then objpos_value[0].roll = objpos_value[0].roll + 0.15 end
					else
						if objpos_value[0].roll < -0.5 then objpos_value[0].roll = objpos_value[0].roll + 0.15 end
						if objpos_value[0].roll > 0.5 then objpos_value[0].roll = objpos_value[0].roll - 0.15 end
					end --

				elseif delta_refuel_altitude < -60 and SGES_vvi_fpm_pilot[0] > 0 then -- end of emergency maneouver when user gets too high)
					--~ placeToBeZ = placeToBeZ + 2 + math.abs(2 * delta_refuel_altitude)
					if objpos_value[0].roll < -0.5 then objpos_value[0].roll = objpos_value[0].roll + 0.15 end
					if objpos_value[0].roll > 0.5 then objpos_value[0].roll = objpos_value[0].roll - 0.15 end
					SplaceToBeX = SplaceToBeX + 0   -- tanker emergency movement

				elseif delta_refuel_altitude < -10 and SGES_vvi_fpm_pilot[0] > 0 then -- end of emergency maneouver when user gets too high
					--~ placeToBeZ = placeToBeZ + 2 + math.abs(2 * delta_refuel_altitude)
					if objpos_value[0].roll < -5.5 then objpos_value[0].roll = objpos_value[0].roll + 0.15 end
					if objpos_value[0].roll > 5.5 then objpos_value[0].roll = objpos_value[0].roll - 0.15 end
					if not captured_tanker then SplaceToBeX = SplaceToBeX + 0.1 end   -- tanker emergency movement

				elseif math.abs(delta_refuel_x) <= 50 and math.abs(delta_refuel_z) <= 50 and SGES_vvi_fpm_pilot[0] > 0 then-- tanker emergency maneouver when user gets too high when he is below the tanker
					--~ placeToBeZ = placeToBeZ + 2 + math.abs(2 * delta_refuel_altitude)
					if objpos_value[0].roll > -25 then objpos_value[0].roll = objpos_value[0].roll - 0.15 end
					--~ object_hdg_corr = object_hdg_corr - 2
					--~ reference_heading =  sges_gs_plane_head[0] - 2
					if not captured_tanker then SplaceToBeX = SplaceToBeX + 0.4 end   -- tanker emergency movement
					saved_refuel_alt = saved_refuel_alt + 0.01 -- more is bad for display
					--~ print("emergency escape")

				else
					if objpos_value[0].roll < -0.5 then objpos_value[0].roll = objpos_value[0].roll + 0.15 end
					if objpos_value[0].roll > 0.5 then objpos_value[0].roll = objpos_value[0].roll - 0.15 end
					if SplaceToBeX > placeToBeX and not captured_tanker then
						SplaceToBeX = SplaceToBeX - 0.05
					end -- tanker replacement
				end

				if frame == number_of_frame_to_count then
					coordinates_of_adjusted_ref_rampservice(reference_x, reference_z, SplaceToBeX, SavedplaceToBeZ, Sreference_heading)
					-- SavedplaceToBeZ instead of placeToBeZ tuned above is to get a more constant pattern during developpement.
					-- I'll keep that in production
					tk_reference_x = g_shifted_x
					tk_reference_z = g_shifted_z
					captured_tanker = false
				elseif delta_refuel_altitude >= -2 and delta_refuel_altitude < 4 - effective_vertical_range and math.abs(delta_refuel_x) <= effective_refuel_range and math.abs(delta_refuel_z) <= effective_refuel_range and sges_tank_to_refuel > 0 and math.abs(SGES_vvi_fpm_pilot[0]) < 1000 and objpos_value[0].roll >= -0.5 and objpos_value[0].roll <= 0.5 then
					-- catching the contact position, an helper to maintain refueling position, when the refuleing is in the future.
					--SplaceToBeX = SplaceToBeX -- in this case, we annihilate all eventual variation
					coordinates_of_adjusted_ref_rampservice(reference_x, reference_z, SplaceToBeX, SavedplaceToBeZ, Sreference_heading)
					captured_tanker = true
					-- SavedplaceToBeZ instead of placeToBeZ tuned above is to get a more constant pattern during developpement.
					if math.abs(g_shifted_x-reference_x) < effective_refuel_range * 2 and math.abs(g_shifted_z-reference_z) < effective_refuel_range * 2 then -- damping
					-- going here without really being in position make than tanker jump in the air suddenly. We try to mitigate this by constraints :
					-- -math.abs(SGES_vvi_fpm_pilot[0]) < x
					-- -conditions to save the values if not too abberant
						tk_reference_x = g_shifted_x
						tk_reference_z = g_shifted_z
						--~ print(tk_reference_z .. " tk_reference_z saving ")
					else
						g_shifted_x = tk_reference_x + (delta_RefuelerX_stored * (init_fps / sges_fps))
						g_shifted_z = tk_reference_z + (delta_RefuelerZ_stored * (init_fps / sges_fps))
						--~ print(tk_reference_z .. " tk_reference_z saving rejected")
						tk_reference_x = g_shifted_x
						tk_reference_z = g_shifted_z
					end
					--~ tk_reference_x = tk_reference_x + (delta_RefuelerX_stored * (init_fps / sges_fps))
					--~ tk_reference_x = tk_reference_z + (delta_RefuelerZ_stored * (init_fps / sges_fps))

				else
					captured_tanker = false
					dampening_fps_factor = (init_fps / sges_fps)
					--~ print(dampening_fps_factor)
					g_shifted_x = tk_reference_x + (delta_RefuelerX_stored * (init_fps / sges_fps))
					g_shifted_z = tk_reference_z + (delta_RefuelerZ_stored * (init_fps / sges_fps))
					--~ print("ref x " .. reference_x .. " vs tk ref x " .. tk_reference_x .. "  ref z " .. reference_z .. " vs tk ref z " .. tk_reference_z)
					tk_reference_x = g_shifted_x
					tk_reference_z = g_shifted_z
					--~ coordinates_of_adjusted_ref_rampservice(tk_reference_x, tk_reference_z, SplaceToBeX, SavedplaceToBeZ, Sreference_heading)
				end
				objpos_addr, float_addr, _ = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,Sreference_heading+object_hdg_corr,nil,object_name)

				-- the altitude
				if saved_refuel_alt == nil then
					-- at first pop up of the plane, we save the values like the altitude
					objpos_value[0].y = sges_gs_plane_y[0] + sges_refuel_port_elev
					saved_refuel_alt = objpos_value[0].y
					saved_reference_heading = reference_heading
					print("[Ground Equipment " .. version_text_SGES .. "] Applying the aircraft position to display the tanker / 1st.")
					-- update that :
					fps_frame3= 1/sges_framerate_period
					init_fps = (fps_frame1 + fps_frame2 + fps_frame3) /3
				else -- after the first shifted position was obtained, we use that to increment to next position
					-- for every subsequent frames, use the stored value, eg altitude
					objpos_value[0].y = saved_refuel_alt
					Sreference_heading = saved_reference_heading
					delta_refuel_altitude =  saved_refuel_alt  - (sges_gs_plane_y[0] + sges_refuel_port_elev)
					delta_refuel_x = tk_reference_x - sges_gs_plane_x[0]
					delta_refuel_z = tk_reference_z - sges_gs_plane_z[0]
				end
				if saved_refuel_alt == nil then save_refuel_alt = sges_gs_plane_y[0] + sges_refuel_port_elev end
				-- pitch changes
				objpos_value[0].pitch = 5
				XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
			end


			-- commanding the KC767 active refueling ----------------------------
			if sges_tank_to_refuel > 0 and (not config_helper or PLANE_ICAO == "HAWK") then
				-- only sges_tank_to_refuel declared in the lua files for aircraft settings can allow refueling, with more than zero tank.
				if sges_tank_ == nil then sges_tank_ = dataref_table("sim/flightmodel/weight/m_fuel") end
				-- what are the maximums of each tank
				if sges_tank_ratios_ == nil then sges_tank_ratios_ = dataref_table("sim/aircraft/overflow/acf_tank_rat") end -- RATIO
				if sges_max_tanks == nil then sges_max_tanks = get("sim/aircraft/weight/acf_m_fuel_tot") end -- kg
				if max_for_tank == nil then
					local n=0
					max_for_tank = {}
					for n=0,sges_tank_to_refuel-1 do
						max_for_tank[n] = math.floor((sges_tank_ratios_[n] * sges_max_tanks) - 10) -- EACH TANK MAX in kilograms
						print("[Ground Equipment " .. version_text_SGES .. "]  Max fuel for each tank (" .. n+1 .. ") " .. math.floor(max_for_tank[n]) .. " kg")
					end
				end

				local i=0
				if delta_refuel_altitude > -3 and delta_refuel_altitude < 5 - effective_vertical_range and math.abs(delta_refuel_x) <= effective_refuel_range and math.abs(delta_refuel_z) <= effective_refuel_range then
					-- INSIDE REFUELING AREA OK
					-- refuel
					for i=0,sges_tank_to_refuel-1 do
						if max_for_tank[i] - 5 >= sges_tank_[i] and sges_tank_full_flag[i] == false then
							sges_tank_[i] = sges_tank_[i] + 2/sges_tank_to_refuel
							--~ print("refueling tank #" .. i+1 .. ".")
						elseif sges_tank_full_flag[i] == false then
							sges_tank_full_flag[i] = true
							print("[Ground Equipment " .. version_text_SGES .. "] Tank #" .. i+1 .. " is FULL.")
						end
					end
					--~ print("-- refueling " .. sges_tank_to_refuel .. " tanks --")
					if sges_tank_full_flag[0] and sges_tank_full_flag[1] and sges_tank_full_flag[2] and sges_tank_full_flag[3] and sges_tank_full_flag[4] and sges_tank_full_flag[5] and sges_tank_full_flag[6] and sges_tank_full_flag[7] and sges_tank_full_flag[8] then
						print("[Ground Equipment " .. version_text_SGES .. "] -- Finished refueling all " .. sges_tank_to_refuel .. " declared internal tanks --")
						sges_tank_to_refuel = 0 -- conclude the refueling.
						play_sound(AAR_Refueling_completed_sound)
					end
				end
			end

			--~ if math.abs(delta_refuel_x) > 2000 or math.abs(delta_refuel_z) > 2000 then
				--~ show_AAR = false
				--~ AAR_chg = true
				--~ changed = true
				--~ play_sound(AAR_Refueling_completed_sound)
			--~ else
				changed = false
			--~ end
			return changed
		end
	end
	-- documentation :
	-- draw_static_object(target X, target Z, object heading correction, object informatic name)
	-- X is controlling left / right axis
	-- Z is controllong forward / aft axis


	function draw_from_simulator_coordinates(sim_x,sim_z,h,Instance,object_name) -- only used for the auto mode
		if (automatic_marshaller_requested or string.match(object_name,"TargetSelfPushback")  or string.match(object_name,"Fireball") or string.match(object_name,"Target_destroyed")) and sim_x ~= nil and sim_z ~= nil and h ~= nil then
			ground,wetness = probe_y(sim_x, 0, sim_z)
			objpos_value[0].x = sim_x
			objpos_value[0].z = sim_z
			objpos_value[0].y = ground
			if string.match(object_name,"Fireball") then
				print("[Ground Equipment " .. version_text_SGES .. "] Fireball at " .. sim_x .. " ; " .. sim_z)
			end
			-- if we draw the arrow which points at the selelected parking stand, we will readuce its visibility when approaching the final marks
			if approaching_TargetMarker > 2 and string.match(object_name,"TargetMarker") then
				if not show_VDGS then
					objpos_value[0].y = ground - 2.5 -- burry partially the ramp marker
				else
					objpos_value[0].y = ground - 10 -- burry the ramp marker
				end
			end
			objpos_value[0].heading = h
			float_value[0] = 0
			float_addr = float_value
			objpos_addr = objpos_value
			--~ if string.match(object_name,"TargetSelfPushback")   then
				--~ print("[Ground Equipment " .. version_text_SGES .. "] placing the TargetSelfPushback on " .. sim_x .. ", " .. sim_z .. ", wetness is " .. wetness)
				--~ print("[Ground Equipment " .. version_text_SGES .. "] but our aircraft is located on coords " .. sges_gs_plane_x[0] .. ", " .. sges_gs_plane_z[0])
				--~ wetness = 0
				--~ objpos_value[0].y = ground + 3.5
			--~ end
			if wetness == 0 then XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr) end
			changed = object_name .. "_chg"
			changed = false
			return changed
		elseif object_name ~= nil then
			print("[Ground Equipment " .. version_text_SGES .. "] I couldn't draw_from_simulator_coordinates " .. object_name ..". Missing coordinate.")
		else
			print("[Ground Equipment " .. version_text_SGES .. "] I couldn't draw_from_simulator_coordinates. Missing coordinate.")
		end
	end

	--------------------------------------------------------------------------------


	--------------------------------------------------------------------------------

	dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Chocks_position.lua")
	Chocks_position_settle() --init

	--------------------------------------------------------------------------------


	--------------------------------------------------------------------------------


	function draw_FUEL()

		-- define final positions :
		if Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
			-- a refueling helicopter needs room to land !
			fuel_finalX = -23
			fuel_finalY = -8
		elseif show_Pump == false and (custom_fuel_finalX ~= nil and custom_fuel_finalY ~= nil) then
			fuel_finalX = custom_fuel_finalX
			fuel_finalY = custom_fuel_finalY

		elseif show_Pump and (custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalY ~= nil) then
			fuel_finalX = custom_fuel_pump_finalX
			fuel_finalY = custom_fuel_pump_finalY
		elseif BeltLoaderFwdPosition <= 5 then
			fuel_finalX = -14
			fuel_finalY = -5
		elseif BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
			fuel_finalX = -30
			fuel_finalY = 0
		else
			fuel_finalX = -20
			fuel_finalY = 2
		end

		aiming_fuel_turn = 27 -- degrees
		-- amend above definition for the very long fuel trucks after X-Plane 12.4.1
		if IsXPlane1241 and (Prefilled_FuelObject == XP1241_EuropeanFuelTruck_white or Prefilled_FuelObject == XP1241_EuropeanFuelTruck_blue or Prefilled_FuelObject == Dayonly_truck_tanker_01) then
			fuel_finalX = fuel_finalX - 1
			fuel_finalY = fuel_finalY - 5
			aiming_fuel_turn = 4
		end

		-- define initial positions
		if fuel_currentX == nil or fuel_currentY == nil then
			if Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
				fuel_StartX = fuel_finalX - 6
				fuel_StartY = fuel_finalY - 240
				groundPitch["Fuel"] = 15
			else
				fuel_StartX = fuel_finalX - 3
				fuel_StartY = fuel_finalY - 40
				groundPitch["Fuel"] = 0
			end
			fuel_currentX = fuel_StartX
			fuel_currentY = fuel_StartY
			fuel_heading = sges_gs_plane_head[0]
		end



		if  Prefilled_FuelObject == XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" and fuel_currentY < fuel_StartY + 5  then
			-- hide objects in the way when fuel hydrant truck is used :
			if show_Pump and (custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalY ~= nil) then
				if custom_fuel_pump_finalX > 2 and custom_fuel_pump_finalX < 20 then -- left hand side
					StairsXPJ2_chg,StairsXPJ2_instance[0],rampserviceref302 = common_unload("StairsXPJ",StairsXPJ2_instance[0],rampserviceref302)
					StairsXPJ2_chg,StairsXPJ2_instance[1],rampserviceref303 = common_unload("StairsXPJ",StairsXPJ2_instance[1],rampserviceref303)
					People3_chg,People3_instance[0],rampserviceref75 = common_unload("People3",People3_instance[0],rampserviceref75)
					Cleaning_chg,Cleaning_instance[0],rampserviceref4 = common_unload("Cleaning",Cleaning_instance[0],rampserviceref4)
					_,Cleaning_instance[1],rampserviceref4L = common_unload("CleaningLight",Cleaning_instance[1],rampserviceref4L)
				elseif custom_fuel_pump_finalX < -2 and custom_fuel_pump_finalX > -11 then-- right hand side
					RearBeltLoader_chg,BeltLoader_instance[2],rampservicerefRBL =  common_unload("RearBeltLoader",BeltLoader_instance[2],rampservicerefRBL)
					Catering_chg,Catering_instance[0],rampserviceref8 = common_unload("Catering",Catering_instance[0],rampserviceref8)
					Catering_chg,Catering_instance[1],rampserviceref8h = common_unload("CateringHighPart",Catering_instance[1],rampserviceref8h)
					Catering_chg,Catering_instance[2],rampserviceref8hE = common_unload("CateringElevator",Catering_instance[2],rampserviceref8hE)
				end
				if custom_fuel_pump_finalX < -2 and custom_fuel_pump_finalX > -15 then-- right hand side
					Baggage_chg,Baggage_instance[2],rampservicerefBaggage3 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
					Baggage_chg,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
				end
			end
		end

		if fuel_currentX < fuel_finalX and fuel_currentY < fuel_finalY  then
			-- slow down as required
			if fuel_currentY < fuel_finalY - 30 and Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj" and objpos_value[0].pitch > 10 then
				groundPitch["Fuel"] =  groundPitch["Fuel"] - 0.035
			elseif fuel_currentY > fuel_finalY - 15 and Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj" and objpos_value[0].pitch > 0 then
				groundPitch["Fuel"] =  groundPitch["Fuel"] - 0.035
			end

			if fuel_currentY < fuel_finalY - 9 then
				fuel_dX= 0.000
				fuel_dY = 0.06
				fuel_heading = sges_gs_plane_head[0]

				-- force again to remove stuff that could have appear in the mean time ue to the timing of the animations :
				if Prefilled_FuelObject == XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" and custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalX < -2 and custom_fuel_pump_finalX > -15 then-- right hand side
					Baggage_chg,Baggage_instance[2],rampservicerefBaggage3 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
					Baggage_chg,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
				end

			elseif fuel_currentY < fuel_finalY - 8.6 then
				fuel_dX= 0.000
				fuel_dY = 0.05
				fuel_heading = sges_gs_plane_head[0]
			elseif fuel_currentY < fuel_finalY - 8.3 then
				fuel_dX= 0.000
				fuel_dY = 0.04
				fuel_heading = sges_gs_plane_head[0]

				-- force again to remove stuff that could have appear in the mean time ue to the timing of the animations :
				if Prefilled_FuelObject == XPlane_Ramp_Equipment_directory   .. "../Dynamic_Vehicles/fuelHydDisp_truck.obj" and custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalX < -2 and custom_fuel_pump_finalX > -15 then-- right hand side
					Baggage_chg,Baggage_instance[2],rampservicerefBaggage3 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
					Baggage_chg,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
				end

			elseif fuel_currentY < fuel_finalY - 7.9 then
				fuel_dX= 0.000
				fuel_dY = 0.03
				fuel_heading = sges_gs_plane_head[0]
			elseif fuel_currentY < fuel_finalY - 5 then
				-- renable the vehicles which were on the way :
				if show_Pump and (custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalY ~= nil) then
					StairsXPJ2_0_show_only_once = true
					StairsXPJ2_1_show_only_once = true
					Catering_chg = true
					StairsXPJ2_chg = true
					Cleaning_chg = true
				end
			elseif fuel_currentY < fuel_finalY - 3 then
				fuel_dX= 0.000
				fuel_dY = 0.02
				fuel_heading = sges_gs_plane_head[0]

			elseif fuel_currentY >= fuel_finalY - 3 and show_Pump and custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalX < -2 then
				-- movement of fuel hydrant dispenser on the right hand side, turning right slightly
				if fuel_currentY >= fuel_finalY - 3 and fuel_heading < sges_gs_plane_head[0] + 9 then
					-- variation to object position at each frame
					fuel_dX = -0.002
					fuel_dY = 0.01
					fuel_heading = fuel_heading + 0.1
				elseif fuel_currentY >= fuel_finalY - 3 and fuel_heading > sges_gs_plane_head[0] + 11 then -- SAFETY
					-- variation to object position at each frame
					fuel_dX = 0.0005
					fuel_dY = 0.01
					fuel_heading = fuel_heading - 0.1
				elseif fuel_currentY >= fuel_finalY - 3 then
					fuel_dX = -0.001
					fuel_dY = 0.005
					fuel_heading = fuel_heading
				end
				Fuel_heading_correcting_factor = 10
			elseif fuel_currentY >= fuel_finalY - 3 then
				-- movement of fuel cistern truck, turning left
				if groundPitch["Fuel"] >= 0.1 then -- safety PATCH
					groundPitch["Fuel"] =  groundPitch["Fuel"] - 0.1
					if groundPitch["Fuel"] < 0.5  then print("[Ground Equipment " .. version_text_SGES .. "] Correcting fuel pitch to zero " .. math.floor(groundPitch["Fuel"])) end
				end

				if fuel_currentY >= fuel_finalY - 3 and fuel_heading > sges_gs_plane_head[0] - aiming_fuel_turn then
					-- variation to object position at each frame
					fuel_dX = 0.002
					fuel_dY = 0.01
					if aiming_fuel_turn ~= 27 then
						fuel_heading = fuel_heading - 0.1
					else
						fuel_heading = fuel_heading - 0.2
					end
				elseif fuel_currentY >= fuel_finalY - 3 and fuel_heading < sges_gs_plane_head[0] - 30 then -- SAFETY
					-- variation to object position at each frame
					fuel_dX = -0.0005
					fuel_dY = 0.01
					fuel_heading = fuel_heading + 0.2
				elseif fuel_currentY >= fuel_finalY - 3 then
					fuel_heading = fuel_heading
					if aiming_fuel_turn ~= 27 then
						fuel_dX = 0.0007
						fuel_dY = 0.01
					else
						fuel_dX = 0.002
						fuel_dY = 0.005
					end
				end
				Fuel_heading_correcting_factor = -1 * aiming_fuel_turn
			end
			if FuelTruck_is_deer then -- a deer is far faster than a fuel truck
				fuel_dY= fuel_dY + 0.15
			end
			fuel_currentX = fuel_currentX + fuel_dX
			fuel_currentY = fuel_currentY + fuel_dY

			-- MIRROR
			if SGES_mirror == 1 then
				fuel_currentX = -1 * fuel_finalX + 2
				fuel_currentY = fuel_finalY + 2
				Fuel_heading_correcting_factor = 17
				fuel_heading = sges_gs_plane_head[0] + 17
			end

			--print("[Ground Equipment " .. version_text_SGES .. "]  Fuel has reached " .. fuel_currentX .. " going to " .. fuel_finalX)
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], fuel_currentX, fuel_currentY, sges_gs_plane_head[0] )
			--~ if sges_military == 1 then objpos_value[0].heading = objpos_value[0].heading  + 180 end

			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			--objpos_value[0].y = acft_y + 1.5 * milheight
			objpos_value[0].y = acft_y
			if Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
				objpos_value[0].y = acft_y + math.abs(fuel_currentY - fuel_finalY)
			end
			objpos_value[0].heading = fuel_heading
			if XTrident_Chinook_Directory ~= nil then
				if XTrident_Chinook_Directory ~= nil and Prefilled_FuelObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/misc/M978.obj" then -- PATCH
					objpos_value[0].heading = objpos_value[0].heading  + 180
					objpos_value[0].y = acft_y + 1.5 * 1.1 -- I have fixed the milheight to be able to mix departing x-trident and non-x-trident assets
				end
			end

			if Clairmarais_Aerodrome_directory ~= nil and Prefilled_FuelObject_option1 ==   Clairmarais_Aerodrome_directory   .. "Vehicles/FuelTruck.obj" then
				objpos_value[0].heading = objpos_value[0].heading + 180
			end

			objpos_value[0].pitch = groundPitch["Fuel"]
			float_value[0] = 0
			float_addr = float_value
			objpos_addr = objpos_value
			--print(objpos_value[0].pitch .. " <-------------- fuel pitch 2")
			if wetness == 0 then XPLM.XPLMInstanceSetPosition(FUEL_instance[0], objpos_addr, float_addr) end   -- FUEL truck
			if wetness == 0 and FUEL_instance[1] ~= nil then XPLM.XPLMInstanceSetPosition(FUEL_instance[1], objpos_addr, float_addr) end   -- FUEL truck
		else
			-- renable the other vehicles which were on the way :
			if show_Pump and (custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalY ~= nil) then
				Catering_chg = true
				RearBeltLoader_chg = true
				People3_chg = true
				Baggage_chg = true
			end
			if Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
				groundPitch["Fuel"] =  0
				objpos_value[0].pitch = 0 --safety to be adopted on takeoff
			end
			FUEL_chg = false               -- indicate that the possible change in ramp/gate has been processed
			print("[Ground Equipment " .. version_text_SGES .. "]  Fuel truck has reached final position " .. fuel_currentX .. " , " .. fuel_currentY)
			--print("draw_rampservice -- preparing fuel truck done")
			-- store final position to start disappearance later
			FuelFinalX = fuel_currentX
			FuelFinalY = fuel_currentY

			-- When the fuel truck animation is used to display wildlife instead of a fuel truck :
			if FuelTruck_is_deer then
				show_FUEL = false
				FUEL_chg = true
				print("[Ground Equipment " .. version_text_SGES .. "]  The curious deer has reached its observation point and starts running away again.")
			else
				print("[Ground Equipment " .. version_text_SGES .. "]  Fuel truck has reached final position " .. fuel_currentX .. " , " .. fuel_currentY)
			end

		end

	end




	function draw_Bus()
		-- Object with datarefs dependencies now
		local hdg_dev = 0
		--if sges_military_default == 1 then hdg_dev = -90 end

		-- define final positions :
		-- -------------------------------
		-- Make that locals !
			--~ local finalX = 18
			--~ local finalY = 0.8*math.abs(targetDoorZ)
			--~ local dX = 0.333
			--~ local dY = 0.333
			--~ local StartX = 38
			--~ local StartY = finalY - 40
		-- -------------------------------
		if BeltLoaderFwdPosition >= 19 then
			-- B747, A340
			finalX = 29
			finalY = 0.8*math.abs(targetDoorZ)
		elseif BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
			finalX = 25
			finalY = 1*math.abs(targetDoorZ)
        elseif PLANE_ICAO == "AT76"  then -- ATR 72-600
			finalX = 15
			finalY = -12 -- boarding at the rear
		elseif string.match(PLANE_ICAO,"AT4") or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)") then -- ATR42 and ATR 72 rear boarding door
			finalX = 16
			finalY = -8 -- boarding at the rear
		elseif math.abs(BeltLoaderFwdPosition) < 4.5 then -- general aviation, helicopters :
			finalX = 16
			finalY = -3
			--~ print("[Ground Equipment " .. version_text_SGES .. "]  Passengers vehicle for small airplans has a final position of  " .. finalX .. " , " .. finalY .. ".")
		else -- general case :
			finalX = 18
			finalY = 0.8*math.abs(targetDoorZ)
		end
		if boarding_from_the_terminal then
			finalX = 40
			finalY = 50
		end

		if protect_the_aircraft then finalY = 0 end -- avoid moved-away airstairs

		-- define initial positions
		if currentXbus == nil or currentYbus == nil then
			StartX = 38
			StartY = finalY - 40
			if BeltLoaderFwdPosition >= 19 then
				-- B748, A330, A340
				StartX = 45
			end
			if protect_the_aircraft then StartX = StartX + 3 end -- avoid moved-away airstairs
			if debugging_passengers then
				StartX = finalX -- debugging conditiond for passengers
				StartY = finalY -- debugging conditiond for passengers
			end
			if boarding_from_the_terminal then
				StartX = finalX + 0.2 -- force to draw
				StartY = finalY - 0.2 -- force to draw
				print("[Ground Equipment " .. version_text_SGES .. "] BOARDING FROM THE TERMINAL")
			end
			currentXbus = StartX
			currentYbus = StartY
			currentH = 24
			print("[Ground Equipment " .. version_text_SGES .. "] Bus starts from " .. currentXbus)
		end
		if currentXbus > finalX and currentYbus < finalY  then

			if IsPassengerPlane == 0 then  -- when is an ULD AAD train, be slow
				currentH = 24
				if IsPassengerPlane == 0 then
					dX= 0.009
					dY = 0.020
				end
			else -- when a bus
				-- slow down as required
				if currentXbus < finalX + 0.5 or currentYbus > finalY - 0.5 then
					-- variation to object position at each frame
					dX= 0.0035
					dY = 0.007
				elseif currentH > 21 and currentXbus < finalX + 4 then
					currentH = currentH - 0.04
					--~ print("turning bus")
					if dX > 0.0035 then dX= dX - 0.00025 end
					if dY > 0.007 then dY = dY - 0.0005 end
				elseif currentXbus >= finalX + 5.5 then
					dX= 0.030
					dY = 0.066
				end
			end
			currentXbus = currentXbus - dX
			currentYbus = currentYbus + dY

			-- MIRROR
			if SGES_mirror == 1 then
				currentXbus = -1 * finalX - 2
				currentYbus = finalY + 3
				hdg_dev = - 5
			end


			if Clairmarais_Aerodrome_directory ~= nil and Prefilled_BusObject ==   Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" then
				hdg_dev = hdg_dev + 180
			end

			-- escape when not really a Bus
			--if IsPassengerPlane == 0 then currentX = finalX currentY = finalY end -- dont bother
			if UseXplaneDefaultObject == true then currentXbus = finalX currentYbus = finalY end -- dont bother
			--~ print("Draw me at " .. currentXbus .. " for " .. finalX .. " with dX = " .. dX)
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], currentXbus, currentYbus, sges_gs_plane_head[0] )

			--if XTrident_Chinook_Directory ~= nil then
				if XTrident_Chinook_Directory ~= nil and Prefilled_BusObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" then
					objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,sges_gs_plane_head[0]+hdg_dev+currentH,nil,"military_Bus")
				else
					objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,sges_gs_plane_head[0]+hdg_dev+currentH,nil,"Bus")
				end
			--end


			if wetness == 0 then XPLM.XPLMInstanceSetPosition(Bus_instance[0], objpos_addr, float_addr)  end  -- Bus UTG
			if wetness == 0 and Bus_instance[1] ~= nil then
				XPLM.XPLMInstanceSetPosition(Bus_instance[1], objpos_addr, float_addr)
			end  -- Bus night lighting after  XP12.1.4

		else
			Bus_chg = false               -- indicate that the possible change in ramp/gate has been processed
			print("[Ground Equipment " .. version_text_SGES .. "]  Bus has reached final position " .. currentXbus .. " , " .. currentYbus)
			if show_StairsXPJ and IsPassengerPlane == 1 then
				if math.abs(BeltLoaderFwdPosition) > 5 then
					if not protect_the_aircraft then  show_Pax = true end
					-- upon bus arrival, enable the passengers automatically, but only for the bigger aircraft.
					-- 		and only when the aircraft is not protected in ZSAR with airstairs away enough.
					-- only offer passengers manually on small aircraft
				end
				Pax_chg = true -- that triggers walking_direction_changed_armed = true which is bad first time, lets change the unload-passengers funciton to arme the reversal only when pax are seen on the scenery !
				terminate_passenger_action = false
				BeltLoader_chg = true -- required for the baggage correct deboarding animation transition
				baggage_pass = 0
			end

			--~ if show_StairsXPJ and IsPassengerPlane == 1 and SGES_total_flight_time_sec < 3600 then
				--~ walking_direction = "boarding"
			--~ elseif show_StairsXPJ and IsPassengerPlane == 1 and SGES_total_flight_time_sec >= 3600 then
				--~ walking_direction = "deboarding" -- deboarding animation !
			--~ end

			-- allow animated baggage
			if IsXPlane1211 and IsPassengerPlane == 0 then
					baggage5_show_only_once = true  -- anti crash too many callback
					show_CargoULD = true
					CargoULD_chg = true
					print("[Ground Equipment " .. version_text_SGES .. "]  Isn't a passenger plane : the arrival of the ULD train unlocked the Cargo ULD once.")
			end
			-- store final position to start passenger deplacement
			BusFinalX = currentXbus
			BusFinalY = currentYbus
		end

	end




	Mashaller_available = false


	function draw_FM()
		--if sges_gs_gnd_spd[0] < 60 then
		  --print("draw_rampservice -- preparing altitude done " .. objpos_value[0].y)
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
				-- attempt at slowing the FM
			if parameter_TM == nil then
				parameter_TM = 49
				if PLANE_ICAO == "A346" then parameter_TM = 70
				elseif PLANE_ICAO == "B742" or PLANE_ICAO == "B744" or PLANE_ICAO == "B748" then parameter_TM = 62 end
			end
			if approaching_TargetMarker == 2 and parameter_TM > 35 then
				parameter_TM = parameter_TM-0.07 -- progressively slowing
				--print(parameter_TM)
			end
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], -0.03 * sges_nosewheel[0], parameter_TM + 1.25 * sges_gs_gnd_spd[0] - 0.15 * math.abs(sges_nosewheel[0]), sges_gs_plane_head[0] )


			local identity = nil
			if XTrident_Chinook_Directory ~= nil then
				if XTrident_Chinook_Directory ~= nil and Prefilled_FMObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" then identity = "military_FM" else identity = nil end
			end
			if Clairmarais_Aerodrome_directory ~= nil and Prefilled_FMObject == Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" then identity = "Clairmarais"	end

			if sges_gs_gnd_spd[0] < 5 then
				objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,sges_gs_plane_head[0] + (0.55 * sges_nosewheel[0])*(0.2*sges_gs_gnd_spd[0]),nil,identity)
			else
				objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,sges_gs_plane_head[0]+ (0.55 * sges_nosewheel[0]),nil,identity)
			end
			-- save a copy for objects attached to the follow me car :
			if approaching_TargetMarker <= 2 or automatic_marshaller_requested then
				follow_me_x = objpos_value[0].x
				follow_me_z = objpos_value[0].z
				follow_me_y = objpos_value[0].y
				follow_me_h = objpos_value[0].heading
			end
			-- also save a copy for the target marker :
			TargetMarkerX = objpos_value[0].x
			TargetMarkerZ = objpos_value[0].z
			TargetMarkerH = objpos_value[0].heading
			TargetMarkerY = objpos_value[0].y
			if wetness == 0 then
				XPLM.XPLMInstanceSetPosition(FM_instance[0], objpos_addr, float_addr)    -- FM truck
				Mashaller_available = true
				--XPLMSpeakString("RELATIVE HDG " .. math.floor(360-l_heading) ..  " ABSOLUTE HDG " ..  math.floor(sges_gs_plane_head[0]-l_heading) .. "  DeltaAltitude = " .. math.floor((sges_gs_plane_y[0]-acft_y)*10)/10 .. " DISTANCE " .. math.floor(l_dist) .. " ")
			else
				show_FM = false
				--XPLMSpeakString("not on dry terrain")
			end
	end

	--------------------------------------------------------------------------------
	--										ULD or BELT LOADERS
	--------------------------------------------------------------------------------




	function draw_Cart()


		-- Now dynamic objects
		heading_correcting_factor = 0



	   -- POSITIVE LEFT < x > NEGATIVE RIGHT
		-- POSITIVE FWD < z > NEGATIVE AFT
		-- define final positions :
		Cart_finalX = -2.3*(targetDoorX + 6.6)
		Cart_finalY = BeltLoaderFwdPosition+10

		--if the PRM boarding truck is displayed, we have to avoid a collision and fall back the final position
		if show_PRM then
			Cart_finalX = -2.8*(targetDoorX + 6.6)
			Cart_finalY = BeltLoaderFwdPosition + 7
		end


		if BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then
			Cart_finalX = -(targetDoorX + 16)
			Cart_finalY = BeltLoaderFwdPosition+2
		elseif PLANE_ICAO == "A306" then
			Cart_finalX = -(targetDoorX + 16)
			Cart_finalY = BeltLoaderFwdPosition+2
		end

		-- regional & turboprops
		if PLANE_ICAO == "SF34" or string.match(PLANE_ICAO,"DH8A") or PLANE_ICAO == "DH8D" or PLANE_ICAO == "DH8C" or string.match(PLANE_ICAO,"CRJ") or ((string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and string.match(SGES_Author,"Marko")) then
			Cart_finalX = -(targetDoorX + 16.7)
			Cart_finalY = 1.5*BeltLoaderFwdPosition
			heading_correcting_factor = heading_correcting_factor + 180
		elseif string.match(PLANE_ICAO,"AT4") or (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)") then -- ATR42 and ATR 72 forward cargo hold on the left
			--~ finalX = 8
			--~ finalY = BeltLoaderFwdPosition + 4
			Cart_finalX = -14
			Cart_finalY = -12
			heading_correcting_factor = heading_correcting_factor + 180
		elseif PLANE_ICAO == "QX" or PLANE_ICAO == "AMF" or PLANE_ICAO == "SW4" then
			Cart_finalX = -(targetDoorX+12)
			Cart_finalY = 1.5*BeltLoaderFwdPosition
			heading_correcting_factor = heading_correcting_factor + 180
		elseif PLANE_ICAO == "ASB" then -- Breguet Deux ponts
			Cart_finalX = -(targetDoorX+14)
			Cart_finalY = 0.6*BeltLoaderFwdPosition
			heading_correcting_factor = heading_correcting_factor + 180
		elseif plane_has_cargo_hold_on_the_left_hand_side then
			Cart_finalX = -(targetDoorX + 16.7)
			Cart_finalY = 1.5*BeltLoaderFwdPosition
			heading_correcting_factor = heading_correcting_factor + 180
		end

		if string.match(PLANE_ICAO,"B46") or PLANE_ICAO == "RJ70" or PLANE_ICAO == "RJ85" or PLANE_ICAO == "RJ1H" then
			Cart_finalX = -2*(targetDoorX + 6.6)
			Cart_finalY = -2
			-- test :
			--~ Cart_finalX = -2.3*(targetDoorX + 6.6)
			--~ Cart_finalY = BeltLoaderFwdPosition+10
		end
		if string.match(PLANE_ICAO,"GLF") then
			Cart_finalX = -2*(targetDoorX + 6.6)
			Cart_finalY = -2
		end

		-- canoe ?
		if wetness == 1 and CartObject == Prefilled_CanoeObject then -- Canoe
			Cart_finalX = -0.7*(targetDoorX + 6.6)
			Cart_finalY = BeltLoaderFwdPosition+10
		end



		if Cart_currentX == nil or Cart_currentY == nil then

			if  heading_correcting_factor == 180 then
				Cart_StartX = Cart_finalX - 0.4
				Cart_StartY = Cart_finalY - 0.2
			else
				Cart_StartX = Cart_finalX - 1.2
				Cart_StartY = Cart_finalY - 10
			end
			Cart_currentX = Cart_StartX
			Cart_currentY = Cart_StartY
			--print("[Ground Equipment " .. version_text_SGES .. "]  BeltLoader starts from " .. currentX)
		end
		if Cart_currentX < Cart_finalX and Cart_currentY < Cart_finalY  then
			-- when not on right side
			if  heading_correcting_factor == 180 then
				Cart_dX= 0.0015 * 2
				Cart_dY = -0.01 * 2
			else
				Cart_dX= 0.0015 * 2
				Cart_dY = 0.01 * 2
			end
			Cart_currentX = Cart_currentX + Cart_dX
			Cart_currentY = Cart_currentY + Cart_dY

			--print("[Ground Equipment " .. version_text_SGES .. "]  Cart has reached " .. Cart_currentX .. " going to " .. Cart_finalX)
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], Cart_currentX, Cart_currentY, sges_gs_plane_head[0] + heading_correcting_factor )
			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			--~ if BeltLoaderFwdPosition >= ULDthresholdx or string.find(CartObject,"Dolly") then -- cargo dolly
				--~ objpos_value[0].heading = sges_gs_plane_head[0] +170
				--~ if  heading_correcting_factor == 180  then
					--~ objpos_value[0].heading = sges_gs_plane_head[0] +190
				--~ end
				-- had to be changed, since the new baggage cart are 180° reversed
			--~ else
				objpos_value[0].heading = sges_gs_plane_head[0] -10
				if  heading_correcting_factor == 180  then
					objpos_value[0].heading = sges_gs_plane_head[0] +10
				end
			--~ end
			-- ok, but when using default object, the laminar object is in the opposite direction :
			if  string.find(CartObject,"leg_lugg_train_str") or string.find(CartObject,"Lugg_Train_Str") or string.find(CartObject,"Dolly") then objpos_value[0].heading = objpos_value[0].heading + 180 end -- and is XP12 ?

			if CartObject == Prefilled_CanoeObject then -- Canoe
				objpos_value[0].heading = objpos_value[0].heading - 90
			end

			if Clairmarais_Aerodrome_directory ~= nil and CartObject ==   Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" then
				objpos_value[0].heading = objpos_value[0].heading + 180
			end
            
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			objpos_value[0].pitch = 0
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = acft_y
		   -- if PLANE_ICAO == "A3ST" then objpos_value[0].y = acft_y + 3 end -- Prefilled_CartObject = AIRCRAFT_PATH   .. "objects/Ground/Cargo_Heli.obj"
		  --print("draw_rampservice -- preparing altitude done " .. objpos_value[0].y)
			objpos_addr = objpos_value



			if wetness == 0  and (BeltLoaderFwdPosition > 2 or (string.match(PLANE_ICAO,"B46") or string.match(PLANE_ICAO,"RJ") or string.match(AIRCRAFT_PATH,"146") )) then
				XPLM.XPLMInstanceSetPosition(BeltLoader_instance[1], objpos_addr, float_addr)
			end  -- baggage cart
			if wetness == 1 and CartObject == Prefilled_CanoeObject then -- Canoe
				XPLM.XPLMInstanceSetPosition(BeltLoader_instance[1], objpos_addr, float_addr)
			elseif wetness == 1 and CartObject ~= Prefilled_CanoeObject then -- Canoe
				CartObject = Prefilled_CanoeObject -- correct the object to be a raft
				show_Cart = false
				Cart_chg = true
			end

		else
			Cart_chg = false               -- indicate that the possible change in ramp/gate has been processed
			print("[Ground Equipment " .. version_text_SGES .. "]  Baggage cart has reached final position " .. Cart_currentX .. " " .. Cart_currentY)
			-- store final position to start passenger deplacement
			CartFinalX = Cart_currentX
			if  heading_correcting_factor == 180 then CartFinalX = -Cart_currentX end
			CartFinalY = Cart_currentY
			if  heading_correcting_factor == 180 then CartFinalY = -Cart_currentY end
			CartFinalHDG = objpos_value[0].heading
			Cart_heading_correcting_factor = heading_correcting_factor
			-- allow animated baggage
			if IsXPlane12 and show_BeltLoader and baggage_x  ~= nil then
					baggage_show_only_once = true  -- anti crash too many callback
					baggage1_show_only_once = true  -- anti crash too many callback
					baggage2_show_only_once = true  -- anti crash too many callback
					baggage3_show_only_once = true  -- anti crash too many callback
					baggage4_show_only_once = true  -- anti crash too many callback
					show_Baggage = true
					Baggage_chg = true
			end
			if IsXPlane12 and show_RearBeltLoader and baggage_x6  ~= nil then
					baggageRear_show_only_once = true  -- anti crash too many callback
					baggageRear1_show_only_once = true  -- anti crash too many callback
					show_Baggage = true
					Baggage_chg = true
			end
			Cones_chg = true
		end

	end
	-- get value (float)
	--~ function getvalue(dataRef_ptr)
	  --~ if dataRef_ptr ~= nil then
		--~ return XPLM.XPLMGetDataf(dataRef_ptr)
	  --~ end
	  --~ return nil
	--~ end


	function Common_draw_departing_vehicles(Initial_X,Initial_Z,Instance,object_name,refrce,heading_correcting_factor)

		-- This is restricted to the passenger bus because I have seen interactions when several vehicles are authorized to share the function.
		-- I'll work on that without pressure.

		if heading_correcting_factor == nil then heading_correcting_factor = 0 end
		if heading_corr[object_name] == nil then heading_corr[object_name] = heading_correcting_factor end
		--heading_corr[object_name] = heading_correcting_factor

		if current_X[object_name] == nil and current_Z[object_name] == nil then
			current_X[object_name] = Initial_X
			current_Z[object_name] = Initial_Z
			object_name_t[object_name] = object_name
			if object_name_t[object_name] ~= nil and heading_corr[object_name] ~= nil and current_X[object_name] ~= nil and current_Z[object_name] ~= nil then
				print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name .. " starting again from " .. current_X[object_name] .. " and " .. current_Z[object_name] .. " with a heading correction to the airplane nose of ".. heading_corr[object_name] .. "°.")
			end
		end


		if object_name_t[object_name] ~= nil and Instance ~= nil and refrce ~= nil and current_X[object_name] ~= nil and current_Z[object_name] ~= nil then
			--if current_heading == nil then current_heading = sges_gs_plane_head[0] end
			local changed = object_name .. "_chg"
			if XTrident_Chinook_Directory ~= nil then
				if object_name_t[object_name] == "FUEL" and XTrident_Chinook_Directory ~= nil and Prefilled_FuelObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/misc/M978.obj"  then
					heading_corr[object_name] = 180
				end
			end
			if object_name_t[object_name] == "FUEL" and Clairmarais_Aerodrome_directory ~= nil and Prefilled_FuelObject_option1 ==   Clairmarais_Aerodrome_directory   .. "Vehicles/FuelTruck.obj" then
				heading_corr[object_name] = 180
			end
			if object_name_t[object_name] == "Bus" and Clairmarais_Aerodrome_directory ~= nil and Prefilled_BusObject ==   Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" then
				heading_corr[object_name] = 180
			end
			if object_name_t[object_name] == "Cart" and Clairmarais_Aerodrome_directory ~= nil and CartObject ==   Clairmarais_Aerodrome_directory   .. "Vehicles/Truck.obj" then
				heading_corr[object_name] = 180
			end
		   -- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
			-- define final positions :
			obj_finalZ = Initial_Z + 25
			if object_name_t[object_name] == "PB" or object_name_t[object_name] == "Pushback" or object_name_t[object_name] == "GenericDriver"  then
			--~ if object_name_t[object_name] == "PB" then -- the tractor will then kill the associated objects
				if BeltLoaderFwdPosition > 9 then obj_finalZ = Initial_Z + 20 else obj_finalZ = Initial_Z + 8 end -- IAS24, extetend a little bit the backward movement for bigger planes
				if BeltLoaderFwdPosition > 16 then obj_finalZ = Initial_Z + 25 end -- IAS24, extetend a little bit the backward movement for bigger planes
			end
			if object_name_t[object_name] == "FUEL" and Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
				obj_finalZ = Initial_Z + 400
			elseif object_name_t[object_name] == "FUEL" and FuelTruck_is_deer then
				obj_finalZ = Initial_Z + 400
			end

			if current_Z[object_name] < obj_finalZ then
				if object_name_t[object_name] ~= "Hydrant" and current_Z[object_name] <= obj_finalZ - 0.5 then
					-- smooth departing angle toward zero, but not for special movements like the fuel hydrant cart
					 heading_corr[object_name] = heading_corr[object_name] / 1.01
				end
				dZ_depart[object_name] = 0.03
				--~ print("bing+")
				if math.abs(heading_corr[object_name]) > 1 then dZ_depart[object_name] = 0.01 end
				if current_Z[object_name] > obj_finalZ - 3 and math.abs(heading_corr[object_name]) > 1 then dZ_depart[object_name] = 0.005 end

				if 		current_Z[object_name] > obj_finalZ - 0.2 then dZ_depart[object_name] = 0.003
				elseif 	current_Z[object_name] > obj_finalZ - 0.5 then dZ_depart[object_name] = 0.004 end


				if object_name_t[object_name] == "FUEL" or object_name_t[object_name] == "FUELKIT" then

					if heading_corr[object_name] <= 0.2 then --starting is minus 27 (regular fuel truck)
						heading_corr[object_name] = heading_corr[object_name] + 0.2 -- added 16-7-23
					elseif current_Z[object_name] > obj_finalZ - 0.6 then --kept on 16-7-23
						heading_corr[object_name] = heading_corr[object_name] + 0.2
					end

					if object_name_t[object_name] == "FUEL" and FuelTruck_is_deer then -- a deer is far faster than a fuel truck
						current_Z[object_name]= current_Z[object_name] + 0.25
					end

				end

				if object_name_t[object_name] == "Hydrant" then


					if current_X[object_name]  < -2 and heading_corr[object_name] <= 28 then
						-- increase right turn
						heading_corr[object_name] = heading_corr[object_name] + 0.1 -- added 16-7-23
						-- on the left side, no need, the heading is alreading aircraft hdg - 28
					elseif current_Z[object_name] > obj_finalZ - 0.6 then --kept on 16-7-23
						heading_corr[object_name] = heading_corr[object_name] + 0.5
					end
				end

				if 		current_Z[object_name] > obj_finalZ - 0.6 and (object_name_t[object_name] == "Bus" or object_name_t[object_name] == "BusLight") and Prefilled_BusObject ~= Prefilled_BusObject_doublet then heading_corr[object_name] = heading_corr[object_name] - 0.1 end
				-- the pushback will turn toward where it came from :  -- IAS24 start
				if 		current_Z[object_name] > obj_finalZ - 0.4 and (object_name_t[object_name] == "PB" or  object_name_t[object_name] == "GenericDriver")     and SPB_orientation ~= nil and  SPB_orientation < 0 then heading_corr[object_name] = heading_corr[object_name] + 0.4
				elseif 		current_Z[object_name] > obj_finalZ - 0.4 and (object_name_t[object_name] == "PB" or  object_name_t[object_name] == "GenericDriver") and SPB_orientation ~= nil and  SPB_orientation > 0 then heading_corr[object_name] = heading_corr[object_name] - 0.4
				elseif 		current_Z[object_name] > obj_finalZ - 0.4 and (object_name_t[object_name] == "PB" or  object_name_t[object_name] == "GenericDriver") then -- when not a preplanned pushback
					--~ math.randomseed(os.time()) -- done in the GUI to avoid having it multiple times here.
					--~ randomView = math.random()
					if randomView > 0.3 and randomView <= 0.8 then
						heading_corr[object_name] = heading_corr[object_name] + 0.4
					else
						heading_corr[object_name] = heading_corr[object_name] - 0.4
					end
				end  -- IAS24 end

				--print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name .. " has reached X = " .. current_X[object_name] .. "  and Z = " .. current_Z[object_name] .. " going to Z = " .. obj_finalZ)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], current_X[object_name], current_Z[object_name], sges_gs_plane_head[0] )

				objpos_value[0].x = g_shifted_x
				objpos_value[0].z = g_shifted_z
				objpos_value[0].heading = sges_gs_plane_head[0] + heading_corr[object_name]

				if object_name_t[object_name] == "PB" and Prefilled_PushBack1Object == SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/Pushback/Tractor.obj"   then
					objpos_value[0].heading = objpos_value[0].heading + 180
				end
				if object_name_t[object_name] == "PB" and (Prefilled_PushBack1Object == Prefilled_Mil_Van or Prefilled_PushBack1Object == Prefilled_CleaningTruckObject or Prefilled_PushBack1Object == Native_PushBack_Tug) then
					objpos_value[0].heading = objpos_value[0].heading + 180
				end


				groundAlt[object_name],wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				-- X-Trident escapments, those objects are buried into the ground.
				if XTrident_Chinook_Directory ~= nil then
					if object_name_t[object_name] == "FUEL" and XTrident_Chinook_Directory ~= nil and Prefilled_FuelObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/misc/M978.obj" then
						groundAlt[object_name] = groundAlt[object_name] + 1.5 * 1.1 -- I have fixed the milheight to be able to mix departing x-trident anf non-x-trident assets
					end
					if object_name_t[object_name] == "Bus" and XTrident_Chinook_Directory ~= nil and Prefilled_BusObject == SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj" then
						groundAlt[object_name] = groundAlt[object_name] + 1.1
					end
				end
				if object_name_t[object_name] == "GenericDriver" then
					groundAlt[object_name] = groundAlt[object_name] + 0.4
					--~ objpos_value[0].heading = objpos_value[0].heading + 15
				end
				if object_name_t[object_name] == "Pushback" then --Pushback bar leveled
					groundAlt[object_name] = groundAlt[object_name] - 0.23
					groundPitch[object_name] = 7
					if IsXPlane1209 then
						groundAlt[object_name] = groundAlt[object_name] - 0.18
						groundPitch[object_name] = 8
					end

					if (FFSTS_777v2_Directory ~= nil and (PLANE_ICAO ~= "B77L" or PLANE_ICAO ~= "B772" or PLANE_ICAO ~= "B773" or PLANE_ICAO ~= "B77W") and string.find(SGES_Author,"FlightFactor") or Prefilled_PushBackObject == SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/Pushback/Supertug.obj") then
						groundPitch[object_name] = 0
						if ground ~= nil then groundAlt[object_name] = ground end
					end
				else
					groundPitch[object_name] = 0
				end

				-- SH 60 fuel truck is gaining altitude slowly
				if object_name_t[object_name] == "FUEL" and Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj"	then
					--objpos_value[0].y = objpos_value[0].y + 0.01
					objpos_value[0].y = groundAlt[object_name]  + (math.abs(current_Z[object_name] - Initial_Z) /1)
					if groundPitch[object_name]  > -6 then groundPitch[object_name]  = groundPitch[object_name]  - 0.1 end
				else
					objpos_value[0].y = groundAlt[object_name] -- on ground
				end
				objpos_value[0].pitch = groundPitch[object_name]
				---------------------------------------------------------------
				if object_name_t[object_name] == "Cart" and CartObject == Prefilled_CanoeObject then -- Canoe
					objpos_value[0].heading = objpos_value[0].heading - 90
				end
				if object_name_t[object_name] == "Cart" and	IsXPlane12 and
					(CartObject == 			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str2.obj" -- baggage cart XP12
					or
					CartObject ==			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str3.obj" -- baggage cart
					or
					CartObject ==			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str4.obj" -- baggage cart
					or
					CartObject ==			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str5.obj" -- baggage cart
					or
					CartObject ==			XPlane_Ramp_Equipment_directory   .. "leg_lugg_train_str1.obj") -- baggage cart
					then
					objpos_value[0].heading = objpos_value[0].heading + 180
				end

				if object_name_t[object_name] == "Cart" and CartObject ~= Prefilled_CanoeObject and current_X[object_name] > 0 then
					-- when the baggage cart is on the left hand side, remove the cones bevore rolling on it.
					_,Cones_instance[1],rampserviceref3 = common_unload("Cones",Cones_instance[1],rampserviceref3)
					-- some configuration (rear left hand side cargo hold) are incompatible with crossing pax in front of the departing luggage train.
					if PLANE_ICAO == "SF34" or PLANE_ICAO == "DH8D" or PLANE_ICAO == "DH8C"  or string.match(PLANE_ICAO,"DH8A") or string.match(PLANE_ICAO,"CRJ") or ((string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and string.match(SGES_Author,"Marko")) or plane_has_cargo_hold_on_the_left_hand_side then
						unload_Passengers() -- hide temporarily the passengers (but also invert the boarding and deboarding).
						walking_direction_changed_armed = false -- important, without that, on reappearence the walking direction will be inverted and we don't want that in this context
					end
				end
				---------------------------------------------------------------

				float_value[0] = 0
				float_addr = float_value

				--groundAltCarriermod
				if wetness == 1 and math.abs(sges_gs_plane_y[0]-acft_y) > 5 and (object_name_t[object_name] == "PB" or object_name_t[object_name] == "Pushback" or object_name_t[object_name] == "GenericDriver")  then
					objpos_value[0].y = sges_gs_plane_y[0] + ref_to_default  + SGES_Vertical_position_gear_strut_extended[0]  - SGES_strut_compression[0] - 0.05 -- all is in meters
				end
				objpos_addr = objpos_value
				XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
				-- increment
				if heading_corr[object_name] >= 20 and object_name_t[object_name] == "Hydrant" then -- fuel hydrant dispenser (right)
					dX_depart[object_name] = - 0.009
					dZ_depart[object_name] = 0.015
				elseif heading_corr[object_name] <= -20 and object_name_t[object_name] == "Hydrant" then -- fuel hydrant dispenser (left)
					dX_depart[object_name] =  0.009
					dZ_depart[object_name] = 0.015
					--~ print(dX_depart[object_name] .. "< dX   HDG corr > " .. heading_corr[object_name])
				elseif  not object_name_t[object_name] == "PB" or not object_name_t[object_name] == "Pushback" or not object_name_t[object_name] == "GenericDriver" then
					dX_depart[object_name] = 0
				end
				if dX_depart[object_name] == nil then dX_depart[object_name] = 0 end
				current_X[object_name] = current_X[object_name] + dX_depart[object_name]
				current_Z[object_name] = current_Z[object_name] + dZ_depart[object_name]

				return true,Instance,refrce,Initial_X,Initial_Z
			else
				if object_name_t[object_name] == "Hydrant" and hide_temporarily_cart then
					-- renable vehicles which were on the way :
					if current_X[object_name] < -2 then -- if on the starboard side :
						show_Cart = true
						Cart_chg = true
						print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name_t[object_name] .. " : renabling starboard side services which where on the way.")
					elseif current_X[object_name] > 2 then
						show_Bus = true
						Bus_chg = true
						walking_direction_changed_armed = false
						--~ show_Pax = true -- will be auto if stairs deployed
						--~ Pax_chg = true
						print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name_t[object_name] .. " : renabling port side services which were on the way.")
					end
				end
				--
				changed = false               -- indicate that the possible change in ramp/gate has been processed
				print("[Ground Equipment " .. version_text_SGES .. "]  " .. object_name_t[object_name] .. " has reached final position before disappearance. Bye bye !")
				--
				if object_name_t[object_name] == "FUEL" and FuelTruck_is_deer then FuelTruck_is_deer = false end
				-- send the vehicle to Common_unload :
				changed,Instance,refrce = common_unload(object_name_t[object_name],Instance,refrce)
				current_X[object_name] = nil -- important
				current_Z[object_name] = nil -- important
				heading_corr[object_name] = nil -- important
				Initial_X = nil -- important
				Initial_Z = nil -- important
				if object_name_t[object_name] == "Cart" and CartObject ~= Prefilled_CanoeObject then
					Cones_chg = true
					if PLANE_ICAO == "SF34" or PLANE_ICAO == "DH8D" or PLANE_ICAO == "DH8C"  or string.match(PLANE_ICAO,"DH8A") or string.match(PLANE_ICAO,"CRJ") or string.match(PLANE_ICAO,"GLF") or ((string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and string.match(SGES_Author,"Marko")) or plane_has_cargo_hold_on_the_left_hand_side then
						Pax_chg = true -- to avoid collision of the cart with moving passengers, we had to hide them. Make them reappear now.
					end
				end


				return changed,Instance,refrce,Initial_X,Initial_Z
			end
		end
	end



	--------------------------------------------------------------------------------
	--										STAIRS
	--------------------------------------------------------------------------------


	--forbid_only_once_the_stairs_to_appear = false
	function react_to_door_dataref()
		--~ Marci353 said :
		--~ I was wondering, would it be possible to move the stairs in binding with a value of a dataref? I did not find yet the solution in SGES script.
		--~ I mean I fly FF B767, where the left front door dataref is "1-sim/anim/doors/FL/anim ". When its value is 0, the door is closed. When it begins to open (animated), the value starts to increase from 0 to 0.999996, then it is fully open. Top close and open I use the EFB's menu in the cockpit.

		-- ALGO FOR THIS IS :
		-- 1) watch my declared dataref in the ACFT SGES Conf file
		-- 2) if the value is a open door, then show the forward stairs but only if it is not already in place.
		if dataref_to_open_the_door ~= nil and index_to_open_the_door ~= nil and not string.match(PLANE_ICAO, "B73") then -- don't go more forward if stairs already in place

			-- find the dataref
			if PaxDoor1Left == nil and XPLMFindDataRef(dataref_to_open_the_door) ~= nil then
					dataref("PaxDoor1Left",dataref_to_open_the_door,"writable",index_to_open_the_door)
			end

			if PaxDoor1Left ~= nil and PaxDoor1Left == target_to_open_the_door  and show_StairsXPJ == false then
				-- then show the forward stairs (and apply consequent actions)
				show_StairsXPJ = true
				StairsXPJ_chg = true
				forbid_only_once_the_stairs_to_appear = true

				if IsPassengerPlane == 0 then
					show_ULDLoader = true
					ULDLoader_chg = true
				end
				show_BeltLoader = true
				if PLANE_ICAO == "A3ST" then show_BeltLoader = false end
				BeltLoader_chg = true
				show_Cart = true
				Cart_chg = true
				show_Cones = true
				Cones_chg = true
				-- if the door is closed by the user, remove the stairs
			elseif PaxDoor1Left ~= nil and PaxDoor1Left ~= target_to_open_the_door and show_StairsXPJ then
				show_StairsXPJ2 = false
				StairsXPJ2_chg = true
				show_StairsXPJ = false
				StairsXPJ_chg = true
				--forbid_only_once_the_stairs_to_appear = false
				show_ULDLoader = false
				ULDLoader_chg = true
				show_BeltLoader = false
				BeltLoader_chg = true
				show_Cart = false
				Cart_chg = true
				show_Cones = false
				Cones_chg = true
			end
		end
	end

	stair_height = 5

	function draw_StairsXPJ()
		--[[

			the higher part of the front airstair

		--]]

		heading_factor = 180
		vertical_position = vertical_door_position - 2.82 + targetDoorH_alternate
		lateral_deviation = targetDoorX+deltaDoorX + 3.6 + targetDoorX_alternate

		if SGES_stairs_type == "Boarding_without_stairs" then --patch
			vertical_position = vertical_door_position - 3.65 + targetDoorH_alternate
			lateral_deviation = targetDoorX+deltaDoorX + 0.99 + targetDoorX_alternate
		end

		if protect_the_aircraft then lateral_deviation = lateral_deviation + 7.5 + 4 end

		-- targetDoorX_alternate is normally zero and is only different than zero if set manually by user in GUI
		--~ if targetDoorX == 0 then -- Warn
				--~ print("[Ground Equipment " .. version_text_SGES .. "] The longitudinal location of the stairs is NOT set in the aircraft file .acf.")
		--~ end
		StairHigherPartX_stairIII = lateral_deviation
		if SGES_stairs_type == "New_Normal" then
			longitudinal_position = -targetDoorZ+0.12
		else
			longitudinal_position = -targetDoorZ+0.25
		end

		longitudinal_position_higher_part = longitudinal_position + targetDoorZ_alternate
		coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], lateral_deviation, longitudinal_position_higher_part, sges_gs_plane_head[0])
		stair_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
		targetDoorAltitude = sges_gs_plane_y[0] + vertical_position -- OK fot ToLiss
		stair_height = targetDoorAltitude - stair_y

		objpos_value[0].x = g_shifted_x
		objpos_value[0].z = g_shifted_z
		objpos_value[0].heading = sges_gs_plane_head[0] - 88 + heading_factor
		float_value[0] = 0
		float_addr = float_value
		--print("[Ground Equipment " .. version_text_SGES .. "] TARGET DOOR ALTITUDE IS ".. targetDoorAltitude .. " and deltaDoorX = " .. deltaDoorX .. "  sges_gs_plane_y[0] : " .. sges_gs_plane_y[0] .. "\n\n")
		objpos_value[0].y = targetDoorAltitude
		objpos_addr = objpos_value

		if wetness == 0  then XPLM.XPLMInstanceSetPosition(StairsXPJ_instance[0], objpos_addr, float_addr) end

		--[[

			the lower part of the front airstair

		--]]
		-- now, the base of the stairs
		--~ print("targetDoorAltitude = " .. targetDoorAltitude)
		--~ print("stair_y = " .. stair_y)
		--~ print("sges_gs_plane_y[0] = " .. sges_gs_plane_y[0])
		--~ print("stair_height = targetDoorAltitude - stair_y = " .. stair_height)
		if SGES_stairs_type == "New_Normal" then
			delta_base = 1.8 * stair_height + 9.39
			if protect_the_aircraft then delta_base = delta_base + 7.5 + 4 end
		elseif SGES_stairs_type == "Boarding_without_stairs" then
			delta_base = 0.5 * stair_height + 8
		else

			if string.match(AIRCRAFT_PATH,"146") and string.match(AIRCRAFT_PATH,"E1") then
				delta_base = 3.8
			else
				--delta_base = 4.5 --made dynamic may 2023
				delta_base = lateral_deviation - 3.5 + (0.2 * vertical_position)
			end
		end

		--if stair_height < 0 then delta_base = 15 end
		-- second run once DeltaDoorX has ben obtained
		coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], delta_base, longitudinal_position + targetDoorZ_alternate, sges_gs_plane_head[0]-0.35)
		acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
		objpos_value[0].x = g_shifted_x
		objpos_value[0].z = g_shifted_z
		objpos_value[0].heading = sges_gs_plane_head[0] - 88 + heading_factor
		--objpos_value[0].heading = sges_gs_plane_head[0] - 85 + heading_factor
		--if PLANE_ICAO == "CONC" then objpos_value[0].heading = sges_gs_plane_head[0] - 90 + heading_factor end
		float_value[0] = 0
		float_addr = float_value
		objpos_value[0].y = acft_y
		objpos_addr = objpos_value
		if wetness == 0 then XPLM.XPLMInstanceSetPosition(StairsXPJ_instance[1], objpos_addr, float_addr)   end
		------------------
		StairsXPJ_chg = false               -- indicate that the possible change in ramp/gate has been processed
		-- store position for passenger deplacement
		local locStairFinalY = longitudinal_position - 0.15 + targetDoorZ_alternate
		local locStairFinalH = targetDoorAltitude + targetDoorH_alternate
        local locStairFinalX = delta_base + 5.7 + targetDoorX_alternate
		if SGES_stairs_type == "New_Normal" then
			locStairFinalX = delta_base + 5.7 + targetDoorX_alternate
		elseif SGES_stairs_type == "Boarding_without_stairs" then
			locStairFinalX = delta_base + 3 + targetDoorX_alternate
		else -- if the stair is the small variant, we start the climb closer to the aircraft
			locStairFinalX = delta_base + 4.65 + targetDoorX_alternate
		end
		local locInitialPaxHeight = stair_y + targetDoorH_alternate
		--  targetDoor(H|Z|X)_alternate is often zero
		--~ DualBoard = true
		--~ BoardStairsXPJ2 = false

		-- store position for passenger deplacement change
		StairFinalY_stairIII = locStairFinalY
		StairFinalH_stairIII = locStairFinalH
		StairFinalX_stairIII = locStairFinalX
		InitialPaxHeight_stairIII = locInitialPaxHeight
	end

	function draw_StairsXPJ2()

		heading_factor = 180
		vertical_position2 = vertical_door_position2 - 2.82
		lateral_deviation2 = targetDoorX+deltaDoorX2 + 3.55

		if SGES_stairs_type == "Boarding_without_stairs" then --patch
			vertical_position2 = vertical_door_position2 - 3.65
			lateral_deviation2 = targetDoorX+deltaDoorX2 + 0.99
		end


		if protect_the_aircraft then lateral_deviation2 = lateral_deviation2 + 7.5 + 7 end

		StairHigherPartX_stairIV = lateral_deviation2

		if SecondStairsFwdPosition ~= -30 then
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], lateral_deviation2, SecondStairsFwdPosition, sges_gs_plane_head[0] + sges_gs_plane_head_correction2 )
			stair_y = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			targetDoorAltitude2 = sges_gs_plane_y[0] + vertical_position2 -- OK fot ToLiss

			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			objpos_value[0].heading = sges_gs_plane_head[0] + sges_gs_plane_head_correction2 - 90 + heading_factor
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = targetDoorAltitude2
			objpos_addr = objpos_value
			XPLM.XPLMInstanceSetPosition(StairsXPJ2_instance[0], objpos_addr, float_addr)

			-- now, the base of the stairs
			stair_height = targetDoorAltitude2 - stair_y

			delta_base2 = 1.8 * stair_height + 9.39
			if protect_the_aircraft then delta_base2 = delta_base2 + 7.5 + 7 end
			if SGES_stairs_type == "Boarding_without_stairs" then
				delta_base2 = 0.5 * stair_height + 8
			end
			-- second run once DeltaDoorX has ben obtauned
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], delta_base2 , SecondStairsFwdPosition, sges_gs_plane_head[0] + sges_gs_plane_head_correction2 )
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			objpos_value[0].heading = sges_gs_plane_head[0] + sges_gs_plane_head_correction2 - 90 + heading_factor
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = acft_y
			objpos_addr = objpos_value
			if wetness == 0 then XPLM.XPLMInstanceSetPosition(StairsXPJ2_instance[1], objpos_addr, float_addr)   end
			------------------
			StairsXPJ2_chg = false               -- indicate that the possible change in ramp/gate has been processed

			-- store position for passenger deplacement change
			StairFinalY_stairIV = SecondStairsFwdPosition - 0.15
			StairFinalH_stairIV = targetDoorAltitude2
			if SGES_stairs_type == "New_Normal" then
				StairFinalX_stairIV = delta_base2 + 5.7
			elseif SGES_stairs_type == "Boarding_without_stairs" then
				StairFinalX_stairIV = delta_base2 + 3
			else

				StairFinalX_stairIV = delta_base2 + 4.65
			end
			InitialPaxHeight_stairIV = stair_y
		end
	end

	function draw_StairsXPJ3()
		if SGES_stairs_type ~= "Boarding_without_stairs" and SecondStairsFwdPosition ~= -30 then

			local vertical_position3 = vertical_position
			local lateral_deviation3 = lateral_deviation

			--~ if protect_the_aircraft then lateral_deviation3 = lateral_deviation + 7.5 end

			if vertical_position == nil then -- happens when a jetway is connected and the front stairs has therefore not be initiliazed, so we use values directly here.
				vertical_position3 = vertical_door_position - 2.82 + targetDoorH_alternate
				lateral_deviation3 = targetDoorX+deltaDoorX + 3.6 + targetDoorX_alternate
			end
			if sign3 == nil then sign3 = 1 end
			if heading_factor3 == nil then heading_factor3 = 180 end
				--~ height_factor3 = 0
				--~ longitudinal_factor3 = 0
				--~ lateral_factor3 = 0

			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], sign3 * (lateral_deviation3+lateral_factor3), longitudinal_factor3, sges_gs_plane_head[0] + sges_gs_plane_head_correction3 )
			stair_y = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)

			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			objpos_value[0].heading = sges_gs_plane_head[0] + sges_gs_plane_head_correction3 - 90 + heading_factor3
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = sges_gs_plane_y[0] + (vertical_position3 + height_factor3) -- OK fot ToLiss
			objpos_addr = objpos_value
			XPLM.XPLMInstanceSetPosition(StairsXPJ3_instance[0], objpos_addr, float_addr)

			-- second run once DeltaDoorX has ben obtained
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], sign3 * (1.8 * (objpos_value[0].y  - stair_y) + 9.39 +lateral_factor3), longitudinal_factor3, sges_gs_plane_head[0] + sges_gs_plane_head_correction3 )
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			objpos_value[0].heading = sges_gs_plane_head[0] + sges_gs_plane_head_correction3 - 90 + heading_factor3
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = acft_y
			objpos_addr = objpos_value
			if wetness == 0 then XPLM.XPLMInstanceSetPosition(StairsXPJ3_instance[1], objpos_addr, float_addr)   end
			------------------
			StairsXPJ3_chg = false               -- indicate that the possible change in ramp/gate has been processed
		end
	end
	--------------------------------------------------------------------------------
    target_aspect_ratio = 0
    target_altitude = 0
    target_distance = 0

	function draw_FireVehicle()
		--if (sges_gs_gnd_spd[0] > 1 and sges_gs_gnd_spd[0] < 120) or (sges_gs_gnd_spd[0] < -1 and sges_gs_gnd_spd[0] > -20) then
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = acft_y
			objpos_value[0].pitch = 0
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
			if show_FireVehicleAhead == false and show_Watersalute == false and show_Pelicandrome == false then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 5, -50 - 0.60 * sges_gs_gnd_spd[0] - 0.15 * math.abs(sges_nosewheel[0]), sges_gs_plane_head[0] )
				objpos_value[0].heading = sges_gs_plane_head[0] - 0.6 * sges_nosewheel[0] -- reverse since it's behind
				if Clairmarais_Aerodrome_directory ~= nil and Prefilled_FireObject ==  Clairmarais_Aerodrome_directory   .. "Vehicles/Truck_Ambulance.obj" then objpos_value[0].heading = objpos_value[0].heading + 180	end
			elseif show_FireVehicleAhead == false and show_Watersalute then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 40, 90, sges_gs_plane_head[0] )
				objpos_value[0].heading = sges_gs_plane_head[0] + 90
			elseif show_FireVehicleAhead == false  and show_Pelicandrome then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 14.80, 8, sges_gs_plane_head[0] )
				objpos_value[0].heading = sges_gs_plane_head[0] - 22
			else
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 0, DistanceToCrashSite, sges_gs_plane_head[0] )
				objpos_value[0].heading = sges_gs_plane_head[0] + 7
			end
			objpos_value[0].x = g_shifted_x
			objpos_value[0].z = g_shifted_z
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			float_value[0] = 0
			float_addr = float_value
			objpos_value[0].y = acft_y
			objpos_addr = objpos_value

			-- save for oral announcements
			target_x = g_shifted_x -- has to be dynamic
			target_y = acft_y
			target_z = g_shifted_z -- has to be dynamic

		if wetness == 0 then
			XPLM.XPLMInstanceSetPosition(FireVehicle_instance[0], objpos_addr, float_addr)
			if FireVehicle_instance[1] ~= nil then XPLM.XPLMInstanceSetPosition(FireVehicle_instance[1], objpos_addr, float_addr) end
			if FireVehicle_instance[2] ~= nil then  -- RED Dog commander
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], -5, -60 - 0.50 * sges_gs_gnd_spd[0] - 0.05 * math.abs(sges_nosewheel[0]), sges_gs_plane_head[0] )
				if show_FireVehicleAhead == false  and show_Pelicandrome then
					coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 11, 18, sges_gs_plane_head[0] )
					objpos_value[0].heading = sges_gs_plane_head[0] + 12
				end
				objpos_value[0].x = g_shifted_x
				objpos_value[0].z = g_shifted_z
				objpos_value[0].y = acft_y
				objpos_addr = objpos_value
				XPLM.XPLMInstanceSetPosition(FireVehicle_instance[2], objpos_addr, float_addr)
			end
			if show_FireVehicleAhead == false and show_Pelicandrome and FireVehicle_instance[3] ~= nil then  -- Hose for Pelicandrome
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 13, 7, sges_gs_plane_head[0] )
				objpos_value[0].heading = sges_gs_plane_head[0] - 85
				objpos_value[0].x = g_shifted_x
				objpos_value[0].z = g_shifted_z
				objpos_value[0].y = acft_y
				objpos_addr = objpos_value
				XPLM.XPLMInstanceSetPosition(FireVehicle_instance[3], objpos_addr, float_addr)
			--~ elseif show_Pelicandrome == false and FireVehicle_instance[3] ~= nil then
				--~ _,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
			end
		else
			--show_FireVehicle = false
		end

		--end
		if show_FireVehicleAhead or show_Watersalute or show_Pelicandrome then
			FireVehicle_chg = false -- make that static if static EMS site ahead
		end

	end

    -- Positions of the 13 Force Vehicles around the aircraft
    -- X positive = aircraft left
    -- Z positive = aircraft forward

    function draw_Force()

        float_value[0] = 0
        float_addr = float_value

        local draw_force_distance = math.abs(BeltLoaderFwdPosition/5) + math.abs(sges_gs_gnd_spd[0])/50

        -- FORCE 1
        local x_corr = -18
        local z_corr = 10
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        objpos_value[0].pitch = 0.1 * math.abs(sges_EngineState[0])
        objpos_value[0].roll = -0.05 * math.abs(sges_EngineState[0])
        local force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[1], objpos_addr, float_addr)
        end
        objpos_value[0].pitch = 0
        objpos_value[0].roll = 0

        -- FORCE 2
        x_corr = -14
        z_corr = 17
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[2], objpos_addr, float_addr)
        end

        -- FORCE 3
        x_corr = -7
        z_corr = 21
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[3], objpos_addr, float_addr)
        end

        -- FORCE 4
        x_corr = 0
        z_corr = 23
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[4], objpos_addr, float_addr)
        end

        -- FORCE 5
        x_corr = 7
        z_corr = 21
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[5], objpos_addr, float_addr)
        end

        -- FORCE 6
        x_corr = 14
        z_corr = 17
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[6], objpos_addr, float_addr)
        end

        -- FORCE 7
        x_corr = 18
        z_corr = 10
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[7], objpos_addr, float_addr)
        end

        -- FORCE 8
        x_corr = 18
        z_corr = -9
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[8], objpos_addr, float_addr)
        end

        -- FORCE 9
        x_corr = 14
        z_corr = -17
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[9], objpos_addr, float_addr)
        end

        -- FORCE 10
        x_corr = 7
        z_corr = -21
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[10], objpos_addr, float_addr)
        end

        -- FORCE 11
        x_corr = 0
        z_corr = -23
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[11], objpos_addr, float_addr)
        end

        -- FORCE 12
        x_corr = -7
        z_corr = -21
        x_corr = draw_force_distance * x_corr
        z_corr = draw_force_distance * z_corr
        coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0])
        force_heading = (sges_gs_plane_head[0] + math.random(-0.2, 0.2)) % 360
        if SGES_parkbrake == 1 then
            force_heading = (sges_gs_plane_head[0] + 0 + math.deg(math.atan2(-x_corr, -z_corr))) % 360
        end
        objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,force_heading)
        
        acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
        if wetness == 0 then objpos_value[0].y = acft_y end
        objpos_addr = objpos_value
        if sges_gs_gnd_spd[0] < 20 and wetness == 0 then 
            XPLM.XPLMInstanceSetPosition(Force_instance[12], objpos_addr, float_addr)
        end


    end
    
	function draw_Ponev()
			float_value[0] = 0
			float_addr = float_value

			--~ if SGES_Vertical_position_gear_strut_extended[0]
			--~ if SGES_strut_compression[0]
			-- POSITIVE LEFT < x > NEGATIVE RIGHT
			-- POSITIVE FWD < z > NEGATIVE AFT
			local x_corr = -8
			local z_corr = 6
			coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], x_corr, gear1Z + 0.01*gear1Z + z_corr, sges_gs_plane_head[0] )
			objpos_value[0].pitch =     0.1 * math.abs(sges_EngineState[0])
			objpos_value[0].roll =     -0.05 * math.abs(sges_EngineState[0])
			objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,sges_gs_plane_head[0]+90)
			-- patch for carrier pushback
			--~ if SGES_Vertical_position_gear_strut_extended[0]
			--~ if SGES_strut_compression[0]
			objpos_value[0].y = sges_gs_plane_y[0] + ref_to_default  + SGES_Vertical_position_gear_strut_extended[0]  - SGES_strut_compression[0] -- all is in meters
			acft_y,wetness = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
			if wetness == 0 then -- dynamic carrier deck personel only over water
				objpos_value[0].y = acft_y
			end
			objpos_addr = objpos_value
			if sges_gs_gnd_spd[0] < 20 then  -- remove it when the cat shot is taken
				XPLM.XPLMInstanceSetPosition(Ponev_instance[0], objpos_addr, float_addr)    -- PONEV
			else
				show_Ponev = false
				Ponev_chg = true
			end
			if wetness == 0 and IsXPlane12 then -- dynamic carrier deck personel only over water -- does not work sadly on XP11
				Ponev_chg = false
			end
			objpos_value[0].pitch =     0
			objpos_value[0].roll =     0
	end


	-------------------------- ARRESTOR SYSTEM DRAW
	selected = 5
	IsCable = false
	ArrestorIsBasedOnILS = false
	ArrestorDeltaPositioning = -280
	function draw_ArrestorSystem()
		--if (sges_gs_gnd_spd[0] > 1 and sges_gs_gnd_spd[0] < 120) or (sges_gs_gnd_spd[0] < -1 and sges_gs_gnd_spd[0] > -20) then
        --~ print("[ARRESTOR] STEP 1")
		float_value[0] = 0
		float_addr = float_value
        objpos_value[0].structSize = ffi.sizeof("XPLMDrawInfo_t")
		objpos_value[0].y = acft_y
        targetX = ArrestorX
        targetZ = ArrestorZ
        targetY = ArrestorY
        targetHeight = outHeight

        --~ print("[ARRESTOR] STEP 2")
		alti_y = probe_y(targetX, targetY, targetZ)
        --~ print("[ARRESTOR] STEP 3")
		retained_Heading = Runway[selected].outHeading -- expect that to be modified
		old_Heading = retained_Heading
		ILS_validity = false
		--~ if SGESMagVar < 0 then
			--~ retained_Heading = Runway[selected].outHeading - SGESMagVar
		--~ else
			--~ retained_Heading = Runway[selected].outHeading + SGESMagVar
		--~ end
		objpos_value[0].heading = retained_Heading
		ILS_Heading_support,ILSname,ILS_validity = Support_Arrestor_Heading_With_ILS(targetX,targetY,retained_Heading) -- give it ILS help
        --~ print("[ARRESTOR] STEP 4")
		-- was filtered for angular tolerance and coordinates tolerance. Return ILS_validity = false if filtered out
		if ILS_Heading_support ~= nil and ILS_validity then
			objpos_value[0].heading = ILS_Heading_support
			Runway[selected].outHeading = ILS_Heading_support -- that line is critical to calculate deported coordinaates
			retained_Heading = ILS_Heading_support -- that line is critical to calculate deported coordinaates
			print("[Ground Equipment " .. version_text_SGES .. "] Arrestor object heading was " .. old_Heading .. "° and is updated to " .. ILS_Heading_support .. "° thanks to the nearby ILS " .. ILSname ..".")-- .. ")    #i=" .. selected)
		end


		if IsCable == true and ArrestorIsBasedOnILS then
			ArrestorDeltaPositioning = -831
		elseif IsCable == true and ILS_Heading_support ~= nil and ILS_validity then
			ArrestorDeltaPositioning = -600
		elseif IsCable == true  then
			ArrestorDeltaPositioning = -300 -- reduced accuracy on runway angle, so lets put it not too far from the runway end
		else
			if ArrestorIsBasedOnILS then -- deprecated
				ArrestorDeltaPositioning = -280 -- when ILS
			else
				ArrestorDeltaPositioning = 15 -- when RWY
			end
		end


        --~ print("[ARRESTOR] STEP 5")

        coordinates_of_adjusted_ref_rampservice( targetX, targetZ,  0,  ArrestorDeltaPositioning,  retained_Heading)
		objpos_value[0].x = g_shifted_x
		objpos_value[0].z = g_shifted_z
		acft_y,wetness = probe_y(g_shifted_x, alti_y, g_shifted_z) -- probe wetness at the obtained position

        --~ print("[ARRESTOR] STEP 6")

		if wetness == 1 then -- move the net barrier forward by iterations until on dry terrain if starting point is wet terrain
			local j=0
			for j=1,5 do -- abandon quickly if dry terrain cannot be easily found
				ArrestorDeltaPositioning = ArrestorDeltaPositioning - 30 -- move the barrier by this factor at each iteration
                coordinates_of_adjusted_ref_rampservice( targetX, targetZ,  0,  ArrestorDeltaPositioning,  retained_Heading)
				objpos_value[0].x = g_shifted_x
				objpos_value[0].z = g_shifted_z
				acft_y,wetness = probe_y(g_shifted_x, alti_y, g_shifted_z)
				if wetness == 0 then break end
			end
		end

        --~ print("[ARRESTOR] STEP 7")
		float_value[0] = 0
		float_addr = float_value
		if IsCable == true then
			objpos_value[0].y = acft_y + 0.08
		else
			objpos_value[0].y = acft_y
		end
		objpos_value[0].pitch = 0
		--~ if IsCable == true then
			--~ objpos_value[0].y = acft_y - 4.45
			--~ objpos_value[0].pitch = 40
		--~ end
		objpos_addr = objpos_value
		-- send to trapping mecanism
		StopZoneX = g_shifted_x
		StopZoneZ = g_shifted_z
		StopzoneY = acft_y

        
        print("[ARRESTOR] Before InstanceSetPosition")
        print("[ARRESTOR] Instance =", tostring(ArrestorSystem_instance[0]))
        print("[ARRESTOR] X =", objpos_value[0].x)
        print("[ARRESTOR] Y =", objpos_value[0].y)
        print("[ARRESTOR] Z =", objpos_value[0].z)
        print("[ARRESTOR] Heading =", objpos_value[0].heading)

        --~ print("[ARRESTOR] STEP 8")
		if wetness == 0 then
            --~ print("[ARRESTOR] structSize =", objpos_value[0].structSize)
			XPLM.XPLMInstanceSetPosition(ArrestorSystem_instance[0], objpos_addr, float_addr)
		end
		ArrestorSystem_chg = false   -- comment that to draw dynamicallyif required
		ArrestorSystemCable_chg = false
        --~ print("[ARRESTOR] STEP 9/9")
	end
	--------------------------------------------------------------------------------

	function unload_probe()

		if proberef ~= nil then
			XPLM.XPLMDestroyProbe(proberef)
		end
		proberef = nil

	end

	function common_unload(name,Instance,reference)

				-- https://forums.x-plane.org/index.php?/forums/topic/268535-xplmdestroyinstance-in-a-function/
				--"I'm almost sure that when common_unload sets 'Instance' and 'reference' to nil, the change is local
				-- and not "seen" by the code that calls the function. This might cause the problem if the code
				-- that creates new instances checks that the values are nil before proceeding.

				-- therefore I return them !

				-- regular unload actions :
				if Instance ~= nil then       XPLM.XPLMDestroyInstance(Instance) end -- that does not work.
				if reference ~= nil then     XPLM.XPLMUnloadObject(reference)  end
				Instance = nil
				reference = nil
				SGES_switch = false --(GPU_chg, and so son)

				-- show only once and peculiar SGES cases
				if name == "FUEL" then fuel_show_only_once = true end
				if name == "Hydrant" then fuel_show_only_once = true end
				if name == "Bus" then bus_show_only_once = true end
				if name == "Cart" then cart_show_only_once = true end
				if name == "FM" then Mashaller_available = false FM_show_only_once = true end
				if name == "PB" then PB_show_only_once = true end
				if name == "Ponev" then Ponev_show_only_once = true end
				if name == "StopSign" then StopSign_show_only_once = true end
				if name == "TargetMarker" then TargetMarker_show_only_once = true end
				if name == "TargetSelfPushback" then TargetSelfPushback_show_only_once = true end
				if name == "CockpitLight" then 	  CockpitLight_show_only_once = true end
				if name == "Baggage" and show_Cart then 	  baggage_show_only_once = true end -- anti crash too many callback
				if name == "Baggage1" and show_Cart  then 	  baggage1_show_only_once = true end -- anti crash too many callback
				if name == "Baggage2" and show_Cart  then 	  baggage2_show_only_once = true end -- anti crash too many callback
				if name == "Baggage3" and show_Cart  then 	  baggage3_show_only_once = true end -- anti crash too many callback
				if name == "Baggage4" and show_Cart  then 	  baggage4_show_only_once = true end -- anti crash too many callback
				if name == "Baggage5" and show_Bus and show_ULDLoader then 	  baggage5_show_only_once = true end -- anti crash too many callback
				if name == "BaggageRear" and show_Cart then 	  baggageRear_show_only_once = true end -- anti crash too many callback
				if name == "BaggageRear1" and show_Cart  then 	  baggageRear1_show_only_once = true end -- anti crash too many callback

				if name == "StairsXPJ2" then 	  StairsXPJ2_0_show_only_once = true end
				if name == "StairsXPJ21" then 	  StairsXPJ2_1_show_only_once = true end
				if name == "StairsXPJ" then 	  StairsXPJ_0_show_only_once = true end
				if name == "StairsXPJ1" then 	  StairsXPJ_1_show_only_once = true end
				if name == "StairsXPJ3" then 	  StairsXPJ3_0_show_only_once = true end
				if name == "StairsXPJ31" then 	  StairsXPJ3_1_show_only_once = true end
				if name == "Deice" then 	  Deice_0_show_only_once = true end
				if name == "Deice1" then 	  Deice_1_show_only_once = true end
				if name == "Deice2" then 	  Deice_2_show_only_once = true end
				if name == "People1" then 	  People1_show_only_once = true end
				if name == "People2" then 	  People2_show_only_once = true end
				if name == "People3" then 	  People3_show_only_once = true end
				if name == "People4" then 	  People4_show_only_once = true end
				if name == "ULDLoader" then 	  ULDLoader_show_only_once = true end
				if name == "PRM" then 	  PRM_0_show_only_once = true end
				if name == "PRMHighPart" then 	  PRM_1_show_only_once = true end
				if name == "Stairs" then 	  stairs_LR_show_only_once = true end
				if name == "RearBeltLoader" then 	  RearBeltLoader_show_only_once = true end
				if name == "BeltLoader" then 	  BeltLoader_show_only_once = true end
				if name == "Cleaning" then 	  Cleaning_show_only_once = true end
				if name == "CateringHighPart" then 	  Catering_show_only_once = true end
				if name == "ASU" then 	  ASU_show_only_once = true end
				if name == "Forklift" then 	  Forklift_show_only_once = true end
				if name == "Ramp" then StairsXPJ_2_show_only_once = true end

				--~ -- aircraft actions
				if XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil then -- check is Thranda plugin is loaded and running
					if string.match(name,"GPU") and string.match(AIRCRAFT_PATH,"146") then set("thranda/electrical/ExtPwrGPUAvailable",0) end
					if string.match(name,"Chock") and  string.match(AIRCRAFT_PATH,"146") then set("thranda/views/chocks",0) end

				end
				if string.match(name,"GPU") and  AIRCRAFT_FILENAME== "Bell412.acf" then command_once("412/buttons/GPU_off") end
				if string.match(name,"GPU")  and AIRCRAFT_FILENAME == "CH47.acf" then set("ch47/other/GPU",0)  end

				if string.match(name,"GPU")  and AIRCRAFT_FILENAME == "AW109SP.acf" then set("sim/cockpit/electrical/gpu_on",0) end

				if string.match(name,"GPU")  and  (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L") and string.match(SGES_Author,"Marko")   and XPLMFindDataRef("XCrafts/other/GPU") ~= nil then set("XCrafts/other/GPU",1) end -- one, for OFF

			   return SGES_switch,Instance,reference
	end



	function unload_Passengers()
		if UseXplaneDefaultObject == false then -- do not arm passengers
		-- print("[Ground Equipment " .. version_text_SGES .. "] unload_Passengers")



				-- revert boarding and deboarding for next cycling
				if Passenger_instance[0] ~= nil or Passenger_instance[1] ~= nil or Passenger_instance[2] ~= nil or Passenger_instance[3] ~= nil or Passenger_instance[4] ~= nil or Passenger_instance[5] ~= nil or Passenger_instance[6] ~= nil then
					-- reverse when only pax are already in use, otherwise that reverse falsely at first start of the lfight session and that is a bad behavior !
					walking_direction_changed_armed = true
					print("[Ground Equipment " .. version_text_SGES .. "] walking_direction_changed_armed = true. Pax were " .. walking_direction .. ". We will reverse that next time.")
				else
					--print("[Ground Equipment " .. version_text_SGES .. "] First operation of the day ! Pax are expected to be " .. walking_direction .. ".")
				end


				if Passenger_instance[0] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[0]) end
				if Paxref0 ~= nil then     XPLM.XPLMUnloadObject(Paxref0)  end
				Passenger_instance[0] = nil
				Paxref0 = nil
				passenger1_show_only_once = true

				if Passenger_instance[1] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[1]) end
				if Paxref1 ~= nil then     XPLM.XPLMUnloadObject(Paxref1)  end
				Passenger_instance[1] = nil
				Paxref1 = nil
				passenger2_show_only_once = true

				if Passenger_instance[2] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[2]) end
				if Paxref2 ~= nil then     XPLM.XPLMUnloadObject(Paxref2)  end
				Passenger_instance[2] = nil
				Paxref2 = nil
				passenger3_show_only_once = true

				if Passenger_instance[3] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[3]) end
				if Paxref3 ~= nil then     XPLM.XPLMUnloadObject(Paxref3)  end
				Passenger_instance[3] = nil
				Paxref3 = nil
				passenger4_show_only_once = true


				if Passenger_instance[4] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[4]) end
				if Paxref4 ~= nil then     XPLM.XPLMUnloadObject(Paxref4)  end
				Passenger_instance[4] = nil
				Paxref4 = nil
				passenger5_show_only_once = true


				if Passenger_instance[5] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[5]) end
				if Paxref5 ~= nil then     XPLM.XPLMUnloadObject(Paxref5)  end
				Passenger_instance[5] = nil
				Paxref5 = nil
				passenger6_show_only_once = true

				--Pax_chg = false

				-- added 12-2022

				if Passenger_instance[6] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[6]) end
				if Paxref6 ~= nil then     XPLM.XPLMUnloadObject(Paxref6)  end
				Passenger_instance[6] = nil
				Paxref6 = nil
				passenger7_show_only_once = true

				if Passenger_instance[7] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[7]) end
				if Paxref7 ~= nil then     XPLM.XPLMUnloadObject(Paxref7)  end
				Passenger_instance[7] = nil
				Paxref7 = nil
				passenger8_show_only_once = true

				if Passenger_instance[8] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[8]) end
				if Paxref8 ~= nil then     XPLM.XPLMUnloadObject(Paxref8)  end
				Passenger_instance[8] = nil
				Paxref8 = nil
				passenger9_show_only_once = true

				if Passenger_instance[9] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[9]) end
				if Paxref9 ~= nil then     XPLM.XPLMUnloadObject(Paxref9)  end
				Passenger_instance[9] = nil
				Paxref9 = nil
				passenger10_show_only_once = true


				if Passenger_instance[10] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[10]) end
				if Paxref10 ~= nil then     XPLM.XPLMUnloadObject(Paxref10)  end
				Passenger_instance[10] = nil
				Paxref10 = nil
				passenger11_show_only_once = true


				if Passenger_instance[11] ~= nil then       XPLM.XPLMDestroyInstance(Passenger_instance[11]) end
				if Paxref11 ~= nil then     XPLM.XPLMUnloadObject(Paxref11)  end
				Passenger_instance[11] = nil
				Paxref11 = nil
				passenger12_show_only_once = true

				Pax_chg = false

				initial_pax_start = true
				Pax_lat_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				Pax_lon_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				Pax_hgt_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				Pax_hdg_t = {Pax1=sges_gs_plane_head[0] - 90,Pax2=sges_gs_plane_head[0] - 90,Pax3=sges_gs_plane_head[0] - 90,Pax4=sges_gs_plane_head[0] - 90,Pax5=sges_gs_plane_head[0] - 90,Pax6=sges_gs_plane_head[0] - 90,Pax7=sges_gs_plane_head[0] - 90,Pax8=sges_gs_plane_head[0] - 90,Pax9=sges_gs_plane_head[0] - 90,Pax10=sges_gs_plane_head[0] - 90,Pax11=sges_gs_plane_head[0] - 90,Pax12=sges_gs_plane_head[0] - 90}
				finalPax_lon_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				last_recorded_pax_height_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				last_recorded_pax_latitude_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				Passenger_step_t = {Pax1=-1,Pax2=-1,Pax3=-1,Pax4=-1,Pax5=-1,Pax6=-1,Pax7=-1,Pax8=-1,Pax9=-1,Pax10=-1,Pax11=-1,Pax12=-1}
				Pax_chrono_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
				checkpoint_chrono_t = {Pax1=0,Pax2=0,Pax3=0,Pax4=0,Pax5=0,Pax6=0,Pax7=0,Pax8=0,Pax9=0,Pax10=0,Pax11=0,Pax12=0}
		end
	end



	 ------------------------ DYNAMICS ---------------------------------------
	if not IsXPlane12 then
		function ActiveDeice() -- not for XP12 where we use the native XP12 slider instead
			-- for "Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand" minutes deicing fluid is efficient
			if sges_current_time <= starting_deice_time + Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand then
				set("sim/flightmodel/failures/frm_ice",0)
				set("sim/flightmodel/failures/frm_ice2",0)
				set("sim/flightmodel/failures/pitot_ice",0)
				set("sim/flightmodel/failures/pitot_ice2",0)
				set("sim/flightmodel/failures/prop_ice",0)
				set("sim/flightmodel/failures/stat_ice",0)
				set("sim/flightmodel/failures/stat_ice2",0)
				set("sim/flightmodel/failures/inlet_ice",0)
				set("sim/flightmodel/failures/window_ice",0)
				set("sim/flightmodel/failures/aoa_ice",0)
				set("sim/flightmodel/failures/aoa_ice2",0)
				if IsXPlane12 then
					set_array("sim/flightmodel/failures/window_ice_per_window",0,0)
					set_array("sim/flightmodel/failures/window_ice_per_window",1,0)
					set_array("sim/flightmodel/failures/window_ice_per_window",2,0)
					set_array("sim/flightmodel/failures/window_ice_per_window",3,0)

					set_array("sim/flightmodel/failures/inlet_ice_per_engine",0,0)
					set_array("sim/flightmodel/failures/inlet_ice_per_engine",1,0)
					set_array("sim/flightmodel/failures/inlet_ice_per_engine",2,0)
					set_array("sim/flightmodel/failures/inlet_ice_per_engine",3,0)

					set_array("sim/flightmodel/failures/prop_ice_per_engine",0,0)
					set_array("sim/flightmodel/failures/prop_ice_per_engine",1,0)
					set_array("sim/flightmodel/failures/prop_ice_per_engine",2,0)
					set_array("sim/flightmodel/failures/prop_ice_per_engine",3,0)

					set("sim/flightmodel/failures/stat_ice_stby",0)
					set("sim/flightmodel/failures/pitot_ice_stby",0)
					set("sim/flightmodel/failures/tail_ice",0)
					set("sim/flightmodel/failures/tail_ice2",0)
					--print("anti ice effect")
				end
			 end
			 -- maintain active while service shown :
			 if show_Deice then
				starting_deice_time = math.floor(os.clock())
			 end
		end
		do_sometimes("ActiveDeice()")
	end

	function ActiveDeice_shot() -- one time deicing execution
			set("sim/flightmodel/failures/frm_ice",0)
			set("sim/flightmodel/failures/frm_ice2",0)
			set("sim/flightmodel/failures/pitot_ice",0)
			set("sim/flightmodel/failures/pitot_ice2",0)
			set("sim/flightmodel/failures/prop_ice",0)
			set("sim/flightmodel/failures/stat_ice",0)
			set("sim/flightmodel/failures/stat_ice2",0)
			set("sim/flightmodel/failures/inlet_ice",0)
			set("sim/flightmodel/failures/window_ice",0)
			set("sim/flightmodel/failures/aoa_ice",0)
			set("sim/flightmodel/failures/aoa_ice2",0)
			if IsXPlane12 then
				set_array("sim/flightmodel/failures/window_ice_per_window",0,0)
				set_array("sim/flightmodel/failures/window_ice_per_window",1,0)
				set_array("sim/flightmodel/failures/window_ice_per_window",2,0)
				set_array("sim/flightmodel/failures/window_ice_per_window",3,0)

				set_array("sim/flightmodel/failures/inlet_ice_per_engine",0,0)
				set_array("sim/flightmodel/failures/inlet_ice_per_engine",1,0)
				set_array("sim/flightmodel/failures/inlet_ice_per_engine",2,0)
				set_array("sim/flightmodel/failures/inlet_ice_per_engine",3,0)

				set_array("sim/flightmodel/failures/prop_ice_per_engine",0,0)
				set_array("sim/flightmodel/failures/prop_ice_per_engine",1,0)
				set_array("sim/flightmodel/failures/prop_ice_per_engine",2,0)
				set_array("sim/flightmodel/failures/prop_ice_per_engine",3,0)

				set("sim/flightmodel/failures/stat_ice_stby",0)
				set("sim/flightmodel/failures/pitot_ice_stby",0)
				set("sim/flightmodel/failures/tail_ice",0)
				set("sim/flightmodel/failures/tail_ice2",0)
			end
			print("-> -> Immediate de-ice commanded.")
	end


	-- ////////////////////////////////// GROUND SERVICE /////////////////////////////////////////////////////////



	-- ////////////////////////////////// LOCATE NEAREST STAND POSITION ///////////////////////////////////////////
	retained_parking_position_lon = 0
	retained_parking_position_lat = 0

	function create_parking_position_cache()

			print("[Ground Equipment " .. version_text_SGES .. "]  CREATING SGES CACHE FOR MARSHALLER (Global Sc)")
			-- to ease calculation time on the go
			io.input(global_apt_dat)
			io.output(SGES_parking_position_cache)
			local count = 1
			while true do
				local apt_content = io.read()
				if apt_content == nil then break end -- when the file is finished
				parking_position_description = string.match(apt_content, "%d%d%d%d%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+%a%-*%s*%a*") -- added %-* on 4th Nov 2023 to account for negative angles
				-- WE ONLY RETAIN LINES CONCERNING PARKING POSITIONS
				-- ALSO we remove lines for ground vehicles positions
				--string.match(parking_position_description,"[fuel|crew|baggage|food|pushback|gpu|misc].*")
				if parking_position_description ~= nil then
					if string.find(parking_position_description,"fuel") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"crew") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"food") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"pushback") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"gpu") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"baggage") ~= nil then parking_position_description = nil
					elseif string.find(parking_position_description,"misc") ~= nil then parking_position_description = nil
					elseif parking_position_description ~= nil then io.write(parking_position_description .. "\n") end
				end
				count = count + 1
			end



			if includeCustomParkingPositions == nil then dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_options.lua") end -- read user settings and preferences

			if includeCustomParkingPositions then
				print("[Ground Equipment " .. version_text_SGES .. "]  CREATING SGES CACHE FOR MARSHALLER (Custom Sc.)")
				local custom_scenery = SCRIPT_DIRECTORY .. "../../../../Custom Scenery/scenery_packs.ini"
				-- we will append custom sceneries
				io.input(custom_scenery)
				io.output(SGES_parking_position_cache_CST)
				local count = 1
				while true do

					local custom_scenery_folder = io.read()
					if custom_scenery_folder == nil then break end
					-- each lines give the folder name to explore
					local custom_scenery_folder_name = string.match(custom_scenery_folder,"SCENERY_PACK%s(.*)")
					if custom_scenery_folder_name == nil then custom_scenery_folder_name ="null/" end
					if string.find(custom_scenery_folder_name,"SCENERY_PACK_DISABLED") then custom_scenery_folder_name = "null/" end
					if string.find(custom_scenery_folder_name,"Global Airports") then custom_scenery_folder_name = "null/" end
					-- we already counted the global airports and that will CTD the sim
					--print("custom_scenery_folder " .. custom_scenery_folder_name)
					reduced_custom_scenery_folder_name = custom_scenery_folder_name
					custom_scenery_folder_name = SCRIPT_DIRECTORY .. "../../../../" .. custom_scenery_folder_name .. "Earth nav data/apt.dat"
					if string.find(custom_scenery_folder_name,"Custom Scenery") then
						--print(custom_scenery_folder)
						--io.input(custom_scenery_folder_name)

						local open = io.open
						local function read_file(path)
							--print("we opên custom_scenery_folder_name : " .. custom_scenery_folder_name)
							local file = open(path, "rb") -- r read mode and b binary mode
							if not file then print("[Ground Equipment " .. version_text_SGES .. "] No apt.dat data from " .. reduced_custom_scenery_folder_name .. "(nothing to collect !)") return nil
							else
								print("[Ground Equipment " .. version_text_SGES .. "] Collecting data from " .. reduced_custom_scenery_folder_name)
							end
							--print("Found it")
							local content = file:read "*a" -- *a or *all reads the whole file
							file:close()
							return content
						end
						local custom_scenery_content = read_file(custom_scenery_folder_name)
						if custom_scenery_content ~= nil then io.write(custom_scenery_content .. "\n") end
						-- simply concatenate, after all, it won't be a monster file, it just a few sceneries compared to global apts
					end
				end
				-- remove bad lines
				io.input(SGES_parking_position_cache_CST) -- temporary cache
				io.output(SGES_parking_position_cache_CS) -- filtered result
				local badlinesfiler = 1
				while true do
					local apt_content = io.read()
					if apt_content == nil then break end -- when the file is finished


					--1300  32.69252015 -016.77783318 136.7 gate jets|turboprops|props|fighters A2
					--1300  32.69201412 -016.77796027 -22.4 tie_down props|helos GA ramp

					parking_position_description = string.match(apt_content, "%d%d%d%d%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+%a%-*%s*%a*") -- added %-* on 4th Nov23 to account for negative angles
					-- WE ONLY RETAIN LINES CONCERNING PARKING POSITIONS
					-- ALSO we remove lines for ground vehicles positions
					--string.match(parking_position_description,"[fuel|crew|baggage|food|pushback|gpu|misc].*")
					if parking_position_description ~= nil then
						if string.find(parking_position_description,"fuel") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"crew") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"food") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"pushback") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"gpu") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"baggage") ~= nil then parking_position_description = nil
						elseif string.find(parking_position_description,"misc") ~= nil then parking_position_description = nil
						elseif parking_position_description ~= nil then io.write(parking_position_description .. "\n") end
					end
					badlinesfiler = badlinesfiler + 1
				end

				local open = io.open
				local function read_fileCS(path)
					local file = open(path, "rb") -- r read mode and b binary mode
					if not file then return nil end
					local content = file:read "*a" -- *a or *all reads the whole file
					file:close()
					return content
				end
				local custom_scenery_content = read_fileCS(SGES_parking_position_cache_CS)
				local open = io.open
				local function append_to_file(path,content)
					local file = open(path, "a+") -- append
					if not file then return nil end
					file:write(content)
					file:close()
				end
				append_to_file(SGES_parking_position_cache,custom_scenery_content)
			else
				print("[Ground Equipment " .. version_text_SGES .. "]  Custom Scenery was EXCLUDED from cache collection, because the human user asked for it.")
			end

		   create_runway_position_cache()

	end
	--~ add_macro("--- Simple Ground Equip. (SGES) --- " .. os.date("%x"),"")
	--~ add_macro("SGES : refresh scenery cache (the normal procedure)", "includeCustomParkingPositions = true create_parking_position_cache() ")
	--~ add_macro("SGES : (refresh cache without the custom sceneries)", "includeCustomParkingPositions = false create_parking_position_cache()")




	function automatic_parking_search() -- - removed for performance on 4th of Nov 2023
		-- when the follow me is activated by the user
		-- and
		-- speed is reduced
		-- beacon is on (or equivalent)
		-- nose light is turned OFF as parking entry procedure (or equivalent)

		--print("[Ground Equipment " .. version_text_SGES .. "] Marshaller : Automatic stand ...")
		-- we launch one short cycle of automatic parking stand search
		if show_FM and sges_gs_gnd_spd[0] < 2 and sges_gs_gnd_spd[0] >= 0.25 and math.abs(sges_nosewheel[0]) < 2 and SGES_parkbrake < 1 and stand_found_flag == 0 and show_TargetMarker == false and automatic_marshaller_already_requested_once == false then
			print("[Ground Equipment " .. version_text_SGES .. "] Marshaller : Automatic stand search (only once per follow-me session) ...")
			automatic_marshaller_requested = true
			automatic_marshaller_already_requested_once = true
			automatic_marshaller_capture_position_threshold = 0.0005
			stand_found_flag = get_airport_intell_Core("automatic")
		end
	end

	retained_parkings_position_lat = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}
	retained_parkings_position_lon = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}
	retained_parkings_position_heading = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}
	retained_parkings_position_local_Z = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}
	retained_parkings_position_local_X = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}
	retained_parkings_position_local_distance = {Park1=0,Park2=0,Park3=0,Park4=0,Park5=0,Park6=0,Park7=0,Park8=0,Park9=0,Park10=0,Park11=0,Park12=0}

	function get_airport_intell_Core(mode)

		if mode == nil then mode = "standard" end
		if custom_scenery_only then io.input(SGES_parking_position_cache_CS) else io.input(SGES_parking_position_cache) end
		local count = 1
		while true do

			local apt_content = io.read()
			if apt_content == nil then break end -- when the file is finished
																	--~ 1300  32.69252015 -016.77783318 136.7 gate
																	--~ 1300  32.69201412 -016.77796027 -22.4 tie
			local parking_position_lat = string.match(apt_content, "%d+%s+(%-*%d+%.%d+)%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+") -- %-* added 4-11-2023
			local parking_position_lon = string.match(apt_content, "%d+%s+%-*%d+%.%d+%s+(%-*%d+%.%d+)%s+%-*%d+%.%d+%s+") -- %-* added 4-11-2023
			local parking_position_heading = string.match(apt_content, "%d+%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+(%-*%d+%.%d+)%s+") -- %-* added 4-11-2023
			--print(parking_position_lat)
			--print(parking_position_lon)

			if parking_position_lat == nil then parking_position_lat = 0 end
			if parking_position_lon == nil then parking_position_lon = 0 end
			if parking_position_heading == nil then parking_position_heading = sges_gs_plane_head[0] end

			parking_position_lat = tonumber(parking_position_lat)
			parking_position_lon = tonumber(parking_position_lon)
			parking_position_heading = tonumber(parking_position_heading)
			if parking_position_heading < 0 then parking_position_heading = parking_position_heading + 360 end -- some ramp headings are negative in x-plane


			difference_lat = math.abs(parking_position_lat - LATITUDE)
			difference_lon = math.abs(parking_position_lon - LONGITUDE)
			--print(parking_position_lat)
			--print(parking_position_lon)
			--print(difference_lat)
			--print(difference_lon)

			local capture_threshold_lat = automatic_marshaller_capture_position_threshold * 4
			local capture_threshold_lon = automatic_marshaller_capture_position_threshold * 4

			--~ if (sges_gs_plane_head[0] > 45 and sges_gs_plane_head[0] <= 135) or (sges_gs_plane_head[0] > 225 and sges_gs_plane_head[0] <= 315) then
				--~ capture_threshold_lat = automatic_marshaller_capture_position_threshold/1.3 -- value changed 4th nov 2023  instead of 1.5
				--~ capture_threshold_lon = automatic_marshaller_capture_position_threshold * 1.8 -- value changed 4th nov 2023  instead of 1.6

			 --~ else
				--~ capture_threshold_lat = automatic_marshaller_capture_position_threshold*1.8 -- value changed 4th nov 2023  instead of 1.6
				 --~ capture_threshold_lon = automatic_marshaller_capture_position_threshold /1.3 -- value changed 4th nov 2023  instead of 1.5
			 --~ end
			 -- value changed 4th nov 2023 : find ramp sport nearer than before of the user, and we can increase the search by one more pass to counterbalance that

			--------------------------------------------------------
			-- that value must be augmented for long airliners where the nose wheel is far from the value of LATITUDE and LONGITUDE, centered on the aircraft center, far behind. --IAS24
			-- otherwise, even the narrow (or "on top") search option, cannot find a stand while we ARE extactly on stand. --IAS24
			if BeltLoaderFwdPosition >= 14 then  --IAS24
				-- increase the threshold for less sensitivity and more tolerance
					 capture_threshold_lat = capture_threshold_lat * 2.1 --IAS24
					 capture_threshold_lon = capture_threshold_lat * 2.1 --IAS24 calibrated with A346 at Saipan PGSN
			else
				 capture_threshold_lat = capture_threshold_lat * 1.4 --IAS24
				 capture_threshold_lon = capture_threshold_lat * 1.4 --IAS24 calibrated with A346 at Saipan PGSN
			end --IAS24
			--------------------------------------------------------

			if difference_lat < capture_threshold_lat and difference_lon < capture_threshold_lon then
			-- collect several parking positions around, instead of just the first one found as before.
				if stand_found_flag < 12 then
					stand_found_flag = stand_found_flag + 1
					Parkname = "Park" .. stand_found_flag
					retained_parkings_position_lon[Parkname] = parking_position_lon
					retained_parkings_position_lat[Parkname] = parking_position_lat
					retained_parkings_position_heading[Parkname] = parking_position_heading
					--print("custom : " .. Parkname .. "retained_parking_position_lat " .. parking_position_lat .. "   retained_parking_position_lon " .. parking_position_lon)
				else
					break
				end
			end

			count = count + 1
		end

		if stand_found_flag >= 1 then print(stand_found_flag .. " stand(s) found in custom scenery. ")
			park = "Park1" -- tempo value
		else --if failed to find in custom scenery, go to global scenery


			-- find where is our aircraft in relation to available parking positions
			-- the user can filter for custom sceneries only
			io.input(SGES_parking_position_cache)
			local count = 1
			while true do

				local apt_content = io.read()
				if apt_content == nil then break end -- when the file is finished
																	--~ 1300  32.69252015 -016.77783318 136.7 gate
																	--~ 1300  32.69201412 -016.77796027 -22.4 tie
				local parking_position_lat = string.match(apt_content, "%d+%s+(%-*%d+%.%d+)%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+") -- %-* added 4-11-2023
				local parking_position_lon = string.match(apt_content, "%d+%s+%-*%d+%.%d+%s+(%-*%d+%.%d+)%s+%-*%d+%.%d+%s+") -- %-* added 4-11-2023
				local parking_position_heading = string.match(apt_content, "%d+%s+%-*%d+%.%d+%s+%-*%d+%.%d+%s+(%-*%d+%.%d+)%s+") -- %-* added 4-11-2023
				--print(parking_position_lat)
				--print(parking_position_lon)

				if parking_position_lat == nil then parking_position_lat = 0 end
				if parking_position_lon == nil then parking_position_lon = 0 end
				if parking_position_heading == nil then parking_position_heading = sges_gs_plane_head[0] end

				parking_position_lat = tonumber(parking_position_lat)
				parking_position_lon = tonumber(parking_position_lon)
				parking_position_heading = tonumber(parking_position_heading)
				if parking_position_heading < 0 then parking_position_heading = parking_position_heading + 360 end -- some ramp headings are negative in x-plane


				difference_lat = math.abs(parking_position_lat - LATITUDE)
				difference_lon = math.abs(parking_position_lon - LONGITUDE)
				--print(parking_position_lat)
				--print(parking_position_lon)
				--print(difference_lat)
				--print(difference_lon)

				local capture_threshold_lat = automatic_marshaller_capture_position_threshold
				local capture_threshold_lon = automatic_marshaller_capture_position_threshold

				if (sges_gs_plane_head[0] > 45 and sges_gs_plane_head[0] <= 135) or (sges_gs_plane_head[0] > 225 and sges_gs_plane_head[0] <= 315) then
					capture_threshold_lat = automatic_marshaller_capture_position_threshold/1.5
					capture_threshold_lon = automatic_marshaller_capture_position_threshold * 1.6

				 else
					capture_threshold_lat = automatic_marshaller_capture_position_threshold*1.6
					 capture_threshold_lon = automatic_marshaller_capture_position_threshold /1.5
				 end


				--------------------------------------------------------
				-- that value must be augmented for long airliners where the nose wheel is far from the value of LATITUDE and LONGITUDE, centered on the aircraft center, far behind. --IAS24
				-- otherwise, even the narrow (or "on top") search option, cannot find a stand while we ARE extactly on stand. --IAS24
				if BeltLoaderFwdPosition >= 14 then  --IAS24
					-- increase the threshold for less sensitivity and more tolerance
					 capture_threshold_lat = capture_threshold_lat * 2.1 --IAS24
					 capture_threshold_lon = capture_threshold_lat * 2.1 --IAS24 calibrated with A346 at Saipan PGSN
				else
					 capture_threshold_lat = capture_threshold_lat * 1.4 --IAS24
					 capture_threshold_lon = capture_threshold_lat * 1.4 --IAS24 calibrated with A346 at Saipan PGSN
				end --IAS24
				--------------------------------------------------------


				if difference_lat < capture_threshold_lat and difference_lon < capture_threshold_lon then
					-- collect several parking positions around, instead of just the first one found as before.
					if (automatic_marshaller_capture_position_threshold < 0.0021 and stand_found_flag < 6) or (automatic_marshaller_capture_position_threshold == 0.0021 and stand_found_flag < 10) or (automatic_marshaller_capture_position_threshold > 0.0021 and stand_found_flag < 12) then -- limit the number of value we store in our table of selectionned parking positions --IAS24
						-- when the search if "FAR" that is, 0.0021 exactly, we allow more stands to be retrieved.
						-- The FIXED value 0.0021 is a flag.
						stand_found_flag = stand_found_flag + 1
						Parkname = "Park" .. stand_found_flag
						print("global : " .. Parkname .. " retained_parking_position_lat " .. parking_position_lat .. "   retained_parking_position_lon " .. parking_position_lon)
						--print("global : " .. Parkname .. " _________________aircraft_lat " .. LATITUDE .. "               _________________aircraft_lon " .. LONGITUDE) --IAS24
						retained_parkings_position_lon[Parkname] = parking_position_lon
						retained_parkings_position_lat[Parkname] = parking_position_lat
						retained_parkings_position_heading[Parkname] = parking_position_heading
					else
						break
					end
				end
				count = count + 1
			end

			if stand_found_flag >= 1 then
				stand_searched_flag = false
				print(stand_found_flag .. " stand(s) found in GLOBAL scenery instead of custom scenery. ")
				park = "Park1" -- tempo value
			else
				if mode == "standard" then
					print("No suitable stand found.")
					stand_searched_flag = true
				end
			end
		end



		if stand_found_flag >= 1 then

			-- the filtered parkinkg must be stored into TargerMarker
			ffi.cdef("void XPLMWorldToLocal(double inLatitude, double inLongitude, double inAltitude, double * outX, double * outY, double * outZ)")
			local inAltitudeW = 0
			local outX = ffi.new("double[1]")
			local outY = ffi.new("double[1]")
			local outZ = ffi.new("double[1]")

			local previous_value = 999999999999999999999999999999999999999999999

			coordinates_of_nose_gear(sges_gs_plane_x[0], sges_gs_plane_z[0], 0, gear1Z, sges_gs_plane_head[0] )
			-- find nose gear position.
			 NosePositionX = nose_x
			 NosePositionZ = nose_z

			for i,value in pairs(retained_parkings_position_lon) do
				if tonumber(string.sub(i,5)) <= stand_found_flag then
                    local inAltitudeW = 0
					XPLM.XPLMWorldToLocal(retained_parkings_position_lat[i], retained_parkings_position_lon[i], inAltitudeW, outX, outY, outZ )
					retained_parkings_position_local_Z[i] = outZ[0]
					retained_parkings_position_local_X[i] = outX[0]
					--~ print(i .. " ... " .. outZ[0])
					_,retained_parkings_position_local_distance[i] = Marshaller_stand_distance_calc(NosePositionX, NosePositionZ, outX[0], outZ[0], sges_gs_plane_head[0], 0)
					--~ print(i .. " ... " .. retained_parkings_position_local_distance[i])
					-- preselect the nearest stand :
					if retained_parkings_position_local_distance[i] < previous_value then
						park = i
						p = tonumber(string.sub(park,5)) + 1
						if stand_found_flag == 1 then p = 1 end
					end
					previous_value = retained_parkings_position_local_distance[i]
				end
			end

			show_TargetMarker = true
			TargetMarker_chg = true
			show_StopSign = false
			StopSign_chg = true

			-- if is a big airport, switch VDGS ON automatically -- IAS24

			if not show_VDGS then -- spare the calculation if VDGS already selected  -- IAS24
				show_VDGS,sges_airport_ID = sges_nearest_airport_type(sges_big_airport,sges_current_time,sges_airport_ID)
				--~ show_VDGS = true -- for XPJavelin dev only
				----------------------------------------------------------------
				-- if VDGS selected, we need to load the module immediatly :
				if show_VDGS and not VDGS_module_loaded then
					print("[Ground Equipment " .. version_text_SGES .. "] Will read VDGS sub-script because it is requested by SGES detecting a major airport.")
					dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_VDGS.lua") -- threat module
				end
				----------------------------------------------------------------
				VDGS_chg = true
			end  -- IAS24
		end

		return stand_found_flag
	end


	-- ----------###################################################################
	function calc_bearing(lat1, long1, lat2, long2)
		-- https://forums.x-plane.org/index.php?/forums/topic/238453-how-do-i-find-runway-orientation/&do=findComment&comment=2131098
		--~ lat1=tonumber(lat1)
		--~ lat2=tonumber(lat2)
		--~ long1=tonumber(long1)
		--~ long2=tonumber(long2)
		--print(long2)
		dlat =lat2 - lat1
		dlong = long2 - long1

		la1 = lat1  * math.pi / 180
		la2 = lat2  * math.pi / 180
		lo1 = long1 * math.pi / 180
		lo2 = long2 * math.pi / 180
		dla = dlat  * math.pi / 180
		dlo = dlong * math.pi / 180

		dalpha =  math.log(math.tan(math.pi/4+la2/2)/math.tan(math.pi/4+la1/2))

		if (math.abs(dlo) > math.pi) then
			if dlo>0 then dlo = -(2*math.pi-dlo) else dlo = (2*math.pi+dlo) end
		end

		brng = math.atan2(dlo, dalpha) * 180/math.pi
		if brng < 0 then brng = 360 + brng end

		return brng
	end


	includeCustomRunways = false
	includeGlobalRunways = true
	function create_runway_position_cache()

		if includeCustomRunways then
			-- we will append custom sceneries
				print("[Ground Equipment " .. version_text_SGES .. "]  CREATING runways (Custom Sc.)")
				local custom_scenery = SCRIPT_DIRECTORY .. "../../../../Custom Scenery/scenery_packs.ini"
				-- we will append custom sceneries
				io.input(custom_scenery)
				io.output(SGES_runway_position_cache_CS)
				local count = 1
				while true do

					local custom_scenery_folder = io.read()
					if custom_scenery_folder == nil then break end
					-- each lines give the folder name to explore
					local custom_scenery_folder_name = string.match(custom_scenery_folder,"SCENERY_PACK%s(.*)")
					if custom_scenery_folder_name == nil then custom_scenery_folder_name ="null/" end
					if string.find(custom_scenery_folder_name,"SCENERY_PACK_DISABLED") then custom_scenery_folder_name = "null/" end
					if string.find(custom_scenery_folder_name,"Global Airports") then custom_scenery_folder_name = "null/" end
					-- we already counted the global airports and that will CTD the sim
					--print("custom_scenery_folder " .. custom_scenery_folder_name)
					custom_scenery_folder_name = SCRIPT_DIRECTORY .. "../../../../" .. custom_scenery_folder_name .. "Earth nav data/apt.dat"
					if string.find(custom_scenery_folder_name,"Custom Scenery") then
						--io.input(custom_scenery_folder_name)
						local open = io.open
						local function read_file(path)
							--print("we opên custom_scenery_folder_name : " .. custom_scenery_folder_name)
							local file = open(path, "rb") -- r read mode and b binary mode
							if not file then return nil end
							--print("Found it")
							local content = file:read "*a" -- *a or *all reads the whole file
							file:close()
							return content
						end
						local custom_scenery_content = read_file(custom_scenery_folder_name)

						--if string.match(custom_scenery_content, "^100%s+.*") then
							if custom_scenery_content ~= nil then io.write(custom_scenery_content .. "\n") end
							-- simply concatenate, after all, it won't be a monster file, it just a few scneeries compared to global apts
						--end
					end
			  end



			-- remove bad lines
			io.input(SGES_parking_position_cache_CST) -- temporary cache
			io.output(SGES_runway_position_cache_CS)
			local icount = 1
			while true do
				local apt_content = io.read()
				if apt_content == nil then break end -- when the file is finished
				runway_position_description = string.match(apt_content, "^100%s+.*")
				--100 20.00 4 0 0.00 0 0 0 06 -06.05187360 -056.30345475    0    0 0 0 0 0 24 -06.04923751 -056.30098970    0    0 0 0 0 0

				-- WE ONLY RETAIN LINES CONCERNING PARKING POSITIONS
				-- ALSO we remove lines for ground vehicles positions
				--string.match(parking_position_description,"[fuel|crew|baggage|food|pushback|gpu|misc].*")
				if runway_position_description ~= nil then
					--print(runway_position_description)
					--io.write(runway_position_description .. "\n")
					--runway_end_position = string.match(runway_position_description, "%d%d%u-s+%--%d%d%.%d%d%d%d%d%d%d%ds+%--%d%d%.%d%d%d%d%d%d%d%ds+%d%d%u-s+%--%d%d%.%d%d%d%d%d%d%d%ds+%--%d%d%.%d%d%d%d%d%d%d%d")
					--runway_end_position = string.match(runway_position_description, "%d%d?%us+%d%d%.%d*s+?%-%d%*.%d*s+?%-%d%*.%d*")
					local pattern = "%d%d%u-%s+%--%d+%.%d*%s+%--%d+%.%d*%s"
					runway_end_position = string.match(runway_position_description, pattern)
					runway_end_position2 = string.match(runway_position_description:reverse(), "%s%d%d*%.%d+%--%s+%d*%.%d+%--%s+%u-%d%d%s") --catch the last occurence

				   if runway_end_position ~= nil then io.write(runway_end_position .. "\n")  end
				   if runway_end_position2 ~= nil then io.write(string.sub(runway_end_position2:reverse(),2) .. "\n")  end
				end
				icount = icount + 1
			end
		end






		if includeGlobalRunways then
			print("[Ground Equipment " .. version_text_SGES .. "]  CREATING Runways (Global Sc)")
			-- to ease calculation time on the go
			io.input(global_apt_dat)
			io.output(SGES_runway_position_cache)
			local count = 1
			local failed = 0
			local angularDeviationGrosscheck = 22
			--if IsXPlane12 then angularDeviationGrosscheck = 32 end -- be more gentle in the last sim
			--~ local angularDeviationGrosscheck = 359
			local angularDeviationGrosscheck = 30
			while true do
				local apt_content = io.read()
				if apt_content == nil then break end -- when the file is finished
				runway_position_description = string.match(apt_content, "^100%s+.*")

				--100 20.00 4 0 0.00 0 0 0 06 -06.05187360 -056.30345475    0    0 0 0 0 0 24 -06.04923751 -056.30098970    0    0 0 0 0 0

				--[[
				100 60.00 1 0 0.00 1 3 0 09L  49.02471900  002.52489200    0    0 3 2 1 0 27R  49.02669400  002.56168900    0   66 3 2 1 0 -- XP11 LFPG
				100 60.00 1 0 0.00 1 3 0 09L 49.0247190 2.5248920 0 0 3 2 1 0 27R 49.0266940 2.5616890 0 66 3 2 1 0 -- XP12 LFPG

				-->
				100 60.00 1 0 0.00 1 3 0 09L  49.02471900  002.52489200    0    0 3 2 1 0 27R  49.02669400  002.56168900    0   66 3 2 1 0 -- XP11 LFPG
				100 60.00 1 0 0.00 1 3 0 09L  49.0247190     2.5248920     0    0 3 2 1 0 27R  49.0266940     2.5616890     0   66 3 2 1 0 -- XP12 LFPG

				leading zero have disappeared in XP12

				-- US airports are not presented with leading zero to in the databank : be carefull for the regex

				1     13 0 0 KJFK John F Kennedy Intl
				1302 city New York
				100 60.96 2 0 0.00 1 3 0 13R 40.6483670 -73.8167280 623 0 3 0 0 0 31L 40.6279870 -73.7717594 995 0 3 0 0 0
				100 46.02 1 0 0.00 1 3 0 13L 40.6577704 -73.7902515 277 0 3 2 1 0 31R 40.6437240 -73.7592717 314 0 3 8 1 0
				100 60.00 2 0 0.00 1 3 0  4L 40.6220201 -73.7855838 140 0 3 0 0 1 22R 40.6505139 -73.7633201 1044 0 3 0 0 0
				100 60.96 1 0 0.00 1 3 0  4R 40.6254250 -73.7703472 0 0 3 2 1 0 22L 40.6452361 -73.7548639 0 0 3 2 1 0
				--]]

				-- WE ONLY RETAIN LINES CONCERNING PARKING POSITIONS
				-- ALSO we remove lines for ground vehicles positions
				--string.match(parking_position_description,"[fuel|crew|baggage|food|pushback|gpu|misc].*")
				if runway_position_description ~= nil then

				   local runwayEnd1_Lat = nil -- prepares the protection
				   local runwayEnd2_Lat = nil
				   local runwayEnd1_Lon = nil
				   local runwayEnd2_Lon = nil
				   local Runway_numbers = nil
				   local Runway2_numbers = nil
				   local RunwayHDG_crosscheck = nil
				   local Runway2HDG_crosscheck = nil

					--~ local pattern         = "%d%d%u-%s+%--%d+%.%d*%s+%--%d+%.%d*%s"
					--~ local reverse_pattern = "%s%d%d*%.%d+%--%s+%d*%.%d+%--%s+%u-%d%d%s"
					-- above worked but not for the US airports without leading zeros


					local pattern         = "%d*%d%u-%s+%--%d+%.%d*%s+%--%d+%.%d*%s"
					local reverse_pattern = "%d%d*%.%d+%--%s+%d*%.%d+%--%s+%u-%d%d*%s"

					runway_end_position  = string.match(runway_position_description, pattern)
					runway_end_position2 = string.match(runway_position_description:reverse(), reverse_pattern) --catch the last occurence
				   --if runway_end_position ~= nil then io.write("runway_end_position " .. runway_end_position .. "\n") end

				   -- compute runway heading
				   if runway_end_position ~= nil and runway_end_position2 ~= nil then

						runwayEnd1_Lat = tonumber(string.match(runway_end_position, "%d*%d%u-%s+(%--%d+%.%d+)%s+%--%d+%.%d"))
						runwayEnd2_Lat = tonumber(string.match(runway_end_position2:reverse(), "%d*%d%u-%s+(%--%d+%.%d+)%s+%--%d+%.%d"))
						runwayEnd1_Lon = tonumber(string.match(runway_end_position, "%d*%d%u-%s+%--%d+%.%d+%s+(%--%d+%.%d+)"))
						runwayEnd2_Lon = tonumber(string.match(runway_end_position2:reverse(), "%d*%d%u-%s+%--%d+%.%d+%s+(%--%d+%.%d+)"))

						Runway_numbers = string.match(runway_end_position, "(%d*%d)%u-%s+%--%d+%.%d+%s+%--%d+%.%d+")
						Runway2_numbers = string.match(runway_end_position2:reverse(), "(%d*%d)%u-%s+%--%d+%.%d+%s+%--%d+%.%d+")

						if Runway_numbers ~= nil then  RunwayHDG_crosscheck = tonumber(Runway_numbers) * 10 end
						if Runway2_numbers ~= nil then Runway2HDG_crosscheck = tonumber(Runway2_numbers) * 10 end


						--~ if Runway_numbers ~= nil then  RunwayHDG_crosscheck = string.format("%02d",tonumber(Runway_numbers)) * 10 end
						--~ if Runway2_numbers ~= nil then Runway2HDG_crosscheck = string.format("%02d",tonumber(Runway_numbers)) * 10 end


						if runwayEnd1_Lat ~= nil and runwayEnd1_Lon ~= nil and runwayEnd2_Lat ~= nil and runwayEnd2_Lon ~= nil then -- protec the operation

							bearing = math.ceil(calc_bearing(runwayEnd1_Lat, runwayEnd1_Lon, runwayEnd2_Lat, runwayEnd2_Lon) + 0.5)
							--print("bearing = math.ceil(calc_bearing(" .. runwayEnd1_Lat .. ", " .. runwayEnd1_Lon .. ", " .. runwayEnd2_Lat .. ", " .. runwayEnd2_Lon ..") + 0.5)")
						else bearing = -9999
						end


						if runway_end_position ~= nil and Runway_numbers ~= nil and bearing > RunwayHDG_crosscheck - angularDeviationGrosscheck and bearing < RunwayHDG_crosscheck + angularDeviationGrosscheck  then
							--~ if bearing == 1 or bearing == 181 then
								--~ io.write(runway_end_position .. ";" ..  tonumber(Runway_numbers) * 10 .. ";bearing estimation\n")
							--~ else
								io.write(runway_end_position .. ";" .. string.format("%03d",bearing) .. ";\n")
							--~ end
						else
							--print("FAILED CHECK " .. runway_end_position .. ";" .. bearing .. ";")
							--io.write("FAILED CHECK " .. runway_end_position .. ";" .. bearing .. ";\n")
							--~ io.write(string.sub(runway_end_position2:reverse(),2) .. ";" .. tonumber(Runway_numbers) * 10  .. ";\n")
								--~ io.write(runway_end_position .. ";" ..  tonumber(Runway_numbers) * 10 .. ";bearing estimation after bearing calc failed " .. bearing .. "\n")
							failed = failed + 1
						 end

						if bearing > 180 then bearing = bearing - 180 else bearing = bearing + 180 end -- reverse the calculated bearing to write the opposite runway end of the runway

						if runway_end_position2 ~= nil and Runway2_numbers ~= nil and bearing > Runway2HDG_crosscheck - angularDeviationGrosscheck and bearing < Runway2HDG_crosscheck + angularDeviationGrosscheck   then
							--~ if bearing == 1 or bearing == 181 then
								--~ io.write(string.sub(runway_end_position2:reverse(),2) .. ";" .. tonumber(Runway2_numbers) * 10 .. ";reverse bearing estimation\n")
							--~ else
								io.write(string.sub(runway_end_position2:reverse(),2) .. ";" .. string.format("%03d",bearing) .. ";\n")
							--~ end
						else
							--print("FAILED CHECK (rev) " .. runway_end_position .. ";" .. bearing .. ";")
							--~ io.write(string.sub(runway_end_position2:reverse(),2) .. ";" .. tonumber(Runway2_numbers) * 10  .. ";\n")
							--~ io.write(string.sub(runway_end_position2:reverse(),2) .. ";" .. tonumber(Runway2_numbers) * 10 .. ";reverse bearing estimation after bearing calc failed " .. bearing .."\n")
							failed = failed + 1
						 end

					   -- We needed to filter :
						--~ 23 -26.11084175  149.96021169 ;1;
						--~ 23 -26.11084175  149.96021169 ;181;
						--~ 19  38.19792807 -090.38492228 ;1;
						--~ 19  38.19792807 -090.38492228 ;181;
					    runwayEnd1_Lat = nil -- prepares the protection
						runwayEnd2_Lat = nil
						runwayEnd1_Lon = nil
						runwayEnd2_Lon = nil
						Runway_numbers = nil
						Runway2_numbers = nil

						-- KJFK becomes :
						--~ 13R 40.6483670 -73.8167280 ;122;
						--~ 31L 40.6279870 -73.7717594;302;
						--~ 13L 40.6577704 -73.7902515 ;122;
						--~ 31R 40.6437240 -73.7592717;302;
						--~ 4L 40.6220201 -73.7855838 ;032;
						--~ 22R 40.6505139 -73.7633201;212;
						--~ 4R 40.6254250 -73.7703472 ;032;
						--~ 22L 40.6452361 -73.7548639;212;
				   end
				end
				count = count + 1
			end


			print("Excluded " .. failed .. " lines which failed the grosscheck between runway number and runway calculated bearing.")
		end
	end
	bearing = -99

	--add_macro("SGES : refresh runway cache", " create_runway_position_cache() ")



	--------------------------------------------------------------------------------

	--------------------------------------------------------------------------------



-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
--                      MARSHALLER MODULE
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////





		--------------------------------------------------------------------------------

	Prefilled_StopSignObject = 	SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/3d_marshaller_animated/3DMarshaller_blender.obj" -- marshaller by Paul Mort on "the Org".
	Prefilled_StopSignReachingObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/3d_marshaller_animated/3DMarshaller_blender_end.obj" -- by Paul Mort on "the Org".
	Prefilled_StopSignFixedObject = SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/3d_marshaller_animated/3DMarshaller_blender_ac3d_static.obj" -- by Paul Mort on "the Org".
	StopSignObject = 	Prefilled_StopSignObject -- INIT

	function load_StopSign()
		if StopSign_show_only_once then
		   XPLM.XPLMLoadObjectAsync(StopSignObject,
					function(inObject, inRefcon)
						TargetMarker_instance[1] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						rampservicerefStopSign = inObject
					end,
					inRefcon )
		   --~ XPLM.XPLMLoadObjectAsync(Prefilled_StopSignArms,
					--~ function(inObject, inRefcon)
						--~ TargetMarker_instance[2] = XPLM.XPLMCreateInstance(inObject, datarefs_addr)
						--~ rampservicerefArms = inObject
					--~ end,
					--~ inRefcon )
			--~ print("load marshaller")
			-- reset for next cycle
			StopSignObject = 	Prefilled_StopSignObject
			StopSign_show_only_once = false

		end
	end



	function service_object_physics_Marshaller() -- The Marshaller position
		if StopSign_chg == true then
			if show_StopSign then
				--~ print("command load marshaller")
				load_StopSign()
			else
				if BeltLoaderFwdPosition >= 14 and show_Stairs then
					show_Stairs = false
					Stairs_chg = true
				end
				--~ print("command unload marshaller")
				if TargetMarker_instance[1] ~= nil then _,TargetMarker_instance[1],rampservicerefStopSign = common_unload("StopSign",TargetMarker_instance[1],rampservicerefStopSign) end
				if TargetMarker_instance[2] ~= nil then StopSign_chg,TargetMarker_instance[2],rampservicerefArms = common_unload("Arms",TargetMarker_instance[2],rampservicerefArms) end
				--unload_StopSign()
			end
			if TargetMarker_instance[1] ~= nil and retained_parking_position_heading ~= nil and TargetMarkerX_stored ~= nil then
				-- POSITIVE LEFT < x > NEGATIVE RIGHT
				-- POSITIVE FWD < z > NEGATIVE AFT()
				--~ print("command draw marshaller")
				local x = 0
				local z = 8.5
				if BeltLoaderFwdPosition > 5 then x = 1 z = 15 end -- for airliner, make him backward
				if BeltLoaderFwdPosition > 14 then x = 1 z = 17 end -- for airliner, make him backward
				local h = 0
				-- when the follow me is visible, move the marshaller a bit to the side :
				if show_FM then x = 2 h = -7 end
				if TargetMarker_instance[1] ~= nil  then StopSign_chg = draw_marshaller_object(x,z,h,TargetMarker_instance[1],"StopSign") end
				if TargetMarker_instance[2] ~= nil  then StopSign_chg = draw_marshaller_object(x,z,h,TargetMarker_instance[2],"Arms") end -- optional

				if BeltLoaderFwdPosition >= 14 and show_StopSign and not show_Stairs then
				-- Force making the marshaller stairs appear
					show_Stairs = true
					Stairs_chg = true
				end
			end
		end

	end


	function Marshaller_stand_distance_calc(plane_x, plane_z, in_target_x, in_target_z, in_heading, VDGS_y ) -- the VDGS already had a calculation function that I didn't want to touch
		local  in_delta_x = plane_x - in_target_x
		local in_delta_z = plane_z - in_target_z
		local stand_distance = math.sqrt ( (in_delta_x ^ 2) + (in_delta_z ^ 2) )
		return (stand_distance/10)+0.5,stand_distance -- the movement quantify the distance to the parking stand
	end -- that function is used in sub modules also.

	function SayInfoOnRampTargetMarker() --IAS24



		if show_TargetMarker or guidance_active then

			local max_allowable_differential_position = 0.3
			if BeltLoaderFwdPosition < 5 then max_allowable_differential_position = 0.35 end
			if BeltLoaderFwdPosition >= 18 then max_allowable_differential_position = 0.5 end
			if automatic_marshaller_requested and custom_scenery_only then max_allowable_differential_position = 3*max_allowable_differential_position
			elseif automatic_marshaller_requested then max_allowable_differential_position = 4*max_allowable_differential_position end

			local distance_factor = 90
			-- if the marshaller is requested without follow-me vehicle, I'll make him appear early
			if direct_Marshaller then
				distance_factor = 180
			end


			_,distance_to_sges_stand =	 Marshaller_stand_distance_calc(NosePositionX, NosePositionZ, TargetMarkerX_stored, TargetMarkerZ_stored, sges_gs_plane_head[0], 0)


			if distance_to_sges_stand < distance_factor and approaching_TargetMarker == 0 then
				approaching_TargetMarker = 1
				-- this step is safety because it can triggered sometimes before marker position reinitialization.
				-- so keep it silent
				--~ print("approaching_TargetMarker = 1,  distance_to_sges_stand = " .. distance_to_sges_stand .. "------------------------------------------------------")

				if not show_VDGS then
					show_StopSign = true  -- show_StopSign is actually a human figure
					StopSign_chg = true
					if BeltLoaderFwdPosition >= 14 then -- only upon a change of parking place make the marshaller stairs appear
						show_Stairs = true
						Stairs_chg = true
					end
				end
				guidance_active = true
				automatic_marshaller_already_requested_once = true -- forbids the automatic search which spoils the experience at this point
			end

			if distance_to_sges_stand < 17 and approaching_TargetMarker == 1 then
				approaching_TargetMarker = 2
				-- for the follow me car
			end

			if distance_to_sges_stand < 15 and approaching_TargetMarker == 2 then
				guidance_active = true
				approaching_TargetMarker = 3.5
				--~ print("approaching_TargetMarker = 2,  distance_to_sges_stand = " .. distance_to_sges_stand)
				--print("Marshaller : 3")
			end

			if distance_to_sges_stand <=3 and approaching_TargetMarker == 3.5 then
				--print("Marshaller : 1")
				approaching_TargetMarker = 3.9
				--~ print("approaching_TargetMarker = 4,  distance_to_sges_stand = " .. distance_to_sges_stand)
				if not show_VDGS then
					StopSign_chg,TargetMarker_instance[1],rampservicerefStopSign = common_unload("StopSign",TargetMarker_instance[1],rampservicerefStopSign)
					StopSignObject = 	Prefilled_StopSignReachingObject
					show_StopSign = true -- changing person Prefilled_StopSignFixedObject if not VDGS
					StopSign_chg = true
					StopSign_show_only_once = true
				end
				store_distance_to_sges_stand = distance_to_sges_stand
			end

			if store_distance_to_sges_stand ~= nil and distance_to_sges_stand > store_distance_to_sges_stand and approaching_TargetMarker == 3.9 then
				approaching_TargetMarker = 4 -- emergency exit to the STOP situation, when not passed below distance 0.7
				print("Marshaller : exit do to distance > threshold (i.e. the backup exit).")
			end

			if distance_to_sges_stand <0.7 and approaching_TargetMarker == 3.9 then
				approaching_TargetMarker = 4
				if not show_VDGS then
					StopSign_chg,TargetMarker_instance[1],rampservicerefStopSign = common_unload("StopSign",TargetMarker_instance[1],rampservicerefStopSign)
					StopSignObject = 	Prefilled_StopSignFixedObject
					show_StopSign = true -- changing person Prefilled_StopSignFixedObject if not VDGS
					StopSign_chg = true
					StopSign_show_only_once = true
				end
			end


			if approaching_TargetMarker == 4 then -- save position

				-- when it's a reducing it's ok.
				-- we are looking for the minimum of the function
				-- when it's increasing, we are distancing the reference point

				-- as soon as the new diff is greater than the previous value, raise a flag !
				-- we anticipate slightly
				if distance_to_sges_stand > store_distance_to_sges_stand or distance_to_sges_stand < 0.6 then
						if SGES_sound and not show_VDGS then
							play_sound(Stop_sound)
						end
						print("Marshaller : Stop")

						--~ print("approaching_TargetMarker = 4.5,  distance_to_sges_stand = " .. distance_to_sges_stand)
						show_TargetMarker = false
						TargetMarker_chg = true
						Mashaller_available = false
						automatic_marshaller_requested = false
						-----------------------
						--show_Bus = l_newval
						--Bus_chg = true
						--show_GPU = l_newval
						--GPU_chg = true
						--show_Cart = l_newval
						--Cart_chg = true
						--show_Cones = l_newval
						--Cones_chg = true
						store_diff_X = 900000
						store_diff_Z = 900000
						-- ////////////////// EXIT 1 ///////////////////////////
						guidance_active = false
				end
				-- store the current distance for the next round
				store_distance_to_sges_stand = distance_to_sges_stand
			end

		end


	end

	function draw_marshaller_object(placeToBeX,placeToBeZ,object_hdg_corr,Instance,object_name)
		-- HERE, z is lateral
		if object_name ~= nil and Instance ~= nil and placeToBeX ~= nil and placeToBeZ ~= nil then
			if object_hdg_corr == nil then object_hdg_corr = 0 end
			local reference_x = TargetMarkerX_stored
			local reference_z = TargetMarkerZ_stored
			local reference_heading = sges_gs_plane_head[0]
			if automatic_marshaller_requested then
				reference_heading = retained_parking_position_heading
			end

			if (TargetMarkerX_stored == nil or TargetMarkerX_stored == nil) and retained_parking_position_heading_backup ~= nil and TargetMarkerZ_backup ~= nil then
				if automatic_marshaller_requested then
					reference_heading = retained_parking_position_heading_backup
				else
					reference_heading = sges_gs_plane_head[0]
				end
				reference_x = TargetMarkerX_backup
				reference_z = TargetMarkerZ_backup
				print("[Ground Equipment " .. version_text_SGES .. "] Drawing a Marshaller object was made with a backup location. " .. object_name)
			end

			coordinates_of_adjusted_ref_rampservice(reference_x, reference_z, placeToBeX, placeToBeZ, reference_heading)
			objpos_addr, float_addr, wetness = OnScenery(g_shifted_x,g_shifted_z,g_shifted_y,reference_heading+object_hdg_corr,nil,object_name)
			local 	changed = object_name .. "_chg"

			if wetness == 0 then
				XPLM.XPLMInstanceSetPosition(Instance, objpos_addr, float_addr)
			else
				print("[Ground Equipment " .. version_text_SGES .. "] Placing the marshaller on scenery was prevented because terrain is water. That's desirable.")
			end
			objpos_value[0].roll = 0
			objpos_value[0].pitch = 0
			changed = false
			return changed
		elseif placeToBeZ == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a marshaller object but couldn't, due to a missing z coordinate.")
		elseif placeToBeX == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a marshaller object but couldn't, due to a missing x coordinate.")
		elseif object_name == nil then
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a marshaller object but couldn't, due to a missing name.")
		else
			print("[Ground Equipment " .. version_text_SGES .. "]  We wanted to draw a marshaller object but couldn't (missing instance).")
		end
	end



-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////
-- //////////////////////////////////////////////////////////////////////////////







	----------------------------------

	show_Automatic_sequence_start = false
	SGES_Automatic_sequence_start_flight_time_sec = SGES_total_flight_time_sec + 9999
	if sequence_debug_factor == nil then sequence_debug_factor = 1 end -- must be one in normal operaiton, 4 for the developper testing the sequences
	function Automatic_sequence_start()
	   if show_Automatic_sequence_start and SGES_total_flight_time_sec < 3600 then
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1/sequence_debug_factor) and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (3/sequence_debug_factor) and show_Chocks == false then
				print("[Ground Equipment " .. version_text_SGES .. "] Automatic_departure_sequence_start")
				if protect_the_aircraft then
					protect_the_aircraft = false
					StairsXPJ_chg 	= true
					StairsXPJ2_chg 	= true
					--~ StairsXPJ3_chg	= true
				end
				--~ StairsXPJ3_chg	= true
				show_Chocks = true Chocks_chg = true
			end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (3/sequence_debug_factor)  and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (6/sequence_debug_factor) and BeltLoaderFwdPosition > 3 and show_StairsXPJ  == false and stairs_authorized then show_StairsXPJ = true StairsXPJ_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (4/sequence_debug_factor)  and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (9/sequence_debug_factor) and BeltLoaderFwdPosition > 3 and SecondStairsFwdPosition ~= -30  and show_StairsXPJ2  == false then show_StairsXPJ2 = true StairsXPJ2_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (10/sequence_debug_factor)  and show_Cleaning  == false then show_Cleaning = true Cleaning_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (60/sequence_debug_factor)  and show_People4 == false then show_People4 = true People4_chg = true end -- pilot
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (80/sequence_debug_factor)   and show_FUEL == false then show_FUEL = true FUEL_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (140/sequence_debug_factor)  and show_Cones == false then show_Cones = true Cones_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (300/sequence_debug_factor)  and show_People1 == false then show_People1 = true People1_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (400/sequence_debug_factor)  and show_People2 == false then show_People2 = true People2_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (430/sequence_debug_factor)  and show_RearBeltLoader == false and BeltLoaderRearPosition ~= nil then show_RearBeltLoader = true RearBeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (550/sequence_debug_factor)  and show_BeltLoader == false then show_BeltLoader = true BeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (600/sequence_debug_factor)  and show_Cart == false then show_Cart = true Cart_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (610/sequence_debug_factor)  and show_People3 == false then show_People3 = true People3_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (660/sequence_debug_factor)  and show_Bus == false and stairs_authorized and terminate_passenger_action == false then show_Bus = true Bus_chg = true end

			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (570/sequence_debug_factor)  and show_Cleaning  == true then show_Cleaning = false Cleaning_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (680/sequence_debug_factor)   and show_FUEL == true then show_FUEL = false FUEL_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (678/sequence_debug_factor)  and show_People4 == true then show_People4 = false People4_chg = true end -- pilot
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (800/sequence_debug_factor)  and show_Pax == true then terminate_passenger_action = true end -- remove the pax and bus, changed April 2024
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (918/sequence_debug_factor)  and show_Cart == true then show_Cart = false Cart_chg = true show_Baggage = false Baggage_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (950/sequence_debug_factor)  and show_Bus == true then show_Bus = false Bus_chg = true show_Pax = false    Pax_chg = true  end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1020/sequence_debug_factor)  and show_BeltLoader == true then show_BeltLoader = false BeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1040/sequence_debug_factor)  and show_RearBeltLoader == true then show_RearBeltLoader = false RearBeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1079/sequence_debug_factor)  and show_StairsXPJ  == true then show_StairsXPJ = false StairsXPJ_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1080/sequence_debug_factor)  and show_Cones == true then
				show_Cones = false Cones_chg = true
			end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1081/sequence_debug_factor)  and show_Chocks == true then show_Chocks = false Chocks_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1083/sequence_debug_factor)  and show_People3 == true then show_People3 = false People3_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1084/sequence_debug_factor)  and show_StairsXPJ2  == true then show_StairsXPJ2 = false StairsXPJ2_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1084/sequence_debug_factor)  and show_StairsXPJ3  == true then show_StairsXPJ3 = false StairsXPJ3_chg = true end --IAS24
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1085/sequence_debug_factor)  and show_People1 == true then show_People1 = false People1_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1087/sequence_debug_factor)  and show_People2 == true then show_People2 = false People2_chg = true  show_Automatic_sequence_start = false print("[Ground Equipment " .. version_text_SGES .. "] Automatic ground services sequence ends.") end
	    elseif show_Automatic_sequence_start and SGES_total_flight_time_sec >= 3600 then
			local sequence_user_factor = sequence_debug_factor -- we will default to max duration but we don't want to ultimately loose the user configuration, save that now.
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1/sequence_debug_factor) and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (3/sequence_debug_factor) and show_Chocks == false then
				if protect_the_aircraft then
					protect_the_aircraft = false
					StairsXPJ_chg 	= true
					StairsXPJ2_chg 	= true
					--~ StairsXPJ3_chg	= true
				end
				if sequence_user_factor <= 1 then
					print("[Ground Equipment " .. version_text_SGES .. "] Automatic arrival and turn-around sequence starts, defaulting to its maximum duration (~25 minutes).")
					sequence_debug_factor = 0.75 -- always default to max duration
				else
					print("[Ground Equipment " .. version_text_SGES .. "] Automatic arrival and turn-around sequence starts, using user settings for its duration.")
				end
				SGES_gui_sequence_chronology = math.floor(((SGES_Automatic_sequence_start_flight_time_sec+1140-SGES_total_flight_time_sec)/60)/sequence_debug_factor)
				show_Chocks = true Chocks_chg = true
			end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (3/sequence_debug_factor)  and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (6/sequence_debug_factor) and BeltLoaderFwdPosition > 3 and show_StairsXPJ  == false and stairs_authorized then show_StairsXPJ = true StairsXPJ_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (4/sequence_debug_factor)  and SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (9/sequence_debug_factor) and BeltLoaderFwdPosition > 3 and SecondStairsFwdPosition ~= -30  and show_StairsXPJ2  == false then show_StairsXPJ2 = true StairsXPJ2_chg = true end
			-- deboarding
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (10/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (15/sequence_debug_factor) and show_Cones == false then show_Cones = true Cones_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (15/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (20/sequence_debug_factor) and show_People1 == false then show_People1 = true People1_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (20/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (25/sequence_debug_factor)  and show_People2 == false then show_People2 = true People2_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (23/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (28/sequence_debug_factor)  and show_BeltLoader == false then show_BeltLoader = true BeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (27/sequence_debug_factor) and
				SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (32/sequence_debug_factor)  and show_RearBeltLoader == false and BeltLoaderRearPosition ~= nil then  show_RearBeltLoader = true RearBeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (30/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (35/sequence_debug_factor)  and show_Bus == false and stairs_authorized then show_Bus = true Bus_chg = true  end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (40/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (45/sequence_debug_factor) and show_People4 == false then show_People4 = true People4_chg = true end -- pilotRearBeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (60/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (65/sequence_debug_factor) and show_Cart == false then show_Cart = true Cart_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (180/sequence_debug_factor) and
			  SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (185/sequence_debug_factor) and show_Pax == true then terminate_passenger_action = true end -- remove the pax and bus, changed April 2024
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (290/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (290/sequence_debug_factor) and show_People3 == false then show_People3 = true People3_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (300/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (305/sequence_debug_factor)  and show_People4 == true then show_People4 = false People4_chg = true end -- pilot
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (360/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (365/sequence_debug_factor) and show_Cleaning  == false then show_Cleaning = true Cleaning_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (390/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (395/sequence_debug_factor)  and show_FUEL == false then show_FUEL = true FUEL_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (450/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (455/sequence_debug_factor) and show_Cart == true then show_Cart = false Cart_chg = true show_Baggage = false Baggage_chg = true end

			-- Reboarding
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (600/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (605/sequence_debug_factor) and show_Bus == true then show_Bus = false Bus_chg = true show_Pax = false    Pax_chg = true  end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (600/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (605/sequence_debug_factor)  and show_Cart == false then show_Cart = true Cart_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (660/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (665/sequence_debug_factor)  and show_Bus == false and terminate_passenger_action == false then show_Bus = true Bus_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (680/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (685/sequence_debug_factor) and show_Cleaning  == true then show_Cleaning = false Cleaning_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (900/sequence_debug_factor) and
			SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (905/sequence_debug_factor)  and show_FUEL == true then show_FUEL = false FUEL_chg = true end
			-- finish the boarding
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1000/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1005/sequence_debug_factor) and show_Pax == true then terminate_passenger_action = true end -- remove the pax and bus, changed April 2024
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1032/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1037/sequence_debug_factor)  and show_Cart == true then show_Cart = false Cart_chg = true show_Baggage = false Baggage_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1050/sequence_debug_factor) and
				SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1055/sequence_debug_factor)  and show_BeltLoader == true then show_BeltLoader = false BeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1055/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1060/sequence_debug_factor) and show_RearBeltLoader == true then show_RearBeltLoader = false RearBeltLoader_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1060/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1065/sequence_debug_factor) and show_StairsXPJ  == true then show_StairsXPJ = false StairsXPJ_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1065/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1070/sequence_debug_factor) and show_Chocks == true then show_Chocks = false Chocks_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1070/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1075/sequence_debug_factor) and show_People3 == true then show_People3 = false People3_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1075/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1080/sequence_debug_factor) and show_StairsXPJ2  == true then show_StairsXPJ2 = false StairsXPJ2_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1077/sequence_debug_factor) and --IAS24
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1080/sequence_debug_factor) and show_StairsXPJ3  == true then show_StairsXPJ3 = false StairsXPJ3_chg = true end --IAS24
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1080/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1085/sequence_debug_factor) and show_People1 == true then show_People1 = false People1_chg = true end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1085/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1090/sequence_debug_factor) and show_Cones == true then	show_Cones = false Cones_chg = true		end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1087/sequence_debug_factor) and
			 SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1092/sequence_debug_factor) and show_People2 == true then show_People2 = false People2_chg = true  sequence_debug_factor = sequence_user_factor  print("[Ground Equipment " .. version_text_SGES .. "] Automatic (arrival/turnaround) ground services sequence ends.") end
			if SGES_total_flight_time_sec > SGES_Automatic_sequence_start_flight_time_sec + (1088/sequence_debug_factor) and
			SGES_total_flight_time_sec < SGES_Automatic_sequence_start_flight_time_sec + (1093/sequence_debug_factor) and show_Bus == true then show_Bus = false Bus_chg = true show_Pax = false    Pax_chg = true  show_Automatic_sequence_start = false end
		end
	end

	function exit_plugin_part3()
		if unload_SamObjects ~= nil then unload_SamObjects() end
		if unload_Front_Line_Objects ~= nil then unload_Front_Line_Objects() end
		automatic_display_EMS_acceptable = false
        if IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and show_Chocks then
            set("B742/INT_PA/set_gear_chokes",0)
        end
        set("sim/operation/override/override_wing_forces",0)
        if PLANE_ICAO == "AT76" and SGES_Author == "Kostas Koronakis, Dimitris Koronakis, Andrzej Borysewicz" then
            set("sim/operation/override/override_engine_forces",1)
        else 
            set("sim/operation/override/override_engine_forces",0)   
        end
        release_override_engine_forces_value = nil
        release_override_wing_forces_value = nil
	end

	function exit_plugin_part2()

		_,Force_instance[12],rampservicerefForce12 = common_unload("ForceVehicle",Force_instance[12],rampservicerefForce12)
		_,Force_instance[11],rampservicerefForce11 = common_unload("ForceVehicle",Force_instance[11],rampservicerefForce11)
		_,Force_instance[10],rampservicerefForce10 = common_unload("ForceVehicle",Force_instance[10],rampservicerefForce10)
		_,Force_instance[9],rampservicerefForce9 = common_unload("ForceVehicle",Force_instance[9],rampservicerefForce9)
		_,Force_instance[8],rampservicerefForce8 = common_unload("ForceVehicle",Force_instance[8],rampservicerefForce8)
		_,Force_instance[7],rampservicerefForce7 = common_unload("ForceVehicle",Force_instance[7],rampservicerefForce7)
		_,Force_instance[6],rampservicerefForce6 = common_unload("ForceVehicle",Force_instance[6],rampservicerefForce6)
		_,Force_instance[5],rampservicerefForce5 = common_unload("ForceVehicle",Force_instance[5],rampservicerefForce5)
		_,Force_instance[4],rampservicerefForce4 = common_unload("ForceVehicle",Force_instance[4],rampservicerefForce4)
		_,Force_instance[3],rampservicerefForce3 = common_unload("ForceVehicle",Force_instance[3],rampservicerefForce3)
		_,Force_instance[2],rampservicerefForce2 = common_unload("ForceVehicle",Force_instance[2],rampservicerefForce2)
		_,Force_instance[1],rampservicerefForce1 = common_unload("ForceVehicle",Force_instance[1],rampservicerefForce1)
        
		_,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
		_,FireVehicle_instance[2],rampserviceref71b = common_unload("FireVehicle",FireVehicle_instance[2],rampserviceref71b)
		_,FireVehicle_instance[1],rampserviceref71L = common_unload("FireVehicle",FireVehicle_instance[1],rampserviceref71L)
		_,Ship1_instance[1],rampserviceref81F = common_unload("Ship1",Ship1_instance[1],rampserviceref81F)
		_,Ship2_instance[1],rampserviceref82F = common_unload("Ship2",Ship2_instance[1],rampserviceref82F)
		Ponev_chg,Ponev_instance[0],rampservicerefPonev = common_unload("Ponev",Ponev_instance[0],rampservicerefPonev)
		TargetSelfPushback_chg,TargetSelfPushback_instance[0],rampservicerefTargetSelfPushback = common_unload("TargetSelfPushback",TargetSelfPushback_instance[0],rampservicerefTargetSelfPushback)
		Forklift_chg,Forklift_instance[0],rampservicerefForklift = common_unload("Forklift",Forklift_instance[0],rampservicerefForklift)
		PB_chg,GenericDriver_instance[0],rampservicerefGenericDriver = common_unload("GenericDriver",GenericDriver_instance[0],rampservicerefGenericDriver)
		if IsXPlane12 then CockpitLight_chg,CockpitLight_instance[0],rampservicerefCockpitLight =  common_unload("CockpitLight",CockpitLight_instance[0],rampservicerefCockpitLight) end
		AAR_chg,AAR_instance[0],rampservicerefAAR = common_unload("AAR",AAR_instance[0],rampservicerefAAR)
		_,Baggage_instance[0],rampservicerefBaggage = common_unload("Baggage",Baggage_instance[0],rampservicerefBaggage)
		_,Baggage_instance[1],rampservicerefBaggage1 = common_unload("Baggage1",Baggage_instance[1],rampservicerefBaggage1)
		_,Baggage_instance[2],rampservicerefBaggage2 = common_unload("Baggage2",Baggage_instance[2],rampservicerefBaggage2)
		_,Baggage_instance[3],rampservicerefBaggage3 = common_unload("Baggage3",Baggage_instance[3],rampservicerefBaggage3)
		_,Baggage_instance[6],rampservicerefBaggageRear = common_unload("BaggageRear",Baggage_instance[6],rampservicerefBaggageRear)
		_,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
		Baggage_chg,Baggage_instance[4],rampservicerefBaggage4 = common_unload("Baggage4",Baggage_instance[4],rampservicerefBaggage4)
		CargoULD_chg,Baggage_instance[5],rampservicerefBaggage5 = common_unload("CargoULD",Baggage_instance[5],rampservicerefBaggage5)
		StairsXPJ_chg,StairsXPJ_instance[0],rampserviceref300 = common_unload("StairsXPJ",StairsXPJ_instance[0],rampserviceref300)
		StairsXPJ_chg,StairsXPJ_instance[1],rampserviceref301 = common_unload("StairsXPJ",StairsXPJ_instance[1],rampserviceref301)
		Ramp_chg,StairsXPJ_instance[2],rampserviceref301b = common_unload("Ramp",StairsXPJ_instance[2],rampserviceref301b)
		StairsXPJ2_chg,StairsXPJ2_instance[0],rampserviceref302 = common_unload("StairsXPJ",StairsXPJ2_instance[0],rampserviceref302)
		StairsXPJ2_chg,StairsXPJ2_instance[1],rampserviceref303 = common_unload("StairsXPJ",StairsXPJ2_instance[1],rampserviceref303)
		StairsXPJ3_chg,StairsXPJ3_instance[0],rampserviceref304 = common_unload("StairsXPJ3",StairsXPJ3_instance[0],rampserviceref304)
		StairsXPJ3_chg,StairsXPJ3_instance[1],rampserviceref305 = common_unload("StairsXPJ31",StairsXPJ3_instance[1],rampserviceref305)
		_,Helicopters_instance[0],rampservicerefXP12Helicopter0 = common_unload("Helicopter",Helicopters_instance[0],rampservicerefXP12Helicopter0)
		Helicopters_chg,Helicopters_instance[1],rampservicerefXP12Helicopter1 = common_unload("Helicopter",Helicopters_instance[1],rampservicerefXP12Helicopter1)
		Helicopters_chg,Helicopters_instance[2],rampservicerefXP12Helicopter2 = common_unload("Helicopter",Helicopters_instance[2],rampservicerefXP12Helicopter2)
		Helicopters_chg,Helicopters_instance[3],rampservicerefXP12Helicopter3 = common_unload("Helicopter",Helicopters_instance[3],rampservicerefXP12Helicopter3)
		Submarine_chg,Submarine_instance[0],rampservicerefSubmarine = common_unload("Submarine",Submarine_instance[0],rampservicerefSubmarine)
		BulkLoader_chg,BeltLoader_instance[3],rampservicerefBulk =  common_unload("BulkLoader",BeltLoader_instance[3],rampservicerefBulk)
		exit_plugin_part3()
	end

	function exit_plugin()
		if not IsXPlane12 and SGES_sound then
			stop_sound(Engine_sound) -- looped sound
		end
		unload_probe()
		Cones_chg,Cones_instance[0],rampserviceref0 = common_unload("Cones",Cones_instance[0],rampserviceref0)
		Cones_chg,Cones_instance[1],rampserviceref3 = common_unload("Cones",Cones_instance[1],rampserviceref3)
		Cones_chg,Cones_instance[2],rampserviceref010 = common_unload("Cones",Cones_instance[2],rampserviceref010)
		Cones_chg,Cones_instance[3],rampservicerefBo = common_unload("Cones",Cones_instance[3],rampservicerefBo)
		Cones_chg,Cones_instance[4],rampservicerefBo4 = common_unload("Cones",Cones_instance[4],rampservicerefBo4)
		GPU_chg,GPU_instance[0],rampserviceref1 = common_unload("GPU",GPU_instance[0],rampserviceref1)
		_,FUEL_instance[0],rampserviceref2 = common_unload("FUEL",FUEL_instance[0],rampserviceref2)
		FUEL_chg,FUEL_instance[1],rampserviceref2FK = common_unload("FUELKIT",FUEL_instance[1],rampserviceref2FK)
		Cleaning_chg,Cleaning_instance[0],rampserviceref4 = common_unload("Cleaning",Cleaning_instance[0],rampserviceref4)
		_,Cleaning_instance[1],rampserviceref4L = common_unload("CleaningLight",Cleaning_instance[1],rampserviceref4L)
		Stairs_chg,Stairs_instance[0],rampserviceref6 = common_unload("Stairs",Stairs_instance[0],rampserviceref6)
		Bus_chg,Bus_instance[0],rampserviceref7 = common_unload("Bus",Bus_instance[0],rampserviceref7)
		Bus_chg,Bus_instance[1],rampserviceref7L = common_unload("BusLight",Bus_instance[1],rampserviceref7L)
		Catering_chg,Catering_instance[0],rampserviceref8 = common_unload("Catering",Catering_instance[0],rampserviceref8)
		Catering_chg,Catering_instance[1],rampserviceref8h = common_unload("CateringHighPart",Catering_instance[1],rampserviceref8h)
		Catering_chg,Catering_instance[2],rampserviceref8hE = common_unload("CateringElevator",Catering_instance[2],rampserviceref8hE)
		PRM_chg,PRM_instance[0],rampservicerefPRM = common_unload("PRM",PRM_instance[0],rampservicerefPRM)
		PRM_chg,PRM_instance[1],rampservicerefPRM2 = common_unload("CateringHighPart",PRM_instance[1],rampservicerefPRM2)
		FM_chg,FM_instance[0],rampserviceref53 = common_unload("FM",FM_instance[0],rampserviceref53)
		FireVehicle_chg,FireVehicle_instance[0],rampserviceref71 = common_unload("FireVehicle",FireVehicle_instance[0],rampserviceref71)
		ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
		FireSmoke_chg,FireSmoke_instance[0],rampserviceref710 = common_unload("FireSmoke",FireSmoke_instance[0],rampserviceref710)
		ULDLoader_chg,ULDLoader_instance[0],rampserviceref72 = common_unload("ULDLoader",ULDLoader_instance[0],rampserviceref72)
		ULDLoader_chg,ULDLoader_instance[1],rampserviceref722 = common_unload("ULDLoader",ULDLoader_instance[1],rampserviceref722)
		ULDLoader_chg,ULDLoader_instance[2],rampserviceref7222 = common_unload("ULDLoaderplateRear",ULDLoader_instance[2],rampserviceref7222)
		People1_chg,People1_instance[0],rampserviceref73 = common_unload("People1",People1_instance[0],rampserviceref73)
		People2_chg,People2_instance[0],rampserviceref74 = common_unload("People2",People2_instance[0],rampserviceref74)
		People3_chg,People3_instance[0],rampserviceref75 = common_unload("People3",People3_instance[0],rampserviceref75)
		People4_chg,People4_instance[0],rampserviceref76 = common_unload("People4",People4_instance[0],rampserviceref76)
		Ship1_chg,Ship1_instance[0],rampserviceref81 = common_unload("Ship1",Ship1_instance[0],rampserviceref81)
		Ship2_chg,Ship2_instance[0],rampserviceref82 = common_unload("Ship2",Ship2_instance[0],rampserviceref82)
		Chocks_chg,Chocks_instance[1],rampserviceref92 = common_unload("Chock2",Chocks_instance[1],rampserviceref92)
		Chocks_chg,Chocks_instance[2],rampserviceref93 = common_unload("Chock3",Chocks_instance[2],rampserviceref93)
		Chocks_chg,Chocks_instance[0],rampserviceref91 = common_unload("Chocks",Chocks_instance[0],rampserviceref91)
		BeltLoader_chg,BeltLoader_instance[0],rampserviceref5 =  common_unload("BeltLoader",BeltLoader_instance[0],rampserviceref5)
		Cart_chg,BeltLoader_instance[1],rampserviceref9 = common_unload("Cart",BeltLoader_instance[1],rampserviceref9)
		Deice_chg,Deice_instance[0],rampserviceref100 = common_unload("Deice",Deice_instance[0],rampserviceref100)
		Deice_chg,Deice_instance[1],rampserviceref101 = common_unload("Deice",Deice_instance[1],rampserviceref101)
		Deice_chg,Deice_instance[2],rampserviceref102 = common_unload("Deice",Deice_instance[2],rampserviceref102)
		Light_chg,Light_instance[0],rampserviceref200 = common_unload("Light",Light_instance[0],rampserviceref200)
		TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker)
		StopSign_chg,TargetMarker_instance[1],rampservicerefStopSign = common_unload("StopSign",TargetMarker_instance[1],rampservicerefStopSign)
		StopSign_chg,TargetMarker_instance[2],rampservicerefArms = common_unload("Arms",TargetMarker_instance[2],rampservicerefArms)
		PB_chg,PB_instance[0],rampservicerefPB = common_unload("Pushback",PB_instance[0],rampservicerefPB)
		PB_chg,PB_instance[1],rampservicerefPB1 = common_unload("PB",PB_instance[1],rampservicerefPB1)
		ASU_chg,ASU_ACU_instance[0],rampservicerefASU_ACU = common_unload("ASU",ASU_ACU_instance[0],rampservicerefASU_ACU)
		ASU_chg,ASU_ACU_instance[1],rampservicerefASU_ACU1 = common_unload("duct",ASU_ACU_instance[1],rampservicerefASU_ACU1)
		RearBeltLoader_chg,BeltLoader_instance[2],rampservicerefRBL =  common_unload("RearBeltLoader",BeltLoader_instance[2],rampservicerefRBL)
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[0],rampservicerefXP12Carrier =  common_unload("XP12Carrier",XP12Carrier_instance[0],rampservicerefXP12Carrier) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[1],rampservicerefXP12CarrierP2 =  common_unload("XP12Carrier",XP12Carrier_instance[1],rampservicerefXP12CarrierP2) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[2],rampservicerefXP12CarrierP3 =  common_unload("XP12Carrier",XP12Carrier_instance[2],rampservicerefXP12CarrierP3) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[3],rampservicerefXP12CarrierP4 =  common_unload("XP12Carrier",XP12Carrier_instance[3],rampservicerefXP12CarrierP4) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[4],rampservicerefXP12CarrierP5 =  common_unload("XP12Carrier",XP12Carrier_instance[4],rampservicerefXP12CarrierP5) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[5],rampservicerefXP12CarrierP6 =  common_unload("XP12Carrier",XP12Carrier_instance[5],rampservicerefXP12CarrierP6) end
		if IsXPlane12 then XP12Carrier_chg,XP12Carrier_instance[6],rampservicerefXP12CarrierP7 =  common_unload("XP12Carrier",XP12Carrier_instance[6],rampservicerefXP12CarrierP7) end
		unload_Passengers()
		exit_plugin_part2()
	end

	store_diff_X = 9000000 -- just a required initialization with something big
	store_diff_Z = 9000000 -- just a required initialization with something big
	distance_to_sges_stand = 9000000


	-- get xplane root path using XPLM utilities. Note that the path ends with /
	XPLM.XPLMGetSystemPath(char_str)
	syspath = ffi.string(char_str)

	XP12boat_location_x = 0
	XP12boat_location_z = 0


	function automatic_display_EMS()

			if SGES_aircraft_has_crashed[0] == 1 and not show_FireVehicle and sges_gs_gnd_spd[0] < 15 and automatic_display_EMS_acceptable then
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, 5, sges_gs_plane_head[0] )
				local y_forward,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, -5, sges_gs_plane_head[0] )
				local y_aft,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference = math.abs(y_forward-y_aft)*100

				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 5, -3, sges_gs_plane_head[0] )
				local y_R,_ = probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 15, -3, sges_gs_plane_head[0] )
				local y_L,_ 	= probe_y(g_shifted_x, sges_gs_plane_y[0], g_shifted_z)
				local ground_level_difference_LR = math.abs(y_R-y_L)*100

				if ground_level_difference < 20 	-- takes into account the pitch of the terrain slope in the acft axis
				and ground_level_difference_LR < 20 -- takes into account the roll of the terrain slope in the acft axis
				then
					show_FireVehicle = true FireVehicle_chg = true
					print("[Ground Equipment " .. version_text_SGES .. "] Sending fire rescue. SGES_aircraft_has_crashed[0] = " .. SGES_aircraft_has_crashed[0])
				end
					-- add a surprise goodie : helicopter fly-by
				if not show_Helicopters and IsXPlane12 then
					show_Helicopters = true
					Helicopters_chg = true
				end
			end
	end


	function execute_service_objects()
		if SGES_XPlaneIsPaused == 0 then
			if sges_gs_gnd_spd[0] < 1 then
				CockpitLight_physics() -- night ambiance in the cockpit
				service_object_physics_Cones() -- all engines and wind traffic cones
				service_object_physics_Beltloader()
				service_object_physics_PRM()	-- People with reduced mobility cart
				--~ service_object_physics_ULD() -- actuated in ships functions .lua
				service_object_physics_People1() -- People1 to People4
				service_object_physics_AllCHOCKS() -- Chocks services - all - restricted to the drawing functions
				service_object_physics_AllDeicing() -- Deicing (both carts)
				service_object_physics_EnvLight() -- light (in the environement, not the cockpit light)
				service_object_physics_stairsXPJ() -- stairsXPJ
				service_object_physics_ASU_GPU_Forklift()	-- as in title
				automatic_display_EMS()
				--automatic_parking_search() -- Marshaller : one cycle of autoamtic search per Follow me -- removed for performance on 4th of Nov 2023
				if show_auto_stairs then react_to_door_dataref() end -- Show the stairs if the doors open, but in auto stairs mode only
			end
			if sges_gs_gnd_spd[0] < 30 then
				service_object_physics_XPlane_stairs() -- static stairs, also used at higher speed for the marshaller
			end

			if sges_gs_gnd_spd[0] < 400 then
				service_object_physics_Catering_Cleaning() -- cleaning and multipurpose truck, also used in emergency situation outside the airport scope
			end
			if show_Automatic_sequence_start	then Automatic_sequence_start() end
		end
	end


	--~ sges_override_planepath = dataref_table("sim/operation/override/override_planepath")

	if sges_framerate_period == nil then dataref("sges_framerate_period","sim/time/framerate_period") end
	function execute_environnemental_objects() -- those ones needs to be available at any time
		----------------------------------------------------------------------------
		-- FOR DEVELOPMENT PURPOSE -------------------------------------------------
		--~ IsXPlane12 = false  IsXPlane1209 = false IsXPlane1211 = false -- do not activate this -- only for XPJavelin
		if groundservices_float_wnd ~= nil then
        
			sges_fps = 1/sges_framerate_period
		end
		----------------------------------------------------------------------------
		----------------------------------------------------------------------------
		if SGES_XPlaneIsPaused == 0 then
			service_object_physics_smallShip() 		-- ship small Ship1
			service_object_physics_largeShip()		-- ship large Ship2
			if IsXPlane12 then XP12boat_location_x,XP12boat_location_z = service_object_physicsXP12Carrier() end
			service_object_physics_WildFire() 		-- wild fire
			service_object_physics_ArrestorSystem() -- arrestor system
			--service_object_physicsTargetSelfPushback()
		end
	end


	ArrestorSystem_sensitivity = 30
	ArrestorSystem_delay_basis = 0.05  -- must be increased when sensitivity is increased !
	catched_time = 9999999999999999999
	deck_altitude = 1
	execute_DYNAMIC_service_objects_wigwag = 0

	--function execute_DYNAMIC_service_objects() -- moved to Ships_functions.lua
	-- end

	load_probe()

	do_often("if SGES_XPlaneIsPaused == 0 and sges_gs_gnd_spd[0] < 20 then execute_service_objects() end")
	do_often("execute_environnemental_objects()") -- those ones needs to be available at any time
	do_every_frame("if SGES_XPlaneIsPaused == 0 and sges_gs_gnd_spd[0] < 250 then execute_DYNAMIC_service_objects() end") -- sometimes too many call back in the baggage function
	do_every_frame("if IsXPlane12 and SGES_XPlaneIsPaused == 0 and (show_Submarine or Submarine_chg) then service_object_physicsSubmarine() end")
	do_on_exit("exit_plugin()")

	-- atrap2ss2 suggestion on February 2025
	-- It would be possible to add these 2 dataref in future versions for integration with other plugins, in this way it would be possible to call the services and start the sequence from other plugins.
	create_command("Simple_Ground_Equipment_and_Services/Services/StartSequenceAll", "Call to ground service in automatic sequence", "show_Pump = false show_Automatic_sequence_start = true SGES_Automatic_sequence_start_flight_time_sec = SGES_total_flight_time_sec initial_pax_start = true baggage_pass = 0", "", "")
	-- walking_direction = \"boarding\"


	-- **************** THIS PART WAS ADDED FOR NEW WINDOW STYLE ********************** START **

	loadOptions = true --show_sges_menu()




	--------------------------------------------------------------------------------

	function load_xp11_sges_sounds()
		if SGES_sound then -- since SGES 65, this is now restricted to XP11 as we went to FMOD
			--########################################
			--#           SOUNDS                     #
			--########################################
			local	init_time = SGES_total_flight_time_sec

			if PilotHeadX == nil then dataref("PilotHeadX", "sim/graphics/view/view_x", "readonly") end
			if PilotHeadY == nil then dataref("PilotHeadY", "sim/graphics/view/view_y", "readonly") end
			if PilotHeadZ == nil then dataref("PilotHeadZ", "sim/graphics/view/view_z", "readonly") end
			if view_is_external_FEV == nil then dataref("view_is_external_FEV", "sim/graphics/view/view_is_external", "readonly") end


			if not IsXPlane12 then
				Engine_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Engine.wav") -- sound number 0
			end
			CatchWire_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Crash.wav") -- -- sound number 2


			Starting_PB_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Starting_PB.wav") -- sound number 3
			Clear_to_start_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Clear_to_start.wav") -- sound number 4
			Set_ParkBrake_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Set_ParkBrake.wav") -- -- sound number 5
			Tow_disconnected_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Tow_disconnected.wav") -- -- sound number 6

			Approaching_stand_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Approaching_stand.wav") -- -- sound number 7
			Stop_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/Stop.wav") -- -- sound number 8

			AAR_Refueling_completed_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/AAR_Refueling_completed.wav")
			AAR_Clear_to_disco_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/AAR_Clear_to_disco.wav")
			AAR_Clear_contact_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/AAR_Clear_contact.wav")


			SGES_SoundLevel = 0.2 --important
			set_sound_gain(CatchWire_sound, 0.9)
			if not IsXPlane12 then
				set_sound_gain(Engine_sound, SGES_SoundLevel)
			end
			set_sound_gain(Starting_PB_sound, 1)
			set_sound_gain(Clear_to_start_sound, 1)
			set_sound_gain(Set_ParkBrake_sound, 1)
			set_sound_gain(Tow_disconnected_sound, 1)
			set_sound_gain(Approaching_stand_sound, 1)
			set_sound_gain(Stop_sound, 1)

			set_sound_gain(AAR_Refueling_completed_sound, 0.9)
			set_sound_gain(AAR_Clear_to_disco_sound, 0.3)
			set_sound_gain(AAR_Clear_contact_sound, 0.8)
			if not IsXPlane12 then
				let_sound_loop(Engine_sound,true) -- 0


				function Set_sound_level()
					-- find the distance to the aircraft
					local distanceX = math.abs(PilotHeadX - sges_gs_plane_x[0])
					local distanceZ = math.abs(PilotHeadZ - sges_gs_plane_z[0])
					local distanceY = math.abs(PilotHeadY - sges_gs_plane_y[0]) -- altitude, max is seven
					--~ print("Lati : " .. distanceX)
					--~ print("longi : " .. distanceZ)
					--~ print("ALTITUDE :" .. distanceY)
					--~ print("-- ")
					local retained_distance = distanceZ + distanceX
					-- when moving away, fade the sound
					if distanceZ > distanceX then retained_distance = distanceZ else retained_distance = distanceX end

					if SGES_XPlaneIsPaused == 1 then
						SGES_SoundLevel = 0.000000000000000000001
					else
						if view_is_external_FEV == 0 then -- reduce the sound from inside the plane
								SGES_SoundLevel = 0.025
						elseif 		(show_GPU or show_ASU or show_ACU or show_FUEL or show_Cart or show_Bus or show_Catering or show_PRM or show_FireVehicle or show_PB or show_Deice)
						then
							if retained_distance < 20 and distanceY < 15 then
									SGES_SoundLevel = 0.45
							elseif 		retained_distance < 30 and distanceY < 25 then
									SGES_SoundLevel = 0.35
							elseif 		retained_distance < 40 and distanceY < 35 then
									SGES_SoundLevel = 0.20
							elseif retained_distance < 50 or  distanceY < 50 then
									SGES_SoundLevel = 0.10
							elseif retained_distance >= 50 or  distanceY >= 50 or  sges_gs_gnd_spd[0] > 2 then
									SGES_SoundLevel = 0.000000000000000000001
							end			-- Baggage cart to test
						else
							SGES_SoundLevel = 0.000000000000000000001
						end
					end

					if not IsXPlane12 and SGES_sound and (show_GPU or show_ASU or show_ACU or show_FUEL or show_Cart or show_Bus or show_Catering or show_PRM or show_FM or show_FireVehicle or show_PB or show_Deice) and sges_gs_gnd_spd[0] < 1 then
					-- apply that :
						--print("set_sound_gain")
						set_sound_gain(Engine_sound, SGES_SoundLevel)
						--print("play sound")
					end


				end
				do_on_keystroke("Set_sound_level()") -- on view change for instance -- or replace by do_sometimes
				do_sometimes("if SGES_XPlaneIsPaused == 0 and sges_gs_gnd_spd[0] < 5 then Set_sound_level() end") -- regular watch
			end -- 		if not IsXPlane12 then
		end
	end
	if SGES_sound then load_xp11_sges_sounds() end

    

    
    --~ if true == true then -- this is used to interrupt the script in debugging steps
        --~ print("=============FLAG return=============")
        --~ return
    --~ end
    
	-- ////////////////////////////////// GROUND SERVICE MENU STARTS /////////////////////////////////////////////////////////
    --~ print("=============FLAG ALPHA=============")

    
    local gui_file = SCRIPT_DIRECTORY ..
        "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_GUI.lua"

    print("Loading GUI : " .. gui_file)

    local ok, err = pcall(dofile, gui_file)

    if not ok then
        print("[SGES ERROR] Erreur dans le GUI : " .. tostring(err))
    else
        print("GUI now loaded")
    end
    
    --~ print("=============FLAG BRAVO=============")
    --~ dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_GUI.lua")
	-- ////////////////////////////////// GROUND SERVICE MENU ENDS /////////////////////////////////////////////////////////
    --~ print("=============FLAG CHARLIE=============")

	print("[Ground Equipment " .. version_text_SGES .. "] The ground Equipment main Lua script has been read entirely by now.")

end
