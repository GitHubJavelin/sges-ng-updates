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

--[[ Toggle Window ]]
function sges_menu_toggle()
    if groundservices_float_wnd ~= nil then hide_sges_menu() else show_sges_menu() end
end
create_command("Simple_Ground_Equipment_and_Services/Window/Toggle", "Toggle Window", "sges_menu_toggle()", "", "")



	function show_sges_menu() -- new version on 27th of June, 2022, floatting variant.
        --~ print("show_sges_menu()")
		-- SGES_XPlane_user_interface_scale == 1 or 1.5 or 2
		--if groundservices_float_wnd == nil and sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then -- IAS24
		if groundservices_float_wnd == nil and sges_gs_ias_spd[0] < 250 then -- IAS24
            
            --~ print("Going to build the menu")
            time_opening_groundservices_float_wnd = SGES_total_flight_time_sec
            sges_menu_width = 280																											----- GUI SIZE HERE
            sges_menu_height = 650
            if PLANE_ICAO == "B742" then
                sges_menu_height = sges_menu_height + 20
            end
            if SecondStairsFwdPosition ~= -30 and SGES_stairs_type ~= "Boarding_without_stairs" and BeltLoaderFwdPosition >= 17 then
                sges_menu_height = sges_menu_height + 15
            end

            if SCREEN_HIGHT == nil then SCREEN_HIGHT = 1024 end -- has a typo in X-Plane ! Beware in XP 12 !
            --~ print("float_wnd_create begins")
            groundservices_float_wnd = float_wnd_create(sges_menu_width, sges_menu_height, 1, true) -- the third parameter is 1  for floating windows, 2 for fixed windows.
            --~ print("float_wnd_create ends")
            --~ float_wnd_set_title(groundservices_float_wnd, "Ground services " .. version_text_SGES)
            --~ float_wnd_set_title(groundservices_float_wnd, "Ground services " .. version_text_SGES)

            if IsXPlane12 and SGES_XPlane_user_interface_scale == nil then SGES_XPlane_user_interface_scale = get("sim/graphics/misc/user_interface_scale")
            elseif SGES_XPlane_user_interface_scale == nil then SGES_XPlane_user_interface_scale = 1 end

            if posy == nil then
                if SCREEN_HIGHT > 2* sges_menu_height then
                    posy = SCREEN_HIGHT*0.5-sges_menu_height/2 - (100 * 2 * SGES_XPlane_user_interface_scale)
                else
                    posy = SCREEN_HIGHT*0.5-sges_menu_height/2
                end
            end
            -- changed 2023 08 :
            if posx == nil then posx=100 end
            --changed 2023 12 :
            if float_wnd_saved_position_x ~= nil then
                if float_wnd_saved_position_x > 101 then
                    posx = float_wnd_saved_position_x
                elseif posx == nil then
                    float_wnd_saved_position_x = 100
                    posx=100
                end
            end


            if float_wnd_live_position_x ~= nil and float_wnd_live_position_y ~= nil then
                float_wnd_set_position(groundservices_float_wnd, float_wnd_live_position_x,  float_wnd_live_position_y)
            elseif float_wnd_saved_position_x == nil and float_wnd_saved_position_y == nil then
                float_wnd_set_position(groundservices_float_wnd, posx,  posy)
            else
                if float_wnd_saved_position_y == nil then float_wnd_saved_position_y = posy end --older SGES didn't saved float_wnd_saved_position_y - backware compatibility is required
                float_wnd_set_position(groundservices_float_wnd, float_wnd_saved_position_x, float_wnd_saved_position_y)
            end -- december 2023 changed to allow saving position
            -- put the content inside :
            --~ print("float_wnd_set_imgui_builder begins")
            float_wnd_set_imgui_builder(groundservices_float_wnd, "build_sges_menu")
            float_wnd_set_onclose(groundservices_float_wnd, "hide_sges_menu")
            --~ print("float_wnd_set_imgui_builder ends")
            --~ if PLANE_ICAO == "CL60" and string.find(PLANE_AUTHOR,"Hot") then command_once("CL650/fbo/debug/tog_status_window") end
            if sges_gs_gnd_spd[0] < 0.1 and sges_gs_plane_y_agl[0] < 1 and SGES_is_glider == 0 and math.abs(BeltLoaderFwdPosition) > 4 then sges_big_airport,sges_airport_ID = sges_nearest_airport_type(sges_big_airport,sges_current_time,sges_airport_ID) end
                
		end
	end




    function hide_sges_menu()
        if groundservices_float_wnd ~= nil then
            local wnd = groundservices_float_wnd
            groundservices_float_wnd = nil -- invalider avant destruction

            set_array("sim/operation/override/override_boats", 0, 0)
            set_array("sim/operation/override/override_boats", 1, 0)

            local left, top, right, bottom = float_wnd_get_geometry(wnd)
            float_wnd_live_position_x = left
            float_wnd_live_position_y = bottom

            float_wnd_destroy(wnd)

            if config_helper ~= nil then
                config_helper = false
                debugging_passengers = false
            end

            sges_ship_cancelled_cause_land = false
        end
    end

	--~ dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_GUI_for_VR.lua") -- VR module

	function auto_hide_sges_menu()
		if not config_helper and not config_options and not show_PB and groundservices_float_wnd ~= nil and
        (
           (sges_gs_ias_spd[0] > 200 and SGES_total_flight_time_sec > time_opening_groundservices_float_wnd + 30) 
        or SGES_total_flight_time_sec > time_opening_groundservices_float_wnd + 120 --2 minute
        ) then --IAS24
            print("Auto-hide SGES menu.")
			hide_sges_menu() -- avoids OOMf
		end
		-- also I will jump on the occasion to remove the chocks if we are flying ! That's a safety to prevent an abrupt stop upon landing.
		-- some addon may trigger chocks falsely an we want to avoid having chocks ON at landing !
		if sges_gs_ias_spd[0] > 80 and sges_gs_plane_y_agl[0] > 100 and show_Chocks ~= nil and Chocks_chg ~= nil and show_Chocks then show_Chocks = false  Chocks_chg = true end -- safety removal of chocks in flight !
		-- I will use this function with do_sometimes to sequences secondary stuff also :


	end
	do_sparsely("auto_hide_sges_menu()")  -- avoids OOM


-- ////////////////////////////////// MENU CONTENT IS FOUND BELOW /////////////////////////////////////////////////////////

function build_sges_menu_tempy(groundservices_float_wnd, x, y)
    imgui.TextUnformatted("Space reserved")
end

function build_sges_menu(groundservices_float_wnd, x, y)
        --~ print("build_sges_menu()")
		-- get the current time
	  local l_is_selected = false
	  local l_changed = false
      
	  --$--imgui.SetWindowFontScale(1.0)
	  --imgui.TextUnformatted(curr_ICAO.. "   ".. curr_ICAO_name)
		if SGES_total_flight_time_sec < time_opening_groundservices_float_wnd + 5 and SGES_local_time_in_simulator_hours ~= nil then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.TextUnformatted(string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " L")
			imgui.PopStyleColor()
			-- we sampled the time once to save performance and datref indexation, so this is not a permanent display of the local time
			if imgui.IsItemHovered() then
				if not show_Helicopters and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then
					show_Helicopters = true
					Helicopters_chg = true
				end
				-- Click & hold tooltip
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
                imgui.TextUnformatted("Version " .. version_text_SGES)
                imgui.TextFormatted(tostring(math.floor(sges_fps)) .. " FPS")
                imgui.TextUnformatted("_")
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Simulator")
				imgui.TextUnformatted(string.format("%02d",SGES_zulu_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " UTC (Z)")
				imgui.TextUnformatted(string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " Local time ")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		elseif SGES_zulu_time_in_simulator_hours ~= nil then
			imgui.TextUnformatted(string.format("%02d",SGES_zulu_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " Z")
			-- we sampled the time once to save performance and datref indexation, so this is not a permanent display of the local time
			if imgui.IsItemHovered() then
				if not show_Helicopters and IsXPlane12 and (sges_military == 1 or sges_military_default == 1)  then
					show_Helicopters = true
					Helicopters_chg = true
				end
				-- Click & hold tooltip
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
                imgui.TextUnformatted("Version " .. version_text_SGES)
                imgui.TextFormatted(tostring(math.floor(sges_fps)) .. " FPS")
                imgui.TextUnformatted("_")
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Simulator")
				imgui.TextUnformatted(string.format("%02d",SGES_zulu_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " UTC (Z)")
				imgui.TextUnformatted(string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " Local time ")
				imgui.PopStyleColor()
				imgui.TextUnformatted(string.format("%02d",os.date("%H")) .. "h" ..  string.format("%02d",os.date("%M")) .. " Computer time")
				imgui.TextUnformatted(os.date("%A") .. " " .. os.date("%x"))
				--~ imgui.TextUnformatted("Your computer time,\noutside the simulator.")
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		else
			imgui.TextUnformatted("SERVICES")
		end

	  --$--imgui.SetWindowFontScale(0.99)
	  if groundservices_float_wnd ~= nil then
			--imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 8)

        
			imgui.SameLine()
			if  imgui.Button("Move",45,18)  then
				if adjust_sges_menu_pos then adjust_sges_menu_pos = false else adjust_sges_menu_pos = true end
			end
            
			imgui.SameLine()
			if adjust_sges_menu_pos == nil then adjust_sges_menu_pos = false end
			if adjust_sges_menu_pos then
				
				imgui.Spacing() imgui.Spacing() imgui.Spacing()
				imgui.TextUnformatted(string.format("Menu location x=%d  y=%d", x, y))
                imgui.Spacing() imgui.Spacing()
                if  imgui.Button(" Save the position",135,30)  then
                    float_wnd_saved_position_x = x
                    float_wnd_saved_position_y = y
                    SGES_WriteToDisk()
                end
                imgui.SameLine()
                if float_wnd_saved_position_x ~= x then
                    if  imgui.Button(" Rev",25,30)  then
                        float_wnd_set_position(groundservices_float_wnd, float_wnd_saved_position_x,  float_wnd_saved_position_y)
                    end
                end
                imgui.SameLine()
                if  imgui.Button(" Defaults",75,30)  then
                    SGES_RevertUI(groundservices_float_wnd, posx,  posy)
                end
			else
				if IsXPlane12 then
					if (math.abs(sges_gs_gnd_spd[0]) < 0.5 or show_CockpitLight) then
						imgui.SameLine()
						if  imgui.Button(" LIT",30,18)  then

							if show_CockpitLight then
								show_CockpitLight = false
								CockpitLight_chg = true
							else
								show_CockpitLight = true
								CockpitLight_chg = true 
							end
						end
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("Night ambiance.")
							imgui.TextUnformatted("Available if stopped.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					else
					imgui.SameLine()
					imgui.Button(" _",30,18)
					end

				else
					imgui.SameLine()
					imgui.Button(" _",30,18)
				end
				if sges_gs_ias_spd[0] < 50 and sges_gs_plane_y_agl[0] < 150 then
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Button,  imgui.ColorConvertFloat4ToU32(0.5, 0.5, 0.5, 1.0))
					if  imgui.Button("W&B",40,18)  then
						command_once("sim/operation/open_weight_and_balance_window")
					end
					imgui.PopStyleColor()
				end
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  imgui.ColorConvertFloat4ToU32(0.3, 0.45, 0.66, 1.0))
				if  imgui.Button("ATIS",45,18)  then
					-- actualize the curr position
					if ATIS_window_requested == nil then ATIS_window_requested = false end
					if ATIS_window_requested then ATIS_window_requested = false
					else
						ATIS_window_requested = true
					end
				end
				imgui.PopStyleColor()
			end

			--imgui.PopStyleVar()
		end

	  imgui.Separator()
	  if not config_options then
	  if sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then
		if sges_gs_gnd_spd[0] < 30 and not GUImoreShip then
		  l_changed, l_newval = imgui.Checkbox(" Follow-me", show_FM)
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("A Follow Me car. You're actually just pretending to follow.")
				imgui.TextUnformatted("Also allows to activate the marshaller.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		  if l_changed then
			--Chocks_position_settle()
			show_FM = l_newval
			FM_chg = true
			FMonce = 0
			show_StopSign = false
			StopSign_chg = true
			show_TargetMarker = false
			TargetMarker_chg = true
			user_targeting_factor = 25
			approaching_TargetMarker = 0
			automatic_marshaller_requested = false
			if show_FM == false then
				stand_found_flag = 0 -- reset to allow auto search once more
				stand_searched_flag = false
				--~ direct_Marshaller = false
			end
			direct_Marshaller = false
		  end
		end
		if sges_gs_gnd_spd[0] < 20 and not GUImoreShip and not show_FM then
                imgui.SameLine()
              l_changed, l_newval = imgui.Checkbox(" Marshaller", direct_Marshaller)
              if l_changed then
                    direct_Marshaller = l_newval
                    Mashaller_available = l_newval
                    --~ FMonce = 0
                    show_StopSign = false
                    StopSign_chg = true
                    show_TargetMarker = false
                    TargetMarker_chg = true
                    user_targeting_factor = 25
                    approaching_TargetMarker = 0
                    automatic_marshaller_requested = false
                    if direct_Marshaller == false then
                        stand_found_flag = 0 -- reset to allow auto search once more
                        stand_searched_flag = false
                    end
                end

                --IAS24 added section below :
                -- to search for stand immediatly

                -- however we want it only hen the aircfrat is a moving at slow pace, because the stutter resulting frmo th stand search i nthe data will be pretty noticeable otherwise.
                -- also we will make the search only once per session.
                if sges_gs_gnd_spd[0] < 5 and direct_Marshaller and not automatic_marshaller_already_requested_once then
                        approaching_TargetMarker = 0
                        stand_found_flag = 0
                        automatic_marshaller_requested = true
                        automatic_marshaller_capture_position_threshold = 0.003 -- value is important
                        stand_found_flag = get_airport_intell_Core("standard")
                        stand_searched_flag = true
                        if show_DockingSystem then show_VDGS = true end
                        VDGS_manual = false
                        automatic_marshaller_already_requested_once = true
                        SGES_park_designation_flight_time_sec = SGES_total_flight_time_sec --IAS24
                end
		end

-------------- Marshaller UI ------------------------------------------
		if (show_FM or direct_Marshaller) and sges_gs_gnd_spd[0] < 6 and (Mashaller_available or direct_Marshaller) then

			----------------------------------------------------------------
			-- if the user has set a permanent option to have the VDGS, we need to allow that by loading the module immediatly :
			if show_VDGS and not VDGS_module_loaded then
				print("[Ground Equipment " .. version_text_SGES .. "] Will read VDGS sub-script early because it is requested by the user as a permanent option.")
				dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_VDGS.lua") -- threat module
			end
			-- otherwise that can be avoided if the user hasn't usage of the VDGS
			----------------------------------------------------------------


			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
			imgui.Separator()
			--imgui.Bullet()
			imgui.TextUnformatted("Stand automatic search:")
			imgui.Spacing()
			if imgui.Button("Far",50,22) then -- IAS24 added
				approaching_TargetMarker = 0
				stand_found_flag = 0
				automatic_marshaller_requested = true
				automatic_marshaller_capture_position_threshold = 0.0021 -- this value is very important, because we use 0.0021 elsewehre to allow more than 6 parking stands for the user --IAS24
				stand_found_flag = get_airport_intell_Core("standard")
				stand_searched_flag = true
				if show_DockingSystem then
					show_VDGS = true
				--~ elseif BeltLoaderFwdPosition >= 14 then -- only upon a change of parking place make the marshaller stairs appear
					--~ show_Stairs = true
					--~ Stairs_chg = true
				end
				VDGS_manual = false

				if TargetMarker_instance[0] ~= nil then TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) end --IAS24
				Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular_noticeable.obj" --IAS24
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Capture the stands around,")
				imgui.PopStyleColor()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
				imgui.TextUnformatted("provided you created the scenery cache.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			imgui.SameLine()

			if imgui.Button("Wide",50,22) then
				approaching_TargetMarker = 0
				stand_found_flag = 0
				automatic_marshaller_requested = true
				automatic_marshaller_capture_position_threshold = 0.0007 -- IAS24 value changed
				stand_found_flag = get_airport_intell_Core("standard")
				stand_searched_flag = true
				if show_DockingSystem then
					show_VDGS = true
				--~ elseif BeltLoaderFwdPosition >= 14 then -- only upon a change of parking place make the marshaller stairs appear
					--~ show_Stairs = true
					--~ Stairs_chg = true
				end
				VDGS_manual = false
				if TargetMarker_instance[0] ~= nil then TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) end --IAS24
				Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular_noticeable.obj" --IAS24
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Capture the nearest stands,")
				imgui.PopStyleColor()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
				imgui.TextUnformatted("provided you created the scenery cache.")
				imgui.PopStyleColor()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("You need to be on the ramp, near a stand.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			imgui.SameLine()
			imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
			imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
			--$--imgui.SetWindowFontScale(0.96)
			if imgui.Button("Narrow",47,22) then
				approaching_TargetMarker = 0
				stand_found_flag = 0
				automatic_marshaller_requested = true
				automatic_marshaller_capture_position_threshold = 0.0003 --IAS24
				stand_found_flag = get_airport_intell_Core("standard")
				stand_searched_flag = true
				if show_DockingSystem then
					show_VDGS = true
				--~ elseif BeltLoaderFwdPosition >= 14 then -- only upon a change of parking place make the marshaller stairs appear
					--~ show_Stairs = true
					--~ Stairs_chg = true
				end
				VDGS_manual = false
				if TargetMarker_instance[0] ~= nil then TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) end --IAS24
				Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" --IAS24
			end
			--$--imgui.SetWindowFontScale(1)
			imgui.PopStyleColor()
			imgui.PopStyleColor()
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Look for the nearest stands, within a narrow range of your aircraft.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end

			if direct_Marshaller and sges_EngineState[0] < 5  then --IAS 24, removed "park == nil"
				-- only for the airrcaft generated on the stand
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				--$--imgui.SetWindowFontScale(0.96)
				if imgui.Button("Here",45,22) then
					show_VDGS = true
					VDGS_manual = true
					VDGS_chg = true
					approaching_TargetMarker = 0
					stand_found_flag = 0
						automatic_marshaller_requested = true
					automatic_marshaller_capture_position_threshold = 0.0001 --IAS24
					stand_found_flag = get_airport_intell_Core("standard")
					stand_searched_flag = true
					if stand_found_flag > 1 then
						if show_DockingSystem then
							show_VDGS = true
						end
						show_StopSign = false --------------------------------------
						StopSign_chg = true
						-- includes some work :
						if p == nil and stand_found_flag > 1 then p = 2 end
						if p == nil then p = 1 end
						park = "Park" .. p
						p = p + 1
						if p > stand_found_flag then p = 1 end -- for user convenience, adjust the number of browsing option to the number of stands found.
						-- (but in reality I didn't cleared the table of eventual previous potiions already found).
						if p > 13 then p = 1 end
						show_StopSign = false
						StopSign_chg = true
						--~ show_VDGS = true
						--~ VDGS_chg = true
						if not VDGS_module_loaded then
							dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_VDGS.lua") -- VDGS module --IAS24 comment update
						end
						load_VDGS()
						direct_Marshaller = false --(close the menu)
					end
					if TargetMarker_instance[0] ~= nil then TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) end --IAS24
					Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" --IAS24
				end
				--$--imgui.SetWindowFontScale(1)
				imgui.PopStyleColor()
				imgui.PopStyleColor()
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Select the current stand to display the VDGS.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
            imgui.TextUnformatted("/")
			imgui.Spacing()
			imgui.BeginGroup()
			if park ~= nil then
				imgui.PushStyleColor(imgui.constant.Col.FrameBg,  0xFF00FF09)
				imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF00FF09)
				imgui.PushStyleColor(imgui.constant.Col.FrameBgActive,  0xFF00FF09)
				--imgui.SameLine() --IAS24 comment that out
				if stand_found_flag == 1 then
					imgui.Spacing() imgui.Spacing() imgui.Spacing() imgui.SameLine()
					imgui.RadioButton(stand_found_flag .. " stand found. ",true) imgui.SameLine() --IAS24
					--imgui.TextUnformatted("    " .. stand_found_flag .. " stand found. ")
				else
					imgui.Spacing() imgui.Spacing() imgui.Spacing() imgui.SameLine()
					imgui.RadioButton(stand_found_flag .. " stands found. ",true) imgui.SameLine() --IAS24
					--imgui.TextUnformatted("    " .. stand_found_flag .. " stands found. ")
				end
				imgui.SameLine()
				if stand_found_flag > 0 then -- IMPORTANT TO PREVENT XPLANE CRASH !
					if imgui.Button(park,62,22) then
						if p == nil and stand_found_flag > 1 then p = 2 end
						if p == nil then p = 1 end
						park = "Park" .. p
						p = p + 1
						if p > stand_found_flag then p = 1 end -- for user convenience, adjust the number of browsing option to the number of stands found.
						-- (but in reality I didn't cleared the table of eventual previous potiions already found).
						if p > 13 then p = 1 end
						approaching_TargetMarker = 0 -- allow the FM to move
						FM_chg = true
						show_TargetMarker = true
						TargetMarker_chg = true
						show_StopSign = false
						StopSign_chg = true
						if BeltLoaderFwdPosition >= 14 then -- only upon a change of parking place make the marshaller stairs appear
							Stairs_chg = true
						end
						automatic_marshaller_requested = true
						-- save the time to reduce the pointing arrow from noticeable to standard after some elapsed time -- IAS24
						SGES_park_designation_flight_time_sec = SGES_total_flight_time_sec
					end
					if imgui.IsItemActive() then
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Browse & select one of the captured stands.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				else
					park = nil
					p = nil
				end
				imgui.PopStyleColor()
				imgui.PopStyleColor()
				imgui.PopStyleColor()
			elseif stand_found_flag == 0 and stand_searched_flag then
				--imgui.SameLine() --IAS24
				--imgui.TextUnformatted("Too far") --IAS24
				imgui.Spacing() imgui.Spacing() imgui.Spacing() imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.FrameBg,  0xFF6C6CFF)
				imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF6C6CFF)
				imgui.PushStyleColor(imgui.constant.Col.FrameBgActive,  0xFF6C6CFF)
				imgui.RadioButton("Too far from a stand.",false)
				imgui.PopStyleColor()
				imgui.PopStyleColor()
				imgui.PopStyleColor()
				imgui.Spacing()
			end

			imgui.EndGroup()

			if BeltLoaderFwdPosition >= 15 then BornInf = -60
			elseif BeltLoaderFwdPosition >= 5 then BornInf = -30 else BornInf = -15 end
				--~ imgui.Spacing() imgui.Spacing() imgui.Spacing()
				--~ imgui.SameLine()



				-- ACTIVATE THE VDGS GUI :
			if (direct_Marshaller or show_FM) and (math.abs(BeltLoaderFwdPosition) > 5 or string.match(PLANE_ICAO,"AT") or string.match(PLANE_ICAO,"B4") or string.match(PLANE_ICAO,"RJ"))  and
			 (stand_found_flag >= 1 or SGES_big_airport) then --IAS24  (removed XP12 condition)

				l_changed, l_newval = imgui.Checkbox(" VDGS", show_VDGS)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 13)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Visual docking guidance system.")
					imgui.TextUnformatted("Local time or UTC can be set permanently in the options file.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if l_changed then
					show_VDGS = l_newval
					show_VDGS_UTC = not l_newval
					VDGS_chg = true
					if show_VDGS and (direct_Marshaller or show_FM) and not VDGS_module_loaded then
						print("[Ground Equipment " .. version_text_SGES .. "] Will read VDGS sub-script")
						dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_VDGS.lua") -- threat module
					end
					show_StopSign = not l_newval
					StopSign_chg = true
					if BeltLoaderFwdPosition >= 14 and not show_VDGS then -- only upon a change of parking place make the marshaller stairs appear
						show_Stairs = true
						Stairs_chg = true
					end
					if not show_VDGS then --IAS24
						VDGS_slider_factor = 0 --IAS24
						if BeltLoaderFwdPosition >= 15 then VDGS_slider_factor = 2 end --IAS24
					end --IAS24
				end

				if show_VDGS then
					imgui.SameLine()
					imgui.TextFormatted("in")
					imgui.SameLine()
					if VDGS_time ~= nil and VDGS_time == "zulu" then
						if imgui.Button("UTC",50,20)  then
							unload_VDGS()
							VDGS_time = "local"
							VDGS_chg = true
						end
					elseif VDGS_time ~= nil then
						if imgui.Button("local",50,20)  then
							unload_VDGS()
							VDGS_time = "zulu"
							VDGS_chg = true
						end
					end
				end

			--~ elseif direct_Marshaller or show_FM then --IAS24 (removed XP12 condition)
				--~ show_VDGS = false -- important to cancel permanent option where required
				--~ imgui.Checkbox(" VDGS", false)
				--~ if imgui.IsItemActive() then
					--~ -- Click & hold tooltip
					--~ imgui.BeginTooltip()
					--~ -- This function configures the wrapping inside the toolbox and thereby its width
					--~ imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					--~ imgui.TextUnformatted("Not available for this aircraft.") --IAS24
					--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					--~ imgui.TextUnformatted("Visual docking guidance system.") --IAS24
					--~ imgui.PopStyleColor()
					--~ -- Reset the wrapping, this must always be done if you used PushTextWrapPos
					--~ imgui.PopTextWrapPos()
					--~ imgui.EndTooltip()
				--~ end
			end
			--imgui.Bullet()
            BornInf = 2
			local changed, newVal = imgui.SliderFloat("Aim", user_targeting_factor, BornInf, 60.000, "at the parking pos.")
				if changed then
					p = nil
					park = nil
					approaching_TargetMarker = 0
					show_TargetMarker = true
					TargetMarker_chg = true
					show_StopSign = false ------------------------------------------------------------------
					StopSign_chg = true
					automatic_marshaller_requested = false

					user_targeting_factor = newVal
					--~ if show_VDGS then unload_VDGS() end
					if show_VDGS then
						VDGS_manual = true
						VDGS_chg = true
					end
					--~ show_VDGS = false -- NO VGDS with manual selection
					if Prefilled_TargetMarkerObject ~=  SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" and TargetMarker_instance[0] ~= nil then --IAS24
						TargetMarker_chg,TargetMarker_instance[0],rampservicerefTargetMarker = common_unload("TargetMarker",TargetMarker_instance[0],rampservicerefTargetMarker) --IAS24
						Prefilled_TargetMarkerObject =       SCRIPT_DIRECTORY   .. "Simple_Ground_Equipment_and_Services/Structures/Arrow_tubular.obj" --IAS24
					end --IAS24
				end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Aim at your intended parking.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end




			if show_VDGS then

				--imgui.Bullet()
				if VDGS_slider_factor == nil then
					VDGS_slider_factor = 0 --IAS24
					if BeltLoaderFwdPosition >= 15 then VDGS_slider_factor = 2 end --IAS24
					--IAS 24 WARNING, modify also the subscript !
				end
				local changed, newVal = imgui.SliderFloat("VDGS", VDGS_slider_factor, 0, 9, "VDGS remoteness " .. math.floor(VDGS_slider_factor))
					if changed then
						VDGS_slider_factor = newVal
					end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Change the distance of the VDGS pylon.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end

				--~ imgui.TextUnformatted("VDGS clock in")
				--~ imgui.SameLine()

				--~ if VDGS_time ~= nil and VDGS_time == "zulu" then
					--~ if imgui.SmallButton("UTC")  then
						--~ unload_VDGS()
						--~ VDGS_time = "local"
						--~ VDGS_chg = true
					--~ end
				--~ elseif VDGS_time ~= nil then
					--~ if imgui.SmallButton("local")  then
						--~ unload_VDGS()
						--~ VDGS_time = "zulu"
						--~ VDGS_chg = true
					--~ end
				--~ end
			end

			imgui.Separator()
			imgui.PopStyleColor()
		end
		------------------------------------------------------------------------
    if sges_gs_ias_spd[0] < 260 then
		if sges_gs_gnd_spd[0] < 160 then
              l_changed, l_newval = imgui.Checkbox(" EMS", show_FireVehicle)
              if l_changed then
                    show_FireVehicle = l_newval
                    FireVehicle_chg = true
                    FVonce = 0

                    if automatic_display_EMS_acceptable and SGES_aircraft_has_crashed[0] then automatic_display_EMS_acceptable = false else  automatic_display_EMS_acceptable = true end

                    if not show_Watersalute then XP12_Fire_VH() end

                    if not IsXPlane12 then
                        if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
                    end
                    if show_FireVehicleAhead then
                        -- use the truck as an accident site :
                        show_Cleaning = l_newval
                        Cleaning_chg = true
                    end
                    if show_FireVehicle == false and show_FireVehicleAhead then
                        -- use the truck as an accident site :
                        show_Cleaning = false
                        Cleaning_chg = true
                    end
                end

                --~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)

                  imgui.SameLine()
                  l_changed, l_newval = imgui.Checkbox(" ahead", show_FireVehicleAhead)

                    if imgui.IsItemActive() then
                        -- Click & hold tooltip
                        imgui.BeginTooltip()
                        -- This function configures the wrapping inside the toolbox and thereby its width
                        imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                        imgui.TextUnformatted("Relocate the emergency services on a situation ahead of your aircraft.")
                        imgui.PopStyleColor()
                        -- Reset the wrapping, this must always be done if you used PushTextWrapPos
                        imgui.PopTextWrapPos()
                        imgui.EndTooltip()
                    end
                  if l_changed then
                    -- change for a civilian and urban fire service :
                    if Prefilled_FireObject ~= User_Custom_Prefilled_AlternativeFireObject then
                        _,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
                        _,FireVehicle_instance[2],rampserviceref71b = common_unload("FireVehicle",FireVehicle_instance[2],rampserviceref71b)
                        _,FireVehicle_instance[1],rampserviceref71L = common_unload("FireVehicle",FireVehicle_instance[1],rampserviceref71L)
                        FireVehicle_chg,FireVehicle_instance[0],rampserviceref71 = common_unload("FireVehicle",FireVehicle_instance[0],rampserviceref71)
                        Prefilled_FireObject = User_Custom_Prefilled_AlternativeFireObject
                        FireVehicle_chg = true
                        FVonce = 0
                        load_FireVehicle()
                    end
                    show_FireVehicleAhead = l_newval
                    FireVehicle_chg = true
                    if show_FireVehicleAhead then show_Pelicandrome = false end
                    if show_FireVehicle then
                        -- use the truck as an accident site :
                        show_Cleaning = l_newval
                        Cleaning_chg = true
                    end
                --~ imgui.PopStyleColor() -- for safety
            end
	  end
		if not show_FireVehicleAhead and show_FireVehicle then
			  imgui.SameLine()
			  l_changed, l_newval = imgui.Checkbox(" W/salute", show_Watersalute)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Water salute.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			  if l_changed then
				show_Watersalute = l_newval
				FireVehicle_chg = true
				if show_Watersalute then show_Pelicandrome = false end
				if not show_Watersalute then load_FireVehicle() end
			  end
			if show_Watersalute and	Prefilled_FireObject ~= User_Custom_Prefilled_WaterSaluteObject then
				-- watersalute object
				_,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
				_,FireVehicle_instance[2],rampserviceref71b = common_unload("FireVehicle",FireVehicle_instance[2],rampserviceref71b)
				_,FireVehicle_instance[1],rampserviceref71L = common_unload("FireVehicle",FireVehicle_instance[1],rampserviceref71L)
				FireVehicle_chg,FireVehicle_instance[0],rampserviceref71 = common_unload("FireVehicle",FireVehicle_instance[0],rampserviceref71)
				Prefilled_FireObject = User_Custom_Prefilled_WaterSaluteObject -- ALSO USED AS FLAG EVEN OF XP12 SINCE IN XP12 WE fill directly FireObject not Prefilled_FireObject
				FVonce = 0
				FireVehicle_chg = true
				load_FireVehicle()
			elseif show_Watersalute == false and (Prefilled_FireObject == User_Custom_Prefilled_WaterSaluteObject or Prefilled_FireObject == User_Custom_Prefilled_AlternativeFireObject) then
				-- return to normal fire department vehicle
				_,FireVehicle_instance[3],rampserviceref71d = common_unload("FireVehicle",FireVehicle_instance[3],rampserviceref71d)
				_,FireVehicle_instance[2],rampserviceref71b = common_unload("FireVehicle",FireVehicle_instance[2],rampserviceref71b)
				_,FireVehicle_instance[1],rampserviceref71L = common_unload("FireVehicle",FireVehicle_instance[1],rampserviceref71L)
				FireVehicle_chg,FireVehicle_instance[0],rampserviceref71 = common_unload("FireVehicle",FireVehicle_instance[0],rampserviceref71)
				Prefilled_FireObject = User_Custom_Prefilled_FireObject
				Prefilled_AlternativeFireObject = User_Custom_Prefilled_AlternativeFireObject
				XP12_Fire_VH()
				FVonce = 0
				FireVehicle_chg = true
				load_FireVehicle()
			end
		end
		if show_FireVehicleAhead and show_FireVehicle and not show_Watersalute then
			imgui.SameLine()
			if  imgui.SmallButton("Say")  then
				SayInfoOnTarget()

			end
			if imgui.IsItemHovered() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Current heading and distance to EMS site when ahead.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			if imgui.IsItemActive() and AccidentSite_Distance_nm ~= nil and AccidentSite_OnClock ~= nil then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
				imgui.Separator()
				imgui.TextUnformatted(AccidentSite_OnClock ..  " O'Clock, " .. AccidentSite_Distance_nm .. " nm")
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			elseif imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
				imgui.Separator()
				imgui.TextUnformatted("Click me again !")
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
	   --~ else
            --~ if math.abs(math.floor(SGES_total_flight_time_sec - time_opening_groundservices_float_wnd)) > 17 then
                --~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                --~ imgui.TextUnformatted("Closing the window now.")
                --~ imgui.PopStyleColor()
                --~ imgui.SameLine()
                --~ if imgui.SmallButton("Cancel")  then
                    --~ time_opening_groundservices_float_wnd = SGES_total_flight_time_sec + 20
                --~ end
            --~ else
                --~ imgui.TextUnformatted("SERVICES IN FLIGHT ")
            --~ end
            --~ imgui.Separator()
	   end

		if show_Ship1 and show_Ship2 then
			l_changed, l_newval = imgui.Checkbox(" Shipwreck at " .. math.floor((DistanceToShipWreckSite/1915)*1)/1 .. " nm", show_Ship1)
		else
			if show_Chocks and show_FireSmoke and show_FireVehicle and outsideAirTemp >= temperature_below_which_we_display_the_active_deicing_service + 10 then
				l_changed, l_newval = imgui.Checkbox(" Wreck", show_Ship1)
			else
				l_changed, l_newval = imgui.Checkbox(" Shipwreck", show_Ship1)
			end
		end
		if l_changed then
            if IsXPlane12 then
                math.randomseed(os.time())
                randomView = math.random()
                if randomView > 0.75 then
                    Prefilled_LargeShipObject = Prefilled_XP12_LargeShip_1
                elseif randomView > 0.50 then
                    Prefilled_LargeShipObject = Prefilled_XP12_LargeShip_2
                elseif randomView > 0.25 then
                    Prefilled_LargeShipObject = Prefilled_XP12_LargeShip_3
                elseif randomView > 0.20 then
                    Prefilled_LargeShipObject = User_Custom_Prefilled_SubmarineObject
                else
                    Prefilled_LargeShipObject = Prefilled_XP12_LargeShip_4
                end
            end
			if l_newval then
				DistanceToShipWreckSite = DistanceToShipWreckSite * 2.5
				if DistanceToShipWreckSite > 17 * DistanceToShipWreckSite_initial then DistanceToShipWreckSite = DistanceToShipWreckSite_initial end
			end
			show_Ship1 = l_newval
			Ship1_chg = true
			show_Ship2 = l_newval
			Ship2_chg = true
		end
		if imgui.IsItemActive() then
			imgui.BeginTooltip()
			imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.TextUnformatted("A ship accident site at sea, located ahead.")
			imgui.TextUnformatted("Cycle to cyle the distance.")
			imgui.PopStyleColor()
			imgui.PopTextWrapPos()
			imgui.EndTooltip()
		end
    end

   if sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then

		--~ if (outsideAirTemp > temperature_below_which_we_display_the_active_deicing_service) and PLANE_ICAO ~= "AT76" then
		if (outsideAirTemp > temperature_below_which_we_display_the_active_deicing_service) then
              imgui.SameLine()
              --~ if PLANE_ICAO == "AT76" then
                  --~ imgui.Checkbox(" Fire", false)
                    --~ if imgui.IsItemActive() then
                        --~ imgui.BeginTooltip()
                        --~ imgui.TextUnformatted("Not toggable for the " .. PLANE_ICAO)
                        --~ imgui.EndTooltip()
                    --~ end
              --~ else
                  l_changed, l_newval = imgui.Checkbox(" Fire", show_FireSmoke)
              --~ end
              if l_changed then
                show_FireSmoke = l_newval
                FireSmoke_chg = true


                if not IsXPlane12 then
                    if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
                end
              end
                 -- imgui.TextUnformatted("(d=" .. DistanceToCrashSite .. ")")
                if show_FireSmoke or show_FireVehicleAhead then
                    imgui.SameLine()
                    if imgui.SmallButton(math.floor((DistanceToCrashSite/1915)*10)/10 .. " nm") then
                        DistanceToCrashSite = DistanceToCrashSite + 1915
                        if DistanceToCrashSite > 15000 then DistanceToCrashSite = 1000 end
                        FireSmoke_chg = true
                        FireVehicle_chg = true
                        Cleaning_chg = true
                    end
                    if imgui.IsItemHovered() then
                        -- Click & hold tooltip
                        imgui.BeginTooltip()
                        -- This function configures the wrapping inside the toolbox and thereby its width
                        imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                        imgui.TextUnformatted("Distance of the fire/smoke, and of the EMS when located ahead of the aircraft.")
                        imgui.PopStyleColor()
                        -- Reset the wrapping, this must always be done if you used PushTextWrapPos
                        imgui.PopTextWrapPos()
                        imgui.EndTooltip()
                    end
                end


                if show_Chocks and not show_Ship1 and show_FireVehicle and outsideAirTemp >= temperature_below_which_we_display_the_active_deicing_service + 10 then
                    imgui.SameLine()
                    l_changed, l_newval = imgui.Checkbox(" Pel", show_Pelicandrome)
                    if imgui.IsItemActive() then
                        -- Click & hold tooltip
                        imgui.BeginTooltip()
                        -- This function configures the wrapping inside the toolbox and thereby its width
                        imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                        imgui.TextUnformatted("Pelicandrome. Ground configuration to refill ground-based fire-fighting aircraft.")
                        imgui.PopStyleColor()
                        -- Reset the wrapping, this must always be done if you used PushTextWrapPos
                        imgui.PopTextWrapPos()
                        imgui.EndTooltip()
                    end
                    if l_changed then
                        show_Pelicandrome = l_newval
                        if show_Pelicandrome then
                            show_Watersalute = false
                            show_FireVehicleAhead = false
                            show_ASU = false
                            show_Bus = false
                            Bus_chg = true
                            ASU_chg = true
                        end
                        FireVehicle_chg = true
                        if show_Pelicandrome then
                            load_FireVehicle()
                        end
                    end
                elseif show_Pelicandrome then
                    show_Pelicandrome = false
                end

                if show_Pelicandrome and get("sim/aircraft/weight/acf_m_jettison") > 0 then
                    --imgui.Bullet()
                    local changed, newVal = imgui.SliderFloat("kg JL", get("sim/flightmodel/weight/m_jettison"), 0, get("sim/aircraft/weight/acf_m_jettison"), "Jett. load " .. math.floor(get("sim/flightmodel/weight/m_jettison")) .. "/" .. math.floor(get("sim/aircraft/weight/acf_m_jettison")))
                        if changed then
                            set("sim/flightmodel/weight/m_jettison",newVal)
                        end
                end
        end


	elseif sges_gs_ias_spd[0] < 40 then --IAS24
			l_changed, l_newval = imgui.Checkbox(" Active deicing", show_Deice)
			if l_changed then
				show_Deice = l_newval
				Deice_chg = true
				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end
				if IsXPlane12 then
					set("sim/cockpit2/ice/ice_deice_holdover_time_left_minutes",Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand/60)
				else
					starting_deice_time = math.floor(os.clock())
				end
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Aircraft shall be protected from ice for " .. math.abs(Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand/60) .. " minutes.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		imgui.PopStyleColor()
	end

	if sges_gs_ias_spd[0] < 200 then --IAS24
		if show_Automatic_sequence_start then
            --~ imgui.Spacing()
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			if SGES_gui_sequence_chronology ~= nil then
				--~ imgui.SameLine() imgui.TextUnformatted("NOW: AUTOMATIC SEQUENCE (" .. math.floor((SGES_gui_sequence_chronology + SGES_Automatic_sequence_start_flight_time_sec/60) - (SGES_total_flight_time_sec/60) +0.5) .. " min)")

				--~ imgui.SameLine() imgui.TextUnformatted("NOW: AUTOMATIC SEQUENCE (" .. math.floor((SGES_total_flight_time_sec-SGES_Automatic_sequence_start_flight_time_sec)/6)/10 .. " min)")
				imgui.TextUnformatted("AUTOMATIC SEQUENCE (" .. math.floor((SGES_total_flight_time_sec-SGES_Automatic_sequence_start_flight_time_sec)/60) .. " min)")

			else
				imgui.TextUnformatted("CURRENTLY: AUTOMATIC SEQUENCE")
			end
			imgui.PopStyleColor()


        elseif show_StairsXPJ and show_StairsXPJ2 == false and show_Pax then
            imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
            if walking_direction == "boarding" then
                imgui.TextUnformatted("(Boarding)")
            else
                imgui.TextUnformatted("(Deboarding)")
            end
            imgui.PopStyleColor()
        elseif show_StairsXPJ2 and show_StairsXPJ == false and show_Pax then
            imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
            if walking_direction == "boarding" then
                imgui.TextUnformatted("(Boarding at the rear)")
            else
                imgui.TextUnformatted("(Deboarding at the rear) ")
            end
            imgui.PopStyleColor()
        elseif show_Pax and show_StairsXPJ2 and show_StairsXPJ then
            imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
            if walking_direction == "boarding" then
                imgui.TextUnformatted("(Dual Boarding)")
            else
                imgui.TextUnformatted("(Dual Deboarding)")
            end
            imgui.PopStyleColor()
        elseif SGES_mirror == 1 then
            imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)
            --~ imgui.RadioButton(" Mirrored",true)
            imgui.TextUnformatted("Mirrored")
            imgui.PopStyleColor()
        
        elseif  SGES_total_flight_time_sec < time_opening_groundservices_float_wnd + 4  then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)
            imgui.TextUnformatted("Welcome to SGES " .. version_text_SGES)
            imgui.PopStyleColor()
        elseif  SGES_total_flight_time_sec < time_opening_groundservices_float_wnd + 6  then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)
            imgui.TextUnformatted("Auto-closes in 2 minutes")
            imgui.PopStyleColor()
        elseif  SGES_total_flight_time_sec > time_opening_groundservices_float_wnd + 117 and not show_PB  then
           imgui.TextUnformatted("Auto-closes...")
        else
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF404040)
            imgui.TextUnformatted("... ...")
            imgui.PopStyleColor()
		end

            imgui.PopStyleColor() -- for safety

		if PLANE_ICAO == "CL60"  and string.find(PLANE_AUTHOR,"Hot") then
			imgui.SameLine()
			if not show_Automatic_sequence_start then
				if imgui.SmallButton("Status")  then
					command_once("CL650/fbo/debug/tog_status_window")
				end
			else
				if imgui.SmallButton("Sta")  then
					command_once("CL650/fbo/debug/tog_status_window")
				end
			end
		end

		if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
			if sges_zibodoorhandling1 ~= nil and sges_zibodoorhandling2 ~= nil then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				if sges_zibodoorhandling1[1] == 0 or sges_zibodoorhandling2[1] == 0 then
					if not show_Automatic_sequence_start then imgui.SameLine() end
					--~ imgui.TextUnformatted(" Built-in services ON in ZIBO EFB")
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
					imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
					--~ --$--imgui.SetWindowFontScale(0.9)
					if imgui.Button("ZIBO built-in services are ON !",230,15) then
						ZIBOToggleServicesOption()
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Click to suppress the ZIBO / LevelUp built-in ground services to favor SGES services.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					--~ --$--imgui.SetWindowFontScale(1)
					imgui.PopStyleColor(2)
				end
				imgui.PopStyleColor()
			end
		end



		if not read_the_SGES_startup_options_delayed_elapsed then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			local rebours = math.floor((SGES_start_time + rebours_delay * SGES_start_delay) - (os.clock() - 3 ))
			if rebours > 0 then
				imgui.SameLine() imgui.TextUnformatted( rebours  .. " :")
				imgui.SameLine()
				--imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
				if  imgui.SmallButton("APPLYING THE USER OPTIONS")  then
					rebours_delay = 0
				end
				if imgui.IsItemHovered() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Expedite the load of user options.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				--imgui.PopStyleColor()
				imgui.PopStyleColor()
			else
				imgui.SameLine() imgui.TextUnformatted("0 : APPLYING THE USER OPTIONS")
			end
			imgui.PopStyleColor()
		end

        
        imgui.Spacing()
		if not ATIS_window_requested and not config_options then
			--~ imgui.Columns(2)
            
		  if PLANE_ICAO == "ALIA" or  AIRCRAFT_FILENAME == "AW109SP.acf" then
			l_changed, l_newval = imgui.Checkbox(" Active GPU", show_GPU)
			if show_GPU then
				imgui.NextColumn()
				imgui.TextUnformatted("(charging batt.)")
			end
		  elseif PLANE_ICAO == "412" or string.match(PLANE_ICAO,"CRJ") or PLANE_ICAO == "ALIA" or PLANE_ICAO == "B738" or IsToLiSs or PLANE_ICAO == "PC12" or PLANE_ICAO == "KODI"or (PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo")) then
			l_changed, l_newval = imgui.Checkbox(" GPU", show_GPU)
		  elseif (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) then
			l_changed, l_newval = imgui.Checkbox(" BAe-146 GPU", show_GPU)
		  elseif (PLANE_ICAO == "E190" or PLANE_ICAO == "E19L" or PLANE_ICAO == "E195" or PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "E145" or PLANE_ICAO == "E45X" or PLANE_ICAO == "E135" or PLANE_ICAO == "E35L") and string.match(SGES_Author,"Marko") then
			l_changed, l_newval = imgui.Checkbox(" X-Crafts GPU", show_GPU)
		  elseif (PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA") then
			l_changed, l_newval = imgui.Checkbox(" EPU / ASU", show_GPU)
		  elseif string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh") then --LevelUp series
			l_changed, l_newval = imgui.Checkbox(" GPU", show_GPU)
		  elseif PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis")  then
			l_changed, l_newval = imgui.Checkbox(" B747 GPU", show_GPU)
			--~ imgui.TextUnformatted(" GPU")
			--~ imgui.SameLine()
			--~ imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
			--~ imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
			--~ if  imgui.Button("ON",25,18)  then -- Felis 742 command menu
				--~ set("B742/INT_PA/connect_gpu",1)
			--~ end
			--~ imgui.SameLine()
			--~ if  imgui.Button("OFF",25,18)  then -- Felis 742 command menu
				--~ set("B742/INT_PA/connect_gpu",0)
			--~ end
			--~ imgui.PopStyleColor(2)
		  elseif string.match(PLANE_AUTHOR,"Thranda") and XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil then
				l_changed, l_newval = imgui.Checkbox(" GPU (Thranda)", show_GPU)

          elseif PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc") ~= nil then
            --~ if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc") ~= nil then
                --~ command_once("DWSim/ATR_Series/commands/misc/extPwr/dc/cover/toggle")
                --~ set("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc",1)
                --~ set("DWSim/ATR_Series/datarefs/ground/services/gpu/groundOffset",1)
                local atr_cable_dc = get("DWSim/ATR_Series/datarefs/ground/services/gpu/cable/dc")
                if atr_cable_dc == 1 then show_GPU = true else show_GPU = false end
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
				_, _ = imgui.Checkbox(" Ext Pwr", show_GPU)
                imgui.PopStyleColor()
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("The DeltaWings Simulation ATR-76 requires the EFB to connect the ground power unit.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
                imgui.SameLine()
                if  imgui.Button("GPU",34,20)  then
                    command_once("DWSim/Screens/Popup/EFB")
                end
		  else
				l_changed, l_newval = imgui.Checkbox(" GPU (visual)", show_GPU)
		  end
		  if l_changed then
			if PLANE_ICAO == string.match(PLANE_ICAO,"CRJ") then command_once("crj700/tablet/menu/settings/hot_external_power_command")
			else
				show_GPU = l_newval
				GPU_chg = true
				if PLANE_ICAO ~= "F104" then -- the F104 should be charged, its starting only with an external power unit
				--if PLANE_ICAO == "ALIA" then -- commented out : nice to have for any aircraft
					--~ if IsXPlane1221 then
						--~ if show_GPU then set("sim/operation/override/override_GPU_volts",1) --https://developer.x-plane.com/article/ground-power-in-x-plane-12-0-8/
						--~ else set("sim/operation/override/override_GPU_volts",0) end
							command_once("sim/electrical/recharge")
					--~ end
				--end
				end



				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end
			end
			if show_GPU  and IsToLiSs then -- add ToLiss GPU
				set("AirbusFBW/EnableExternalPower",1)
			elseif  IsToLiSs then -- remove ToLiss GPU
				set("AirbusFBW/EnableExternalPower",0)
			end
			if show_GPU  and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then -- add Felis GPU
				set("B742/INT_PA/connect_gpu",1)
			elseif  PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then -- remove Felis GPU
				set("B742/INT_PA/connect_gpu",0)
			end
			if show_GPU and PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104
				set("Colimata/F104_A_SW_GROUND_gpu_i",1)
			elseif 			   PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then -- toggle F104
				set("Colimata/F104_A_SW_GROUND_gpu_i",0)
			end

			if show_GPU  and PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo") then -- add Melbo's GPU
				command_once("uh60m/ops/show_gpu")
				set("uh60m/conf/cable",1)
			elseif PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo") then -- remove Melbo's GPU
				command_once("uh60m/ops/hide_gpu")
				set("uh60m/conf/cable",0)
			end

			if show_GPU and not show_ASU and IsToLiSs then -- add ToLiss GPU
				show_ASU =  true -- also prepare the Low pressure and High pressure object depiction, but then their appearance is 3D animation driven.
				ASU_chg = true
			elseif show_ASU == true and IsToLiSs then -- remove ToLiss GPU
				show_ASU =  false -- couple the GPU removal with the ASU+ACU object removal (ease of use)
				ASU_chg = true
			end

				if (string.match(PLANE_AUTHOR,"Thranda") or string.match(PLANE_AUTHOR,"JustFlight")) and XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil and show_GPU then -- toggle Thranda GPU
					set("thranda/electrical/ExtPwrGPUAvailable",1)
					set("sim/cockpit/electrical/gpu_on",1)
				elseif (string.match(PLANE_AUTHOR,"Thranda") or string.match(PLANE_AUTHOR,"JustFlight")) and  XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil  then
					set("sim/cockpit/electrical/gpu_on",0)
					set("thranda/electrical/ExtPwrGPUAvailable",0)
				end


		  end
		  if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				--~ --$--imgui.SetWindowFontScale(0.9)
				if imgui.Button("GPU",50,20) then
					ZIBOToggleGPU()
				end
				--~ --$--imgui.SetWindowFontScale(1)
				imgui.PopStyleColor(2)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ZIBO or LevelUp Ground Power Unit")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end


        
        --~ imgui.SameLine() -- comment that when Colmuns are in use

        if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/ground/equipment/engineCovers/rightExhaust/installed") ~= nil then
			  imgui.SameLine()
				if imgui.Button("ATR-72 RBF") then
					command_once("DWSim/ATR_Series/commands/ground/equipment/rbf/fitAll")
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Sets the RBF. Please cycle the\nchocks to remove them later.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
        end
                

		if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
				--~ imgui.NextColumn()
			  imgui.SameLine()
			  l_changed, l_newval = imgui.Checkbox(" B747 ACU", show_ASU)
			  if l_changed then
				show_ASU = l_newval
				ASU_chg = true
				if show_ASU then
					set("B742/anim/ACU_called",1)
				else
					set("B742/anim/ACU_called",0)
				end
			  end
		  elseif show_ASU or (IsToLiSs == false and SGES_BushMode == false and PLANE_ICAO ~= "F104" and math.abs(BeltLoaderFwdPosition) > 4) then
				--~ imgui.NextColumn()
			  imgui.SameLine()
			  l_changed, l_newval = imgui.Checkbox(" ASU", show_ASU)
			  if l_changed then
				show_ASU = l_newval
				ASU_chg = true

				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end
			  end
			if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				if imgui.Button("ASU",40,20) then
					ZIBOToggleASU()
				end
				imgui.PopStyleColor(2)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ZIBO or LevelUp Air Start Unit")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
		  end

			--~ if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis")  then
				--~ imgui.SameLine()
				--~ imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				--~ imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				--~ if  imgui.Button("ACU",38,18)  then -- Felis 742 command menu
					--~ if show_ASU then
						--~ set("B742/anim/ACU_called",1)
					--~ else
						--~ set("B742/anim/ACU_called",0)
					--~ end
				--~ end
				--~ imgui.PopStyleColor(2)
				--~ if imgui.IsItemHovered() then
					--~ -- Click & hold tooltip
					--~ imgui.BeginTooltip()
					--~ -- This function configures the wrapping inside the toolbox and thereby its width
					--~ imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					--~ imgui.TextUnformatted("Felis B742 Air Conditionning Unit.\nIf SGES Air Start Unit is already present, this will request the Felis ACU, in the contrary a request for removal will be sent.")
					--~ imgui.PopStyleColor()
					--~ -- Reset the wrapping, this must always be done if you used PushTextWrapPos
					--~ imgui.PopTextWrapPos()
					--~ imgui.EndTooltip()
				--~ end
			--~ end

			if string.match(AircraftPath ,"146") and XPLMFindDataRef("thranda/electrical/ExtPwrGPUAvailable") ~= nil then -- check is Thranda plugin is loaded and running
				imgui.SameLine()
				if  imgui.Button("Ladder",50,20)  then
					if ladder_state ~= 2 and (not show_Stairs and not show_StairsH and not show_StairsXPJ) then set_array("thranda/cockpit/animations/doormanip",2,1) ladder_state = 2
					else
						set_array("thranda/cockpit/animations/doormanip",2,0) ladder_state = 0
					end
				end
			end

			--~ imgui.Columns(1)

		  if PLANE_ICAO ~= "ALIA" then -- ALIA doesn't require petroleum derivatives directly
			if FuelTruck_is_deer and SGES_deer_run_cycle ~= nil then
			  l_changed, l_newval = imgui.Checkbox(" The curious deer (" .. math.floor(SGES_deer_run_cycle[0]*10)/10 .. ")", show_FUEL)
			elseif SGES_BushMode and IsXPlane12 and sges_military == 0 and sges_military_default == 0 then
			  l_changed, l_newval = imgui.Checkbox(" Small fuel", show_FUEL)
			elseif  Prefilled_FuelObject == XPlane12_ford_carrier_accessories_directory .. "SH60_Seahawk_animated.obj" then
			  l_changed, l_newval = imgui.Checkbox(" Fuel (air delivery)", show_FUEL)
			else
			  l_changed, l_newval = imgui.Checkbox(" Fuel", show_FUEL)
			end
			  if l_changed then
				show_FUEL = l_newval
				FUEL_chg = true
				if show_FUEL and FuelTruck_is_deer then FuelTruck_is_deer = false end


				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end

			  end

			if show_Chocks and PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" then
				imgui.SameLine()
				l_changed, l_newval = imgui.Checkbox(" F-104 Tanker", show_ColimataFUEL)
			  if l_changed then
				show_ColimataFUEL = l_newval
				if l_newval then
					set("Colimata/F104_A_SW_GROUND_tanker_i",1)
					show_People2 = false
					People2_chg = true
					show_People4 = false
					People4_chg = true
				else
					set("Colimata/F104_A_SW_GROUND_tanker_i",0)
					if show_People1 then
						show_People2 = true
						People2_chg = true
						show_People4 = true
						People4_chg = true
					end
				end
			  end
			end
			--~ if show_FUEL  and PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo") then -- add Melbo's fuel
				--~ command_once("uh60m/ops/show_truck")
				--~ set("uh60m/conf/hose",1)
			--~ elseif PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo") then -- remove Melbo's fuel
				--~ command_once("uh60m/ops/hide_truck")
				--~ set("uh60m/conf/hose",0)
			--~ end
			if sges_ahr == 1 and (show_AAR or sges_gs_ias_spd[0] > 160) then
				imgui.SameLine()
				l_changed, l_newval = imgui.Checkbox(" AAR", show_AAR)
				if l_changed then
					show_AAR = l_newval
					AAR_chg = true
				end
			end
			if (not show_AAR and sges_big_airport and (math.abs(BeltLoaderFwdPosition) > 4.5 or PLANE_ICAO == "AT76") and IsXPlane12) or show_Pump then

				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
				--~ imgui.SameLine()
				--~ imgui.TextUnformatted("/")
				imgui.SameLine()
				l_changed, l_newval = imgui.Checkbox(" Is a dispenser", show_Pump)
				if l_changed then
					show_Pump = l_newval
				end
				imgui.PopStyleColor()
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("The fuel truck is an hydrant dispenser in this case. Fuel hydrant is a pressurized fuel supply point.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end

			if show_FUEL and fuel_currentX ~= nil and fuel_currentY ~= nil and fuel_finalX ~= nil and fuel_finalY ~= nil and show_Chocks and not IsToLiSs then

				if fuel_currentX < fuel_finalX and fuel_currentY < fuel_finalY then
					-- nothing, the fuel truck is not in place at the moment, arriving.
				else
					imgui.SameLine()
					--~ if active_fueling_is_possible == nil then active_fueling_is_possible = false end
					--~ l_changed, active_fueling_is_possible = imgui.Checkbox(" Replenish", active_fueling_is_possible)
					if imgui.SmallButton("R!") then
						active_fueling_is_possible = true
						aircraft_refueling_in_SGES()
					end
					if imgui.IsItemActive() then
						imgui.BeginTooltip()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Replenishing")
						if sges_max_tanks ~= nil and sges_max_tanks > 0 then
							if sges_tank_all ~= nil then imgui.TextUnformatted("Cur : " .. math.floor(sges_tank_all) .. " kg") end
							imgui.TextUnformatted("Max : " .. math.floor(sges_max_tanks) .. " kg")
						end
						imgui.PopStyleColor()
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
						imgui.TextUnformatted("Custom systems shall not be compatible, use at your own risk")
						imgui.PopStyleColor()
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
						active_fueling_is_possible = true
						aircraft_refueling_in_SGES()
					elseif sges_tank_all ~= nil and imgui.IsItemHovered() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted(" ")
						imgui.TextUnformatted("Cur : " .. math.floor(sges_tank_all) .. " kg")
						imgui.PopStyleColor()
						imgui.EndTooltip()
					end
				end
			end

		  else
			if SGES_ELEC[2] == 1 then show_ELEC = true else show_ELEC = false end
			  l_changed, l_newval = imgui.Checkbox(" Toggle ALL batteries ON.", show_ELEC)
			  if l_changed then
					show_ELEC = l_newval
					ELEC_chg = true
					command_once("sim/electrical/batteries_toggle")
					command_once("sim/electrical/battery_1_toggle")
			end
		  end

			if SGES_BushMode and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then
				l_changed, l_newval = imgui.Checkbox(" Car", show_Cleaning)
			elseif SGES_BushMode and IsXPlane1240 and outsideAirTemp < 14 and sges_big_airport ~= nil and not sges_big_airport then
				l_changed, l_newval = imgui.Checkbox(" Tent", show_Cleaning)
			elseif SGES_BushMode and IsXPlane12 then
				l_changed, l_newval = imgui.Checkbox(" Table, sunshade", show_Cleaning)
			else
				l_changed, l_newval = imgui.Checkbox(" Cleaning van", show_Cleaning)
			end

		  if l_changed then
			show_Cleaning = l_newval
			Cleaning_chg = true
			--show_Light = l_newval
			--Light_chg = true
		  end


			  if show_RearBeltLoader and BeltLoaderFwdPosition >= 7.80 and BeltLoaderFwdPosition < 29 and wetness == 0 then
				if (string.match(PLANE_ICAO,"A3") or string.match(PLANE_ICAO,"B77") or string.match(PLANE_ICAO,"B78") or string.match(PLANE_ICAO,"B74")) and not plane_has_cargo_hold_on_the_left_hand_side then
					  imgui.SameLine()
					  l_changed, l_newval = imgui.Checkbox(" Bulk", show_BulkLoader)
					  if l_changed then
						show_BulkLoader = l_newval
						BulkLoader_chg = true
					  end
				 end
			   elseif heliDollyObject ~= nil and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 and wetness == 0 then
					  imgui.SameLine()
					  l_changed, l_newval = imgui.Checkbox(" H. Dolly", show_BulkLoader)
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("A wooden helipad (NEEDS some flat terrain).")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					  if l_changed then
						show_BulkLoader = l_newval
						BulkLoader_chg = true
					  end
			   end


		  if BeltLoaderFwdPosition > 2 then
			  if PLANE_ICAO == "B742" and SGES_Author == "Felis Leopard" and sges_military_default == 1 then
					 l_changed, l_newval = imgui.Checkbox(" E-4 stairs", show_BeltLoader)
			  elseif BeltLoaderFwdPosition >= ULDthresholdx and PLANE_ICAO ~= "MD88" then l_changed, l_newval = imgui.Checkbox(" Loader", show_BeltLoader) imgui.SameLine()
				if  imgui.SmallButton("+")  then
					if adjust_BeltLoader == false then
						adjust_BeltLoader = true
					else
						adjust_BeltLoader = false
					end
				end
				imgui.SameLine()

			  elseif PLANE_ICAO == "A321" and IsPassengerPlane == 0 then l_changed, l_newval = imgui.Checkbox(" LD Loader", show_BeltLoader)
			  elseif PLANE_ICAO == "A21N" and IsPassengerPlane == 0 then l_changed, l_newval = imgui.Checkbox(" LD Loader", show_BeltLoader)
			   elseif (PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") and User_prefers_containerized_freight then
					l_changed, l_newval = imgui.Checkbox(" LD Loader", show_BeltLoader)

			  else l_changed, l_newval = imgui.Checkbox(" Loader", show_BeltLoader) imgui.SameLine()
				if  imgui.SmallButton("+")  then
					if adjust_BeltLoader == false then
						adjust_BeltLoader = true
					else
						adjust_BeltLoader = false
					end
				end
				imgui.SameLine()
				--~ imgui.TextUnformatted(" ")
				--~ imgui.SameLine()
			  end
			  if l_changed then
				show_BeltLoader = l_newval
				BeltLoader_chg = true
				-- don't show for the Beluga
				if PLANE_ICAO == "A3ST" then show_BeltLoader = false end
				if l_newval then
					show_Cart = l_newval
					Cart_chg = true
				end
				-- also link the rear belt loader when defined in the aircraft set, or on removal always
				if BeltLoaderRearPosition ~= nil or l_newval == false then
					show_RearBeltLoader = l_newval
					RearBeltLoader_chg = true
				end
				if l_newval == false then
					show_Baggage = l_newval
					Baggage_chg = true
				end

				if l_newval == false then
					show_BulkLoader = l_newval
					BulkLoader_chg = true
				end
			  end
			  imgui.SameLine()
			  -- but user can also manually unlink it :
			  l_changed, l_newval = imgui.Checkbox(" Cart", show_Cart)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Luggage train.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			  if l_changed then
				show_Cart = l_newval
				Cart_chg = true

				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end

			  end

			  if show_RearBeltLoader or BeltLoaderFwdPosition > 6 then
				if PLANE_ICAO ~= "D328" and PLANE_ICAO ~= "SF34" and not string.match(PLANE_ICAO,"CRJ") and not string.match(PLANE_ICAO,"DH8A") and not (string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) and PLANE_ICAO ~= "DH8D" and PLANE_ICAO ~= "DH8C" and PLANE_ICAO ~= "QX" and  PLANE_ICAO ~= "AMF" and PLANE_ICAO ~= "GLF650ER" and not plane_has_cargo_hold_on_the_left_hand_side then
					  imgui.SameLine()
					  l_changed, l_newval = imgui.Checkbox(" rear", show_RearBeltLoader)
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
								-- This function configures the wrapping inside the toolbox and thereby its width
								imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
								imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
								if BeltLoaderRearPosition == nil then
									imgui.TextUnformatted("A rear loader in the vicinity of the fuselage (but not in direct contact to it : BeltLoaderRearPosition not set in the config).")
								else
									imgui.TextUnformatted("A rear loader (defined by BeltLoaderRearPosition in the config.).")
								end
								imgui.PopStyleColor()
								-- Reset the wrapping, this must always be done if you used PushTextWrapPos
								imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					  if l_changed then
						show_RearBeltLoader = l_newval
						RearBeltLoader_chg = true
						if l_newval == false then
							show_BulkLoader = l_newval
							BulkLoader_chg = true
						end
					  end
					  --~ imgui.SameLine()
					  --~ l_changed, l_newval = imgui.Checkbox(" Bulk", show_BulkLoader)
					  --~ if l_changed then
						--~ show_BulkLoader = l_newval
						--~ BulkLoader_chg = true
					  --~ end
				 end
			   end
		  --elseif math.abs(BeltLoaderFwdPosition) >= 4.9 and dataref_to_open_the_door ~= nil then -- allow at least the luggage cart to show
				-- the |4.9| value allows the cart on some BAe-146 variants (-200)
				-- checking dataref_to_open_the_door ensures my offer of the cart is limited to airliners that I know in X-Plane
				-- and is practical to avoid the offer on General Aviation aircraft

		  -- finally I prefer it to limit it manually to the Avro RJs :
		  elseif string.match(PLANE_ICAO,"B46") or string.match(PLANE_ICAO,"RJ") then
				l_changed, l_newval = imgui.Checkbox(" Baggages cart", show_Cart)
			  if l_changed then
				show_Cart = l_newval
				Cart_chg = true



				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end

			  end
		  elseif wetness == 1 then
				imgui.SameLine() --IAS24 , avoid jumping GUI
				l_changed, l_newval = imgui.Checkbox(" Canoe", show_Cart)
			  if l_changed then
				show_Cart = l_newval
				Cart_chg = true
			  end
		  elseif show_Cart then
				l_changed, l_newval = imgui.Checkbox(" Cart (as available)", show_Cart)
			  if l_changed then
				show_Cart = l_newval
				Cart_chg = true
			  end
		  end

		-- manual slider ajustment of the front beltloader
		if adjust_BeltLoader then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			local changed, newVal4 = imgui.SliderFloat("D", distance_to_fuselage, -4, 2, "Distance " .. math.floor(distance_to_fuselage*10)/10)
			if changed then
				distance_to_fuselage = newVal4
				--l_changed = true
				BeltLoader_chg = true
				RearBeltLoader_chg = true
				BulkLoader_chg = true
				Catering_chg = true
				if distance_to_fuselage < -1 then
					show_Cart = false
					Cart_chg = true
					show_Baggage = false
					Baggage_chg = true
				end
			end
			imgui.SameLine()
			if  imgui.Button("Reset D",44,20)  then
				distance_to_fuselage = 0.5
				--l_changed = true
				BeltLoader_chg = true
				RearBeltLoader_chg = true
				BulkLoader_chg = true
				Catering_chg = true
			end
			imgui.PopStyleColor()
			if init_BeltLoaderFwdPosition == nil then
				init_BeltLoaderFwdPosition = BeltLoaderFwdPosition
			end
			local changed, newVal5 = imgui.SliderFloat("L", BeltLoaderFwdPosition, init_BeltLoaderFwdPosition-0.4, init_BeltLoaderFwdPosition+0.4, "Loader pos. " .. math.floor(BeltLoaderFwdPosition*100)/100)
			if changed then
				BeltLoaderFwdPosition = newVal5
				--l_changed = true
				BeltLoader_chg = true
				RearBeltLoader_chg = true
				BulkLoader_chg = true
			end
			imgui.SameLine()
			if  imgui.Button("Reset F",44,20)  then
				BeltLoaderFwdPosition = init_BeltLoaderFwdPosition
				BeltLoader_chg = true
				RearBeltLoader_chg = true
				BulkLoader_chg = true
			end
			--~ bulkloader_longitudinal_factor
			if show_BulkLoader then
				local changed, newVal5 = imgui.SliderFloat("B", bulkloader_longitudinal_factor, -2, 2, "Bulk pos. " .. math.floor(bulkloader_longitudinal_factor*10)/10)
				if changed then
					bulkloader_longitudinal_factor = newVal5
					BulkLoader_chg = true
				end
				imgui.SameLine()
				if  imgui.Button("Reset B",44,20)  then
					BulkLoader_chg = true
				end
			end

			if BeltLoaderFwdPosition >= ULDthresholdx then
				imgui.TextUnformatted("In this range ULD are used.")
			else
				imgui.TextUnformatted("In this range loose cargo is used.")
			end
		end

		if SGES_BushMode and IsXPlane12 then
		  l_changed, l_newval = imgui.Checkbox(" Forklift", show_Forklift)
		  if l_changed then
			show_Forklift = l_newval
			Forklift_chg = true
		  end
		elseif IsPassengerPlane == 0 or show_ULDLoader or show_Forklift then
		  l_changed, l_newval = imgui.Checkbox(" ULD loader", show_ULDLoader)
		  if l_changed then
			show_ULDLoader = l_newval
			ULDLoader_chg = true
		  end


		  if show_ULDLoader then
			if adjust_ULDLoader == nil then adjust_ULDLoader = false end
			imgui.SameLine()
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
			if  imgui.SmallButton("!")  then
				if adjust_ULDLoader == false then
					adjust_ULDLoader = true
				else
					adjust_ULDLoader = false
				end
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Adjust the cargo loader.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			imgui.PopStyleColor()


		  if math.abs(BeltLoaderFwdPosition) > 12 and string.find(PLANE_ICAO,"B74") then
			  imgui.SameLine()
			  l_changed, l_newval = imgui.Checkbox(" Nose loader", show_Forklift)
			  if l_changed then
				show_Forklift = l_newval
				Forklift_chg = true
			  end
		  elseif math.abs(BeltLoaderFwdPosition) > 4 then
			  imgui.SameLine()
			  l_changed, l_newval = imgui.Checkbox(" Forklift", show_Forklift)
			  if l_changed then
				show_Forklift = l_newval
				Forklift_chg = true
			  end
		  end

			if show_ULDLoader and adjust_ULDLoader then



				imgui.Separator()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				local changed, newVal1 = imgui.SliderFloat("X Loader", lateral_factor_ULDLoader, -1, 1, "Lateral " .. math.floor(lateral_factor_ULDLoader*10)/10)
				if changed then
					lateral_factor_ULDLoader = newVal1
					ULDLoader_chg = true
					CargoULD_chg = true
				end
				local changed, newVal2 = imgui.SliderFloat("Z Loader", longitudinal_factor3_ULDLoader, -5, 5, "Longitudinal " .. math.floor(longitudinal_factor3_ULDLoader*10)/10)
				if changed then
					longitudinal_factor3_ULDLoader = newVal2
					ULDLoader_chg = true
					CargoULD_chg = true
				end
				if imgui.Button("Long. -0.1",79,17) then
					longitudinal_factor3_ULDLoader = longitudinal_factor3_ULDLoader - 0.1
					ULDLoader_chg = true
					CargoULD_chg = true
				end
				imgui.SameLine()
				if imgui.Button("Long. +0.1",79,17) then
					longitudinal_factor3_ULDLoader = longitudinal_factor3_ULDLoader + 0.1
					ULDLoader_chg = true
					CargoULD_chg = true
				end


				if string.find(Prefilled_CargoDeck_ULDLoaderObject,"cLoader.obj") then --77F FF/STS loader
					height_value_cargo_uld_display = get("1-sim/anim/service/mdlmainliftcargo")
					local changed, height_value_cargo_uld_display = imgui.SliderFloat("H MAIN", height_value_cargo_uld_display, 0, 1, "Main part " .. math.floor(height_value_cargo_uld_display*1000)/1000)
					if changed then
						set("1-sim/anim/service/mdlmainliftcargo",height_value_cargo_uld_display)

					end
					local newVal3 = get("1-sim/anim/service/mdlfrontliftcargo")
					local changed, newVal1 = imgui.SliderFloat("H FRT", newVal3, 0, 1, "Front part " .. math.floor(newVal3*1000)/1000)
					if changed then
						set("1-sim/anim/service/mdlfrontliftcargo",newVal1)
					end
				elseif string.find(Prefilled_CargoDeck_ULDLoaderObject,"ContainerLoader.obj") then --ToLiss loader
					height_value_cargo_uld_display = get("toliss/anim/container/rearLift")
					local changed, height_value_cargo_uld_display = imgui.SliderFloat("H MAIN", height_value_cargo_uld_display, 0, 1, "Main part " .. math.floor(height_value_cargo_uld_display*1000)/1000)
					if changed then
						set("toliss/anim/container/rearLift",height_value_cargo_uld_display)
					end
					local newVal3 = get("toliss/anim/container/forwardLift")
					local changed, newVal1 = imgui.SliderFloat("H FRT", newVal3, 0, 1, "Front part " .. math.floor(newVal3*1000)/1000)
					if changed then
						set("toliss/anim/container/forwardLift",newVal1)
					end
				end

				imgui.PopStyleColor()
				imgui.Separator()


			  if show_CargoULD then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
					  l_changed, l_newval = imgui.Checkbox(" Keep displaying the ULD", show_CargoULD)
					  if l_changed then
						show_CargoULD = l_newval
						CargoULD_chg = true
					  end

						imgui.PopStyleColor()
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Removes the ULD currently loading on the main deck.")
						imgui.TextUnformatted("You can otherwise immobilize it by removing the ULD train, and make it reappear by recalling the ULD train.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
			   end


			end



		  end
		end



		--[[
		  l_changed, l_newval = imgui.Checkbox(" Stairs Mark I ", show_Stairs) -- deprecated
		  if l_changed then
			show_Stairs = l_newval
			Stairs_chg = true
			show_StairsXPJ = false
			StairsXPJ_chg = true
			show_StairsH = false
			StairsH_chg = true
		  end
		  ]]

		  if (BeltLoaderFwdPosition > 3 or string.match(AIRCRAFT_PATH,"146")) and not string.match(PLANE_ICAO,"CRJ") and not (string.match(PLANE_ICAO,"E14") or string.match(PLANE_ICAO,"E13")) then
			  --imgui.SameLine()
			  if show_auto_stairs then
				  imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF999999)
				  l_changed, l_newval = imgui.Checkbox(" Stairs Mk III", show_StairsXPJ)
				  imgui.PopStyleColor()
					if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Currently controlled by the 1L door. (Auto stairs).")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			  else

				if SGES_stairs_type ~= "Boarding_without_stairs" then
					l_changed, l_newval = imgui.Checkbox(" Stairs Mk III", show_StairsXPJ)
				else

					if not SGES_BushMode and Transporting_Jetsetpeople ~= nil and Transporting_Jetsetpeople and show_Cones then
						if (LATITUDE > 36 and LATITUDE < 55) and (LONGITUDE > -5 and LONGITUDE < 19) or (LATITUDE > 24 and LATITUDE < 44) and (LONGITUDE > -84 and LONGITUDE < -69)  then
							if show_StairsXPJ then
								l_changed, l_newval = imgui.Checkbox(" Board directly", show_StairsXPJ)
							else
								l_changed, l_newval = imgui.Checkbox(" Board directly (red carpet)", show_StairsXPJ)
							end
						else
							l_changed, l_newval = imgui.Checkbox(" Board directly", show_StairsXPJ)
						end
					else
						l_changed, l_newval = imgui.Checkbox(" Board directly", show_StairsXPJ)
					end

					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Will allow passengers boarding without airport stairs. Please adjust the door coordinates.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end
			  end

			  if show_StairsXPJ or show_StairsXPJ2 then -- Warn
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				if  imgui.SmallButton("*")  then
					if adjust_StairsXPJ == false then
						adjust_StairsXPJ = true
					else
						adjust_StairsXPJ = false
					end
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Adjust the door coordinates.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				imgui.PopStyleColor()
				-- Protect as required the aircraft by moving airstairs far away enough :
				if SGES_stairs_type ~= "Boarding_without_stairs" and (not show_Pax or protect_the_aircraft) then
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					if  imgui.SmallButton("P")  then
						if protect_the_aircraft == false then
							protect_the_aircraft = true
							-- and close the door as required in ZSAR :
							if PaxDoor1Left ~= nil 		and PaxDoor1Left == target_to_open_the_door 		then PaxDoor1Left = target_to_open_the_door-1				end
							if PaxDoorRearLeft ~= nil 	and PaxDoorRearLeft == target_to_open_the_door 	then	PaxDoorRearLeft = target_to_open_the_door-1 	end
							show_Pax = false   
							show_Bus = false
							Pax_chg = true PaxR_chg = true
							Bus_chg = true
							-- also moves the cargo hold loaders
							distance_to_fuselage = -15
							BeltLoader_chg = true
							RearBeltLoader_chg = true
							BulkLoader_chg = true
							show_Baggage = false
							Baggage_chg = true
							Catering_chg = true
							Ramp_chg = true
						else
							protect_the_aircraft = false
							-- also moves the cargo hold loaders
							distance_to_fuselage = 0.5
							BeltLoader_chg = true
							RearBeltLoader_chg = true
							BulkLoader_chg = true
							show_Baggage = true
							Baggage_chg = true
							Catering_chg = true
							Ramp_chg = true
						end
						StairsXPJ_chg 	= true
						StairsXPJ2_chg 	= true
						--~ StairsXPJ3_chg	= true
					end
					if protect_the_aircraft then
						imgui.SameLine() imgui.TextUnformatted("Protected")
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Protect the aircraft.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					imgui.PopStyleColor()
				end

				--~ if show_StairsXPJ and show_StairsXPJ2 == false and show_Pax then
					--~ imgui.SameLine()
					--~ if walking_direction == "boarding" then
						--~ imgui.TextUnformatted("(Boarding)")
					--~ else
						--~ imgui.TextUnformatted("(Deboarding)")
					--~ end
				--~ end
				if adjust_StairsXPJ then
					imgui.Separator()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
					Adjust_Alternate_Passenger_Attachement_Point_via_sliders()
					imgui.PopStyleColor()
					imgui.Separator()
				end
			  end



			  if l_changed then
				show_StairsH = false
				StairsH_chg = true
				if BeltLoaderFwdPosition >= 14 and show_StopSign and not show_VDGS and
				Prefilled_StairsObject == SCRIPT_DIRECTORY ..  "Simple_Ground_Equipment_and_Services/Ground_carts/Stair_maintenance.obj" then
					-- none
					show_Stairs = show_Stairs -- easy patch
					-- the marshaller steps cannot be removed when the marshaller has climb on stairs !
				else
					show_Stairs = false
					Stairs_chg = true
				end
				show_StairsXPJ = l_newval
				StairsXPJ_chg = true
				if show_Ramp then
					show_Ramp = false
					Ramp_chg = true
				end
				option_StairsXPJ_override = l_newval -- once action, absolutely required
				if show_StairsXPJ2 and show_StairsXPJ then
					--~ DualBoard = true
				else
					--~ DualBoard = false
					if PaxDoor1Left~= nil then PaxDoor1Left = target_to_open_the_door-1 end
				end
				--also stops or remove the passengers if there is no stairs :
				if show_StairsXPJ == false and show_StairsXPJ2 == false and show_Pax then
					show_Pax = l_newval
					Pax_chg = true
					if show_Pax then 	initial_pax_start = true		 end
				end
				-- With BAe-146 ladder deplyed, display sthe stairs away form the fuselage :
				if (string.match(PLANE_AUTHOR,"Thranda") and string.match(AIRCRAFT_PATH,"146")) then
					if ladder_state ~= nil and ladder_state == 2 then
						protect_the_aircraft = true
					end
				end

			  end

			else


				if SGES_stairs_type ~= "Boarding_without_stairs" then
					if SGES_BushMode and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then
						l_changed, l_newval = imgui.Checkbox(" Mobile crane", show_Stairs)
					elseif SGES_BushMode and IsXPlane12 then
						l_changed, l_newval = imgui.Checkbox(" Inspection ladder", show_Stairs)
					else
						l_changed, l_newval = imgui.Checkbox(" Stairs Mark I", show_Stairs)
					end
				  if l_changed then
					show_Stairs = l_newval
					Stairs_chg = true
					show_StairsXPJ = false
					StairsXPJ_chg = true
					show_StairsH = false
					StairsH_chg = true
				  end
					if show_Stairs then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
						if  imgui.SmallButton("*")  then
							if adjust_StairsXPJ == false then
								adjust_StairsXPJ = true
							else
								adjust_StairsXPJ = false
							end
						end
						imgui.PopStyleColor()
					end
				else


					--~ if show_StairsXPJ and not show_Stairs then
						--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
						--~ -- hides the option a little because it is mutually exclusice with the directo boarding without stairs
					--~ end
					l_changed, l_newval = imgui.Checkbox(" Stairs Mark I", show_Stairs)
					if l_changed then
						show_Stairs = l_newval
						Stairs_chg = true
						show_StairsXPJ = false
						StairsXPJ_chg = true
						show_StairsXPJ2 = false
						StairsXPJ2_chg = true
						show_StairsH = false
						StairsH_chg = true
					end

					--~ if show_StairsXPJ then
						--~ imgui.PopStyleColor()
					--~ end
					if show_Stairs then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
						if  imgui.SmallButton("*")  then
							if adjust_StairsXPJ == false then
								adjust_StairsXPJ = true
							else
								adjust_StairsXPJ = false
							end
						end
						imgui.PopStyleColor()
					end

					--~ if show_Stairs and not show_StairsXPJ then
						--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
						--~ -- hides the option a little because it is mutually exclusice with the Stairs Mark I
					--~ end
					if show_StairsXPJ then
						if not SGES_BushMode and Transporting_Jetsetpeople ~= nil and Transporting_Jetsetpeople and show_Cones then
							if (LATITUDE > 36 and LATITUDE < 55) and (LONGITUDE > -5 and LONGITUDE < 19) or (LATITUDE > 24 and LATITUDE < 44) and (LONGITUDE > -84 and LONGITUDE < -69)  then
								l_changed, l_newval = imgui.Checkbox(" Board directly (red carpet)", show_StairsXPJ)
							else
								l_changed, l_newval = imgui.Checkbox(" Board directly", show_StairsXPJ)
							end
						else
							l_changed, l_newval = imgui.Checkbox(" Board directly", show_StairsXPJ)
						end
					else
						l_changed, l_newval = imgui.Checkbox(" Direct boarding", show_StairsXPJ)
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Board or deboard without stair.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if l_changed then
						show_Stairs = false
						Stairs_chg = true
						show_StairsXPJ = l_newval
						StairsXPJ_chg = true
						show_StairsXPJ2 = false
						StairsXPJ2_chg = true
						show_StairsH = false
						StairsH_chg = true
					end
					--~ if show_Stairs then
						--~ imgui.PopStyleColor()
					--~ end
				end



			  if show_Stairs or (show_StairsXPJ and SGES_stairs_type == "Boarding_without_stairs") then -- Warn
				if not show_Stairs then
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					if  imgui.SmallButton("*")  then
						if adjust_StairsXPJ == false then
							adjust_StairsXPJ = true
						else
							adjust_StairsXPJ = false
						end
					end
					imgui.PopStyleColor()
				end
			  end


			  if show_Stairs or (show_StairsXPJ and SGES_stairs_type == "Boarding_without_stairs") then -- Warn
				if show_Stairs and adjust_StairsXPJ then
					imgui.Separator()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					imgui.TextUnformatted("Move the maintenance stairs.")
					Adjust_Alternate_Passenger_Attachement_Point_via_sliders("Angle")
					imgui.PopStyleColor()
					imgui.Separator()
				elseif (show_StairsXPJ and SGES_stairs_type == "Boarding_without_stairs") and adjust_StairsXPJ then
					imgui.Separator()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)

					-- special settings
					-- can be set in the general SGES aircrfat config file !
					imgui.TextUnformatted("Please adjust the passengers path")
					Adjust_Alternate_Passenger_Attachement_Point_via_sliders()
					imgui.PopStyleColor()
					imgui.Separator()
				end
			  end
			end





			if SecondStairsFwdPosition ~= -30 and SGES_stairs_type ~= "Boarding_without_stairs" then
				if PLANE_ICAO == "B732" then

					l_changed, l_newval = imgui.Checkbox(" Stairs 1R (service)", show_StairsXPJ2)
					if l_changed then
						show_StairsXPJ2 = l_newval
						StairsXPJ2_chg = true
					end
					-- THE B732 has the stairs at the 1R door ! we can't board passengers to it due to the geometry.
				else

				  --imgui.SameLine()
				  l_changed, l_newval = imgui.Checkbox(" Stairs Mk IV", show_StairsXPJ2)
				  if l_changed then
					show_StairsXPJ2 = l_newval
					StairsXPJ2_chg = true
					if show_StairsXPJ2 and show_StairsXPJ then
						--~ DualBoard = true
					else
						--~ DualBoard = false
						if PaxDoorRearLeft~= nil then PaxDoorRearLeft = target_to_open_the_door-1 end
					end
				  end
					--also stops or remove the passengers if there is no stairs :
					if show_StairsXPJ == false and show_StairsXPJ2 == false and show_Pax then
						show_Pax = l_newval
						Pax_chg = true
						if show_Pax then 	initial_pax_start = true		 end
					end
				end
			end





			-- third stairs added 23 th may 2024 :
			-- theird stairs will NOT be used by passengers, to make it easier
			if (SecondStairsFwdPosition ~= -30 and SGES_stairs_type ~= "Boarding_without_stairs" and BeltLoaderFwdPosition >= 17 and (show_StairsXPJ or (sges_openSAM ~= nil and sges_openSAM[0] == 2)) and show_StairsXPJ2 and StairFinalY_stairIV ~= nil and StairFinalY_stairIII ~= nil) or show_StairsXPJ3 then
				if SGES_stairs_type ~= "Boarding_without_stairs" then
					l_changed, l_newval = imgui.Checkbox(" Stairs Mk V", show_StairsXPJ3)
					  if l_changed then
						show_StairsXPJ3 = l_newval
						StairsXPJ3_chg = true
					  end


				end
				if adjust_StairsXPJ3 == nil then adjust_StairsXPJ3 = false end

				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				if  imgui.SmallButton("<-")  then
					if adjust_StairsXPJ3 == false then
						adjust_StairsXPJ3 = true
					else
						adjust_StairsXPJ3 = false
					end
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Adjust the stairs.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				imgui.PopStyleColor()

				if show_StairsXPJ3 and adjust_StairsXPJ3 then
					imgui.Separator()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					local changed, newVal1 = imgui.SliderFloat("X MkV", lateral_factor3, -0.5, 10, "Lateral " .. math.floor(lateral_factor3*10)/10)
					if changed then
						lateral_factor3 = newVal1
						StairsXPJ3_chg = true
					end
					local changed, newVal2 = imgui.SliderFloat("Z MkV", longitudinal_factor3, -25, StairFinalY_stairIII, "Longitudinal " .. math.floor(longitudinal_factor3*10)/10)
					if changed then
						longitudinal_factor3 = newVal2
						StairsXPJ3_chg = true
					end
					if imgui.Button("Long. -0.1",79,17) then
						longitudinal_factor3 = longitudinal_factor3 - 0.1
						StairsXPJ3_chg = true
					end
					imgui.SameLine()
					if imgui.Button("Long. +0.1",79,17) then
						longitudinal_factor3 = longitudinal_factor3 + 0.1
						StairsXPJ3_chg = true
					end
					local changed, newVal3 = imgui.SliderFloat("H MkV", height_factor3, -1.25, 1, "Door height " .. math.floor(height_factor3*100)/100)
					if changed then
						height_factor3 = newVal3
						l_changed = true
						StairsXPJ3_chg = true
					end
					local changed, newVal3 = imgui.SliderFloat("Hdg MkV", sges_gs_plane_head_correction3, -6, 6, "Stairway heading " .. math.floor(sges_gs_plane_head_correction3*100)/100)
					if changed then
						sges_gs_plane_head_correction3 = math.floor(newVal3*100)/100
						l_changed = true
						StairsXPJ3_chg = true
					end
					if imgui.Button("Inverse side",165,20) then
						sign3 = -sign3
						heading_factor3 = heading_factor3 + 180
						StairsXPJ3_chg = true
					end
					imgui.TextUnformatted("Please note that the animated \npassengers can't use this way.")
					imgui.PopStyleColor()
					imgui.Separator()
				end
			end

			if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
				--~ imgui.SameLine() -- clutter management !
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				if imgui.Button(" Stairs",50,20) then
					ZIBOToggleStairs()
				end
				imgui.PopStyleColor(2)


				if imgui.IsItemHovered() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ZIBO or LevelUp aircraft stairs.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
			if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				if imgui.SmallButton("Option to toggle stairs") then
					ZIBOToggleStairsOption()
				end
				imgui.PopStyleColor(2)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Toggle the presence of aircraft airstairs in this ZIBO or LevelUp model.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end

			--~ imgui.Columns(2) --// TEMPO OFF

			if not boarding_from_the_terminal then
				if LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) )  then
					l_changed, l_newval = imgui.Checkbox(" Limousine", show_Bus) -- At the White house
				elseif IsPassengerPlane == 0 then
					l_changed, l_newval = imgui.Checkbox(" ULD train", show_Bus)
				elseif SGES_BushMode and IsXPlane12 then
					l_changed, l_newval = imgui.Checkbox(" Pax car", show_Bus)
				else
					l_changed, l_newval = imgui.Checkbox(" Bus", show_Bus)
				end
				  if l_changed then
					show_Bus = l_newval
					Bus_chg = true
					boarding_from_the_terminal = false
					if l_newval then boarding_from_the_terminal = false end
					option_StairsXPJ_override = l_newval
					if SGES_stairs_type == "Boarding_without_stairs" then
						show_StairsXPJ = l_newval
						StairsXPJ_chg = true
						show_Stairs = false
						Stairs_chg = true
						if not l_newval then terminate_passenger_action = true end
					end

						if not IsXPlane12 then
							if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
						end

				  end
			end

			if not SGES_BushMode and IsPassengerPlane == 1 and (boarding_from_the_terminal or (StairsXPJ_instance[0] ~= nil or StairsXPJ2_instance[0] ~= nil)) and (not show_Bus or boarding_from_the_terminal) then
				if not boarding_from_the_terminal then imgui.SameLine() end

				if not boarding_from_the_terminal then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D) end
				l_changed, l_newval = imgui.Checkbox(" Terminal", boarding_from_the_terminal)
				if not boarding_from_the_terminal then imgui.PopStyleColor() end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Pax walk without bus to or from the terminal building.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if l_changed then
					show_Bus = l_newval
					if l_newval then boarding_from_the_terminal = l_newval end
					Bus_chg = true
				end
			end
			if UseXplaneDefaultObject == false then
				if show_Pax or (show_Bus and (show_StairsXPJ or show_StairsXPJ2) and Bus_chg == false) then
                    imgui.SameLine()
					if IsPassengerPlane == 0 then
						l_changed, l_newval = imgui.Checkbox(" Crew", show_Pax)
                          if l_changed then
                             if l_newval == false then
                                show_Pax = l_newval
                                if protect_the_aircraft then show_Pax = false    end
                                Pax_chg = true PaxR_chg = true
                                terminate_passenger_action = false
                                --~ if show_Pax then terminate_passenger_action = true -- 15-7-2023 : make the disappearance progressive only
                                --~ else -- safety exit
                                    --~ show_Pax = l_newval
                                    --~ Pax_chg = true
                                --~ end
                             elseif (show_StairsXPJ or show_StairsXPJ2) then
                                show_Pax = l_newval
                                if protect_the_aircraft then show_Pax = false    PaxR_chg = true end
                                Pax_chg = true  
                                terminate_passenger_action = false
                                initial_pax_start = true
                                baggage_pass = 0
            
                             end
						end -- closes if l_changed (Crew)
					else
						if not terminate_passenger_action then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
						else imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						end
						if show_Pax then
							l_changed, l_newval = imgui.Checkbox("", show_Pax)
                              if l_changed then
                                 if l_newval == false then
                                    show_Pax = l_newval
                                    if protect_the_aircraft then show_Pax = false    end
                                    Pax_chg = true PaxR_chg = true
                                    terminate_passenger_action = false
                                    --~ if show_Pax then terminate_passenger_action = true -- 15-7-2023 : make the disappearance progressive only
                                    --~ else -- safety exit
                                        --~ show_Pax = l_newval
                                        --~ Pax_chg = true
                                    --~ end
                                 elseif (show_StairsXPJ or show_StairsXPJ2) then
                                    show_Pax = l_newval
                                    if protect_the_aircraft then show_Pax = false    PaxR_chg = true end
                                    Pax_chg = true
                                    terminate_passenger_action = false
                                    initial_pax_start = true
                                    baggage_pass = 0
                
                                 end
                            end
						else
							l_changed, l_newval = imgui.Checkbox(" Passengers", show_Pax)
                              if l_changed then
                                 if l_newval == false then
                                    show_Pax = l_newval
                                    if protect_the_aircraft then show_Pax = false    end
                                    Pax_chg = true PaxR_chg = true
                                    terminate_passenger_action = false
                                    --~ if show_Pax then terminate_passenger_action = true -- 15-7-2023 : make the disappearance progressive only
                                    --~ else -- safety exit
                                        --~ show_Pax = l_newval
                                        --~ Pax_chg = true
                                    --~ end
                                 elseif (show_StairsXPJ or show_StairsXPJ2) then
                                    show_Pax = l_newval
                                    if protect_the_aircraft then show_Pax = false    PaxR_chg = true end
                                    Pax_chg = true
                                    terminate_passenger_action = false
                                    initial_pax_start = true
                                    baggage_pass = 0
                
                                 end
                            end
						end
						if imgui.IsItemHovered() and show_Pax then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 13)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("Cycle between boarding and deboarding.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
						if show_Pax and not terminate_passenger_action then
							imgui.SameLine()
							if  imgui.SmallButton("Passengers")  then
								terminate_passenger_action = true
							end
							if imgui.IsItemActive() then
								-- Click & hold tooltip
								imgui.BeginTooltip()
								-- This function configures the wrapping inside the toolbox and thereby its width
								imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
								imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
								imgui.TextUnformatted("Click to conclude progressively the (de)boarding.")
								imgui.PopStyleColor()
								-- Reset the wrapping, this must always be done if you used PushTextWrapPos
								imgui.PopTextWrapPos()
								imgui.EndTooltip()
							end
						elseif show_Pax then
							imgui.SameLine()
							if  imgui.TextUnformatted("Passengers")  then
								terminate_passenger_action = true
							end
							if imgui.IsItemActive() then
								-- Click & hold tooltip
								imgui.BeginTooltip()
								-- This function configures the wrapping inside the toolbox and thereby its width
								imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
								imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
								imgui.TextUnformatted("Click to conclude progressively the (de)boarding.")
								imgui.PopStyleColor()
								-- Reset the wrapping, this must always be done if you used PushTextWrapPos
								imgui.PopTextWrapPos()
								imgui.EndTooltip()
							end
						end
                        imgui.PopStyleColor()
					end -- closes if IsPassengerPlane
				elseif show_Pax or show_Baggage then
					--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					--~ l_changed, l_newval = imgui.Checkbox(" Load/unload", false)
					if  imgui.SmallButton("Load/unload")  then
						baggage_pass = 0
						if walking_direction == "deboarding" then walking_direction = "boarding" else walking_direction = "deboarding" end
						BeltLoader_chg = true -- this steps allow the inversion of the animated baggages
						Baggage_chg = true
					end
					imgui.PopStyleColor()
					if imgui.IsItemHovered() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 13)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Cycle between boarding and deboarding.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					--~ if l_changed then
						--~ baggage_pass = 0
						--~ if walking_direction == "deboarding" then walking_direction = "boarding" else walking_direction = "deboarding" end
						--~ BeltLoader_chg = true -- this steps allow the inversion of the animated baggages
						--~ Baggage_chg = true
					--~ end
				end
			end



			if LATITUDE > 38.79 and LATITUDE < 38.90 and ((LONGITUDE > -77.037 and LONGITUDE < -77.035) or (LONGITUDE > -76.88 and LONGITUDE < -76.86) )  then
				l_changed, l_newval = imgui.Checkbox(" Protection", show_Catering) -- At the White house
			elseif SGES_BushMode and IsXPlane12 and sges_military == 0 and sges_military_default == 0 then
				l_changed, l_newval = imgui.Checkbox(" Clutter", show_Catering)
			else
				l_changed, l_newval = imgui.Checkbox(" Catering", show_Catering)

				if PLANE_ICAO == "E170" or PLANE_ICAO == "E175" or PLANE_ICAO == "DH8D" or PLANE_ICAO == "AT76"  then
					imgui.SameLine()

					--imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 12)
					_, SGES_Embraer_catering_is_small = imgui.Checkbox(" (small)", SGES_Embraer_catering_is_small)
					--imgui.PopStyleVar()

					if imgui.IsItemHovered() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 14)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Normal catering van. Uncheck for a variant of the catering service.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end

			end
		  if l_changed then
			show_Catering = l_newval
			Catering_chg = true
		  end

			if SGES_BushMode and IsXPlane12 and (sges_military == 1 or sges_military_default == 1) then
				l_changed, l_newval = imgui.Checkbox(" Weapons", show_Cones)
			elseif SGES_BushMode and IsXPlane12 then
				l_changed, l_newval = imgui.Checkbox(" Barils", show_Cones)
			else
				l_changed, l_newval = imgui.Checkbox(" Cones", show_Cones)
			end
		  if l_changed then
			show_Cones = l_newval
			Cones_chg = true
			show_TargetMarker = false -- we cancel the nose wheel position marker upon chocks selection
			TargetMarker_chg = true
		  end
          

            if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/ground/equipment/engineCovers/rightExhaust/installed") ~= nil then
                imgui.SameLine()
                if imgui.SmallButton("Cones") then
                    command_once("DWSim/ATR_Series/commands/ground/equipment/cones/set")
                end
            end

			if sges_gs_gnd_spd[0] < 30 and math.abs(BeltLoaderFwdPosition) < 6 and (sges_military == 1 or sges_military_default == 1)  then
                
                imgui.SameLine() -- added april 2021
				l_changed, l_newval = imgui.Checkbox(" Handler", show_Ponev)
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("If on a flight deck, shows an aircraft Handling Officer.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if l_changed then
					show_Ponev = l_newval
					Ponev_chg = true
				end
			end


			if not SGES_BushMode and (sges_military == 1 or sges_military_default == 1) and BeltLoaderFwdPosition < 6 and show_Chocks then
                imgui.SameLine()
				if imgui.SmallButton("Rearm") then
					command_once("sim/weapons/re_arm_aircraft")
					set("sim/cockpit/weapons/guns_armed",1)
					show_Catering = true
					Catering_chg = true
				end
			end


			if not SGES_BushMode and (string.find(PLANE_AUTHOR,"Virtavia") or   string.find(PLANE_AUTHOR,"Khamsin")) and show_Chocks then
                imgui.SameLine()
				if imgui.SmallButton("Reload") then
					command_once("sim/weapons/re_arm_aircraft")
					set("sim/cockpit/weapons/guns_armed",1)
					show_Catering = true
					Catering_chg = true
				end
			end
            
			-- TOLISS CHOCKS
			-- added april 2022
			--	if show_Chocks and PLANE_ICAO == "A319" or PLANE_ICAO == "A321" or PLANE_ICAO == "A346" then
			--		imgui.SameLine()
			--		if  imgui.Button("OFF",40,20)  then
			--			set("AirbusFBW/Chocks",0)
			--			show_Chocks = false
			--			Chocks_chg = true
			--		end
			--	end


			if UseXplaneDefaultObject then
				l_changed, l_newval = imgui.Checkbox(" Misc.", show_People1)
			else
				l_changed, l_newval = imgui.Checkbox(" People", show_People1)
			end
			if l_changed then
				show_People1 = l_newval
				People1_chg = true
				show_People2 = l_newval
				People2_chg = true
				show_People3 = l_newval
				People3_chg = true
				show_People4 = l_newval
				People4_chg = true
			end

			if UseXplaneDefaultObject == false then
				imgui.SameLine()
				if not PRM_is_catering then
				  l_changed, l_newval = imgui.Checkbox(" PRM", show_PRM)
					if l_changed then
						show_PRM = l_newval
						PRM_chg = true
					end
					if show_PRM and PRM_instance[0] ~= nil and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 and UseXplane1214DefaultObject then
							imgui.SameLine()
						  l_changed, l_newval = imgui.Checkbox(" Amb", get_hospital_ambulance)
							if l_changed then
								get_hospital_ambulance = l_newval
								if get_hospital_ambulance and Stored_CateringObject == nil then
									Stored_CateringObject = Prefilled_CateringObject
								end
								_,PRM_instance[0],rampservicerefPRM = common_unload("PRM",PRM_instance[0],rampservicerefPRM)
								_,PRM_instance[1],rampservicerefPRM2 = common_unload("PRMHighPart",PRM_instance[1],rampservicerefPRM2)
								PRM_chg = true
								if not get_hospital_ambulance and Stored_CateringObject ~= nil then
									Prefilled_CateringObject = Stored_CateringObject -- Important to reset !
									Prefilled_CateringHighPartObject = Prefilled_LightObject
								end
								PRM_chg = true
							end
					elseif not show_PRM and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 0 then
						get_hospital_ambulance = false
					end
				else
				  l_changed, l_newval = imgui.Checkbox(" Cater.", show_PRM)
				if l_changed then
					show_PRM = l_newval
					PRM_chg = true
					get_hospital_ambulance = false
				end
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Persons with Reduced Mobility boarding.\n\nTip: if you display the L1 stair while PRM is active a ramp will replace the regular airstair (after XP12.4).")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			  end

				if SecondStairsFwdPosition ~= -30 then
				-- only offer the catering truck instead of the PRM when the PRM is not the small car
					imgui.SameLine()
					if imgui.SmallButton("/") then
						if PRM_is_catering then PRM_is_catering = false else PRM_is_catering = true end
					end
				end
				if IsXPlane1244 and SGES_IsAirliner ~= nil and SGES_IsAirliner == 1 then
					imgui.SameLine()
					if imgui.SmallButton("Ramp") then
						if not show_Ramp then
							show_Ramp = true
							Ramp_chg = true
						elseif show_Ramp then
							show_Ramp = false
							Ramp_chg = true
						end
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("An accessible ramp just standing nearby (not animated)")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end
				--imgui.Spacing() imgui.Spacing() imgui.Spacing() -- return line
		--------------------------------------------------------------------------------
		--~ imgui.NextColumn() --// TEMPO OFF


			--~ if  imgui.SmallButton("FORCE PB")  then
				--~ show_WingWalkers = false
				--~ PB_chg = true
				--~ remove_wingwalkers()
			--~ end

			if show_PB and show_WingWalkers and Baggage_instance[3] ~= nil and Baggage_instance[4] ~= nil and not show_Baggage then --IAS24 start
				if (sges_current_time % 2 == 0) then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				else
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
				end
				if  imgui.SmallButton("CANCEL WALKERS")  then
					show_WingWalkers = false
					PB_chg = true
					remove_wingwalkers()
				end
				imgui.PopStyleColor()
				if imgui.IsItemHovered() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Remove the wing walkers.")
					imgui.TextUnformatted("The pushback continues.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end  --IAS24 ends



			  if sges_gs_gnd_spd[0] < 5 or show_Chocks then
				--~ imgui.SameLine() -- added 30 december 2020
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)

				if wetness == 1 then
				  l_changed, l_newval = imgui.Checkbox(" Dock lines", show_Chocks)
				elseif IsXPlane1220 and UseXplane1220Chocks then
				  l_changed, l_newval = imgui.Checkbox(" XP Chocks", show_Chocks)
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.TextUnformatted("Laminar Research chocks (only after after X-Plane 12.2).")
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				else
				  l_changed, l_newval = imgui.Checkbox(" Chocks", show_Chocks)
				end
				imgui.PopStyleColor()
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Active chocks allowing you to release the parking brake.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if l_changed then
					show_Chocks = l_newval
					Chocks_chg = true -- use SGES chocks
					show_TargetMarker = false -- we cancel the nose wheel position marker upon chocks selection
					TargetMarker_chg = true
					show_StopSign = false
					StopSign_chg = true
					force_factor_forced = -0.02

					if IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
						if show_Chocks then
							set("B742/INT_PA/set_gear_chokes",1)
						else
							set("B742/INT_PA/set_gear_chokes",0)
						end
					end

					if UseXplane1220Chocks and not IsXPlane1220 then
						UseXplane1220Chocks = false -- we cannot use the xplane chocks before XP12.2, so even if the ACFT says we prefer XP chocks, we must force that disabled.
						print("[Ground Equipment " .. version_text_SGES .. "] This very aircraft has been configured by you to use the Laminar Research native chocks published after X-Plane 12.2. However it seems you are using an older version of X-Plane. We are reversing for this session to the use of SGES chocks instead of X-Plane chocks. Allright !")
					elseif IsXPlane1220 and UseXplane1220Chocks then
						if l_newval then command_once("sim/flight_controls/install_chocks")
						else command_once("sim/flight_controls/remove_chocks")
						end
					end
					if show_Chocks and IsToLiSs and not UseXplane1220Chocks then -- add ToLiss chocks
						set("AirbusFBW/Chocks",1)
					elseif 			   IsToLiSs then -- remove ToLiss chocks
						set("AirbusFBW/Chocks",0)
						print("Remove toliss chocks")
					end
					if show_Chocks and IsSimcoders then -- toggle simcoders chocks
						command_once("simcoders/rep/walkaround/static_elements/toggle")
						command_once("sim/flight_controls/door_open_1")
						command_once("sim/flight_controls/door_open_2")
					elseif 			   IsSimcoders then -- toggle simcoders chocks
						command_once("simcoders/rep/walkaround/static_elements/toggle")
						command_once("sim/flight_controls/door_close_1")
						command_once("sim/flight_controls/door_close_2")
					end
					if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh") and not UseXplane1220Chocks  then
						ZIBOToggleChocks()
					end
					if not IsXPlane12 then
						if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
					end

				end
			end


			if string.match(PLANE_ICAO,"B73") and string.find(PLANE_AUTHOR,"Unruh")  then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				--~ --$--imgui.SetWindowFontScale(0.9)
				if imgui.Button("Cho",30,20) then
					ZIBOToggleChocks()
				end
				--~ --$--imgui.SetWindowFontScale(1)
				imgui.PopStyleColor(2)


				if imgui.IsItemHovered() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ZIBO/LevelUp chocks and cones.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			elseif PLANE_ICAO == "CL60" and string.find(PLANE_AUTHOR,"Hot") then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				--~ --$--imgui.SetWindowFontScale(0.9)
				if imgui.Button("Cho",30,20) then
					if show_Chocks then
						command_once("CL650/hand_signals/chocks_in")
						show_Chocks = false -- replace XP chocks by Hot Start chocks
						Chocks_chg = true
						if IsXPlane1220 and UseXplane1220Chocks then
							command_once("sim/flight_controls/remove_chocks")
						end
					else
						command_once("CL650/hand_signals/chocks_out")
					end
				end
				--~ --$--imgui.SetWindowFontScale(1)
				imgui.PopStyleColor(2)
				if imgui.IsItemHovered() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("CL650 chocks.\nIf SGES chocks are already on, this will replace them by Hot Start ones.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end





		  if show_TargetSelfPushback == false or show_PB then
                imgui.SameLine()
          
			  l_changed, l_newval = imgui.Checkbox(" PB", show_PB)
				  if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Here's a nice & simple Push-back. You must turn OFF the Parking Brake to be able to move. See the dedicated manual for more.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			  if l_changed then
				show_Chocks = false
				Chocks_chg = true
				if IsToLiSs then -- remove ToLiss chocks
					set("AirbusFBW/Chocks",0)
				end
                if IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
                    set("B742/INT_PA/set_gear_chokes",0)
                end
				show_PB = l_newval
				Go_PB = l_newval
				if Go_PB then pushback_manual = false
				else pushback_manual = true force_factor_forced = -0.02 end
				PB_chg = true


				if not IsXPlane12 then
					if SGES_sound and l_newval == true then	play_sound(Engine_sound) elseif SGES_sound and l_newval == false and show_Bus == false and show_Cart == false and show_GPU == false and show_FireVehicle == false and show_Deice == false and show_PB == false and show_FUEL == false and show_ASU == false then stop_sound(Engine_sound) end
				end

				if show_PB == false then
					set("sim/flightmodel/position/Rrad",0)
					math.randomseed(os.time()) -- this is for the decision to quit left or right in the departing animation -- IAS24
					randomView = math.random()  -- this is for the decision to quit left or right in the departing animation -- IAS24
				end
				--~ show_Light = l_newval
				--~ Light_chg = true
			  end
			  if show_PB then
				  imgui.SameLine() -- added april 2021
				  l_changed, l_newval = imgui.Checkbox("Go", Go_PB)
					  if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("If 'GO', then as soon as the parking brake is released, the push-back is pushing you backward. Otherwise you control it manually with the joystick.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				  if l_changed then
					Go_PB = l_newval
					if Go_PB then pushback_manual = false
					else pushback_manual = true force_factor_forced = -0.02 end
				  end
			   --~ elseif sges_gs_gnd_spd[0] < 20 and BeltLoaderFwdPosition < 5 and (sges_military == 1 or sges_military_default == 1) then -- speed is 15 when on the XP12 carrier
					--~ imgui.SameLine()
					  --~ if imgui.Button("Push",35,17) then
								--~ if SGES_pushTurn_ratio == nil then SGES_pushTurn_ratio = 0 end -- TEMPO, dataref is loaded in the subscript for pushback
								--~ set("sim/flightmodel/position/Rrad",-SGES_pushTurn_ratio/2) -- change the heading before applying coordinates translations
								--~ coordinates_of_adjusted_ref_rampservice(sges_gs_plane_x[0], sges_gs_plane_z[0], 0, -1, sges_gs_plane_head[0])
								--~ set("sim/flightmodel/position/local_x",g_shifted_x)
								--~ set("sim/flightmodel/position/local_z",g_shifted_z)
					  --~ end
                    --~ imgui.Spacing() imgui.Spacing() imgui.Spacing()
						 --~ if imgui.IsItemActive() then
							--~ -- Click & hold tooltip
							--~ imgui.BeginTooltip()
							--~ -- This function configures the wrapping inside the toolbox and thereby its width
							--~ imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							--~ imgui.TextUnformatted("A single push backward, usefull for aircraft carrier operations. You can rotate with the joystick.")
							--~ imgui.PopStyleColor()
							--~ -- Reset the wrapping, this must always be done if you used PushTextWrapPos
							--~ imgui.PopTextWrapPos()
							--~ imgui.EndTooltip()
						--~ end

			   end


			if show_PB and Go_PB then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				if  imgui.SmallButton("f")  then
					if adjust_Strength == false then
						adjust_Strength = true
					else
						adjust_Strength = false
					end
				end

				imgui.PopStyleColor()
				if show_PB and adjust_Strength then
					 local changed, newVal7 = imgui.SliderFloat("PB", force_factor_forced, 0.03, -0.1, "- Force +")
					if changed then
						force_factor_forced = newVal7
					end
					 if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("If the tug cannot push you, increase the force. Otherwise, please keep the cursor aligned with the reference.")
						imgui.PopStyleColor()
						--~ imgui.TextUnformatted("Otherwise, please keep the cursor aligned with the reference.")
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					imgui.PushStyleColor(imgui.constant.Col.Text,  imgui.ColorConvertFloat4ToU32(0.690, 0.565, 0.0, 1.0))
					imgui.PushStyleColor(imgui.constant.Col.SliderGrab,  imgui.ColorConvertFloat4ToU32(0.690, 0.565, 0.0, 1.0))
					imgui.PushStyleColor(imgui.constant.Col.SliderGrabActive,  imgui.ColorConvertFloat4ToU32(0.690, 0.565, 0.0, 1.0))
					imgui.PushStyleColor(imgui.constant.Col.FrameBg,  0xFF444444)
					imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF444444)
					imgui.PushStyleColor(imgui.constant.Col.FrameBgActive,  0xFF444444)
					local slider_text = "| | | | | | |"
					if SGES_override_engine_forces ~= nil and SGES_override_engine_forces == 0 then slider_text = "Override OFF " end

					imgui.PushStyleVar(imgui.constant.Col.Text, 0.75)
					local changed, _ = imgui.SliderFloat("Ref", -0.02, 0.03, -0.1, slider_text)
					imgui.PopStyleVar()
					if changed then
						force_factor_forced = -0.02
					end
                    if imgui.SmallButton("Trigger the turn right now!") then
                        turn_flag = true
                    end
                    imgui.Spacing()
					imgui.PopStyleColor(6)
				end

			end

			--elseif show_TargetSelfPushback then

				--imgui.Spacing() imgui.Spacing() imgui.Spacing()
			end


			-- SELF PUSHBACK COMMAND


			if show_TargetSelfPushback and show_PB == false and SGES_parkbrake < 1 then
			  --imgui.SameLine() -- added april 2021
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			  if  imgui.Button("Start the pushback",170,25)  then
				show_Chocks = false
				Chocks_chg = true
                if IsXPlane1220 then
                    command_once("sim/flight_controls/remove_chocks")
                end
				if IsToLiSs then -- remove ToLiss chocks
					set("AirbusFBW/Chocks",0)
				end
                if IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
                    set("B742/INT_PA/set_gear_chokes",0)
                end
				show_PB = true
				Go_PB = true
				pushback_manual = false
				SGES_startPB_time = os.time()
				PB_chg = true
				final_heading = false

				-- clean also other vehicles :


				if SGES_sound then
					play_sound(Starting_PB_sound)
				end
				show_Bus = false
				Bus_chg = true
				show_FireVehicle = false
				FireVehicle_chg = true
				if PLANE_ICAO == string.match(PLANE_ICAO,"CRJ") then command_once("crj700/tablet/menu/settings/hot_external_power_command")
				elseif IsToLiss == false then
					show_GPU = false
					GPU_chg = true
				end
				show_RearBeltLoader = false
				RearBeltLoader_chg = true
				show_FUEL = false
				FUEL_chg = true
				show_Cleaning = false
				Cleaning_chg = true
				show_PRM = false
				PRM_chg = true
				show_Forklift = false
				Forklift_chg = true
				show_BeltLoader = false
				BeltLoader_chg = true
				show_Cart = false
				Cart_chg = true
				show_ULDLoader = false
				ULDLoader_chg = true
				show_Stairs = false
				Stairs_chg = true
				show_StairsH = false
				StairsH_chg = true
				show_Catering = false
				Catering_chg = true
				show_Cones = false
				Cones_chg = true
				show_Pax = false   
				Pax_chg = true PaxR_chg = true
				--~ show_People1 = false
				--~ People1_chg = true
				show_People2 = false
				People2_chg = true
				show_People3 = false
				People3_chg = true
				show_People4 = false
				People4_chg = true
				show_Deice = false
				Deice_chg = true
				show_Light = false
				Light_chg = true
				show_StairsXPJ = false
				StairsXPJ_chg = true
				show_StairsXPJ2 = false
				StairsXPJ2_chg = true
				show_StairsXPJ3 = false --IAS24
				StairsXPJ3_chg = true --IAS24
				show_ASU = false
				show_ACU = false
				ASU_chg = true
				show_Baggage = false
				Baggage_chg = true

				--ensure aim is ok :
				show_TargetSelfPushback = true
				TargetSelfPushback_chg = true
				end
				imgui.PopStyleColor()
			end

		  -- SELF PUSHBACK COMMAND


			if show_PB == false and SGES_parkbrake > 0.8 and (math.abs(BeltLoaderFwdPosition) >= 5 or string.match(PLANE_ICAO,"AT") or string.match(PLANE_ICAO,"B4") or string.match(PLANE_ICAO,"RJ")) and IsXPlane12 then
			--if show_PB == false and SGES_parkbrake > 0.8 and IsXPlane12 then -- LINE FOR TESTS ONLY
				if show_PB == false and show_TargetSelfPushback == true then imgui.Checkbox(" PB", false) end
				imgui.SameLine()
				l_changed, l_newval = imgui.Checkbox("Aim", show_TargetSelfPushback)
				if l_changed then
					show_TargetSelfPushback = l_newval
					TargetSelfPushback_chg = true
					pushback_manual = false
					service_object_physicsTargetSelfPushback(SPB_distance,SPB_orientation)
					if l_newval then -- allow to see the pushback marker behind the aircraft
						--~ local psi=get("sim/cockpit/misc/compass_indicated")+180
						--~ -- correct negative or more than 360 degrees values :
						--~ if psi > 360 then
							--~ psi = psi - 360
						--~ end
						--~ if psi < 0 then
							--~ psi = psi + 360
						--~ end
						set("sim/graphics/view/pilots_head_psi",180)--+get("sim/flightmodel/position/magnetic_variation"))
						set("sim/graphics/view/pilots_head_the",-70)  -- pitch
						set("sim/graphics/view/pilots_head_phi",0) -- roll
						set("sim/graphics/view/pilots_head_y",150) -- altitude
						--~ command_once("sim/view/free_camera")
					end
				end
				 if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("1/ Aim at your desired position at the end of the pushback with parking brake set. 2/ Release the parking brake to continue. 3/ Click on 'Start PB'. 4/ Wait for the pushback to complete. Note : to pause the pushback at any time, set the parking brake.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
		--~ imgui.Columns(1) --//TEMPO OFF
	end -- ATIS_window_requested  -- closes 1166	if sges_gs_ias_spd[0] < 200 then
    end
	--------------------------------------------------------------------------------


	imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)


	if show_TargetSelfPushback and SGES_parkbrake > 0.8 then
		imgui.Spacing() --IAS24
		local changed, newVal2 = imgui.SliderFloat("Nose", SPB_orientation, -110, 110, "Nose orientation")
		if changed then

			SPB_orientation = newVal2

			-- sticky positions : 0° and 90° :

			if SPB_orientation < center_line_sticky_heading_threshold and SPB_orientation > - 1* center_line_sticky_heading_threshold then SPB_orientation = 0
			elseif SPB_orientation <= 99 and SPB_orientation >= 86 then SPB_orientation = 90
			elseif SPB_orientation >= -99 and SPB_orientation <= -86 then SPB_orientation = -90 end

			TargetSelfPushback_chg = true
			if SPB_distance > - 37 then SPB_distance = - 37 end
			service_object_physicsTargetSelfPushback(SPB_distance,SPB_orientation)
		end
		if imgui.IsItemActive() then
			-- Click & hold tooltip
			imgui.BeginTooltip()
			-- This function configures the wrapping inside the toolbox and thereby its width
			imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.TextUnformatted("Nose orientation after the pushback.")
			imgui.PopStyleColor()
			-- Reset the wrapping, this must always be done if you used PushTextWrapPos
			imgui.PopTextWrapPos()
			imgui.EndTooltip()
		end


		--imgui.SameLine()

		if PB_extended_length_option == nil then PB_extended_length_option = false PB_extended_length = -95 end

		local changed, newVal1 = imgui.SliderFloat("Length", SPB_distance, -38, PB_extended_length, "Pushback length")
		if changed then
			SPB_distance = newVal1
			show_Chocks = false
			Chocks_chg = true
            if show_Chocks and IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
                set("B742/INT_PA/set_gear_chokes",0)
            end
				--~ show_PB = true
				--~ PB_chg = true
			TargetSelfPushback_chg = true
			service_object_physicsTargetSelfPushback(SPB_distance,SPB_orientation)
		end
		if imgui.IsItemActive() then
			-- Click & hold tooltip
			imgui.BeginTooltip()
			-- This function configures the wrapping inside the toolbox and thereby its width
			imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.TextUnformatted("Aim at your intended position after the pushback.")
			imgui.PopStyleColor()
			-- Reset the wrapping, this must always be done if you used PushTextWrapPos
			imgui.PopTextWrapPos()
			imgui.EndTooltip()
		end


		l_changed, l_newval = imgui.Checkbox("Extended length", PB_extended_length_option)
		if l_changed then
			PB_extended_length_option = l_newval
			if l_newval then
				PB_extended_length = -200
			else
				PB_extended_length = -95
				if SPB_distance > PB_extended_length then
					SPB_distance = PB_extended_length
					TargetSelfPushback_chg = true
					service_object_physicsTargetSelfPushback(SPB_distance,SPB_orientation)
				end
			end
		end

		imgui.TextUnformatted("Then release the parking brake.")
        imgui.Spacing()
	end

	imgui.PopStyleColor()

	imgui.Columns(1)
	--------------------------------------------------------------------------------

		if  imgui.Button("Clean",50,20)  then
			l_newval = false
			show_FireVehicle = l_newval
			FireVehicle_chg = true
			if string.match(PLANE_ICAO,"CRJ") then command_once("crj700/tablet/menu/settings/hot_external_power_command")
			elseif IsToLiss == false then
				show_GPU = l_newval
				GPU_chg = true
			end
            
			show_RearBeltLoader = l_newval
			RearBeltLoader_chg = true
			show_FUEL = l_newval
			FUEL_chg = true
			show_Cleaning = l_newval
			Cleaning_chg = true
			show_PRM = l_newval
			PRM_chg = true
			show_BeltLoader = l_newval
			BeltLoader_chg = true
			show_Cart = l_newval
			Cart_chg = true
			show_ULDLoader = l_newval
			ULDLoader_chg = true
            show_BulkLoader = l_newval
            BulkLoader_chg = true
			show_Stairs = l_newval
			Stairs_chg = true
			show_StairsH = l_newval
			StairsH_chg = true
			show_Catering = l_newval
			Catering_chg = true
			show_Cones = l_newval
			Cones_chg = true
			show_People1 = l_newval
			People1_chg = true
			show_People2 = l_newval
			People2_chg = true
			show_People3 = l_newval
			People3_chg = true
			show_People4 = l_newval
			People4_chg = true
			show_Bus = l_newval
			Bus_chg = true
			show_Pax = l_newval
			Pax_chg = true PaxR_chg = true
			initial_pax_start = true
			terminate_passenger_action = false
			show_Deice = l_newval
			Deice_chg = true
			show_Light = l_newval
			Light_chg = true
			show_StairsXPJ = l_newval
			StairsXPJ_chg = true
			show_StairsXPJ2 = l_newval
			StairsXPJ2_chg = true
			show_StairsXPJ3 = l_newval
			StairsXPJ3_chg = true
			show_TargetMarker = l_newval
			TargetMarker_chg = true
			show_StopSign = l_newval
			StopSign_chg = true
			show_ArrestorSystem = l_newval
			ArrestorSystem_chg = true
			show_ASU = l_newval
			show_ACU = l_newval
			ASU_chg = true
			show_Forklift = l_newval
			Forklift_chg = true
			show_Baggage = l_newval
			Baggage_chg = true
			Baggage_pass = 0
			if SGES_sound and l_newval == false and not IsXPlane12 and show_GPU == false then stop_sound(Engine_sound)  end
		end imgui.SameLine()
		if  imgui.Button("All",50,20)  then
			l_newval = true
			if SecondStairsFwdPosition ~= nil and SecondStairsFwdPosition ~= -30 then
				show_StairsXPJ = l_newval
				StairsXPJ_chg = true

				if IsPassengerPlane == 1  and string.find(AIRCRAFT_FILENAME,"Felis")  then
					show_StairsXPJ3 = l_newval
					StairsXPJ3_chg = true
				elseif IsPassengerPlane == 1 and PLANE_ICAO ~= "B732" then
					show_StairsXPJ2 = l_newval
					StairsXPJ2_chg = true
				end
			end
			show_Bus = l_newval
			Bus_chg = true
			if SGES_stairs_type == "Boarding_without_stairs" and math.abs(BeltLoaderFwdPosition) >= 4.5 then
				show_StairsXPJ = l_newval
				StairsXPJ_chg = true
			end
			show_FireVehicle = false
			FireVehicle_chg = true
			if string.match(PLANE_ICAO,"CRJ") then command_once("crj700/tablet/menu/settings/hot_external_power_command")
			elseif not SGES_BushMode then
				if not string.find(AIRCRAFT_FILENAME,"Felis") and not (PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis")) then
					show_GPU = l_newval
					GPU_chg = true
				end
			end
			show_FUEL = l_newval
			FUEL_chg = true
			if not string.match(PLANE_ICAO,"AT4") and not (string.match(PLANE_ICAO,"AT7") or SGES_Author == "ATGCAB (Alfredo Torrado & Juan Alcon)") then
				show_Cleaning = l_newval
				Cleaning_chg = true
			end
			if math.abs(BeltLoaderFwdPosition) > 4 and IsPassengerPlane == 0 and not SGES_BushMode then
				show_ULDLoader = l_newval
				ULDLoader_chg = true
			end
			if math.abs(BeltLoaderFwdPosition) > 4 and not string.match(PLANE_ICAO,"GLF") then
				show_BeltLoader = l_newval
				if PLANE_ICAO == "A3ST" then show_BeltLoader = false end
				BeltLoader_chg = true
				show_Cart = l_newval
				Cart_chg = true
			end
            
			if (Prefilled_ForkliftObject == 	Prefilled_ULDLoaderObject or Prefilled_ForkliftObject == Prefilled_CargoDeck_ULDLoaderObject ) and IsPassengerPlane == 0 then
				show_Forklift = l_newval
				Forklift_chg = true
			end
			if math.abs(BeltLoaderFwdPosition) > 4 and BeltLoaderRearPosition ~= nil then -- we want to avoid a rear belt loader when there is no room for it so we display it only when explicitely defined
				show_RearBeltLoader = l_newval -- the user will always have the choice to make it appear manually
				RearBeltLoader_chg = true
			end
            if Clairmarais_Aerodrome_directory ~= nil and Use_Clairmarais ~= nil and Use_Clairmarais then
                show_BeltLoader = false
                BeltLoader_chg = true
				show_RearBeltLoader = false
				RearBeltLoader_chg = true
            end
			if not string.match(PLANE_ICAO,"MD8") and not string.match(PLANE_ICAO,"MD9") then -- when the catering is forward, don't interfere with belt loader
				show_Catering = l_newval
				Catering_chg = true
			end
			show_Cones = l_newval
			Cones_chg = true
			--show_ACU = l_newval
			--show_ASU = l_newval
			--ASU_chg = true
			show_People1 = l_newval
			People1_chg = true
			show_People2 = l_newval
			People2_chg = true
			show_People3 = l_newval
			People3_chg = true
			show_People4 = l_newval
			People4_chg = true
			--show_Light = l_newval
			--Light_chg = true
			show_StopSign = false
			StopSign_chg = true
			show_Chocks = l_newval
			Chocks_chg = true
            if IsXPlane1220 and PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then
                set("B742/INT_PA/set_gear_chokes",1)
            end
			--if string.match(PLANE_ICAO, "B75") or string.match(PLANE_ICAO, "B76") or string.match(PLANE_ICAO, "B74") or string.match(PLANE_ICAO, "A3") then
			--    show_StairsXPJ = l_newval
			--    StairsXPJ_chg = true
			--end
			--if string.match(PLANE_ICAO, "A34") then
			--    show_StairsXPJ2 = l_newval
			 --   StairsXPJ2_chg = true
			 -- faire aussi attention au cas de SGES_stairs_type ~= "Boarding_without_stairs" où on veut eviter l'arriere de l'avion
			--end
			if show_GPU and not show_ASU and IsToLiSs then -- add ToLiss GPU
				show_ASU =  true -- also prepare the Low pressure and High pressure object depiction, but then their appearance is 3D animation driven.
				ASU_chg = true
			elseif show_ASU == true and IsToLiSs then -- remove ToLiss GPU
				show_ASU =  false -- couple the GPU removal with the ASU+ACU object removal (ease of use)
				ASU_chg = true
			end
			if show_Pax then 		initial_pax_start = true end
			if SGES_sound and not IsXPlane12 and l_newval == true then	play_sound(Engine_sound) end
		end

		if show_Automatic_sequence_start then
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.SameLine()
			l_changed, l_newval = imgui.Checkbox("Auto", show_Automatic_sequence_start) imgui.SameLine()
			  if l_changed then
				show_Automatic_sequence_start = false
			end
			imgui.SameLine()
			if  SGES_gui_sequence_chronology == nil then
				SGES_gui_sequence_chronology = math.floor(((SGES_Automatic_sequence_start_flight_time_sec+1140-SGES_total_flight_time_sec)/60)/sequence_debug_factor)
			end
			if imgui.Button(SGES_gui_sequence_chronology .. " m",50,18) 	then
				sequence_debug_factor = sequence_debug_factor + 0.5
				if sequence_debug_factor > 2 then sequence_debug_factor = 1 end -- cycling
				SGES_gui_sequence_chronology = math.floor(((SGES_Automatic_sequence_start_flight_time_sec+1140-SGES_total_flight_time_sec)/60)/sequence_debug_factor)
				show_Automatic_sequence_start = true
				SGES_Automatic_sequence_start_flight_time_sec = SGES_total_flight_time_sec
				initial_pax_start = true
				baggage_pass = 0
				--~ print(sequence_debug_factor)
			end

			imgui.PopStyleColor()
		else
		if SGES_total_flight_time_sec < 3600 and sges_gs_gnd_spd[0] < 1 and read_the_SGES_startup_options_delayed_elapsed then
			imgui.SameLine()
			if  imgui.Button("Sequence",80,20)  then
				show_Pump = false -- to avoid handling special 3D geometries in a mode where the user wants everything to be auto
				show_Automatic_sequence_start = true
				SGES_Automatic_sequence_start_flight_time_sec = SGES_total_flight_time_sec
				initial_pax_start = true
				baggage_pass = 0
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Start a ground services sequence.\nAlso available as a command in X-Plane preferences.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		elseif sges_gs_gnd_spd[0] < 1 and read_the_SGES_startup_options_delayed_elapsed then
			imgui.SameLine()
			if  imgui.Button("Turn seq.",80,20)  then
				show_Pump = false -- to avoid handling special 3D geometries in a mode where the user wants everything to be auto
				show_Automatic_sequence_start = true
				SGES_Automatic_sequence_start_flight_time_sec = SGES_total_flight_time_sec
				initial_pax_start = true
				baggage_pass = 0
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Start a turn-around sequence.\nAlso available as a command in X-Plane preferences.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		end
		end


        imgui.Spacing()


        l_changed, l_newval = imgui.Checkbox(" Passenger", GUIIsPassengerPlane)
		if imgui.IsItemActive() then
			-- Click & hold tooltip
			imgui.BeginTooltip()
			-- This function configures the wrapping inside the toolbox and thereby its width
			imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
			imgui.TextUnformatted("Switch between a passenger ground services set or a cargo set. Some services have an alternative suited to cargo ops, after recycling them individually.")
			imgui.PopStyleColor()
			-- Reset the wrapping, this must always be done if you used PushTextWrapPos
			imgui.PopTextWrapPos()
			imgui.EndTooltip()
		end
	  if l_changed then
		AircraftParameters() -- it's probable the user has changed aircraft
		if SGES_mirror == 1 and BeltLoaderFwdPosition > 5 then SGES_mirror = 0 print("[Ground Equipment " .. version_text_SGES .. "] SGES has removed mirrored ground services.") end -- we need to forbid acess to mirrorring passengers when this is NOT suitable to mirror
		--print("[Ground Equipment " .. version_text_SGES .. "] Aircraft Path : " .. AircraftPath )
		GUIIsPassengerPlane = l_newval

		if IsPassengerPlane == 1 then
				IsPassengerPlane = 0
		   else
				IsPassengerPlane = 1
			end

		-- reload different set
		show_Bus = false
		show_Catering = false
		Bus_chg = true
		Catering_chg = true
	  end



		imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)


	  if XTrident_Chinook_Directory ~= nil and file_exists(SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj") then
		  imgui.SameLine()
		   l_changed, l_newval = imgui.Checkbox(" Army", GUImilitary_sges)
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("You have the X-Trident Chinook installed.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		  if l_changed then
			GUImilitary_sges = l_newval

			if sges_military == 1 then
					sges_military = 0
					milheight = 0
		    else
					sges_military = 1
					milheight = 1.1
					sges_military_default = 0 -- destroy default military
					GUImilitary_default_sges = not l_newval
			end
			BushObjectsToggle(sges_military)
		  end
	  else
		  imgui.SameLine()
		   imgui.Checkbox(" Army", false)
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("If you have the X-Trident Chinook installed, we can display a HEMTT M978 fuel truck and a HMMWV M998 Hummer. Please see the manual how to unlock that.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
	  end
	 -- if GUImilitary_sges == false then
		  imgui.SameLine()
		   l_changed, l_newval = imgui.Checkbox(" Mil.", GUImilitary_default_sges)
			if imgui.IsItemActive() then
				--~ -- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Green painted vehicles will appear instead of the regular ones.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		  if l_changed then
			GUImilitary_default_sges = l_newval

			if sges_military_default == 1 then
					sges_military_default = 0
					milheight = 0
			   else
					sges_military_default = 1
					milheight = 0
					sges_military = 0 -- destroy x-trident
					GUImilitary_sges = not l_newval
				end
				BushObjectsToggle(sges_military_default)
		  end
	 -- end

	 end -- IAS24

	  if (sges_military_default == 1 or sges_military == 1 or sges_gs_ias_spd[0] >= 200 ) then --IAS24

		if imgui.TreeNode("More military options") then

            --~ if x_mtr_boats_table == nil then
                --~ assert(type(dataref_table) == "function",
                    --~ "SGES DEBUG: dataref_table vaut " .. type(dataref_table))

                --~ x_mtr_boats_table = dataref_table("sim/world/boat/x_mtr")
            --~ end
        
			if x_mtr_boats_table == nil then x_mtr_boats_table = dataref_table("sim/world/boat/x_mtr") end
			if z_mtr_boats_table == nil then z_mtr_boats_table = dataref_table("sim/world/boat/z_mtr") end
			if user_boat_lon ~= nil then user_boat_lon_GUI = user_boat_lon end
			if user_boat_lat ~= nil then user_boat_lat_GUI = user_boat_lat end
			-- emergency read of the config file if we cant find the info -- safety
			if user_boat_lon_GUI == nil or user_boat_lat_GUI == nil then
				dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_CONFIG_options.lua") -- user settings and preferences
				-- this embark other stuff but also saves the day regarding undefined values
				if user_boat_lon ~= nil then user_boat_lon_GUI = user_boat_lon else user_boat_lon_GUI = -1 end
				if user_boat_lat ~= nil then user_boat_lat_GUI = user_boat_lat else user_boat_lat_GUI = -1  end
			end


			if GUIcoordinates == false and user_boat_lon ~= nil and user_boat_lat ~= nil then
				user_boat_lon = nil
				user_boat_lat = nil
			end

            imgui.Separator()
            --~ imgui.Columns(2)
            --~ imgui.SetColumnWidth(0, 110)
            imgui.TextUnformatted("X-Plane carrier and frigate")
            imgui.Spacing()
			-- for user convenience :
		   l_changed, l_newval =  imgui.Checkbox(" Straight ahead at " .. (math.floor((DistanceToShipWreckSite/1915)*1)/1 .. " nm"), not GUIcoordinates)
			if imgui.IsItemHovered() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Cycle to cycle the distance.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
		  if l_changed then
				GUIcoordinates = not l_newval
				if GUIcoordinates then
					user_boat_lon = tonumber(user_boat_lon_GUI)
					user_boat_lat = tonumber(user_boat_lat_GUI)
					carrier_rank = 1
				else
					user_boat_lon = nil
					user_boat_lat = nil
					DistanceToShipWreckSite = DistanceToShipWreckSite * 2.5
					if DistanceToShipWreckSite > 42 * DistanceToShipWreckSite_initial then DistanceToShipWreckSite = DistanceToShipWreckSite_initial end
				end
		  end

		   l_changed, l_newval = imgui.Checkbox(" On defined coordinates", GUIcoordinates)
		  if l_changed then
				GUIcoordinates = l_newval
				if GUIcoordinates then
					user_boat_lon = tonumber(user_boat_lon_GUI)
					user_boat_lat = tonumber(user_boat_lat_GUI)
					carrier_rank = 1
				else
					user_boat_lon = nil
					user_boat_lat = nil
				end
		  end



			if user_boat_location_name ~= nil and GUIcoordinates then
				imgui.PushItemWidth(80)
				local changed, newText = imgui.InputText("Latitude", user_boat_lat_GUI, 15)
				-- Parameters: Label, current text, maximum number of allowed characters
				if changed then
					if string.len(newText) > 2 then
						user_boat_lat = tonumber(newText)
						user_boat_location_name = "User coordinates"
					end
				end
				imgui.PopItemWidth()
				--~ imgui.SameLine()
				imgui.PushItemWidth(80)
				local changed, newText = imgui.InputText("Longitude", user_boat_lon_GUI, 15)
				-- Parameters: Label, current text, maximum number of allowed characters
				if changed then
					if string.len(newText) > 2 then
						user_boat_lon = tonumber(newText)
						user_boat_location_name = "User coordinates"
					end
				end
				imgui.PopItemWidth()

				if GUIcoordinates then
					if imgui.SmallButton("On my coordinates") then
						user_boat_lat  = math.floor(LATITUDE*100000)/100000
						user_boat_lon =  math.floor(LONGITUDE*100000)/100000
						user_boat_location_name = "User coordinates"
					end
				end
				--imgui.TextUnformatted(user_boat_location_name)
				if imgui.Button("< " .. user_boat_location_name .. " >",190,20) then
					if carrier_rank > 22 then carrier_rank = 1 end
					user_boat_lat = 			tonumber(Carrier_group_lat_t[carrier_rank])
					user_boat_lon = 			tonumber(Carrier_group_lon_t[carrier_rank])
					user_boat_location_name = 	Carrier_group_name_t[carrier_rank]
					if user_boat_lon ~= nil then user_boat_lon_GUI = user_boat_lon else user_boat_lon_GUI = -1 end
					if user_boat_lat ~= nil then user_boat_lat_GUI = user_boat_lat else user_boat_lat_GUI = -1  end
					if user_boat_location_name ~= nil then
						print("[Ground Equipment " .. version_text_SGES .. "] User has selected the carrier group location '" .. user_boat_location_name .. "' #" .. carrier_rank ..".")
					else
						print("[Ground Equipment " .. version_text_SGES .. "] User has selected the carrier group location #" .. carrier_rank .." which somehow failed to be retrieved.")
					end
					carrier_rank = carrier_rank + 1
				end
			end

			--imgui.Separator()


			-- the dynamic ships :

			if imgui.Button("Carrier",60,20) then
				if IsXPlane12 then
					set_array("sim/operation/override/override_boats", 0, 1)
					set_array("sim/operation/override/override_boats", 1, 1)
				end
				PlaceTheBoat(0)
				heading_flag_selected = 0
			end


			imgui.SameLine()
			if imgui.Button("Frigate",60,20) then
				if IsXPlane12 then
					set_array("sim/operation/override/override_boats", 0, 1)
					set_array("sim/operation/override/override_boats", 1, 1) -- a bug prevents the frigate to really be overriden in XP12
				end
				PlaceTheBoat(1)
				heading_flag_selected = 1
			end
			--imgui.Separator()

			-- set speed and course for the boats, only when located on coordinates
			if IsXPlane12 and sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then
				imgui.SameLine()
				-- display more ships options :
				l_changed, l_newval = imgui.Checkbox(" Steer", GUImoreShip)
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Do not steer to let X-Plane drive the ships.")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if l_changed then
						if SGES_Sim_WindDir == nil or SGES_Sim_WindSpd[0] == nil then
							delayed_loading_ships_datarefs()
						end
						GUImoreShip = l_newval
						if not GUImoreShip then -- release the steering to automatic navigation by X-Plane
							boat_manual_control = false
							auto_release_boats()
						end
						-- otherwise display manual steering controls
					end

				if GUImoreShip then
					imgui.Separator()


					imgui.PushItemWidth(130)


					if SGES_Sim_WindDir == nil or SGES_Sim_WindSpd[0] == nil then
						delayed_loading_ships_datarefs()
					end

					if BoatH == nil then BoatH = dataref_table("sim/world/boat/heading_deg","writable") end

					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)

					local changed, newVal = imgui.SliderFloat("W.hdg.from", SGES_Sim_WindDir, 0, 360, "wind " .. math.floor(SGES_Sim_WindDir) .. "°/" .. math.floor(SGES_Sim_WindSpd[0]) .. " kts")--local changed, newVal4 = imgui.SliderFloat("Ship CRS", target_boat_course, 0, 360, "Course " .. math.floor(math.abs(target_boat_course)) .. "°")
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("This is the wind at the user aircraft location (readonly).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end

					if heading_flag_selected == 0 then
						local changed, newVal4 = imgui.SliderFloat("Carrier CRS", BoatH[heading_flag_selected], 0, 360, "Course " .. math.floor(BoatH[heading_flag_selected]) .. "°")
						elseif heading_flag_selected == 1 then
						local changed, newVal4 = imgui.SliderFloat("Frigate CRS", BoatH[heading_flag_selected], 0, 360, "Course " .. math.floor(BoatH[heading_flag_selected]) .. "°")
					end

					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("If you popped up both the frigate and the CVN at the same time their two heading should be close (readonly).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					imgui.PopStyleColor()
					imgui.PopItemWidth()

					if IsXPlane1230 then
						imgui.TextUnformatted("X-Plane 12.3 & above :\n steering disabled\n (lua crash).")
						imgui.SliderFloat("Ship", target_boat_knots, -4, 28, "Speed " .. math.floor(target_boat_knots) .. " kts")
					else
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.PushItemWidth(130)
						local changed, newVal = imgui.SliderFloat("Steering", target_rudder_course, -10, 10, "Rudder " .. math.floor(target_rudder_course) .. "°")
						if changed then
							boat_manual_control = true
							target_rudder_course = newVal
							if target_boat_knots > 299 then target_rudder_course = target_rudder_course*30 end
						end
						imgui.PopItemWidth()


						imgui.PushItemWidth(130)
						local changed, newVal2 = imgui.SliderFloat("Ship speed", target_boat_knots, -4, 28, "Speed " .. math.floor(target_boat_knots) .. " kts")
						-- Maximum speed of the Oliver H Perry frigate should be around 30 knots, I set the max to 28 knots above.
						if changed then
							boat_manual_control = true
							target_boat_knots = newVal2
							target_boat_speed = newVal2*0.514444 -- m/sec
						end
						imgui.PopItemWidth()
						imgui.PopStyleColor()
						imgui.TextUnformatted("Steering is optional.")
						--imgui.TextUnformatted("You don't have to steer.")
						imgui.TextUnformatted("X-Plane can do it by default.")

						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)

						if imgui.TreeNode("Acceleration") then
							if imgui.Button("Jump ahead ON/OFF",130,28) then
								boat_manual_control = true
								if target_boat_knots < 300 then
									target_boat_knots = 300
								else
									-- reinit
									target_boat_knots = 5
									target_rudder_course = 0
								end
								target_boat_speed = target_boat_knots*0.514444 -- m/sec
							end

							imgui.SameLine()

							imgui.TextUnformatted("Caution")
						end

						imgui.PopStyleColor()
					end
					--~ if imgui.Button("Auto. nav.",80,20) then
						--~ boat_manual_control = false
						--~ auto_release_boats()
					--~ end
					imgui.Separator()
				end

			end


			-- static carrier and frigate in XP12 -- SGES v 61.9 change of logic
			if IsXPlane12 then
	          if sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then
				if z_mtr_boats_table ~= nil then
				--~ if not GUImoreShip and z_mtr_boats_table ~= nil then --IAS24
					if imgui.SmallButton("On deck !") then
						set("sim/flightmodel/position/local_x",x_mtr_boats_table[0])
						set("sim/flightmodel/position/local_z",z_mtr_boats_table[0])
						set("sim/flightmodel/position/local_y",get("sim/world/boat/y_mtr",0)+21)
						set("sim/cockpit2/controls/parking_brake_ratio",1)
						show_Helicopters = true
						Helicopters_chg = true
					end
					imgui.SameLine()
					if imgui.SmallButton("In hangar !") then
						set("sim/flightmodel/position/local_x",x_mtr_boats_table[0])
						set("sim/flightmodel/position/local_z",z_mtr_boats_table[0])
						set("sim/flightmodel/position/local_y",get("sim/world/boat/y_mtr",0)+9)
						set("sim/cockpit2/controls/parking_brake_ratio",1)
					end
				end
			  end



				imgui.Separator()
				--~ imgui.Columns(2)
				--~ imgui.SetColumnWidth(0, 110)
				imgui.TextUnformatted("Dynamic and static ships")
                
				--~ imgui.NextColumn()
				imgui.SameLine()
				imgui.SmallButton("?")
				if imgui.IsItemHovered() then
					sges_ship_cancelled_cause_land = false -- also reset that conveniently
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 18)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Supports :")
					imgui.TextUnformatted("Virginia class sub, Akula class sub, Barbel class sub, Type 45 Destroyer, MEKO 360 frigate,\nCavour carrier, USS Tarawa, HMS Eagle, CV 9 Essex.")
					imgui.TextUnformatted("See documentation to install from x-plane.org.")
					imgui.PopStyleColor()
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					imgui.TextUnformatted("\nCredits :")
					imgui.TextUnformatted("Virginia and Akula, XPJavelin's own work.")
					imgui.TextUnformatted("HMS Eagle by Alpeggio and juanik0, authorized use.")
					imgui.TextUnformatted("MEKO 360 by juanik0, authorized use.")
					imgui.TextUnformatted("USS Tarawa by juanik0 and helodriver89, authorized use.")
					imgui.TextUnformatted("Barbel class SS-581 submarine by Alpeggio, authorized use. Original model\n by Gacek (3dwarehouse under the General Model licence).")
					imgui.TextUnformatted("In the SAM site, some armoured vehicles are by Alpeggio, with authorization.")
					imgui.TextUnformatted("USS Essex found here:  https://store.x-plane.org/Grumman-F6F-3-Hellcat_p_2319.html.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				--~ imgui.Columns(1)
				--~ imgui.Columns(2)

				if show_XP12Carrier and Prefilled_XP12Boat == Prefilled_XP12Carrier then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
					l_changed, l_newval = imgui.Checkbox(" Static carrier", true)
					imgui.PopStyleColor()
					if l_changed then
						switch_static_sges_boat()
					end
				elseif show_XP12Carrier and Prefilled_XP12Boat == Prefilled_XP12Frigate then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
					l_changed, l_newval = imgui.Checkbox(" Static frigate", true)
					imgui.PopStyleColor()
					if l_changed then
						switch_static_sges_boat()
					end
				elseif show_XP12Carrier and Type45Destroyer_Object ~= nil and Prefilled_XP12Boat == Type45Destroyer_Object then
					if Type45Destroyer_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox("Static HMS Dragon", true)
					if Type45Destroyer_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end
				elseif show_XP12Carrier and Prefilled_XP12Boat == MekoFrigate_Object then
					if MekoFrigate_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox(" Static Meko 360", true)
					if MekoFrigate_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end

				elseif show_XP12Carrier and Prefilled_XP12Boat == TarawaLHA1_Object then
					if TarawaLHA1_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox(" Static USS Tarawa", true)
					if TarawaLHA1_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end

				elseif show_XP12Carrier and Prefilled_XP12Boat == XTrident_NaveCavour_Object then
					if XTrident_NaveCavour_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox(" Static Cavour", true)
					if XTrident_NaveCavour_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end

				elseif show_XP12Carrier and Prefilled_XP12Boat == HMSEagle_Object then
					if HMSEagle_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox(" Static HMS Eagle", true)
					if HMSEagle_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end


				elseif show_XP12Carrier and Prefilled_XP12Boat == CV9_Essex_Object then
					if CV9_Essex_Object ~= nil then imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26) end
					l_changed, l_newval = imgui.Checkbox(" Static CV-9 Essex", true)
					if CV9_Essex_Object ~= nil then imgui.PopStyleColor() end
					if l_changed then
						switch_static_sges_boat()
					end

				elseif show_XP12Carrier and Prefilled_XP12Boat == Prefilled_CanoeObject  then
						switch_static_sges_boat() --twice is very important
						switch_static_sges_boat() --twice is very important


				elseif not show_XP12Carrier and  XP12Carrier_instance[0] == nil then
					l_changed, l_newval = imgui.Checkbox(" Select a static vessel", false)
					if l_changed then
						switch_static_sges_boat()
					end
					if imgui.IsItemActive() and (MekoFrigate_Object == nil or TarawaLHA1_Object == nil or Type45Destroyer_Object == nil) then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
						imgui.TextUnformatted("To add the type 45 destroyer or the Cavour carrier, see our doc Optional_Ships.pdf.")
						--imgui.TextUnformatted("https://forums.x-plane.org/index.php?/files/file/65422-ara-almirante-brown-d10-argentinian-meko-360-class-frigate/")
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				elseif not show_XP12Carrier and  XP12Carrier_instance[0] ~= nil then --sort of transparent "please wait before loading next ship"
					-- should only appear very transitoirely
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						imgui.Checkbox(" Select a ship", true)
					imgui.PopStyleColor()
					-- can stay blocked so, add a transparent unload command if the user force click on that setting because unloading didn't went according to plans :
					if XP12Carrier_instance[0] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[0],rampservicerefXP12Carrier =  common_unload("XP12Carrier",XP12Carrier_instance[0],rampservicerefXP12Carrier) end
					if XP12Carrier_instance[1] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[1],rampservicerefXP12CarrierP2 =  common_unload("XP12Carrier",XP12Carrier_instance[1],rampservicerefXP12CarrierP2) end
					if XP12Carrier_instance[2] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[2],rampservicerefXP12CarrierP3 =  common_unload("XP12Carrier",XP12Carrier_instance[2],rampservicerefXP12CarrierP3) end
					if XP12Carrier_instance[3] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[3],rampservicerefXP12CarrierP4 =  common_unload("XP12Carrier",XP12Carrier_instance[3],rampservicerefXP12CarrierP4) end
					if XP12Carrier_instance[4] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[4],rampservicerefXP12CarrierP5 =  common_unload("XP12Carrier",XP12Carrier_instance[4],rampservicerefXP12CarrierP5) end
					if XP12Carrier_instance[5] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[5],rampservicerefXP12CarrierP6 =  common_unload("XP12Carrier",XP12Carrier_instance[5],rampservicerefXP12CarrierP6) end
					if XP12Carrier_instance[6] ~= nil  then XP12Carrier_chg,XP12Carrier_instance[6],rampservicerefXP12CarrierP7 =  common_unload("XP12Carrier",XP12Carrier_instance[6],rampservicerefXP12CarrierP7) end
				end
				--~ imgui.NextColumn()


				-- I will write "Akula.", not "Akula" because to avoid the impossibility of two same captions on the GUI (see static ships above). Lua doesn't support that.
				if show_Submarine and User_Custom_Prefilled_SubmarineObject ~= nil then
					if string.find(User_Custom_Prefilled_SubmarineObject,"Akula") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Akula", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The Akula-class submarines are nuclear-powered attack submarines developed by the Soviet Union during the 1980s.\nKnown for their stealth, they are designed for anti-submarine and anti-ship warfare.\nThey can carry a mix of torpedoes and cruise missiles, making them highly versatile.\nDespite being an old design, several Akula-class submarines remain in service with the Russian Navy today.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif string.find(User_Custom_Prefilled_SubmarineObject,"Virginia") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Virginia", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The Virginia-class submarines are nuclear-powered fast attack submarines serving in the U.S. Navy.\nDesigned for a variety of missions, they specialize in anti-submarine warfare, intelligence gathering, and strike operations.\nTheir advanced stealth technology allows them to operate in both deep and shallow waters. The class continues to be built, with ongoing upgrades to enhance their capabilities.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif (string.find(User_Custom_Prefilled_SubmarineObject,"45") or string.find(User_Custom_Prefilled_SubmarineObject,"Dragon")) then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Dragon.", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The Type 45 Destroyer, aka the Daring-class, is a British Royal Navy warship designed for advanced air defense, equipped with the Sea Viper missile and stealth technology")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif (string.find(User_Custom_Prefilled_SubmarineObject,"Meko") or string.find(User_Custom_Prefilled_SubmarineObject,"ARA")) then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Meko.", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The MEKO 360 is a class of multi-purpose frigates designed by the German company Blohm + Voss.\nThese ships are known for their modular design, allowing for flexibility in armaments and equipment. The MEKO 360 was built for export, with Argentina being the main operator.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif (string.find(User_Custom_Prefilled_SubmarineObject,"581") or string.find(User_Custom_Prefilled_SubmarineObject,"Barbel") or string.find(User_Custom_Prefilled_SubmarineObject,"Blueback")) then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Barbel", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The Barbel-class submarines were a series of three diesel-electric submarines built for the U.S. Navy in the late 1950s.\nThey featured a teardrop-shaped hull, which significantly improved underwater speed and maneuverability.\nThese submarines were among the last non-nuclear subs commissioned by the U.S. Navy. The class was retired from service in the 1990s.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif string.find(User_Custom_Prefilled_SubmarineObject,"Eagle") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Eagle", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("HMS Eagle was a British aircraft carrier commissioned in 1951 for the Royal Navy. Originally laid down during World War II, it was modernized several times.\nEagle played a key role during the Suez Crisis in 1956. The ship was decommissioned in 1972 and eventually scrapped.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif string.find(User_Custom_Prefilled_SubmarineObject,"Essex") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Essex", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("USS Essex (CV/CVA/CVS-9) was the lead ship of the 24-ship Essex class. Commissioned in December 1942, Essex participated in several campaigns in the Pacific.\nShe was modernized and recommissioned in the early 1950s as an attack carrier (CVA), eventually becoming an antisubmarine aircraft carrier (CVS) where she served mainly in the Atlantic, playing a role in the Cuban Missile Crisis.\nShe also participated in the Korean War. She was decommissioned for the last time in 1969.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif string.find(User_Custom_Prefilled_SubmarineObject,"Tarawa") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Tarawa", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("USS Tarawa (LHA-1) was the lead ship of the Tarawa-class amphibious assault ships in the U.S. Navy, commissioned in 1976.\nIt was designed to carry Marines, helicopters, and landing craft for amphibious operations, essentially acting as a small aircraft carrier. The ship played a significant role in various military and humanitarian missions over its service life.\nTarawa was decommissioned in 2009 after over three decades of service. The last of the class to be decommissionned being USS Peleliu (LHA-5) in 2015.\nThese ships have been replaced by the America-class.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif string.find(User_Custom_Prefilled_SubmarineObject,"Cavour") then
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF3DFF26)
						l_changed, l_newval = imgui.Checkbox(" Dynamic Cavour", show_Submarine)
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 16)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("The Italian aircraft carrier Cavour (C550), commissioned in 2009, serves as the flagship of the Italian Navy.\nIt can carry helicopters and F-35B jets, and also supports amphibious operations and humanitarian missions.\nAfter recent upgrades, Cavour is fully equipped to operate F-35B aircraft, enhancing its versatility and power.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					end
				else
					l_changed, l_newval = imgui.Checkbox(" Select a dynamic class", show_Submarine)
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Only effective when already above the sea.")
						imgui.PopStyleColor()
						--imgui.TextUnformatted("This eats FPS.") -- shapes optimized in Blender since
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if sges_ship_cancelled_cause_land then
						imgui.BeginTooltip()
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Not above water !")
						imgui.PopStyleColor()
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end

				if l_changed then
					if show_Submarine then
						show_Submarine = false
					else
						switch_moving_sges_boat()
					end
					Submarine_chg = true
				end

				--~ imgui.Columns(1)

				if show_Submarine and sges_gs_ias_spd[0] < 210 and sges_gs_plane_y_agl[0] > 1 and sges_gs_plane_y_agl[0] < 1000 then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)

					if SGES_Sim_WindDir == nil or SGES_Sim_WindSpd[0] == nil then
						delayed_loading_ships_datarefs()
					else
						imgui.SliderFloat("Winds", SGES_Sim_WindDir, 0, 360, "wind " .. math.floor(SGES_Sim_WindDir) .. "°/" .. math.floor(SGES_Sim_WindSpd[0]) .. " kts")
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("This is the wind at the user aircraft location (readonly).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					imgui.PopStyleColor()
				end

			end
			imgui.Separator()
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
			-- SAM SITE
			--~ imgui.SameLine()
			--~ imgui.TextUnformatted(" ")
			--~ imgui.SameLine()
			if Sam_button_text == nil then Sam_button_text = " SAM " end
			l_changed, l_newval = imgui.Checkbox(Sam_button_text, show_Sam)
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("A threat to airplanes in the vicinity. Fly low and fast, drop decoys, or hit the silk ! The SAM site can be destroyed by bombs.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			if l_changed then
				show_Sam = l_newval
				Sam_chg = true
				if show_Sam and not Threat_module_loaded then
					print("[Ground Equipment " .. version_text_SGES .. "] Will read threat sub-script")
					dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Threat.lua") -- threat module
				end
			end
			-- PREVENTS RESPAWN
			imgui.SameLine()
			--~ imgui.TextUnformatted(" ")
			--~ imgui.SameLine()
			l_changed, l_newval = imgui.Checkbox(" No respawn", prevent_respawn)
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Downed AI aircraft in battle won't be respawned.")
				imgui.TextUnformatted("Any plane reaching the combat floor of " .. math.floor(sges_capture_elevation_threshold*3.2809) .. " feet AGL will be disabled.")
				imgui.TextUnformatted("To reborn all airplanes, disable this or start a new flight.")
				imgui.TextUnformatted("For this function to work, kill all your plugins which may control AI planes like PilotEdge.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			if l_changed then
				prevent_respawn = l_newval
				if prevent_respawn and not sges_respawn_loaded then
					dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_AiDontReborn.lua") -- prevent respawn
				elseif not prevent_respawn and sges_respawn_loaded then
					AcquireAircraft_sges() -- reborn the AI
					ReleaseAircraft_sges()
				end
			end
			if prevent_respawn then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFC9C9C9)
				imgui.PushItemWidth(110)
				local changed, newVal2 = imgui.SliderFloat(" combat floor", sges_capture_elevation_threshold, 400, 1500, math.floor(sges_capture_elevation_threshold) .. " meters AGL")
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Any active plane reaching the combat floor of " .. math.floor(sges_capture_elevation_threshold*3.2809) .. " feet AGL or below will be disabled.")
					imgui.PopStyleColor()
					imgui.TextUnformatted("Capturing planes above the ground also prevents X-Plane to crash when AI reach the earth.\nThat's why 500 m AGL is the minimum recommanded value.")
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if changed then
					sges_capture_elevation_threshold = newVal2
				end
				imgui.PopItemWidth()
				imgui.TextUnformatted("Anyone < " .. math.floor(sges_capture_elevation_threshold*3.2809) .. "ft AGL is OFF.")
				imgui.PopStyleColor()
			end

			if show_Sam and SamAirport ~= nil then
				imgui.Separator()
				imgui.TextUnformatted(string.sub(SamAirport,1,30))
			end

			--~ if prevent_respawn and (sges_military == 1 or sges_military_default == 1) and BeltLoaderFwdPosition < 6 then
				--~ imgui.Separator()
				--~ if imgui.TreeNode("More...") then
						--~ if imgui.SmallButton("Arm guns") then
							--~ set("sim/cockpit/weapons/guns_armed",1)
						--~ end
						--~ imgui.SameLine()
						--~ if imgui.SmallButton("Disarm guns") then
							--~ set("sim/cockpit/weapons/guns_armed",0)
						--~ end
						--~ if imgui.SmallButton("MASTER ARM on") then
							--~ command_once("sim/cockpit/weapons/master_arm_on")
						--~ end
						--~ imgui.SameLine()
						--~ if imgui.SmallButton("MASTER off") then
							--~ command_once("sim/cockpit/weapons/master_arm_off")
						--~ end
					--~ imgui.TreePop()
				--~ end
			--~ end


			imgui.PopStyleColor()
			imgui.Separator()
			if FrontCount ~= nil and FrontCount > 20 and not show_Front_Line then
				imgui.TextUnformatted(" Front Line (now disabled)")
				imgui.Button(preselected_Front_line_title,200,18)
			elseif not Front_Line_chg then

				if preselected_Front_line_title == "Select" then
					imgui.TextUnformatted(" Front Line")
				else
					l_changed, l_newval = imgui.Checkbox(" Front Line", show_Front_Line)
				end
				if l_changed and preselected_Front_line_title ~= "Select" then
					if l_newval then FrontCount = FrontCount + 1 end
					show_Front_Line = l_newval
					Front_Line_chg = true
					if show_Front_Line and sges_Load_locations == nil then
						dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Front_Line.lua") -- Front Line module
					end
				end
				--~ if total_number_of_battles ~= nil then
					--~ imgui.SameLine()
					--~ imgui.TextUnformatted(" (" .. total_number_of_battles .. " battles)")
				--~ end
				--~ imgui.SameLine()
				if preselected_Front_line_title == nil then preselected_Front_line_title = "Select" end
				if imgui.Button(preselected_Front_line_title,200,18) then
					if sges_Load_locations == nil then
						dofile (SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Front_Line.lua") -- Front Line module
					end
					front_line_file_path = load_next_profile()
					preselected_Front_line_title = sges_retrieve_profile_title()
				end

			else
				--~ imgui.TextUnformatted("     Front Line...")
				l_changed, _ = imgui.Checkbox(" Front Line...", show_Front_Line)
					if l_changed then
						show_Front_Line = false
						Front_Line_chg = true
					end
			end
			if show_Front_Line and not Front_Line_chg and Front_line_title ~= nil then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Active : " .. string.sub(Front_line_title,1,21))
				imgui.PopStyleColor()
			--~ else
				--~ imgui.TextUnformatted("Max 2 displays by session.")
			end
			--~ if (show_Front_Line or modern_assets) and not Front_Line_chg then
			if not Front_Line_chg then
				l_changed, modern_assets = imgui.Checkbox(" With modern assets", modern_assets)
				if l_changed then
                    if show_Front_Line then 
                        show_Front_Line = false
                        Front_Line_chg = true
                        print("Front line with modern assets requested")
                        unload_Front_Line_Objects()
                        print("Front line with modern assets requested .. unloading the current front line objects first.")
                        Front_Line_chg = true
                        Front_Line_object_physics()
                        show_Front_Line = false
                        Front_Line_chg = true
                        Front_Line_object_physics() -- patch
                        print("Front line with modern assets requested .. Please reenable the front line now.")
                    end
				end
			end
            imgui.Separator()
			imgui.TreePop()
		end

	   end



		if not Mashaller_available and not direct_Marshaller then
			--~ imgui.Spacing()
				  -- added 2022
			if show_ArrestorSystem then
				--$--imgui.SetWindowFontScale(0.9)
			  l_changed, l_newval = imgui.Checkbox("Arr.", show_ArrestorSystem) -- for window space reasons I diminush the text
			  --$--imgui.SetWindowFontScale(1.0)
			else
                if BeltLoaderFwdPosition > 4.5 then
                  l_changed, l_newval = imgui.Checkbox("Arrestor", show_ArrestorSystem)
                else
                    --~ --$--imgui.SetWindowFontScale(0.95)
                    l_changed, l_newval = imgui.Checkbox("Arr.", show_ArrestorSystem)
                    --~ --$--imgui.SetWindowFontScale(1.0)
                end
			end
			if imgui.IsItemActive() then
				-- Click & hold tooltip
				imgui.BeginTooltip()
				-- This function configures the wrapping inside the toolbox and thereby its width
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Select a landing runway to put the arresting system on. You may change EMAS for a cable or a net barrier.")
				imgui.PopStyleColor()
				-- Reset the wrapping, this must always be done if you used PushTextWrapPos
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			if l_changed then
				show_ArrestorSystem = l_newval
				if show_ArrestorSystem == false then
					ArrestorSystem_chg = true
				end
				if show_ArrestorSystem == false then
					-- reset everything
					for i=1,12 do
						Runway[i].Name = "**"
					end
					count_runways 	= nil
					runways_t 		= nil
				else
					ArrestorSystemAirportRWY()
					runway_autoselected = true
				end
			end

			if sges_gs_ias_spd[0] < 200 then --IAS24
				if (BeltLoaderFwdPosition <= 4.5 or PLANE_ICAO == "ASB") and IsXPlane12 and not show_ArrestorSystem then
					imgui.SameLine()
					l_changed, l_newval = imgui.Checkbox("Bush", SGES_BushMode)
					  if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("BUSH MODE")
						imgui.TextUnformatted("Variant of the vehicles for remote places.")
						imgui.TextUnformatted("Available for the small aircraft.")
						imgui.PopStyleColor()
						imgui.TextUnformatted("Military mode is still available in combination.")
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if l_changed then
						SGES_BushMode = l_newval
						if sges_military == 1 or sges_military_default == 1 then
							BushObjectsToggle(1)
						else
							BushObjectsToggle(0)
						end

                        
						if not show_FUEL and IsXPlane12 and SGES_BushMode and BeltLoaderFwdPosition < 2 and outsideAirTemp > 5 and outsideAirTemp <= 35 and SGES_local_time_in_simulator_hours ~= nil and (SGES_local_time_in_simulator_hours[0] <= 10 or SGES_local_time_in_simulator_hours[0] >= 16) and sges_big_airport ~= nil and not sges_big_airport then
							FuelTruck_is_deer = true
							show_FUEL = true
							FUEL_chg = true
							print("[Ground Equipment " .. version_text_SGES .. "] Have you seen the wildlife here ?")
                            if SGES_deer_run_cycle[0] == 0 then
                                SGES_deer_run_cycle = create_dataref_table("sges/sim/graphics/animation/deer/deer_run_cycle", "FloatArray")
                                SGES_deer_run_cycle[0] = -1
                            end
						end

						if SGES_BushMode then show_Pump = false sges_big_airport = false end
					end


				end
				if not show_ArrestorSystem then -- declutter
					imgui.SameLine()
					--~ imgui.PushStyleColor(imgui.constant.Col.FrameBg,  0xFF444444)
					--~ imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF444444)
					if BeltLoaderFwdPosition > 4.5 or config_options then
						l_changed, l_newval = imgui.Checkbox("Options", config_options)
					else
						l_changed, l_newval = imgui.Checkbox("Op", config_options)
					end
					imgui.PopStyleColor(2)
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Display SGES options")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if l_changed then
						config_options = l_newval
						Buttonstring = "Save the changes"
						-- save when closing the options :
						if not config_options then WriteToDisk_SGES_USER_CONFIG() end
					end
					if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and SpeedyCopilotForFelis ~= nil and not show_ArrestorSystem and sges_EngineState[0] < 3  then
					imgui.SameLine()
					if FelisHatches == nil then FelisHatches = false end
					l_changed, FelisHatches = imgui.Checkbox(" Htch", FelisHatches)
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Actuate all Felis 747 hatches and doors")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					if l_changed then
						if FelisHatches then
							if string.find(AIRCRAFT_FILENAME,"Cargo") then
								command_once("B742/command/open_side_cargo_door")
								command_once("B742/command/open_nose_cargo_door")
							end
							command_once("B742/command/open_pax_door_1L")
							command_once("B742/command/open_pax_door_5L")
							command_once("B742/command/open_cargo_1")
							command_once("B742/command/open_cargo_2")
							command_once("B742/command/open_cargo_3")
						else
							if string.find(AIRCRAFT_FILENAME,"Cargo") then
								command_once("B742/command/close_side_cargo_door")
								command_once("B742/command/close_nose_cargo_door")
							end
							command_once("B742/command/close_pax_door_1L")
							command_once("B742/command/close_pax_door_5L")
							command_once("B742/command/close_cargo_1")
							command_once("B742/command/close_cargo_2")
							command_once("B742/command/close_cargo_3")
						end
					end
			end


				end
			end --IAS24

			if BeltLoaderFwdPosition <= 6.5 and SGES_IsHelicopter == 0 and not show_ArrestorSystem and not config_options then -- management of the clutter
				imgui.SameLine()
				--~ imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF444444)
				l_changed, l_newval = imgui.Checkbox("Brief", SGES_HandlingSpeeds)
				--~ imgui.PopStyleColor()
				if l_changed then
					SGES_HandlingSpeeds = l_newval
				end
				if imgui.IsItemActive() or SGES_HandlingSpeeds then
					-- Click & hold tooltip
					imgui.SetNextWindowBgAlpha(0.95)
					imgui.PushStyleColor(imgui.constant.Col.PopupBg,  0xFFB393939)
					imgui.BeginTooltip()
					--~ imgui.PushStyleColor(imgui.constant.Col.PopupBg,  0xFF00FFFF)
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 18)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Speeds based on the X-Plane model definition file.")
						imgui.PopStyleColor()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFFFFFF)
						imgui.TextUnformatted(sges_flight_profile)
						imgui.PopStyleColor()
						imgui.TextUnformatted("VS0 : " .. sges_acf_Vso[0] .. " KIAS")
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
						imgui.TextUnformatted("VS1 : " .. sges_acf_Vs[0] .. " KIAS")
						imgui.PopStyleColor()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFFFFFF)
						imgui.TextUnformatted("Vfe : " .. sges_acf_Vfe[0] .. " KIAS")
						imgui.PopStyleColor()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Vno : " .. sges_acf_Vno[0] .. " KIAS")
						imgui.PopStyleColor()
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
						imgui.TextUnformatted("Vne : " .. sges_acf_Vne[0] .. " KIAS")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
					imgui.EndTooltip()
					imgui.PopStyleColor()
				end
			end


		end

		if show_ArrestorSystem and Runway[1].Name ~= "**" then

			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)

			if ArrestorX ~= nil then
				imgui.SameLine() -- added 2022
				l_changed, l_newval = imgui.Checkbox("Cable", IsCable)
				  if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Can only catch aircraft with hook down.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if l_changed then
					IsCable = l_newval
					if IsCable then
						IsEMAS = false
					end
					--show_ArrestorSystem = l_newval
					if  show_ArrestorSystem then
						ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
                        print("Reload ArrestorSystem")
						load_ArrestorSystem()
					end
					ArrestorSystem_chg = true
					--if IsCable then
					--	set("sim/cockpit2/switches/tailhook_deploy",1)
					--else
					--	set("sim/cockpit2/switches/tailhook_deploy",0)
					--end
				end

				imgui.SameLine() -- added 2022
				l_changed, l_newval = imgui.Checkbox("EMAS", IsEMAS) -- EMAS
				if l_changed then
					IsEMAS = l_newval
					if IsEMAS then
						IsCable = false
					end
					--show_ArrestorSystem = l_newval
					if  show_ArrestorSystem then
						ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
                        print("Reload ArrestorSystem")
						load_ArrestorSystem()
					end
					ArrestorSystem_chg = true
					--if IsCable then
					--	set("sim/cockpit2/switches/tailhook_deploy",1)
					--else
					--	set("sim/cockpit2/switches/tailhook_deploy",0)
					--end
				end

				imgui.SameLine() -- added 2022
				l_changed, l_newval = imgui.Checkbox("Net", IsNet) -- -- for info
				if l_changed then
					IsNet = l_newval
					if IsNet then IsCable = false IsEMAS = false end
					if  show_ArrestorSystem then
						ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
                        print("Reload ArrestorSystem")
						load_ArrestorSystem()
					end
					ArrestorSystem_chg = true
				end

			end


            -- //////////////////// THIS PART BELOW WITH RUNWAYS TO SELECT FOR THE ARRESTING SYSTEM //////////////////
			imgui.TextUnformatted(":")
			--if tonumber(string.gsub(RunwayEnd_name[1],1,2)) > 18 then RunwayEnd_name[1] = RunwayEnd_name[1] - 18 else RunwayEnd_name[1] = RunwayEnd_name[1] + 18 end
			-- imgui.TextUnformatted("Select ")

			--if string.find(RunwayEnd_name[1],"R") then RunwayEnd_name[1] = string.gsub(RunwayEnd_name[1],"R","L") end
			--if string.find(RunwayEnd_name[1],"L") then RunwayEnd_name[1] = string.gsub(RunwayEnd_name[1],"R","L") end

                for i=1,12 do
                    if Runway[i].Name ~= "nil" and Runway[i].Name ~= "**" then
                        if i == 5 then imgui.TextUnformatted(":") end
                        if i == 9 then imgui.TextUnformatted(":") end
                        imgui.SameLine()
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFECECFF)
                        if imgui.Button(tostring(Runway[i].Name),40,20) then
                            if ArrestorSystem_instance[0] == nil then
                                --~ print("[Ground Equipment " .. version_text_SGES .. "] Runway " .. Runway[i].Name .. " is now equipped with an arrestor system, near the " .. Runway[i].EndName .. " threshold. ")-- .. Runway[i].outHeading .. "°.")
                                selected = i
                                runway_autoselected = false
                                ArrestorX, ArrestorY, ArrestorZ = ObtainArrestorCoordinates(i)
                                ArrestorSystem_chg = true
                            else
                                ArrestorSystem_chg,ArrestorSystem_instance[0],rampservicerefAS = common_unload("ArrestorSystem",ArrestorSystem_instance[0],rampservicerefAS)
                                print("[Ground Equipment " .. version_text_SGES .. "] Special arrestor unload. ")-- .. Runway[i].outHeading .. "°.")
                                selected = i
                                runway_autoselected = false
                                ArrestorX, ArrestorY, ArrestorZ = ObtainArrestorCoordinates(i)
                                ArrestorSystem_chg = true
                            end
                        end
                        imgui.PopStyleColor()
                    else
                        break
                    end
            -- //////////////////// THIS PART ABOVE WITH RUNWAYS TO SELECT FOR THE ARRESTING SYSTEM //////////////////
            end
			imgui.PopStyleColor()
		elseif show_ArrestorSystem and Runway[1].Name == "**" then -- no runway found !
			imgui.TextUnformatted("No runway in the vicinity.")
			if  imgui.Button("Rebuild the runways databank",200,20)  then
				includeCustomParkingPositions = true create_parking_position_cache()
				show_ArrestorSystem = false
			end
		end
	end -- close 1166

	 if sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333 then



     
		if sges_gs_ias_spd[0] < 200 then --IAS24
			--------------------- specific aircraft code
                if not show_ArrestorSystem and not adjust_Strength then
					imgui.Separator()

					if XPLMFindDataRef("bp/connected") ~= nil then -- when the plugin is here, offer a button to it.
					--~ imgui.SameLine()
					if  imgui.Button("BPB",35,20)  then
						command_once("BetterPushback/start")

						show_Chocks = false
						Chocks_chg = true
						config_helper = false -- remove any unwanted displaced click to the developer button just below
						debugging_passengers = false
						if IsToLiSs then
							set("AirbusFBW/Chocks",0)
						end
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("BetterPushback (as installed)")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end
			elseif not adjust_Strength then

				if not show_ArrestorSystem then
					-- if we don't have better push back, anyway we'll manage the window arrangement :
					--imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
					imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF222222)
					imgui.Button(" ",19,20)
					imgui.PopStyleColor()
					--imgui.PopStyleColor()
					if imgui.IsItemActive() then
						imgui.BeginTooltip()
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("BetterPushback (not installed)")
						imgui.PopStyleColor()
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end
			end

			if IsXPlane12 and sges_gs_gnd_spd[0] < 0.1 and (show_Chocks or show_PB or sges_EngineState[0] < 5) and wetness == 0 and not show_ArrestorSystem and not adjust_Strength and not config_options then


				if XPLMFindDataRef("bp/connected") ~= nil then imgui.SameLine() end
				if IsXPlane12 and SGES_IsAirliner ~= nil and SGES_IsAirliner == 1 then
					if  imgui.Button("Jetw.",42,20)  then
						command_once("sim/ground_ops/jetway")
						show_StairsXPJ = false
						StairsXPJ_chg = true
						--also stops or remove the passengers if there is no stairs :
						if show_StairsXPJ == false and show_StairsXPJ2 == false and show_Pax then
							show_Pax = l_newval
							Pax_chg = true PaxR_chg = true
							if show_Pax then 	initial_pax_start = true end
						end
					end
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Actuate the X-Plane 12 jetway in range.\n\n'sim/ground_ops/jetway'")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end

				if IsXPlane12 and UseXplane1214DefaultObject then


					if SGES_IsAirliner ~= nil and SGES_IsAirliner == 1 then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
						if  imgui.Button("Serv.",38,20)  then
							command_once("sim/ground_ops/service_plane")
						end
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("Actuate the X-Plane 12 services, instead of using SGES services.\n\n'sim/ground_ops/service_plane'")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					end

				elseif sges_openSAM ~= nil and SGES_IsAirliner ~= nil and SGES_IsAirliner == 1 then
					if sges_openSAM[0] ~= nil and sges_openSAM[0] == 2 then
						imgui.SameLine()
						if  imgui.Button("SAM jwy.",60,20)  then
							command_once("openSAM/undock_jwy")
						end
					elseif sges_openSAM[0] ~= nil and sges_openSAM[0] == 1 then
						imgui.SameLine()
						if  imgui.Button("SAM jwy",60,20)  then
							command_once("openSAM/dock_jwy")
							show_StairsXPJ = false
							StairsXPJ_chg = true
							--also stops or remove the passengers if there is no stairs :
							if show_StairsXPJ == false and show_StairsXPJ2 == false and show_Pax then
							show_Pax = l_newval
							Pax_chg = true PaxR_chg = true
								if show_Pax then 	initial_pax_start = true end
							end
						end
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("Actuate the jetway using openSAM.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif sges_openSAM[0] ~= nil and sges_openSAM[0] == -1 then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
						imgui.Button("SAM jwy.",60,20)
						imgui.PopStyleColor()
					end
				end

			end
		end

        
		if not adjust_Strength and not config_options then

			if IsToLiSs and sges_gs_gnd_spd[0] < 10 and not show_ArrestorSystem then -- clean a little the interface at higher speeds
				imgui.SameLine()
                --imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 8)
				if  imgui.Button("ISCS",38,20)  then -- toliss command menu
					command_once("toliss_airbus/iscs_open")
				end
                --imgui.PopStyleVar()

				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Open ToLiss ISCS.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end



			if PLANE_ICAO == "UH60M" and string.find(SGES_Author,"melbo") and not show_ArrestorSystem then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				if  imgui.Button("UH60M",50,20)  then -- Felis 742 command menu
					command_once("uh60m/menu")
				end
				imgui.PopStyleColor(2)

				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Open Melbo's menu.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end

			if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and not show_ArrestorSystem then
				imgui.SameLine()
				imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444444)
				imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				if  imgui.Button("EFB",40,20)  then -- Felis 742 command menu
					command_once("B742/menu/showHide2D_EFB")
				end
				imgui.PopStyleColor(2)

				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Open Felis EFB.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				--~ if (SGES_parkbrake > 0.8 or show_Chocks) and sges_EngineState[0] < 5 then
					--~ imgui.SameLine()
					--~ if  imgui.Button("Jit",12,20)  then -- Felis 742 command menu
						--~ if get("B742/anim/jit_off") == 0 then
							--~ set("B742/anim/jit_off",1)
						--~ else
							--~ set("B742/anim/jit_off",0)
						--~ end
					--~ end
					--~ if imgui.IsItemActive() then
						--~ -- Click & hold tooltip
						--~ imgui.BeginTooltip()
						--~ -- This function configures the wrapping inside the toolbox and thereby its width
						--~ imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						--~ imgui.TextUnformatted("Toggles Lua JIT ON and OFF in the Felis EFB. Toggling it off increases the FPS for some people.")
						--~ imgui.PopStyleColor()
						--~ -- Reset the wrapping, this must always be done if you used PushTextWrapPos
						--~ imgui.PopTextWrapPos()
						--~ imgui.EndTooltip()
					--~ end
				--~ end
			end
			if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and SpeedyCopilotForFelis ~= nil and SpeedyCopilotForFelis and not show_ArrestorSystem then
				--~ 0xAABBGGRR
				--~ (A = alpha, puis bleu, vert, rouge)
				--~ Ton 0xFF444444 correspond donc à :
				--~ A = FF
				--~ B = 44
				--~ G = 44
				--~ R = 44

				if sges_gs_gnd_spd[0] < 10 then
					if (SGES_parkbrake > 0.8 or show_Chocks) and sges_EngineState[0] < 5 and
					sges_strobe_lights_on ~= nil and sges_strobe_lights_on[0] == 0 then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF444470)
						if  imgui.Button("B/ST",45,20)  then -- Felis 742
							if step_proc_742 == nil or step_proc_742 == 99 then step_proc_742 = 1 end
							B742ProcNumber = 0
						end
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("B742 before start procedure (scripted).")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					elseif sges_EngineState[0] >= 5 then
						imgui.SameLine()
						imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF447044)
						if  imgui.Button("B/TO",45,20)  then -- Felis 742
							if step_proc_742 == nil or step_proc_742 == 99 then step_proc_742 = 1 end
							B742ProcNumber = 1
						end
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("B742 before takeoff procedure (scripted).")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
					end
				end
				-- also display the button to launch the after landing procedure form SGES window, but only with lights on and parkbrake off and engines running !
				if SGES_parkbrake < 1 and sges_EngineState[0] >= 5 and sges_gs_plane_y_agl[0] < 1 and not show_Chocks then
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF704470)
					if  imgui.Button("A/LDG",50,20)  then -- Felis 742
						step_proc_742 = 1
						B742ProcNumber = 2
						--~ do_often("B742_After_Landing_Procedure_sequence()")
					end
					imgui.PopStyleColor()
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("B742 after landing procedure (scripted).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				elseif sges_EngineState[0] >= 5 and sges_gs_plane_y_agl[0] > 100 then
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF507050)
					if  imgui.Button("CLIMB",50,20)  then -- Felis 742
						step_proc_742 = 1
						B742ProcNumber = 3
					end
					imgui.PopStyleColor()
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF704470)
						imgui.TextUnformatted("B742 climb and acceleration procedure (scripted).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
					imgui.SameLine()
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF704470)
					if  imgui.Button("APPR",50,20)  then -- Felis 742
						step_proc_742 = 1
						B742ProcNumber = 4
					end
					imgui.PopStyleColor()
					if imgui.IsItemActive() then
						-- Click & hold tooltip
						imgui.BeginTooltip()
						-- This function configures the wrapping inside the toolbox and thereby its width
						imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("B742 descent and approach procedure (scripted).")
						imgui.PopStyleColor()
						-- Reset the wrapping, this must always be done if you used PushTextWrapPos
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
				end

			end

			if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") and SpeedyCopilotForFelis ~= nil and not show_ArrestorSystem then
					if SpeedyCopilotForFelis == nil then SpeedyCopilotForFelis = true end
					l_changed, l_newval = imgui.Checkbox(" Activate the 747-200 crew", SpeedyCopilotForFelis)
					if l_changed then
						SpeedyCopilotForFelis = l_newval
						Buttonstring = "Save the changes"
                        if l_newval then
                            if XPLMFindDataRef("B742/SND/crew_accent_used") ~= nil then
                                crew_accent_used = get("B742/SND/crew_accent_used") -- actualize
                            else
                                crew_accent_used = "" -- the 742P doesn't have so far crew choice !
                            end
                            --~ print("[AircraftPath " .. AircraftPath .. "]")
                            --~ print("[SCRIPT_DIRECTORY " .. SCRIPT_DIRECTORY .. "]")
                            --~ // Caution, all load_WAV_file instructions must carry an absolute path !
                            if SGES_B742_entry_sound == nil then
                                SGES_B742_entry_sound = load_WAV_file(AIRCRAFT_PATH .. "../../" .. "Custom Sounds/crew/" .. crew_accent_used .. "/FE/letSee.wav")
                            end
                            if SGES_is_available_sound == nil then
                                SGES_is_available_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/SGES_is_available.wav")
                            end
                            set_sound_gain(SGES_B742_entry_sound, 1)
                            play_sound(SGES_B742_entry_sound)
                            set_sound_gain(SGES_is_available_sound, 1)
                            play_sound(SGES_is_available_sound)
                            play_sound(SGES_is_available_sound)
                            play_sound(SGES_is_available_sound)
                            set_sound_gain(SGES_is_available_sound, 0.35)
                            --~ SGES_B742_entry_sound = nil
                            print("[Ground Equipment " .. version_text_SGES .. "] The user is manually requesting the Felis automated copilot in the interface.")
                        end
					end
					if imgui.IsItemActive() then
						imgui.BeginTooltip()
						imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
						imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
						imgui.TextUnformatted("Here are some 742 scripted procedures directly available through SGES. \nClick on B/ST to start the before start procedure. \nAfter landing and approach flows start automatically. \nIt's all documented in the documentation folder.")
						imgui.PopStyleColor()
						imgui.PopTextWrapPos()
						imgui.EndTooltip()
					end
			end

			if PLANE_ICAO == "ch47" and not show_ArrestorSystem then
				imgui.SameLine()
				if  imgui.Button("Chinook",80,20)  then
					command_once("ch47/custom/control_panel")
				end
			end


			if PLANE_ICAO == "DH8D" and AIRCRAFT_FILENAME == "Q4XP.acf" and sges_gs_gnd_spd[0] < 160 and not show_ArrestorSystem then -- clean a little the interface at higher speeds
				--~ imgui.SameLine()
				--~ imgui.TextUnformatted("Q4XP")
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
				imgui.SameLine()
                --imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 8)
				if  imgui.Button("JPAD",38,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/JPad/Toggle_Popup")
				end
                --imgui.PopStyleVar()
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Open FlyJSim JPAD.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end

				imgui.SameLine()
				if  imgui.Button("NWS",40,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/Switches/steering")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Nose Wheel steering switch toggle, captain side. Forward means NWS is ON.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end


				imgui.PopStyleColor()
                ----------------------------------------------------------------
				imgui.SameLine()
                if Breakers_Anim  ~= nil then
                    if Breakers_Anim[64] == 1 then
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
                        l_changed, _ = imgui.Checkbox(" EGPWS", false)
                        if l_changed then
                            Breakers_Anim[64] = 0 -- active the EGPWS
                        end
                        imgui.PopStyleColor()
                    elseif Breakers_Anim[64] == 0 then
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
                        l_changed, _ = imgui.Checkbox(" EGPWS", true)
                        if l_changed then
                            Breakers_Anim[64] = 1 -- trip out the annoying EGPWS
                        end
                        imgui.PopStyleColor()
                    end
                    if imgui.IsItemActive() then
                        -- Click & hold tooltip
                        imgui.BeginTooltip()
                        -- This function configures the wrapping inside the toolbox and thereby its width
                        imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                        imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                        imgui.TextUnformatted("Disable the Q400 EGPWS completely by poping out the circuit breaker 1A.")
                        imgui.PopStyleColor()
                        -- Reset the wrapping, this must always be done if you used PushTextWrapPos
                        imgui.PopTextWrapPos()
                        imgui.EndTooltip()
                    end
                end
                ----------------------------------------------------------------

				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
                
				if  imgui.Button("MFD1",35,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/popout/MFD1")
				end
				imgui.SameLine()
				if  imgui.Button("MFD2",35,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/popout/MFD2")
				end
				imgui.SameLine()
				if  imgui.Button("Key",30,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/JPad/Toggle_FMS1_keyboard_input")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Activate the FMS1 input by the physical keyboard.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("Y",16,20)  then -- FlyJSim command menu
					command_once("sim/operation/toggle_yoke")
				end
				imgui.SameLine()
				if  imgui.Button("1L D.",40,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/Animation/Toggle_Main_Cabin_Door")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Toggle Main Cabin Door.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("Doors",40,20)  then -- FlyJSim command menu
					command_once("FJS/Q4XP/Animation/Toggle_Main_Cargo_Door")
					command_once("FJS/Q4XP/Animation/Toggle_Fwd_Right_Cabin_Door")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Toggle Main Cargo Door.\nToggle Fwd Right Cabin Door")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end

				if SGES_parkbrake > 0 then
					if get("sim/cockpit/engine/APU_switch") == 1 and get("sim/cockpit/engine/APU_running") == 0 then
						if  imgui.Button("Force APU on",90,15)  then -- FlyJSim command menu
							set("sim/cockpit/engine/APU_running",1)
						end
						imgui.SameLine()
						imgui.TextUnformatted("for debug.")
					end
				end
				imgui.PopStyleColor()
			end

            if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then
                --~ imgui.SameLine()
                --imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 8)
                imgui.PushStyleColor(imgui.constant.Col.Button,  imgui.ColorConvertFloat4ToU32(0.5, 0.5, 0.5, 1.0))
                if  imgui.Button("EFB",38,20)  then
                    command_once("DWSim/Screens/Popup/EFB")
                end
				imgui.SameLine()
				if  imgui.SmallButton("Lock EFB")  then -- FlyJSim command menu
					command_once("DWSim/ATR_Series/commands/efb/lockToggle")
				end
                imgui.PopStyleColor()
                imgui.PopStyleVar()
                imgui.SameLine()
            end
            if PLANE_ICAO == "AT76" and string.match(SGES_Author,"Koronakis") and sges_gs_gnd_spd[0] < 160 and not show_ArrestorSystem and XPLMFindDataRef("DWSim/ATR_Series/datarefs/misc/cabin/doors/catering/door") ~= nil then -- clean a little the interface at higher speeds
                imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
                if  imgui.Button("NWS",50,20) then
                
                    if  get("DWSim/ATR_Series/datarefs/nwSteering/switch") == 1 then -- when NWS is engage
                        if get("DWSim/ATR_Series/datarefs/nwSteering/cover") == 0 then -- when the cover is in normal position
                            command_once("DWSim/ATR_Series/commands/nwSteering/cover/toggle") -- open this cover
                        end
                        command_begin("DWSim/ATR_Series/commands/nwSteering/switch/toggle") -- disengage the NWS
                    else -- when the NWS is disengaged
                        command_once("DWSim/ATR_Series/commands/nwSteering/switch/toggle") -- reengage it
                        command_once("DWSim/ATR_Series/commands/nwSteering/cover/toggle") -- and close the cover
                    end
                end    
                if imgui.IsItemHovered() then
                     -- prepare the Nose Wheel steering switch by already opening the switch cover :
                    if get("DWSim/ATR_Series/datarefs/nwSteering/cover") == 0 and get("DWSim/ATR_Series/datarefs/nwSteering/switch") == 1 then -- when the cover is in normal position
                        command_once("DWSim/ATR_Series/commands/nwSteering/cover/toggle") -- open this cover
                    end  
                end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Nose Wheel steering switch toggle, captain side, side panel. Garded means ON.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end


                imgui.PopStyleColor()
                ----------------------------------------------------------------
				imgui.SameLine()
				if  imgui.Button("EGPWS",65,20)  then 
                    command_once("DWSim/ATR_Series/commands/CBs/A20") -- CB A21 TAWS
                    command_once("DWSim/ATR_Series/commands/CBs/A21") -- CB A21 TAWS
                end
                if imgui.IsItemActive() then
                    -- Click & hold tooltip
                    imgui.BeginTooltip()
                    -- This function configures the wrapping inside the toolbox and thereby its width
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Disable the ATR-76 TAWS completely by poping out the circuit breaker A21.")
                    imgui.PopStyleColor()
                    -- Reset the wrapping, this must always be done if you used PushTextWrapPos
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
                ----------------------------------------------------------------

                

				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
                
				if  imgui.Button("DU1",33,20)  then 
					command_once("DWSim/Screens/Popup/DU1")
				end
				imgui.SameLine()
				if  imgui.Button("DU2",33,20)  then 
					command_once("DWSim/Screens/Popup/DU2")
				end
				imgui.SameLine()
				if  imgui.Button("Key",30,20)  then 
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Click the MCDU scratchpad to type with the computer physical keyboard.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("Y",16,20)  then -- FlyJSim command menu
					command_once("sim/operation/toggle_yoke")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Toggle the yoke visibility or click the screw circled in red on the glareshield panel next to the WARN and CAUT lights.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("H",16,20)  then -- FlyJSim command menu
					command_once("DWSim/ATR_Series/commands/efgcp/helper/left/toggle")
					command_once("DWSim/ATR_Series/commands/efgcp/helper/right/toggle")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Some of the controls for the PFD and MFD are far from the display units. The EFGCP helper is a repeat panel, placed above the PFD and MFD.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("Pax",32,20)  then
                    --~ if door_status == nil then door_status = index_to_open_the_door end
                    --~ door_status = math.abs(door_status-1)
                    --~ set("DWSim/ATR_Series/datarefs/misc/cabin/doors/passenger/door",door_status)
                    command_once("DWSim/ATR_Series/commands/misc/cabin/doors/passenger/door/toggle")
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Toggle Main Cabin Door.")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end
				imgui.SameLine()
				if  imgui.Button("Doors",40,20)  then -- FlyJSim command menu
                    command_once("DWSim/ATR_Series/commands/misc/cabin/doors/catering/door/toggle")
                    if get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") == 0 then
                        command_end("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/right")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/movement/toggle")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/cargoLight/toggle")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/unlock")
                        command_begin("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/left")
                        set("DWSim/ATR_Series/datarefs/misc/tailStrike/prop/toggle",1)
                    elseif get("DWSim/ATR_Series/datarefs/misc/cargo/door/movement") > 1 then
                        command_end("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/left")
                        command_begin("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/doorOpener/right")
                        command_once("DWSim/ATR_Series/commands/misc/cargo/door/controlPanel/cargoLight/toggle")
                        set("DWSim/ATR_Series/datarefs/misc/tailStrike/prop/toggle",0)
                    end
				end
                if imgui.IsItemActive() then
                    imgui.BeginTooltip()
                    imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                    imgui.TextUnformatted("Toggle Main Cargo Door.\nToggle Right Cabin Door")
                    imgui.PopStyleColor()
                    imgui.PopTextWrapPos()
                    imgui.EndTooltip()
                end

				if SGES_parkbrake > 0 then
					if get("sim/cockpit/engine/APU_switch") == 1 and get("sim/cockpit/engine/APU_running") == 0 then
						if  imgui.Button("Force APU on",90,15)  then -- FlyJSim command menu
							set("sim/cockpit/engine/APU_running",1)
						end
						imgui.SameLine()
						imgui.TextUnformatted("for debug.")
					end
				end
				imgui.PopStyleColor()
			end


			if PLANE_ICAO == "F104" and PLANE_AUTHOR == "COLIMATA" and sges_gs_gnd_spd[0] < 10 and not show_ArrestorSystem then -- clean a little the interface at higher speeds
				--~ imgui.SameLine()
				--~ imgui.TextUnformatted("F-104 FXP")
				imgui.SameLine()
				if  imgui.Button("GUI",30,20)  then -- FlyJSim command menu
					command_once("Colimata/F104_FXP/GUI/GUI_window_toggle")
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Open Colimata F-104 GUI.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				imgui.SameLine()
				if  imgui.Button("Checks",50,20)  then -- FlyJSim command menu
					command_once("Colimata/F104_FXP/GUI/CHECKLIST_window_toggle")
				end
			end

			if sges_gs_ias_spd[0] < 200 then --IAS24
				if outsideAirTemp < 1 and sges_gs_gnd_spd[0] > 100 and IsXPlane12 then
					imgui.SameLine()
					if  imgui.Button("Deice !",60,28)  then
						ActiveDeice_shot()
					end
				end
			----------------------------------------------
			-- aircraft specific
				if IsXPlane12 and SGES_IsHelicopter == 1 and sges_gs_plane_y_agl[0] < 80 and sges_gs_gnd_spd[0] < 25 and (AIRCRAFT_FILENAME ~= "Bell412.acf" and AIRCRAFT_FILENAME ~= "AW109SP.acf") and not show_ArrestorSystem then

					imgui.Spacing()
					if config_helper == nil then config_helper = false end
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
					imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF222222)
					if  imgui.SmallButton("d")  then
						if config_helper == false and sges_gs_plane_y_agl[0] < 2 and sges_gs_gnd_spd[0] < 2 then
							config_helper = true
						else
							config_helper = false
							debugging_passengers = false
						end
					end
					imgui.PopStyleColor(2)

					imgui.SameLine()
					imgui.TextUnformatted("Sling load")
					imgui.SameLine()
					if  imgui.Button("Hook",45,25)  then
						command_once("sim/flight_controls/jettison_reset")
						set("sim/aircraft/overflow/acf_jett_is_slung",1)
					end
					imgui.SameLine()
					if  imgui.Button("Release",60,25)  then
						--~ command_once("sim/flight_controls/jettison_payload")
						set("sim/aircraft/overflow/acf_jett_is_slung",0)
					end
					imgui.TextUnformatted("Cable length")
					imgui.SameLine()
					if  imgui.Button("15",20,18)  then
						set("sim/flightmodel/misc/jett_len",15)
						command_once("sim/flight_controls/jettison_reset") -- required or die
					end
					imgui.SameLine()
					if  imgui.Button("35",20,18)  then
						set("sim/flightmodel/misc/jett_len",35)
						command_once("sim/flight_controls/jettison_reset") -- required or die
					end
					imgui.SameLine()
					if  imgui.Button("UP",30,18)  then
						set("sim/flightmodel/misc/jett_len",get("sim/flightmodel/misc/jett_len")-5)
						--if get("sim/flightmodel/misc/jett_len") < 0 then set("sim/flightmodel/misc/jett_len",0) -- no, not suited for callbacks
					end
					imgui.SameLine()
					if  imgui.Button("Down",30,18)  then
						set("sim/flightmodel/misc/jett_len",get("sim/flightmodel/misc/jett_len")+5)
						command_once("sim/flight_controls/jettison_reset") -- required or die
					end

				elseif IsXPlane12 and SGES_IsHelicopter == 1 and AIRCRAFT_FILENAME == "Bell412.acf" and not show_ArrestorSystem then
					imgui.Spacing()
					--~ if  sges_gs_plane_y_agl[0] < 80 and sges_gs_gnd_spd[0] < 25 then
						--~ if  imgui.Button("Remove before flight",160,18)  then
							--~ command_once("412/buttons/remove_before_flight_toggle")
							--~ command_once("412/buttons/PATIENT_off")
						--~ end
					--~ end
					--~ if  imgui.Button("Spotlight",80,18)  then
						--~ command_once("412/buttons/spotlight_toggle")
					--~ end
					--~ imgui.SameLine()
					--~ if  imgui.Button("Hide patient",90,18)  then
						--~ command_once("412/buttons/PATIENT_off")
					--~ end
					if  imgui.Button("Cyclic force trim release",190,18)  then
						command_once("SPECIAL/buttons/cmd_ft_cyc_rel")
					end


				elseif IsXPlane12 and SGES_IsHelicopter == 0 and AIRCRAFT_FILENAME == "Thranda_PC12.acf" and  XPLMFindDataRef("thranda/cockpit/animations/windowmanip") ~= nil  and not show_ArrestorSystem then

					imgui.Spacing()
					if  imgui.Button("Open cargo",86,18)  then
						set_array("thranda/cockpit/animations/door",2,1)
						set_array("thranda/cockpit/animations/doormanip",2,1)
					end
					imgui.SameLine()
					if  imgui.Button("Close cargo",86,18)  then
						set_array("thranda/cockpit/animations/door",2,0)
						set_array("thranda/cockpit/animations/doormanip",2,0)
					end

					imgui.SameLine()
					if config_helper == nil then config_helper = false end
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
					imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF222222)
                    imgui.Spacing()
					if  imgui.SmallButton("d")  then
						if config_helper == false and sges_gs_plane_y_agl[0] < 2 and sges_gs_gnd_spd[0] < 2 then
							config_helper = true
						else
							config_helper = false
							debugging_passengers = false
						end
					end
					imgui.PopStyleColor(2)

					if  imgui.Button("Open windows",86,18)  then
						set_array("thranda/cockpit/animations/windowmanip",21,0)
						set_array("thranda/cockpit/animations/windowmanip",22,0)
						set_array("thranda/cockpit/animations/windowmanip",23,0)
						set_array("thranda/cockpit/animations/windowmanip",24,0)
						set_array("thranda/cockpit/animations/windowmanip",25,0)
						set_array("thranda/cockpit/animations/windowmanip",26,0)
						set_array("thranda/cockpit/animations/windowmanip",27,0)
						set_array("thranda/cockpit/animations/windowmanip",28,0)
						set_array("thranda/cockpit/animations/windowmanip",29,0)
						set_array("thranda/cockpit/animations/windowmanip",30,0)
					end
					imgui.SameLine()
					if  imgui.Button("Close windows",86,18)  then
						set_array("thranda/cockpit/animations/windowmanip",23,1)
						set_array("thranda/cockpit/animations/windowmanip",24,1)
						set_array("thranda/cockpit/animations/windowmanip",25,1)
						set_array("thranda/cockpit/animations/windowmanip",26,1)
						set_array("thranda/cockpit/animations/windowmanip",27,1)
						set_array("thranda/cockpit/animations/windowmanip",28,1)
						set_array("thranda/cockpit/animations/windowmanip",29,1)
						set_array("thranda/cockpit/animations/windowmanip",30,1)
					end
					imgui.SameLine()
					if  imgui.Button("Panel",40,18)  then
						command_once("thranda/switches/SwitchUp15")
						command_once("thranda/switches/SwitchUp18")
					end

				elseif IsXPlane12 and SGES_IsHelicopter == 1 and AIRCRAFT_FILENAME == "AW109SP.acf" and not show_ArrestorSystem then
					imgui.Spacing()
					if config_helper == nil then config_helper = false end
					imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
					imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF222222)
					if  imgui.SmallButton("d")   then
						if config_helper == false and sges_gs_plane_y_agl[0] < 2 and sges_gs_gnd_spd[0] < 2 then
							config_helper = true
						else
							config_helper = false
							debugging_passengers = false
						end
					end
					imgui.PopStyleColor()
					imgui.PopStyleColor()
					imgui.SameLine()
					if  sges_gs_plane_y_agl[0] < 1 and sges_gs_gnd_spd[0] < 5 then
						if  imgui.Button("Remove RbF",110,18)  then
							set("aw109/anim/rbf/cowling_left",0)
							set("aw109/anim/rbf/cowling_right",0)
							set("aw109/anim/rbf/engine1_cover",0)
							set("aw109/anim/rbf/engine1_plug",0)
							set("aw109/anim/rbf/engine2_cover",0)
							set("aw109/anim/rbf/engine2_plug",0)
							set("aw109/anim/rbf/pitot_left",0)
							set("aw109/anim/rbf/pitot_right",0)
							--~ set("aw109/anim/rbf/ignore",0)
							set("aw109/anim/door",2,0)
							set("aw109/anim/door",3,0)
						end
						imgui.SameLine()

						if  imgui.Button("Add RbF",60,18)  then
							set("aw109/anim/rbf/cowling_left",1)
							set("aw109/anim/rbf/cowling_right",1)
							set("aw109/anim/rbf/engine1_cover",1)
							set("aw109/anim/rbf/engine1_plug",1)
							set("aw109/anim/rbf/engine2_cover",1)
							set("aw109/anim/rbf/engine2_plug",1)
							set("aw109/anim/rbf/pitot_left",1)
							set("aw109/anim/rbf/pitot_right",1)
							--~ set("aw109/anim/rbf/ignore",1)
						end
					end


					--~ if  imgui.Button("control_panel",60,18)  then -- non existent May 2024
						--~ command_once("aw109/config_widget/show")
						--~ set("aw109/config_widget/page",1)
						--~ command_once("ch47/custom/control_panel")
					--~ end

					if imgui.TreeNode(AIRCRAFT_FILENAME) then


						if  imgui.Button("Close doors",100,18)  then
							set_array("aw109/anim/door",0,0)
							set_array("aw109/anim/door",1,0)
							set_array("aw109/anim/door",2,0)
							set_array("aw109/anim/door",3,0)


							set_array("aw109/anim/door_handle",0,1)
							set_array("aw109/anim/door_handle",1,1)
							set_array("aw109/anim/door_handle",2,1)
							set_array("aw109/anim/door_handle",3,1)
						end
							imgui.SameLine()
						if  imgui.Button("Open doors",90,18)  then
							set_array("aw109/anim/door",0,1)
							set_array("aw109/anim/door",1,1)
							set_array("aw109/anim/door",2,0.75)
							set_array("aw109/anim/door",3,1)
						end

						if  imgui.Button("Close cabin door",100,18)  then
							set_array("aw109/anim/door",0,0)
							set_array("aw109/anim/door",1,0)

							set_array("aw109/anim/door_handle",0,1)
							set_array("aw109/anim/door_handle",1,1)
						end
							imgui.SameLine()
						if  imgui.Button("Open cabin door",90,18)  then
							set_array("aw109/anim/door",0,0.8)
							set_array("aw109/anim/door",1,0.85)
							if get("aw109/variants/sliding_step_right") == 0 then
								-- RIGHT DOOR
								set_array("aw109/anim/door",1,1)
								-- LEFT DOOR
								set_array("aw109/anim/door",0,1)
							end
						end

						if  imgui.Button("Remove cabin door",120,18)  then
							set_array("aw109/anim/door",0,2000)
							set_array("aw109/anim/door",1,2000)
						end

						imgui.SameLine()

						if  imgui.Button("Load",40,18)  then
							command_once("aw109/menu/options/anim")
						end
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("aw109/menu/options/anim")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end
						--~ if  imgui.Button("Spotlight",80,18)  then
							--~ command_once("412/buttons/spotlight_toggle")
						--~ end
						--~ imgui.SameLine()
						--~ if  imgui.Button("Hide patient",90,18)  then
							--~ command_once("412/buttons/PATIENT_off")
						--~ end
						imgui.Separator()
						imgui.Spacing() imgui.Spacing() imgui.Spacing()
						imgui.PushStyleColor(imgui.constant.Col.FrameBg,  0xFF444444)
						imgui.PushStyleColor(imgui.constant.Col.FrameBgHovered,  0xFF444444)
						if  imgui.Button("Cyclic force trim release",190,18)  then
							command_once("SPECIAL/buttons/cmd_ft_cyc_rel")
						end
						if  imgui.Button("Use hat switch as trim",190,18)  then
							command_once("SPECIAL/buttons/trim_shift")
						end
						if  imgui.Button("Disengage upper AP modes",190,18)  then
							command_once("aw109/cyclic/att")
						end
						if  imgui.Button("Collective force trim release",190,18)  then
							command_once("SPECIAL/buttons/cmd_ft_col_rel")
						end
						if  imgui.Button("Pedals force trim release",190,18)  then
							command_once("SPECIAL/buttons/cmd_ft_ped_rel")
						end
						imgui.PopStyleColor()
						imgui.PopStyleColor()
						imgui.TreePop()
					end
				else -- in order to simplify the GUI, I don't display the SGES etadata when an helicopter in XP12, to avoid the overdose of information
					if UseXplaneDefaultObject then
						imgui.TextUnformatted("Uses X-Plane default objects.")
					end
						if config_helper == nil then config_helper = false end
						imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
						imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF222222)
                        imgui.Spacing()
						if  imgui.SmallButton("d")  then
							if config_helper == false and sges_gs_plane_y_agl[0] < 2 and sges_gs_gnd_spd[0] < 2 then
								config_helper = true
							else
								config_helper = false
								debugging_passengers = false
							end
						end
						imgui.PopStyleColor()
						imgui.PopStyleColor()
						if imgui.IsItemActive() then
							-- Click & hold tooltip
							imgui.BeginTooltip()
							-- This function configures the wrapping inside the toolbox and thereby its width
							imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
							imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
							imgui.TextUnformatted("Developer mode available on the ground. Do not use if you are not sure.")
							imgui.PopStyleColor()
							-- Reset the wrapping, this must always be done if you used PushTextWrapPos
							imgui.PopTextWrapPos()
							imgui.EndTooltip()
						end

						imgui.SameLine()
						imgui.TextUnformatted("t+ " .. string.format("%03d",math.floor((SGES_total_flight_time_sec/60)+0.5)) .. " min. - ")


						if IsXPlane12 and (GUImoreShip or Go_PB) then
							imgui.SameLine()
							imgui.TextUnformatted("GS " .. math.floor(sges_gs_gnd_spd[0]) .. " kts.")
						elseif IsXPlane12 then
							imgui.SameLine()
							imgui.TextUnformatted(string.format("%02d",SGES_zulu_time_in_simulator_hours[0]) .. ":" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. " z")
						end

						--~ imgui.Spacing()
						--~ imgui.SameLine()
						--~ if  imgui.SmallButton("Save window position")  then
							--~ SGES_WriteToDisk()
						--~ end

					--~ imgui.PopStyleColor()
				end

			end -- IAS24 --speed 200 KIAS max

            imgui.PopStyleColor(1)
		end -- ends sges_gs_ias_spd[0] < 260 and sges_gs_plane_y_agl[0] < 3333
        --~ if  SGES_total_flight_time_sec < time_opening_groundservices_float_wnd + 5  then
            --~ imgui.Spacing()
           --~ imgui.TextUnformatted("Auto-closes in 2 min.")
        --~ end

			--~ imgui.SameLine()
			--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF7D7D7D)
			--~ imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF000000)
		    --~ if  imgui.SmallButton("Dev.")  then
				--~ if config_helper == false then
					--~ config_helper = true
				--~ else
					--~ config_helper = false
				--~ end
			--~ end
			--~ imgui.PopStyleColor()
			--~ imgui.PopStyleColor()
		if config_helper and not config_options then

			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
			imgui.Separator()
			--~ imgui.TextUnformatted("Developer only. This page will \nallow to research in live \nthe configuration to be \nlater hand written in the \naircraft configuration file.\n")
			imgui.TextUnformatted("Developer mode.\n\nThis page will allow to research in live the configuration and save it in an optional aircraft user profile.")
            imgui.PopStyleColor(1)

            imgui.Spacing()

			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
			if  imgui.Button("Close this page",125,23)  then
				config_helper = false
				debugging_passengers = false
			end
            imgui.Spacing()
            if dataref_to_open_the_door ~= nil and index_to_open_the_door ~= nil and target_to_open_the_door ~= nil and PaxDoor1Left ~= nil then
                if PaxDoor1Left == target_to_open_the_door then PaxDoor1Left_toggle = true else PaxDoor1Left_toggle = false end
                _, _ = imgui.Checkbox("Door #1",PaxDoor1Left_toggle)
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.TextUnformatted("This is a reporting of the PaxDoor1Left status.")
					imgui.EndTooltip()
				end
                imgui.SameLine()
                if index_to_open_the_second_door ~= nil and PaxDoorRearLeft ~= nil then
                    if PaxDoorRearLeft == target_to_open_the_door then PaxDoorRearLeft_toggle = true else PaxDoorRearLeft_toggle = false end
                    _, _ = imgui.Checkbox("Door #2",PaxDoorRearLeft_toggle)
                    if imgui.IsItemActive() then
                        imgui.BeginTooltip()
                        imgui.TextUnformatted("This is a reporting of the PaxDoorRearLeft status.")
                        imgui.EndTooltip()
                    end
                end
            end
			imgui.Spacing() 
			if debugging_passengers then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				imgui.Separator()
				imgui.TextUnformatted("DATAREF REPORTING")
				imgui.TextUnformatted("left_brake_ratio \t"  .. math.floor(get("sim/cockpit2/controls/left_brake_ratio")*10000)/10000)
				imgui.TextUnformatted("right_brake_ratio \t" .. math.floor(get("sim/cockpit2/controls/right_brake_ratio")*10000)/10000)
				imgui.TextUnformatted("parking_brake_ratio \t"  .. math.floor(get("sim/cockpit2/controls/parking_brake_ratio")*10000)/10000)
				if  imgui.Button("Diff brake to zero",125,18)  then
					set("sim/cockpit2/controls/right_brake_ratio",0)
					set("sim/cockpit2/controls/left_brake_ratio",0)
				end
				imgui.TextUnformatted("override_engine_forces \t"  .. get("sim/operation/override/override_engine_forces"))
				imgui.TextUnformatted("override_wing_forces \t"  .. get("sim/operation/override/override_wing_forces"))
				imgui.Separator()
				imgui.Spacing() imgui.Spacing() imgui.Spacing()
				imgui.PopStyleColor()
			end

			if AIRCRAFT_FILENAME ~= nil then imgui.TextUnformatted(AIRCRAFT_FILENAME) end
			if PLANE_ICAO ~= nil then imgui.TextUnformatted(PLANE_ICAO) imgui.SameLine() if sges_airport_ID ~= nil then imgui.TextUnformatted("at " .. sges_airport_ID) end end
			if IsToLiSs then imgui.TextUnformatted("Is a ToLiSs model.") end

			if IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1 then
				imgui.TextUnformatted("Is declared as an helicopter (acf).")
			end
			if IsXPlane12 and SGES_IsAirliner ~= nil and SGES_IsAirliner == 1 then
				imgui.TextUnformatted("Is declared as an airliner (acf).")
			end

			if file_exists(SCRIPT_DIRECTORY .. "SimLoadManager.lua") and not IsToLiSs then
				-- SimLoadManager by RackhamRPL
				-- https://forums.x-plane.org/index.php?/files/file/93858-simload-manager
				--~ imgui.SameLine()
				if imgui.Button("SLM",33,20)  then
					--~ start_embarkation()
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("SimLoadManager.lua by RackhamRPL is installed.")
					imgui.TextUnformatted("This button does nothing at the moment.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
			-------------------------------------------------------
			imgui.Separator()
			imgui.Spacing() imgui.Spacing() imgui.Spacing()
			if imgui.TreeNode("MASTER PARAMETER (fwd loader)") then
				imgui.TextUnformatted("Front loader (required)")
				--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
				--~ imgui.PushStyleColor(imgui.constant.Col.ButtonHovered,  0xFF555555)
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Beltloader.jpg"), 130, 110)
				if  imgui.SmallButton("F--")  then
					BeltLoaderFwdPosition = BeltLoaderFwdPosition - 0.5
					developer_change()
				end
				imgui.SameLine()
				if  imgui.SmallButton("Fl -")  then
					BeltLoaderFwdPosition = BeltLoaderFwdPosition - 0.1
					developer_change()
				end

				imgui.SameLine()
				if BeltLoaderFwdPosition ~= nil then imgui.TextFormatted(string.format("%.02f",BeltLoaderFwdPosition)) else imgui.TextUnformatted("ABNORMAL") end
				--~ if imgui.IsItemHovered() then BeltLoaderFwdPosition = SGES_mouse_wheel_action(BeltLoaderFwdPosition)	 end
				imgui.SameLine()
				if  imgui.SmallButton("Fl +")  then
					BeltLoaderFwdPosition = BeltLoaderFwdPosition + 0.1
					developer_change()
				end
				imgui.SameLine()
				if  imgui.SmallButton("F++")  then
					BeltLoaderFwdPosition = BeltLoaderFwdPosition + 0.5
					developer_change()
				end

				imgui.Spacing()
				if imgui.TreeNode("Left hand side cargo") then
					_,plane_has_cargo_hold_on_the_left_hand_side = imgui.Checkbox("Plane has cargo holds on\n the left hand side",plane_has_cargo_hold_on_the_left_hand_side)
					imgui.TreePop()
				end

				imgui.TreePop()
			end
			imgui.Separator()

			-------------------------------------------------------

			if imgui.TreeNode("Rear loader (optional)") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Rearloader.jpg"), 130, 110)
				if  imgui.SmallButton("Rl -")  then
					if BeltLoaderRearPosition == nil then BeltLoaderRearPosition = -10 end
					BeltLoaderRearPosition = BeltLoaderRearPosition - 0.1
					RearBeltLoader_chg = true
				end
				imgui.SameLine()
				if BeltLoaderRearPosition ~= nil then imgui.TextFormatted(string.format("%.02f",BeltLoaderRearPosition))  else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Rl +")  then
					if BeltLoaderRearPosition == nil then BeltLoaderRearPosition = -10 end
					BeltLoaderRearPosition = BeltLoaderRearPosition + 0.1
					RearBeltLoader_chg = true
				end
				imgui.TreePop()
			end


			-------------------------------------------------------

			--~ imgui.Separator()
			imgui.Spacing()
			imgui.Spacing()
			imgui.Separator()
			if imgui.TreeNode("Front stairs") then
				imgui.TextUnformatted("Stairs Mark III.")
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Frontstairs.jpg"), 130, 110)
				imgui.TextUnformatted("Front stairs longitudinal pos.")
				if targetDoorZ ~= nil  and targetDoorZ ~= nil then imgui.TextUnformatted(math.floor(targetDoorZ + targetDoorZ_alternate)) else imgui.TextUnformatted("nil") end
				--imgui.SameLine()
				imgui.TextUnformatted("(from Plane Maker)")

				imgui.TextUnformatted("Front stairs longitudinal adjust")
				--~ if  imgui.SmallButton("Fl -")  then
					--~ targetDoorZ_alternate = targetDoorZ_alternate - 0.1
					--~ StairsXPJ_chg = true
				--~ end
				--~ imgui.SameLine()
				if targetDoorZ_alternate ~= nil then imgui.TextFormatted(string.format("%.02f",targetDoorZ_alternate)) else imgui.TextUnformatted("nil") end
				--~ imgui.SameLine()
				--~ if  imgui.SmallButton("Fl +")  then
					--~ targetDoorZ_alternate = targetDoorZ_alternate + 0.1
					--~ StairsXPJ_chg = true
				--~ end

				imgui.TextUnformatted("Front stairs vertical pos.")
				if  imgui.SmallButton("Fv -")  then
					vertical_door_position = vertical_door_position - 0.1
					StairsXPJ_chg = true
				end
				imgui.SameLine()
				if vertical_door_position ~= nil then imgui.TextFormatted(string.format("%.02f",vertical_door_position)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Fv +")  then
					vertical_door_position = vertical_door_position + 0.1
					StairsXPJ_chg = true
				end
				imgui.TextUnformatted("Front stairs lat. distance")
				if  imgui.SmallButton("Fd -")  then
					deltaDoorX = deltaDoorX - 0.05
					StairsXPJ_chg = true
				end
				imgui.SameLine()
				if deltaDoorX ~= nil then imgui.TextFormatted(string.format("%.02f",deltaDoorX)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Fd +")  then
					deltaDoorX = deltaDoorX + 0.05
					StairsXPJ_chg = true
				end
				imgui.TreePop()
			end



			-------------------------------------------------------
			if (SecondStairsFwdPosition ~= -30 and BeltLoaderFwdPosition >= 17) then
				imgui.Separator()
				if imgui.TreeNode("Middle stairs (optional)") then
					imgui.TextUnformatted("Stairs Mark V.")
					imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Thirdstairs.jpg"), 130, 110)
					imgui.Spacing()
					imgui.TextUnformatted("Conditional to III & IV stairs")
					imgui.Spacing()
					imgui.TextUnformatted("Third stairs longitudinal pos.")
					if  imgui.SmallButton("3s -")  then
						longitudinal_factor3 = longitudinal_factor3 - 0.3
						show_StairsXPJ3 = true
						StairsXPJ3_chg = true
					end
					imgui.SameLine()
					if longitudinal_factor3 ~= 0 then imgui.TextFormatted(string.format("%.02f",longitudinal_factor3)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("3s +")  then
						longitudinal_factor3 = longitudinal_factor3 + 0.3
						show_StairsXPJ3 = true
						StairsXPJ3_chg = true
					end

				-------------------------------------------------------

					imgui.TextUnformatted("3rd stairs vertical pos.")
					if  imgui.SmallButton("3Vp -")  then
						height_factor3 = height_factor3 - 0.1
						if height_factor3 > -0.05 and height_factor3 < 0.05 then height_factor3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.SameLine()
					if height_factor3 ~= nil then imgui.TextFormatted(string.format("%.02f",height_factor3)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("3Vp +")  then
						height_factor3 = height_factor3 + 0.1
						if height_factor3 > -0.05 and height_factor3 < 0.05 then height_factor3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.TextUnformatted("3rd stairs lat. distance")
					if  imgui.SmallButton("3Ld -")  then
						lateral_factor3 = lateral_factor3 - 0.05
						if lateral_factor3 > -0.05 and lateral_factor3 < 0.05 then lateral_factor3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.SameLine()
					if lateral_factor3 ~= nil then imgui.TextFormatted(string.format("%.02f",lateral_factor3)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("3Ld +")  then
						lateral_factor3 = lateral_factor3 + 0.05
						if lateral_factor3 > -0.05 and lateral_factor3 < 0.05 then lateral_factor3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.TextUnformatted("3rd stairs heading.")
					if  imgui.SmallButton("3Sh -")  then
						sges_gs_plane_head_correction3 = sges_gs_plane_head_correction3 - 0.5
						if sges_gs_plane_head_correction3 > -0.05 and sges_gs_plane_head_correction3 < 0.05 then sges_gs_plane_head_correction3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.SameLine()
					if sges_gs_plane_head_correction3 ~= nil then imgui.TextFormatted(string.format("%.02f",sges_gs_plane_head_correction3)) else imgui.TextUnformatted("nil") sges_gs_plane_head_correction3 = 0 end -- avoid LUA crash
					imgui.SameLine()
					if  imgui.SmallButton("3Sh +")  then
						sges_gs_plane_head_correction3 = sges_gs_plane_head_correction3 + 0.5
						if sges_gs_plane_head_correction3 > -0.05 and sges_gs_plane_head_correction3 < 0.05 then sges_gs_plane_head_correction3 = 0 end
						StairsXPJ3_chg = true
					end
					imgui.TextUnformatted("|Angle limit for pax| = 0.2")

					--~ if math.abs(sges_gs_plane_head_correction3) > 0.2 then
						--~ imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Paxunfriendly.jpg"), 130, 110)
					--~ else
						--~ imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Paxfriendly.jpg"), 130, 110)
					--~ end
					-------------------------------------------------------

					imgui.TreePop()
				end
			else

				imgui.Separator()
				if imgui.TreeNode("Middle stairs (not avail.)") then
					imgui.TextUnformatted("Stairs Mark V.")
					imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Thirdstairs.jpg"), 130, 110)
					imgui.TextUnformatted("Not available.")
					imgui.TextUnformatted("This aircraft is too small.")
					imgui.TreePop()
				end
			end

			-------------------------------------------------------

			imgui.Separator()
			if imgui.TreeNode("Rear stairs (optional)") then
				imgui.TextUnformatted("Stairs Mark IV.")
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Rearstairs.jpg"), 130, 110)
				imgui.TextUnformatted("Rear stairs longitudinal pos.")
				if  imgui.SmallButton("Rs -")  then
					SecondStairsFwdPosition = SecondStairsFwdPosition - 0.3
					StairsXPJ2_chg = true
				end
				imgui.SameLine()
				if SecondStairsFwdPosition ~= -30 then imgui.TextFormatted(string.format("%.02f",SecondStairsFwdPosition)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Rs +")  then
					SecondStairsFwdPosition = SecondStairsFwdPosition + 0.3
					StairsXPJ2_chg = true
				end

				-------------------------------------------------------

				imgui.TextUnformatted("Rear stairs vertical pos.")
				if  imgui.SmallButton("Vp -")  then
					vertical_door_position2 = vertical_door_position2 - 0.1
					StairsXPJ2_chg = true
				end
				imgui.SameLine()
				if vertical_door_position2 ~= nil then imgui.TextFormatted(string.format("%.02f",vertical_door_position2)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Vp +")  then
					vertical_door_position2 = vertical_door_position2 + 0.1
					StairsXPJ2_chg = true
				end
				imgui.TextUnformatted("Rear stairs lat. distance")
				if  imgui.SmallButton("Ld -")  then
					deltaDoorX2 = deltaDoorX2 - 0.05
						if deltaDoorX2 > -0.05 and deltaDoorX2 < 0.05 then deltaDoorX2 = 0 end
					StairsXPJ2_chg = true
				end
				imgui.SameLine()
				if deltaDoorX2 ~= nil then imgui.TextFormatted(string.format("%.02f",deltaDoorX2)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("Ld +")  then
					deltaDoorX2 = deltaDoorX2 + 0.05
						if deltaDoorX2 > -0.05 and deltaDoorX2 < 0.05 then deltaDoorX2 = 0 end
					StairsXPJ2_chg = true
				end
				imgui.TextUnformatted("Rear stairs heading.")
				if  imgui.SmallButton("Sh -")  then
					sges_gs_plane_head_correction2 = sges_gs_plane_head_correction2 - 0.1
						if sges_gs_plane_head_correction2 > -0.05 and sges_gs_plane_head_correction2 < 0.05 then sges_gs_plane_head_correction2 = 0 end
					StairsXPJ2_chg = true
				end
				imgui.SameLine()
				if sges_gs_plane_head_correction2 ~= nil then imgui.TextFormatted(string.format("%.02f",sges_gs_plane_head_correction2)) else imgui.TextUnformatted("nil") sges_gs_plane_head_correction2 = 0 end -- avoid LUA crash
				imgui.SameLine()
				if  imgui.SmallButton("Sh +")  then
					sges_gs_plane_head_correction2 = sges_gs_plane_head_correction2 + 0.1
						if sges_gs_plane_head_correction2 > -0.05 and sges_gs_plane_head_correction2 < 0.05 then sges_gs_plane_head_correction2 = 0 end
					StairsXPJ2_chg = true
				end
				imgui.TextUnformatted("|Angle limit for pax| = 0.2")

					if math.abs(sges_gs_plane_head_correction2) >= 0.3 then
						imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Paxunfriendly.jpg"), 130, 110)
						imgui.TextUnformatted("Geometry not friendly for pax")
					else
						imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Paxfriendly.jpg"), 130, 110)
					end

				imgui.TreePop()
			end

			imgui.Spacing()
			imgui.Spacing()
			if show_ULDLoader then
				imgui.Separator()
				if imgui.TreeNode("ULD loader (cargo deck)") then
					imgui.TextUnformatted("longitudinal : " .. ULDLoaderFwdPositionFactor)
					imgui.TextUnformatted("lateral : " .. ULDLoaderLateralPositionFactor)
					imgui.TextUnformatted("(From CONFIG_aircraft.lua).")
					imgui.TreePop()
				end
			end

			-------------------------------------------------------
			imgui.Spacing()
			imgui.Spacing()
			if SGES_stairs_type == "Boarding_without_stairs" then
				imgui.Separator()
				if imgui.TreeNode("Direct boarding (optional)") then
					imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/NoStairs.jpg"), 130, 110)
					Adjust_Alternate_Passenger_Attachement_Point_via_sliders()
					imgui.TextUnformatted("Door location for small air-\ncraft without stairs.")
					if  imgui.Button("Erase",44,20)  then
						targetDoorX_alternate = 0
						targetDoorX_alternate_boarding = 0
						targetDoorZ_alternate = 0
						targetDoorH_alternate = 0
						l_changed = true
						StairsXPJ_chg = true
					end
					imgui.SameLine()
					imgui.TextUnformatted("(Prevents saving).")
					imgui.TextUnformatted("This is only saved when \nboarding without stairs is\navailable for the current\nmachine.")
					imgui.TreePop()
				end
			else
				imgui.Separator()
				if imgui.TreeNode("Direct boarding (unavail.)") then
					imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/NoStairsUnavail.jpg"), 130, 110)
					imgui.TextUnformatted("Not for this aircraft.")
					imgui.TextUnformatted("Use stairs.")
					imgui.TreePop()
				end
			end
			-------------------------------------------------------

			--~ imgui.Separator()
			imgui.Spacing()
			imgui.Spacing()
			imgui.Separator()
			if imgui.TreeNode("Air start (optional)") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/AsuAcu.jpg"), 130, 110)
				if  imgui.SmallButton("As -")  then
					airstart_unit_factor = airstart_unit_factor - 1
					show_ASU = true
					developer_change()
				end
				imgui.SameLine()
				if airstart_unit_factor ~= nil then imgui.TextFormatted(string.format("%.02f",airstart_unit_factor)) else imgui.TextUnformatted("nil") end
				imgui.SameLine()
				if  imgui.SmallButton("As +")  then
					airstart_unit_factor = airstart_unit_factor + 1
					show_ASU = true
					developer_change()
				end
				imgui.TextUnformatted("Change only for 3D\nconflicts.")
				imgui.TreePop()
			end
			-------------------------------------------------------
			imgui.Separator()
			if imgui.TreeNode("Refueling truck (optional)") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Fuel.jpg"), 130, 110)
				if show_FUEL then
					if  imgui.SmallButton("Rx -")  then
						if custom_fuel_finalX == nil then custom_fuel_finalX = fuel_finalX end
						custom_fuel_finalX = custom_fuel_finalX - 1
					end
					imgui.SameLine()
					if custom_fuel_finalX ~= nil then imgui.TextFormatted(string.format("%.02f",custom_fuel_finalX)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("Rx +")  then
						if custom_fuel_finalX == nil then custom_fuel_finalX = fuel_finalX end
						custom_fuel_finalX = custom_fuel_finalX + 1
					end

					imgui.SameLine() imgui.TextUnformatted("Lateral")

					if  imgui.SmallButton("Ry -")  then
						if custom_fuel_finalY == nil then custom_fuel_finalY = fuel_finalY end
						custom_fuel_finalY = custom_fuel_finalY - 1
					end

					imgui.SameLine()
					if custom_fuel_finalY ~= nil then imgui.TextFormatted(string.format("%.02f",custom_fuel_finalY)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("Ry +")  then
						if custom_fuel_finalY == nil then custom_fuel_finalY = fuel_finalY end
						custom_fuel_finalY = custom_fuel_finalY + 1
					end

					imgui.SameLine() imgui.TextUnformatted("Longit.")

					if custom_fuel_finalX ~= nil and custom_fuel_finalY ~= nil then
						if imgui.SmallButton("Actuate Fuel truck")  then

							fuel_currentY = custom_fuel_finalY - 0.1
							FuelFinalY = custom_fuel_finalY

							fuel_currentX = custom_fuel_finalX - 2 	-- developer mode offset
							FuelFinalX = custom_fuel_finalX - 2		 -- developer mode offset

							fuel_heading = sges_gs_plane_head[0] - 28

							show_Fuel = true
							developer_change()
						end
					end


				else
					l_changed, l_newval = imgui.Checkbox(" Show the fuel truck", show_FUEL)
					if l_changed then
						show_Pump = false
						show_FUEL = l_newval
						FUEL_chg = true
					end
				end

				imgui.TreePop()
			end

-------------------------------------------------------
			imgui.Separator()
			if imgui.TreeNode("Hydrant dispenser (optional)") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/FuelPump.jpg"), 130, 110)



				if custom_fuel_finalX ~= nil and custom_fuel_finalY ~= nil then
					if imgui.SmallButton("Copy from fuel truck")  then
						custom_fuel_pump_finalY = custom_fuel_finalY
						custom_fuel_pump_finalX = custom_fuel_finalX
					end
				end

				if show_FUEL then
					if  imgui.SmallButton("Px -")  then
						if custom_fuel_pump_finalX == nil then custom_fuel_pump_finalX = fuel_finalX end
						custom_fuel_pump_finalX = custom_fuel_pump_finalX - 0.5
					end
					imgui.SameLine()
					if custom_fuel_pump_finalX ~= nil then imgui.TextFormatted(string.format("%.02f",custom_fuel_pump_finalX)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("Px +")  then
						if custom_fuel_pump_finalX == nil then custom_fuel_pump_finalX = fuel_finalX end
						custom_fuel_pump_finalX = custom_fuel_pump_finalX + 0.5
					end
					imgui.SameLine()
					if  imgui.SmallButton("Px ++")  then
						if custom_fuel_pump_finalX == nil then custom_fuel_pump_finalX = fuel_finalX end
						custom_fuel_pump_finalX = custom_fuel_pump_finalX + 2
					end

					imgui.SameLine() imgui.TextUnformatted("Lateral")

					if  imgui.SmallButton("Py -")  then
						if custom_fuel_pump_finalY == nil then custom_fuel_pump_finalY = fuel_finalY end
						custom_fuel_pump_finalY = custom_fuel_pump_finalY - 0.5
					end

					imgui.SameLine()
					if custom_fuel_pump_finalY ~= nil then imgui.TextFormatted(string.format("%.02f",custom_fuel_pump_finalY)) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("Py +")  then
						if custom_fuel_pump_finalY == nil then custom_fuel_pump_finalY = fuel_finalY end
						custom_fuel_pump_finalY = custom_fuel_pump_finalY + 0.5
					end


					imgui.SameLine() imgui.TextUnformatted("Longit.")

					if custom_fuel_pump_finalX ~= nil and custom_fuel_pump_finalY ~= nil then
						if imgui.SmallButton("Actuate dispenser")  then

							fuel_currentY = custom_fuel_pump_finalY - 0.1
							FuelFinalY = custom_fuel_pump_finalY

							if show_Pump and custom_fuel_pump_finalX < -2  then
								fuel_heading = sges_gs_plane_head[0] + 10
								Fuel_heading_correcting_factor = 10
								fuel_currentX = custom_fuel_pump_finalX - 3.5 	-- developer mode offset
								FuelFinalX = custom_fuel_pump_finalX - 3.5		 -- developer mode offset
							else
								fuel_heading = sges_gs_plane_head[0] - 28
								Fuel_heading_correcting_factor = - 28
								fuel_currentX = custom_fuel_pump_finalX - 2 	-- developer mode offset
								FuelFinalX = custom_fuel_pump_finalX - 2		 -- developer mode offset
							end

							show_Fuel = true
							developer_change()
						end
					end


				else
					l_changed, l_newval = imgui.Checkbox(" Show the hydrant dispenser", show_FUEL)
					if l_changed then
						show_Pump = true
						show_FUEL = l_newval
						FUEL_chg = true
					end
				end

				imgui.TreePop()
			end
			-------------------------------------------------------

			imgui.Separator()
			if imgui.TreeNode("Air to air refueling") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Refueler.jpg"), 130, 100)
				if sges_ahr == 1 then
					imgui.TextUnformatted("Refuel available for this \naircraft.")
				elseif PLANE_ICAO ~= nil then
					imgui.TextUnformatted("Refuel not available for \nthis aircraft.\nAdd " .. PLANE_ICAO .." to ...\n_Refuelable_Aircraft_list.lua")
				else
					imgui.TextUnformatted("Refuel not available for \nthis aircraft.\nAdd the type to ...\n_Refuelable_Aircraft_list.lua")
				end
				if sges_refuel_port_lateral ~= nil then
					imgui.TextUnformatted("Refuel lateral (optional)")
					if  imgui.SmallButton("La -")  then
						sges_refuel_port_lateral = sges_refuel_port_lateral - 0.1
						if sges_refuel_port_lateral > -0.05 and sges_refuel_port_lateral < 0.05 then sges_refuel_port_lateral = 0 end
						developer_change()
						AAR_chg = true
					end
					imgui.SameLine()
					if sges_refuel_port_lateral ~= nil then imgui.TextUnformatted(sges_refuel_port_lateral) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("La +")  then
						sges_refuel_port_lateral = sges_refuel_port_lateral + 0.1
						if sges_refuel_port_lateral > -0.05 and sges_refuel_port_lateral < 0.05 then sges_refuel_port_lateral = 0 end
						developer_change()
						AAR_chg = true
					end

					imgui.TextUnformatted("Refuel longitudinal (optional)")
					if  imgui.SmallButton("Lo -")  then
						sges_refuel_port_longitudinal = sges_refuel_port_longitudinal - 0.5
						developer_change()
						AAR_chg = true
					end
					imgui.SameLine()
					if sges_refuel_port_longitudinal ~= nil then imgui.TextUnformatted(sges_refuel_port_longitudinal) else imgui.TextUnformatted("nil") end
					imgui.SameLine()
					if  imgui.SmallButton("Lo +")  then
						sges_refuel_port_longitudinal = sges_refuel_port_longitudinal + 0.5
						developer_change()
						AAR_chg = true
					end
					imgui.TextUnformatted("Add a significant forward\nmargin and test in flight.")
					imgui.TextUnformatted("Add like at least +15 to\nlongitudinal contact \ngeometry.")
					imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Ahr.jpg"), 130, 51)

					imgui.TextUnformatted("Refuel elevation (optional)")
					if  imgui.SmallButton("El -")  then
						sges_refuel_port_elev = sges_refuel_port_elev - 0.1
						if sges_refuel_port_elev > -0.05 and sges_refuel_port_elev < 0.05 then sges_refuel_port_elev = 0 end
						developer_change()
						AAR_chg = true
					end
					imgui.SameLine()
					if sges_refuel_port_elev ~= nil then imgui.TextUnformatted(sges_refuel_port_elev) else imgui.TextUnformatted("nil") sges_refuel_port_elev = 0.8 end
					imgui.SameLine()
					if  imgui.SmallButton("El +")  then
						sges_refuel_port_elev = sges_refuel_port_elev + 0.1
						if sges_refuel_port_elev > -0.05 and sges_refuel_port_elev < 0.05 then sges_refuel_port_elev = 0 end
						developer_change()
						AAR_chg = true
					end
				end
				if sges_ahr == 1 then
					l_changed, l_newval = imgui.Checkbox(" show refueler", show_AAR)
					if l_changed then
						show_AAR = l_newval
						AAR_chg = true
					end
					imgui.SameLine()
					l_changed, l_newval = imgui.Checkbox(" basket", false)
					if l_changed and l_newval then
						set("sim/cockpit/electrical/taxi_light_on",1)
					elseif l_changed then
						set("sim/cockpit/electrical/taxi_light_on",0)
					end
				--~ else
					--~ imgui.Checkbox(" not available", false)
				end

				--~ if sges_ahr == 0 then
					--~ if  imgui.SmallButton("Force refuelable acft")  then -- does not work
						--~ sges_ahr = 1
						--~ if sges_refuel_port_lateral == nil then sges_refuel_port_lateral = 0 end
						--~ if sges_refuel_port_longitudinal == nil then sges_refuel_port_longitudinal = 15 end
						--~ if sges_refuel_port_elev == nil then sges_refuel_port_elev = 3 end
					--~ end
				--~ end
			imgui.TreePop()
			end

			imgui.Separator()
			if imgui.TreeNode("Chocks") then
				imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Chocks.jpg"), 130, 100)

				imgui.TextUnformatted("Nose gear (gear1)")
				if gear1X ~= nil then
					if imgui.SmallButton("g1X-") then
						gear1X = gear1X - 0.1
						Chocks_chg = true
						gear1X = math.floor(gear1X*100)/100
						if gear1X < -1 then gear1X = -1 end
					end
					imgui.SameLine()
					imgui.TextUnformatted("X " .. math.floor(gear1X*1000)/1000)
					imgui.SameLine()
					if imgui.SmallButton("g1X+") then
						gear1X = gear1X + 0.1
						Chocks_chg = true
						gear1X = math.floor(gear1X*100)/100
						if gear1X > 1 then gear1X = 1 end
					end
					imgui.SameLine()
					if imgui.SmallButton("g1X0") then
						gear1X = 0
						Chocks_chg = true
					end
				end
				if gear1Z ~= nil then
					if imgui.SmallButton("1Z-") then
						gear1Z = gear1Z - 0.05
						Chocks_chg = true
						gear1Z = math.floor(gear1Z*100)/100
					end
					imgui.SameLine()
					imgui.TextUnformatted("Z " .. math.floor(gear1Z*1000)/1000)
					imgui.SameLine()
					if imgui.SmallButton("1Z+") then
						gear1Z = gear1Z + 0.05
						Chocks_chg = true
						gear1Z = math.floor(gear1Z*100)/100
					end
				end
				imgui.Spacing()
				imgui.TextUnformatted("Main gear (gear2)")
				if gear2X ~= nil then
					if imgui.SmallButton("2X-") then
						gear2X = gear2X - 0.1
						Chocks_chg = true
						gear2X = math.floor(gear2X*100)/100
					end
					imgui.SameLine()
					imgui.TextUnformatted("X " .. math.floor(gear2X*1000)/1000)
					imgui.SameLine()
					if imgui.SmallButton("2X+") then
						gear2X = gear2X + 0.1
						Chocks_chg = true
						gear2X = math.floor(gear2X*100)/100
					end
				end


				if gear2Z ~= nil then
					if imgui.SmallButton("2Z-") then
						gear2Z = gear2Z - 0.1
						Chocks_chg = true
						gear2Z = math.floor(gear2Z*100)/100
					end
					imgui.SameLine()
					imgui.TextUnformatted("Z " .. math.floor(gear2Z*1000)/1000)
					imgui.SameLine()
					if imgui.SmallButton("2Z+") then
						gear2Z = gear2Z + 0.1
						Chocks_chg = true
						gear2Z = math.floor(gear2Z*100)/100
					end
				end
				--~ if imgui.SmallButton("Cancel chocks changes") then
					--~ Chocks_position_settle()
					--~ Chocks_chg = true
				--~ end
			imgui.TreePop()
			elseif IsXPlane1220 then
				l_changed, l_newval = imgui.Checkbox(" Prefer X-Plane 12 chocks\n for this aircraft type", UseXplane1220Chocks_specific)
				if l_changed then
					show_Chocks = false
					Chocks_chg = true
					command_once("sim/flight_controls/remove_chocks")
					UseXplane1220Chocks = l_newval
					UseXplane1220Chocks_specific = l_newval
				end
				if UseXplane1220Chocks_specific then
					l_changed, l_newval = imgui.Checkbox(" Load those X-Plane chocks\n at startup", LoadXplane1220Chocks_specific)
					if l_changed then
						LoadXplane1220Chocks_specific = l_newval
					end
				end
			end

			-------------------------------------------------------
			if BeltLoaderFwdPosition <= 5 and SGES_stairs_type == "Boarding_without_stairs" then
				imgui.Separator()
				if imgui.TreeNode("Mirror everything (optional)") then
					imgui.TextUnformatted("Not standard, some-\nthing more special.\nLeave that alone.")
					-- MIRROR
					if SGES_mirror == 1 then
						imgui.Spacing()
						imgui.TextUnformatted("Currently : is mirrored.")
						imgui.Spacing()
						imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Mirroring.jpg"), 130, 110)
						if  imgui.SmallButton("Cancel mirroring")  then
							SGES_mirror =  0
							developer_change()
						end
						imgui.TextUnformatted("= Some animations are reduced\n while mirroring. =")
						imgui.Spacing()
						imgui.TextUnformatted("Click on the button to\nboard on port side,\nnot starboard.\n\nSome animations will be\nrecovered by doing that.")
					elseif BeltLoaderFwdPosition < 5 then
						imgui.Spacing()
						imgui.TextUnformatted("Currently : is regular config.")
						imgui.Spacing()
						imgui.Image(float_wnd_load_image(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/UI/Mirroring.jpg"), 130, 110)
						if  imgui.SmallButton("Mirror ground equipment")  then
							SGES_mirror =  1
							developer_change()
						end
						imgui.TextUnformatted("Click on the button to\nboard on starboard\ninstead of port.\n\nSome animations will\nbe lost when mirrored.")
					end
					imgui.TreePop()
				end
			elseif SGES_mirror == 1 then SGES_mirror =  0 -- for big airliners, if the value is increased in the developer mode, we want to sancturarise it as normal, port side, config.
			end

			-------------------------------------------------------

			imgui.Separator()
			if imgui.TreeNode("Save") then
				imgui.TextUnformatted("EXPORT TO USER PROFILE\n\n")
				if  imgui.Button("Export to user profile",200,20)  then
					SGES_13march2024_WriteToDisk(1)
					config_helper = false
				end
				imgui.TextUnformatted("aircraft_optional_profiles/\nSGES_CONFIG_" .. AIRCRAFT_FILENAME .. ".lua")
				--~ imgui.TextUnformatted("\nThe SGES embedded files will\nnot be overwritten. You\ncan delete this profile \nlater manually without danger.")
                imgui.Spacing()
				imgui.TextUnformatted("Your optional export will never\nbe overwritten by SGES, ever !")

				imgui.TextUnformatted("\n")
				--~ imgui.Separator()
				--~ imgui.TextUnformatted("EXPORT TO TEXT FILE")
				--~ imgui.TextUnformatted("A text file, for information.")
				--~ if  imgui.SmallButton("Export to text file")  then
					--~ SGES_13march2024_WriteToDisk(0)
				--~ end
				--~ imgui.TextUnformatted("(No effect in the sim).")
				imgui.TreePop()
			end

			imgui.Spacing()
            
			imgui.PopStyleColor()
			imgui.Separator()
			--~ imgui.TextUnformatted("Cancel ALL changes")
			if  imgui.SmallButton("Cancel ALL changes and reset\nfrom CONFIG_aircraft file")  then
				BeltLoaderRearPosition = nil
				SecondStairsFwdPosition = -30
				AircraftParameters()
				if SGES_mirror == 1 and BeltLoaderFwdPosition > 5 then SGES_mirror = 0 print("[Ground Equipment " .. version_text_SGES .. "] SGES has removed mirrored ground services.") end -- we need to forbid acess to mirrorring passengers when this is NOT suitable to mirror
				developer_change()
			end
			imgui.PopStyleColor()
			imgui.PopStyleColor()
			imgui.Spacing()
			imgui.Spacing()
			----------------------------------------------------------------
			imgui.Separator()
			if  imgui.SmallButton("\nRebuild the runways databank\nfor the marshaller and\nthe aircraft arresting systems.\n ")  then
				includeCustomParkingPositions = true create_parking_position_cache()
			end
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF6C6CFF)
			imgui.TextUnformatted("Be patient while we scan all\nthe airports installed.")
			imgui.Separator()
			imgui.Spacing()
            
			imgui.TextUnformatted("LAT/LON: " .. math.floor(LATITUDE*1000)/1000 ..  " / " .. math.floor(LONGITUDE*1000)/1000 .. " " .. math.floor(sges_fps) .. "FPS")
			if (LATITUDE > 36 and LATITUDE < 55) and (LONGITUDE > -5 and LONGITUDE < 19) then -- Occidental Europe
			imgui.TextUnformatted("We are in Europe today.")
			elseif  (LATITUDE > 24 and LATITUDE < 44) and (LONGITUDE > -84 and LONGITUDE < -69) then -- East Coast USA
			imgui.TextUnformatted("In the Eastern time zones today.")
			end


			l_changed, l_newval = imgui.Checkbox(" debugging_passengers", debugging_passengers)
			if l_changed then
				debugging_passengers = l_newval
			end
			imgui.PopStyleColor()

		end
        
		if config_options then
            if not config_helper then
                imgui.PopStyleColor() -- patch 20260816
            else
                config_helper = false
            end

			--~ if  imgui.Button("Look for SGES updates",230,30)  then
				--~ dofile(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_skinfat_updater.lua") -- threat module
			--~ end
            
			imgui.Spacing()
			if  imgui.Button("Close the options",230,25)  then
				config_options = false
			end

			--~ imgui.Separator()
			imgui.Spacing()
            if EnableUpdates == nil then EnableUpdates = false end
            l_changed, EnableUpdates = imgui.Checkbox(" Open the update menu", EnableUpdates)
            if EnableUpdates then
                imgui.Separator()
                imgui.TextUnformatted("SGES UPDATES")
                imgui.Spacing()
                imgui.TextUnformatted("You are using the version:\n" .. version_text_SGES)
                imgui.TextUnformatted("Reminder : some updates might only be available as full packages on the source website.")
                --~ imgui.Spacing()
                --~ if  imgui.Button("Visit the source website",230,25)  then
                    --~ open_that_sges_url("https://forums.x-plane.org/index.php?/files/file/62296-simple-ground-equipment-services-low-tech-services")
                --~ end
                --~ imgui.Spacing()
                --~ if imgui.Button("Check the stable version",230,25) then
                    --~ if not SGESUpdater then
                        --~ dofile(
                            --~ SCRIPT_DIRECTORY ..
                            --~ "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Updater.lua"
                        --~ )
                    --~ end
                    --~ SGESUpdater.CheckForUpdates("https://raw.githubusercontent.com/GitHubJavelin/sges-updates/main")
                --~ end    
                imgui.Spacing()
                if imgui.Button("Check for new files",230,25) then -- ex SKU beta channel updater
                    if not SGESUpdater then
                        dofile(
                            SCRIPT_DIRECTORY ..
                            "Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Updater.lua"
                        )
                    end
                    SGESUpdater.CheckForUpdates("https://raw.githubusercontent.com/GitHubJavelin/sges-ng-updates/main")
                end
                if  SGESUpdater ~= nil and SGESUpdater and SGESUpdater.UpdateAvailable ~= nil and  SGESUpdater.UpdateAvailable and SGESUpdater.FilesToUpdate ~= nil then
                    local button_update_string = tostring(#SGESUpdater.FilesToUpdate) .. " files"
                    if #SGESUpdater.FilesToUpdate == 1 then button_update_string = " file" end
                    imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
                    imgui.TextUnformatted(button_update_string .. " available for update.")
                    imgui.PopStyleColor()
                    l_changed, l_newval = imgui.Checkbox(" Backup before install", Update_backup)
                    if l_changed then
                        Update_backup = l_newval
                    end
                    if imgui.Button("Download and install the " .. button_update_string) then
                        SGESUpdater.InstallUpdates(Update_backup)
                    end
                elseif SGESUpdater ~= nil and SGESUpdater and SGESUpdater.UpdateAvailable ~= nil and  not SGESUpdater.UpdateAvailable  then
                    imgui.TextUnformatted("All good !")
                end
                imgui.Spacing()
                imgui.Separator()
                imgui.Spacing()
            else
                imgui.Spacing()
            end
			imgui.TextUnformatted("SGES OPTIONS")
			--~ imgui.TextUnformatted("Keep the mouse button down\nfor a description.")
            
			imgui.Spacing()
			imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF505090)
			if imgui.Button(Buttonstring,210,30)  then
				WriteToDisk_SGES_USER_CONFIG()
				if SGES_local_time_in_simulator_hours[0] ~= nil then
					Buttonstring = "Saved (" .. string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. ")"
				else
					Buttonstring = "Saved"
				end
			end
			imgui.PopStyleColor()
			imgui.Spacing()
			imgui.Spacing()
            imgui.Checkbox(" Auto-close the menu after\n2 minutes (always true)", true)
            if imgui.IsItemActive() then
                imgui.BeginTooltip()
                imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
                imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
                imgui.TextUnformatted("We always auto-close the menu because it saves performance in the simulator.")
                imgui.PopStyleColor()
                imgui.PopTextWrapPos()
                imgui.EndTooltip()
            end
			if IsXPlane1214 then
				l_changed, l_newval = imgui.Checkbox(" Use X-Plane native vehicles", UseXplane1214DefaultObject)
				if l_changed then
					UseXplane1214DefaultObject = l_newval
					if l_newval then UseXplaneDefaultObject = false end
					Buttonstring = "Save the changes"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("X-Plane 12.1.4 or above brings new objects like Snow and De-Icing Equipment, Ambulances, Trucks Airside and Airport Operations that we can use.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
			if IsXPlane1220 then
				--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				if UseXplane1220Chocks_specific ~= nil and UseXplane1220Chocks_specific then
					l_changed, l_newval = imgui.Checkbox(" Prefer X-Plane 12 chocks\n (enforced with this model)*", UseXplane1220Chocks)
				else
					l_changed, l_newval = imgui.Checkbox(" Always prefer X-Plane chocks\n for all aircraft", UseXplane1220Chocks)
				end
				if l_changed then
					show_Chocks = false
					Chocks_chg = true
					command_once("sim/flight_controls/remove_chocks")
					UseXplane1220Chocks = l_newval
					Buttonstring = "Save the changes (chocks)"
				end
				--~ imgui.PopStyleColor()
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("X-Plane 12.2.0 brings new objects : the chocks.\nThis parameter is global and not carried over the next session. You can instead choose & save your preference for a given model in the developer menu.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if UseXplane1220Chocks_specific ~= nil and UseXplane1220Chocks_specific and LoadXplane1220Chocks_specific ~= nil then
					imgui.Checkbox(" Load X-Plane 12 chocks\n at startup.", LoadXplane1220Chocks_specific)
				end
			elseif not IsXPlane1220 and UseXplane1220Chocks then UseXplane1220Chocks = false
			end

			-- Speedy Copilot for Felis
			if PLANE_ICAO == "B742" and string.find(AIRCRAFT_FILENAME,"Felis") then

				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				if SpeedyCopilotForFelis == nil then SpeedyCopilotForFelis = true end
				l_changed, l_newval = imgui.Checkbox(" Activate the copilot and\n flight engineer (Felis 742)", SpeedyCopilotForFelis)
				if l_changed then
					SpeedyCopilotForFelis = l_newval
					--~ Buttonstring = "Save the changes (Felis)"
				end
				imgui.PopStyleColor()
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 17)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("My Speedy Copilot series are stand-alone packages to bring a crew to X-Plane 12 models. Here some 742 procedures (but not all) are directly available through SGES, not as a separate stand-alone. Click on B/ST to start the before start procedure. After landing and approach flows start automatically.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if SpeedyCopilotForFelis then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
					if SpeedyCopilotForFelis_wait4spoilers == nil then SpeedyCopilotForFelis_wait4spoilers = true end
					l_changed, l_newval = imgui.Checkbox(" The 742 copilot waits for\n spoiler down to start\n the after landing procedure.", SpeedyCopilotForFelis_wait4spoilers)
					if l_changed then
						SpeedyCopilotForFelis_wait4spoilers = l_newval
						Buttonstring = "Save the changes"
					end
					imgui.PopStyleColor()
				end
			end

			l_changed, l_newval = imgui.Checkbox(" Use automatic stairs at 1L", show_auto_stairs)
			if l_changed then
				show_auto_stairs = l_newval
				Buttonstring = "Save the changes"
			end
			if imgui.IsItemActive() then
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Front stairs (and loader, cones) will appear automatically upon 1L door opening. Warning : even with a jetway connected.")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			if not IsXPlane12 or SGES_sound == false then
				l_changed, l_newval = imgui.Checkbox(" Play SGES sounds in X-Plane", SGES_sound)
				if l_changed then
					SGES_sound = l_newval
					if l_newval then load_xp11_sges_sounds() end
					Buttonstring = "Save the changes"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("When in X-Plane 11, this settings can disable engine sounds. In X-Plane 12, this setting is ONLY applicable to planned pushback communications. Engine sounds in X-Plane 12 made in FMOD cannot be removed.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end

			if (UseXplane1214DefaultObject == nil or not UseXplane1214DefaultObject) or not IsXPlane12 then --and UseXplaneDefaultObject then
				-- this option can only be offered in a way : deactivating this, otherwise, x-plane crashes because of missing functions
				l_changed, l_newval = imgui.Checkbox(" Don't use SGES vehicles\n (Change can only be written\n in CONFIG_vehicles.lua)", UseXplaneDefaultObject)
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("When you don't use the SGES custom 3D vehicles, you revert to legacy X-Plane 11 vehicles where possible.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end

			--~ imgui.Spacing() --IAS24
			--~ imgui.Spacing() --IAS24
			--~ if show_PB == false and math.abs(BeltLoaderFwdPosition) > 5 and PLANE_ICAO ~= "B772" then -- the STS FF B772 will always use a TBL tug
			--~ imgui.Separator()
			--~ imgui.Spacing() --IAS24
			--~ imgui.Spacing() --IAS24
			if button_PB_mention == nil then
				button_PB_mention = "Use a towbarless tug"
			end
			if current_PB_mention == nil then
				current_PB_mention = "tug with towbar"
			end

			if math.abs(BeltLoaderFwdPosition) > 5 then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				l_changed, l_newval = imgui.Checkbox(" Use a pushback tug with bar*\n Currently : " .. current_PB_mention, Prefilled_PushBackObject == 		PushBackBar)
				if  l_changed and math.abs(BeltLoaderFwdPosition) > 5 and PLANE_ICAO ~= "B772" and PLANE_ICAO ~= "B773" and PLANE_ICAO ~= "B77L"  and PLANE_ICAO ~= "B77W" then -- the STS FF B772 will always use a TBL tug  then
					if Prefilled_PushBack1Object == Prefilled_LightObject and Prefilled_PushBackObject_civ ~= nil and Prefilled_PushBack1Object_civ ~= nil then
						--~ Prefilled_PushBackObject = 	Prefilled_PushBackObject_civ
						Prefilled_PushBackObject = 		PushBackBar
						Prefilled_PushBack1Object = 	Prefilled_PushBack1Object_civ
						button_PB_mention = "Use a towbarless tug" -- click to revert to that
						current_PB_mention = "tug with bar\n"
						show_PB = false -- force a user pushback reload
						PB_chg = true
					else
						Prefilled_PushBack1Object_civ = Prefilled_PushBack1Object
						Prefilled_PushBackObject_civ = Prefilled_PushBackObject
						-- Towbarless (TBL) pushback -------------------------------
						Prefilled_PushBack1Object = 		Prefilled_LightObject
						Prefilled_PushBackObject = 			SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/MisterX_Lib/Pushback/Supertug.obj"
						button_PB_mention = "tug with towbar" -- revert to that
						current_PB_mention = "towbarless (TBL)"
						show_PB = false
						PB_chg = true
					end
				end
				imgui.PopStyleColor()
			else
				imgui.Checkbox(" Use a pushback tug with bar\n Currently : " .. current_PB_mention .. "\n Towbar mandatory for " .. PLANE_ICAO, true)
			end
			--~ imgui.TextUnformatted("Currently : " .. current_PB_mention)

			if math.abs(BeltLoaderFwdPosition) > 5 and (PLANE_ICAO == "A319" or PLANE_ICAO == "A19N" or PLANE_ICAO=="A320" or PLANE_ICAO == "A20N" or PLANE_ICAO == "A321" or PLANE_ICAO == "A21N") then
				--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				l_changed, l_newval = imgui.Checkbox(" Prefer containerized cargo\n for the Airbus A320 series.",User_prefers_containerized_freight)
				if  l_changed then
					User_prefers_containerized_freight = l_newval
					Buttonstring = "Save the changes"
				end
				--~ imgui.PopStyleColor()
			end


			if math.abs(BeltLoaderFwdPosition) > 5 then
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				l_changed, l_newval = imgui.Checkbox(" Display loading at the rear.*",sges_use_bagage_at_rear)
				if  l_changed then
					sges_use_bagage_at_rear = l_newval
					if not sges_use_bagage_at_rear then
						ULDLoader_chg,ULDLoader_instance[2],rampserviceref7222 = common_unload("ULDLoaderplateRear",ULDLoader_instance[2],rampserviceref7222)
						_,Baggage_instance[6],rampservicerefBaggageRear =  common_unload("BaggageRear", Baggage_instance[6],rampservicerefBaggageRear)
						_,Baggage_instance[7],rampservicerefBaggageRear1 = common_unload("BaggageRear1",Baggage_instance[7],rampservicerefBaggageRear1)
					end
				end
				imgui.PopStyleColor()
			end


			--~ imgui.Spacing() --IAS24
			--~ imgui.Spacing() --IAS24
			--~ imgui.Separator()
			--~ imgui.Spacing() --IAS24

			if math.abs(BeltLoaderFwdPosition) < ULDthresholdx or reduce_even_more_the_number_of_passengers then
				local ttlnmbrpx = 12
				local pxbhvr = "and cycling"
				if math.abs(BeltLoaderFwdPosition) < 4.5 or (IsXPlane12 and SGES_IsHelicopter ~= nil and SGES_IsHelicopter == 1) or PLANE_ICAO == "GLF650ER" or PLANE_ICAO == "E19L" then ttlnmbrpx = 4 pxbhvr = "in total" end
				if reduce_even_more_the_number_of_passengers then ttlnmbrpx = ttlnmbrpx - 2 end

				if show_Pax then
					_, _ = imgui.Checkbox(" Reduce the total pax number\n Available without pax shown.\n  Current : " .. ttlnmbrpx .. " " .. pxbhvr .. ".",reduce_even_more_the_number_of_passengers)
				else
					_, reduce_even_more_the_number_of_passengers = imgui.Checkbox(" Reduce the total pax number\n (Read the description please)\n Selected : " .. ttlnmbrpx .. " " .. pxbhvr .. ".",reduce_even_more_the_number_of_passengers)
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 14)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("With small aircraft, the passengers number is already reduced to 4 in total without having to use this option !\nWith this option selected you remove two passengers to the current total of pax objects (4 with smaller airplanes).\nFor instance, you will only get 2 passengers with smaller aircraft.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end






			l_changed, l_newval = imgui.Checkbox(" Ring softly when SGES ready", play_sound_SGES_is_available)
			if l_changed then
				play_sound_SGES_is_available = l_newval
				if l_newval then
					SGES_is_available_sound = load_WAV_file(SCRIPT_DIRECTORY .. "Simple_Ground_Equipment_and_Services/Sounds/SGES_is_available.wav") -- -- sound number 2
					set_sound_gain(SGES_is_available_sound, 0.35)
					play_sound(SGES_is_available_sound)
					SGES_is_available_sound = nil
				end
				Buttonstring = "Save the changes"
			end
			l_changed, l_newval = imgui.Checkbox(" Show cones at startup", show_Cones_initially)
			if l_changed then
				show_Cones_initially = l_newval
				Buttonstring = "Save the changes"
			end
			if imgui.IsItemActive() then
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Show cones around the aircraft when SGES loads. A nice visual confirmation SGES is ready !")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end

			l_changed, _ = imgui.Checkbox(" Airstairs & cones cast light", Airstairs_with_lights)
			if l_changed then
				Buttonstring = "Save the changes"
				set("sges/airstairs/light",math.abs(get("sges/airstairs/light")-1))
				if math.abs(get("sges/airstairs/light")) == 0 then
					Airstairs_with_lights = false
				else
					Airstairs_with_lights = true
				end
			end
			if imgui.IsItemActive() then
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("At night SGES stairs cast light if true. Casting light is the normal setting.")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end


			--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
			--~ l_changed, _ = imgui.Checkbox(" Airstairs has hood", true)
			--~ if l_changed then
				--~ set("sges/airstairs/hood",math.abs(get("sges/airstairs/hood")-1))
			--~ end
			--~ imgui.PopStyleColor()

			imgui.Spacing()
			--~ imgui.PushStyleColor(imgui.constant.Col.CheckMark,  imgui.ColorConvertFloat4ToU32(0.690, 0.565, 0.0, 1.0))
			--imgui.PushStyleVar(imgui.constant.StyleVar.FrameRounding, 12)
			imgui.TextUnformatted("METAR external website:")
			imgui.TextUnformatted("- ")   imgui.SameLine()
			l_changed, l_newval = imgui.Checkbox(" USA", aviationweather_source_us)
			if l_changed then
				aviationweather_source_us = l_newval
				aviationweather_source_eu = not l_newval
				aviationweather_source_es = not l_newval
				Buttonstring = "Save the changes"
			end
			imgui.TextUnformatted("- ")   imgui.SameLine()
			l_changed, l_newval = imgui.Checkbox(" Norway", aviationweather_source_eu)
			if l_changed then
				aviationweather_source_eu = l_newval
				aviationweather_source_us = not l_newval
				aviationweather_source_es = not l_newval
				Buttonstring = "Save the changes"
			end
			if imgui.IsItemActive() then
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Attention, weather reports in Europe will change in 2025. Access to METAR and TAF data will require integrating with the SWIM nodes APIs and adapting to the new IWXXM format in the future.")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end
			imgui.TextUnformatted("- ")   imgui.SameLine()
			l_changed, l_newval = imgui.Checkbox(" Spain", aviationweather_source_es)
			if l_changed then
				aviationweather_source_es = l_newval
				aviationweather_source_us = not l_newval
				aviationweather_source_eu = not l_newval
				Buttonstring = "Save the changes"
			end
			--~ imgui.PopStyleColor()
			--imgui.PopStyleVar()


            imgui.Spacing()
            
			l_changed, l_newval = imgui.Checkbox(" Autodetect 3rd-party assets", scan_third_party_initially)
			if l_changed then
				scan_third_party_initially = l_newval
				Buttonstring = "Save the autodetection"
			end
			if imgui.IsItemActive() then
				imgui.BeginTooltip()
				imgui.PushTextWrapPos(imgui.GetFontSize() * 15)
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
				imgui.TextUnformatted("Scan all aircraft at each startup to detect your installation of third-parties.\nX-Trident CH47 and AV-8B come in mind.\nIf already detected in the past, we will never scan even is the option is ON.\n\nIf you relocate your X-Trident folders, revert all options to SGES defaults to allow autoscanning again or use manual detection below.")
				imgui.PopStyleColor()
				imgui.PopTextWrapPos()
				imgui.EndTooltip()
			end

			if not scan_third_party_initially then
				imgui.TextUnformatted("Are those options installed ?")
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFCAFFCC)
				imgui.TextUnformatted("Please save the changes once done, then reload all lua scripts")
				imgui.PopStyleColor()
                imgui.Spacing()
				l_changed, l_newval = imgui.Checkbox(" X-Trident CH-47", XTrident_Chinook_Directory)
				if l_changed then
					if XTrident_Chinook_Directory then
						XTrident_Chinook_Directory = nil
					else
						XTrident_Chinook_Directory = scan_for_external_asset("CH47 v2.0","CH47-D Chinook v1.0",1) -- 1 is verbose
					end
					Buttonstring = "Save the Chinook path"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("This item is used for military people and asset around the aircraft when you select the ARMY handling set. Scan Aircraft directory for third-party items now.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if XTrident_Chinook_Directory and not file_exists(SCRIPT_DIRECTORY .. XTrident_Chinook_Directory   .. "/plugins/CH47/mission/loads/humvee.obj") then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ERROR in the CH47 path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					imgui.PopStyleColor()
				end
				imgui.SameLine()
				if  imgui.Button("Go CH47",80,18)  then
					open_that_sges_url("https://store.x-plane.org/CH47-D-Chinook_p_1428.html")
				end
				l_changed, l_newval = imgui.Checkbox(" X-Trident AV8-B", XTrident_NaveCavour_Directory)
				if l_changed then

					if XTrident_NaveCavour_Directory then
						XTrident_NaveCavour_Directory = nil
					else
						XTrident_NaveCavour_Directory= scan_for_external_asset("AV-8B v2","AV-8B v3",1) -- 1 is verbose
						if XTrident_NaveCavour_Directory ~= nil then XTrident_NaveCavour_Object =  SCRIPT_DIRECTORY .. XTrident_NaveCavour_Directory .. "/extra/Nave Cavour/Nimitz.obj" end
					end
					Buttonstring = "Save the AV8B path"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("This item is used for plotting an aircraft STOL carrier.  Scan Aircraft directory for third-party assets now.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if XTrident_NaveCavour_Directory and not file_exists(SCRIPT_DIRECTORY .. XTrident_NaveCavour_Directory .. "/extra/Nave Cavour/Nimitz.obj") then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ERROR in the AV-8B path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					imgui.PopStyleColor()
				end
				imgui.SameLine()
				if  imgui.Button("Go AV-8B",80,18)  then
					open_that_sges_url("https://store.x-plane.org/Harrier-AV-8B-XP11_p_919.html")
				end

				l_changed, l_newval = imgui.Checkbox(" FF/STS B777 v2", FFSTS_777v2_Directory)
				if l_changed then

					if FFSTS_777v2_Directory then
						FFSTS_777v2_Directory = nil
					else
						FFSTS_777v2_Directory= scan_for_external_asset("Boeing777-200ER","Boeing777-300ER",1) -- 1 is verbose
					end
					Buttonstring = "Save the FF 777 path"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("This item is used for container loaders and other services around the aircraft.  Scan Aircraft directory for third-party assets now.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if FFSTS_777v2_Directory and not file_exists(SCRIPT_DIRECTORY .. FFSTS_777v2_Directory .. "/objects/service/Tug2.obj") then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ERROR in the 777v2 path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					imgui.PopStyleColor()
				end
				imgui.SameLine()
				if  imgui.Button("Go 777v2",70,18)  then
					open_that_sges_url("https://store.x-plane.org/FlightFactor-777-200ER-v2-Ultimate_p_1883.html")
				end
				l_changed, l_newval = imgui.Checkbox(" CDB-Library", Cami_de_Bellis_Directory)
				if l_changed then
					if Cami_de_Bellis_Directory then
						Cami_de_Bellis_Directory = nil
					else
						Cami_de_Bellis_Directory= scan_for_external_asset("is in custom scenery folder","CDB-Library",1) -- 1 is verbose
					end
					Buttonstring = "Save the library change"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("This item is used for people around the aircraft. Scan X-Plane for third-party assets now.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if Cami_de_Bellis_Directory and not file_exists(SCRIPT_DIRECTORY .. Cami_de_Bellis_Directory .. "/Peeps/pilots/peeps_pilots_P2-goingup.obj") then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ERROR in the CDB-Library path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					imgui.PopStyleColor()
					Cami_de_Bellis_authorized = false
				end
				imgui.SameLine()
				if  imgui.Button("Go CDB",70,18)  then
					open_that_sges_url("https://forums.x-plane.org/index.php?/files/file/27907-cdb-library")
				end
				---------------------------
				l_changed, l_newval = imgui.Checkbox(" ToLiss wide-body", TolissWB_Directory)
				if l_changed then
					if TolissWB_Directory then
						TolissWB_Directory = nil
					else
						TolissWB_Directory= scan_for_external_asset("ToLissA34","ToLissA33",1) -- 1 is verbose
						if TolissWB_Directory ~= nil then TolissWB_Directory_Object =  SCRIPT_DIRECTORY .. TolissWB_Directory .. "/objects/GroundServices/ContainerLoader.obj" end
					end
					Buttonstring = "Save the Toliss path"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("This item is used for container loaders around the aircraft. Scan Aircraft directory for third-party assets now.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				if TolissWB_Directory and not file_exists(SCRIPT_DIRECTORY .. TolissWB_Directory .. "/objects/GroundServices/ContainerLoader.obj") then
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("ERROR in the Toliss wide body path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					imgui.PopStyleColor()
				end
				imgui.SameLine()
				if  imgui.Button("Go A340",70,18)  then
					open_that_sges_url("https://store.x-plane.org/Airbus-A340-600-by-Toliss_p_1459.html")
				end
				--~ l_changed, l_newval = imgui.Checkbox(" ToLiss single-aisle", TolissSA_Directory)
				--~ if l_changed then
						--~ if TolissSA_Directory then
							--~ TolissSA_Directory = nil
						--~ else
							--~ TolissSA_Directory= scan_for_external_asset("ToLissA319","ToLissA32",1) -- 1 is verbose
							--~ if TolissSA_Directory == nil then scan_for_external_asset("ToLissA319","ToLissA33",1)  end
							--~ if TolissSA_Directory ~= nil then TolissSA_Directory_Object =  SCRIPT_DIRECTORY .. TolissSA_Directory .. "/objects/GroundServices/BaggageLoader.obj" end
						--~ end
					--~ Buttonstring = "Save the Toliss A32X path"
				--~ end
				--~ if imgui.IsItemActive() then
					--~ imgui.BeginTooltip()
					--~ imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					--~ imgui.TextUnformatted("This item is used for belt loaders (loose cargo) around the aircraft. Scan Aircraft directory for third-party assets now.")
					--~ imgui.PopStyleColor()
					--~ imgui.PopTextWrapPos()
					--~ imgui.EndTooltip()
				--~ end
				--~ if TolissSA_Directory and not file_exists(SCRIPT_DIRECTORY .. TolissSA_Directory .. "/objects/GroundServices/BaggageLoader.obj") then
					--~ imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					--~ imgui.TextUnformatted("ERROR in the Toliss single-aisle path !\nConsider writting it manually \nto SGES_USER_CONFIG.lua.")
					--~ imgui.PopStyleColor()
				--~ end
				--~ imgui.SameLine()
				--~ if  imgui.Button("Link - Open Toliss A321 URL",30,18)  then
					--~ open_that_sges_url("https://store.x-plane.org/Airbus-A321-XP12-by-Toliss_p_1632.html")
				--~ end
				--~ imgui.TextUnformatted("See the X-Plane console for more.")
                imgui.Spacing()
                imgui.Spacing()
			end



			if FFSTS_777v2_Directory ~= nil and BeltLoaderFwdPosition > 6.10 and SGES_Author ~= nil
				and (string.find(SGES_Author,"Gliding") or string.find(SGES_Author,"FlightFactor")  or string.find(SGES_Author,"FlyJSim")  or string.find(SGES_Author,"COLIMATA") or PLANE_ICAO == "A333")
				then -- limit that when 777 is installed and for airliners
				imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
				l_changed, l_newval = imgui.Checkbox(" Force B777 v2 services once.\n Used only for this session.", string.match(Prefilled_CleaningTruckObject,"lsu"))
				--~ _, _ = imgui.Checkbox(" Force B777v2 services (disabled)", false)
				if l_changed then
					if FFSTS_777v2_Directory ~= nil then -- this is not a saved option, because not our objects, so even if the user has paid for the 777v2, we still don't want to hijack their objects
						-- it is therefore more aimed at a demonstration
						load_special_B777v2_objects(FFSTS_777v2_Directory)
						--~ Reuse_special_B777v2_Cargo()
					end
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Force to use B777 v2 objects only for this flight. Always true if FF/STS B777 v2 is the current aircraft.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
				imgui.PopStyleColor()
			end

			if Cami_de_Bellis_Directory ~= nil then
				l_changed, Cami_de_Bellis_authorized = imgui.Checkbox(" Use CDB-Library people\n installed on your computer.", Cami_de_Bellis_authorized)
				if l_changed then
					Load_Cami_de_Bellis_Objects()
					Buttonstring = "Save the changes"
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Cami de Bellis Library 2.6 has some nice people and if the library is installed, we can use that in your scenery.")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
			if Clairmarais_Aerodrome_directory_prefill ~= nil then -- do not change !
				l_changed, l_newval = imgui.Checkbox(" Use nhadrian Clairmarais\n aerodrome.", Use_Clairmarais)
				if l_changed then
                    Use_Clairmarais = l_newval
                    Clairmarais_Aerodrome_lib() -- act as a toggle after Nov 2026
				end
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("By nhadrian (Clairmarais aerodrome).\nhttps://forums.x-plane.org/files/file/95289-clairmarais-aerodrome-wwi-historical-airport/")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			else
				_, _ = imgui.Checkbox(" Use nhadrian Clairmarais\n aerodrome.", false)
				if imgui.IsItemActive() then
					imgui.BeginTooltip()
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("By nhadrian (Clairmarais aerodrome). This is only available when you use the nhadrian Sopwith F1 Camel.\nhttps://forums.x-plane.org/files/file/95289-clairmarais-aerodrome-wwi-historical-airport/")
					imgui.PopStyleColor()
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end
			----------------------------------------------------------------
			l_changed, l_newval = imgui.Checkbox(" Load the stairs automatically\n during the loading sequence ?\n (Manual request stays\n available at all times).", stairs_authorized)
			if l_changed then
				stairs_authorized = l_newval
				Buttonstring = "Save the changes"
			end

			--~ if stairs_authorized then
				--~ imgui.TextUnformatted("Currently : loading the stairs,\nexcept with an OpenSAM jetway,\nduring the loading sequence.")
			--~ else
				--~ imgui.TextUnformatted("Currently : never load the stairs\nduring the SGES sequence.")
			--~ end
			if option_StairsXPJ_override then
				imgui.TextUnformatted("= Manual override is active. =")
			end

			if IsXPlane12 and outsideAirTemp < temperature_below_which_we_display_the_active_deicing_service + 7 then
				imgui.Spacing()
				imgui.TextUnformatted("Deicing service : aircraft is\nprotected from ice for " .. math.abs(Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand/60) .. " min.")
				if  imgui.SmallButton("Deice +")  then
					Buttonstring = "Save the changes"
					Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand + 300
					if Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand >= 3600 then Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = 3600 end
				end
				imgui.SameLine()
				if  imgui.SmallButton("Deice -")  then
					Buttonstring = "Save the changes"
					Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand - 300
					if Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand < 900 then Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = 900 end
				end
				imgui.SameLine()
				if  imgui.SmallButton("Deice 45")  then
					Buttonstring = "Save the changes"
					Antiice_application_elapsed_time_ie_duration_of_the_active_protection_gained_from_the_deice_stand = 2700
				end
				imgui.Spacing()
			end
			imgui.Spacing()
			imgui.PushStyleColor(imgui.constant.Col.Text,  0xFFFFCACA)
			imgui.TextUnformatted("* Options in color aren't saved\nfor the next X-Plane session.")
			imgui.PopStyleColor()
			imgui.Spacing()

            
			imgui.Spacing()
			imgui.PushStyleColor(imgui.constant.Col.Button,  0xFF505090)
			if imgui.Button(Buttonstring .. ".",230,30)  then
				WriteToDisk_SGES_USER_CONFIG()
				if SGES_local_time_in_simulator_hours[0] ~= nil then
					Buttonstring = "Saved (" .. string.format("%02d",SGES_local_time_in_simulator_hours[0]) .. "h" .. string.format("%02d",SGES_local_time_in_simulator_mins[0]) .. ")"
				else
					Buttonstring = "Saved"
				end
			end
			imgui.PopStyleColor()
            imgui.Spacing() 
			if  imgui.Button("Revert options to defaults.",230,30)  then
				Wipe_SGES_USER_CONFIG()
			end

			imgui.Separator()
			imgui.TextUnformatted("Marshaller + arresting system:")
			imgui.Spacing()
			imgui.Spacing()
			imgui.Spacing()
			if  imgui.Button(" Rebuild the runways databank.",230,55)  then
				includeCustomParkingPositions = true create_parking_position_cache()
			--~ elseif  imgui.Button("Rebuild without custom sceneries",230,35)  then
				--~ includeCustomParkingPositions = false create_parking_position_cache()
			end
			--~ imgui.TextUnformatted("(It looks frozen but it will be in progress).")




		end

		-------------------------------------------------- ------------------ --------------------------
		-------------------------------------------------- ------------------ --------------------------
		if ATIS_window_requested == nil then ATIS_window_requested = false end
		if ATIS_window_requested then
		imgui.Separator()



			imgui.TextUnformatted("hoppie.nl by Hoppenbrouwers")
            imgui.Spacing()

			-- Variable persistante
			if hoppie_logon == nil or not hoppie_logon then hoppie_logon = "" end
			if SGES_hoppie_logon ~= nil and SGES_hoppie_logon ~= "" then
				hoppie_logon = SGES_hoppie_logon -- Hoppie logon code
			end

			-- Champ texte masqué
			local changed, new_logon = imgui.InputText(
				"Logon",
				hoppie_logon,
				32,
				imgui.constant.InputTextFlags.Password
			)

			if changed then
				hoppie_logon = new_logon
				TL_hoppie_logon = hoppie_logon -- save that in the persistent options
				-- print("Logon modifié :", hoppie_logon)  -- debug si besoin
			end


			if hop_netw_index_NEW == nil then hop_netw_index_NEW = 1 end

		--~ function draw_hoppie_atis_window()
			--~ imgui.Begin("ATIS Hoppie")

			-- Champ hop_icao
			local changed, new_hop_icao = imgui.InputText("Airf.", hop_icao, 8)
			if changed then hop_icao = new_hop_icao:upper() end
			-- Choix position
			changed, hop_netw_index = imgui.Combo("Src", hop_netw_index, table.concat(hop_networks, "\0"))
			if changed then  hop_netw_index_NEW = hop_netw_index + 1 end
				--~ inforeqnetwk = hop_networks[hop_netw_index]

			if hop_netw_index_NEW ~= nil and hop_networks[hop_netw_index_NEW] == "ivaoatis" then
				changed, hop_pos_index = imgui.Combo("Pos", hop_pos_index, table.concat(hop_positions, "\0"))
				if changed then hop_pos_index_NEW = hop_pos_index + 1 end
			end
			-- special FF777v2 helper :
			if string.find(PLANE_AUTHOR,"FlightFactor") and XPLMFindDataRef("1-sim/cduL/display/symbols") ~= nil and
			FFcallsign ~= nil and FFcallsign ~= "" and not string.find(FFcallsign,"-----") then
				imgui.Button(FFcallsign)
				imgui.SameLine()
				imgui.TextUnformatted("Check CDU FLT NO = EFB !")
			elseif string.find(PLANE_AUTHOR,"FlightFactor") and XPLMFindDataRef("1-sim/cduL/display/symbols") ~= nil then
				imgui.TextUnformatted("777 callsign: CDU-Left RTE FLT NO.")
			end
			---------------------------
			if imgui.Button("Nearest") then
				_, _, _, _, _, _, hop_icao, _ = XPLMGetNavAidInfo( XPLMFindNavAid( nil, nil, LATITUDE, LONGITUDE, nil, xplm_Nav_Airport) )
			end
			-- Bouton
			if imgui.Button("Request ATIS") and hop_netw_index_NEW ~= nil then
				inforeqnetwk = hop_networks[hop_netw_index_NEW]
				--~ print(inforeqnetwk)
				if hop_pos_index_NEW == nil then hop_pos_index_NEW = 1 end
				local pos = hop_positions[hop_pos_index_NEW]
				hop_atis_result = get_hoppie_atis_sges(hoppie_logon, inforeqnetwk, hop_icao, pos)
				if string.find(PLANE_AUTHOR,"Gliding") or (string.find(PLANE_ICAO,"B77") and string.find(PLANE_AUTHOR,"FlightFactor")) then
					sges_send_hoppie_acars(hop_icao,hop_atis_result)
				end
			end

			imgui.SameLine()
			if imgui.Button("METAR") then
				taf_line = get_last_taf_line(hop_icao)
				if string.find(PLANE_AUTHOR,"Gliding") or (string.find(PLANE_ICAO,"B77") and string.find(PLANE_AUTHOR,"FlightFactor")) then
					if taf_line ~= "No data" then
						sges_send_hoppie_acars(hop_icao,taf_line)
					end
				end
			end

			imgui.SameLine()
			if sges_airport_ID ~= nil then
				--~ if  imgui.Button(sges_airport_ID,35,20)  then
				if  imgui.Button("WT",30,20)  then
					-- actualize the curr position
					local weather_x,weather_z,_ = local_to_latlon(sges_gs_plane_x[0],0,sges_gs_plane_z[0])
					open_that_sges_url("https://earth.nullschool.net/fr/#current/wind/isobaric/1000hPa/overlay=precip_3hr/equirectangular/loc=" .. weather_z .. "," .. weather_x)
					--~ open_that_sges_url("https://aviationweather.gov/gfa/?tab=obs&center=" .. weather_x .. "," .. weather_z .. "&zoom=6&pop=yes&tab=obs")
					--~ open_that_sges_url("http://skyvector.com/?ll=" .. weather_x .. "," .. weather_z .. "&chart=304&zoom=3")
                    if hop_icao == nil and sges_airport_ID == nil then
                        _,sges_airport_ID = sges_nearest_airport_type(sges_big_airport,sges_current_time,"ZZZZ") -- force search with ZZZZ
                    end
					--~ if sges_airport_ID ~= nil and not string.find(sges_airport_ID,"X") == 1 then
						if aviationweather_source_us then
							open_that_sges_url("https://aviationweather.gov/data/metar/?ids=" .. hop_icao .. "&taf=1")
						elseif aviationweather_source_eu then
							open_that_sges_url("https://api.met.no/weatherapi/tafmetar/1.0/tafmetar.txt?icao=" .. hop_icao)
						elseif aviationweather_source_es then
							open_that_sges_url("https://www.ogimet.com/display_metars2.php?lang=en&tipo=ALL&ord=REV&nil=SI&fmt=txt&nil=NO&lugar=" .. hop_icao)
						end
					--~ end
				end
				if imgui.IsItemActive() then
					-- Click & hold tooltip
					imgui.BeginTooltip()
					-- This function configures the wrapping inside the toolbox and thereby its width
					imgui.PushTextWrapPos(imgui.GetFontSize() * 12)
					imgui.PushStyleColor(imgui.constant.Col.Text,  0xFF00FFFF)
					imgui.TextUnformatted("Request weather at nearest airport.")
					imgui.PopStyleColor()
					-- Reset the wrapping, this must always be done if you used PushTextWrapPos
					imgui.PopTextWrapPos()
					imgui.EndTooltip()
				end
			end


			-- Affichage résultat
			imgui.PushTextWrapPos(imgui.GetFontSize() * 18)
			if hop_atis_result ~= nil and hop_atis_result ~= "" then
				imgui.PushStyleColor(imgui.constant.Col.Text,  imgui.ColorConvertFloat4ToU32(0.6, 0.9, 0.6, 1.0))
				imgui.TextUnformatted(hop_atis_result)
				imgui.PopStyleColor()
			else
				imgui.TextUnformatted("Requires 'curl' installed.")
			end
			if taf_line ~= nil and taf_line ~= "" then
				imgui.PushStyleColor(imgui.constant.Col.Text,  imgui.ColorConvertFloat4ToU32(0.6, 0.9, 0.6, 1.0))
				imgui.TextUnformatted(taf_line .. "\n(met.no)")
				imgui.PopStyleColor()
			end
			imgui.PopTextWrapPos()
		end

	-------------------------------------------------- ------------------ --------------------------
		-------------------------------------------------- ------------------ --------------------------

			-------------------------------------------------- aircraft specifics --------------------------
			-- displayed in both XP11 and XP12 !

		if AIRCRAFT_FILENAME== "Bell412.acf" and not show_ArrestorSystem then
			--~ imgui.Separator()
			--~ imgui.TextUnformatted(AIRCRAFT_FILENAME)
			if  imgui.Button("CREW on winch",100,20)  then
				command_once("412/buttons/CREW_on")
				set("412/visible_objects/patient",1)
				set("412/visible_objects/co_pilot",1)
				set ("412/winch/patient",2)
				-- open the door
				set_array("sim/cockpit2/switches/custom_slider_on",1,1)
				set_array("sim/cockpit2/switches/custom_slider_on",3,1)
				--
				-- patient on ground
				set("412/visible_objects/patient",1)
				set ("412/winch/patient",3)
				set("412/special/show_PatientOnGround",2)
			end
			imgui.SameLine() -- added 2022
			if  imgui.Button("off winch",70,20)  then
				command_once("412/buttons/CREW_off")
				set("412/visible_objects/patient",0)
				set("412/visible_objects/co_pilot",0)
				set("412/special/show_PatientOnGround",0)
			end
			imgui.SameLine() -- added 2022
			if  imgui.Button("D",30,20)  then
				-- close the door
				-- right hand side
				set_array("sim/cockpit2/switches/custom_slider_on",1,0)
				set_array("sim/cockpit2/switches/custom_slider_on",3,0)
				-- left hand side
				set_array("sim/cockpit2/switches/custom_slider_on",0,0)
				set_array("sim/cockpit2/switches/custom_slider_on",2,0)
				-- pilot door
				set_array("sim/cockpit2/switches/custom_slider_on",4,0)
				-- copilot door
				set_array("sim/cockpit2/switches/custom_slider_on",5,0)
			end
			if  imgui.Button("Hoist up",70,20)  then
				command_once("412/buttons/HOIST_up")
				set("412/special/show_PatientOnGround",3)
				set ("412/winch/patient",1)
			end
			imgui.SameLine() -- added 2022
			if  imgui.Button("down",60,20)  then
				command_once("412/buttons/HOIST_down")
			end
			imgui.SameLine() -- added 2022
			if  imgui.Button("Stop",60,20)  then
				command_once("412/buttons/HOIST_stop")
			end
			imgui.Separator()
			if  imgui.Button("Attach LOAD",100,20)  then
				set("412/LOAD_current",0)
				command_once("412/LOAD/set_cable_10m")
				set("412/LOAD_cable_len",9)
			end imgui.SameLine()
			if  imgui.Button("Drop LOAD",100,20)  then
				command_once("412/LOAD/set_cable_off")
				command_once("412/LOAD/drop")
				command_once("412/buttons/PATIENT_off")
			end
		end
		if AIRCRAFT_FILENAME== "CH47.acf" and not show_ArrestorSystem then
			--~ imgui.Separator()
			--~ imgui.TextUnformatted(AIRCRAFT_FILENAME)
			if  imgui.Button("Attach LOAD",100,20)  then
				set("ch47/anim/load/current",0)
				set("ch47/anim/load/cable_len",9)
				set("ch47/anim/load_assist/show",0)
			end imgui.SameLine()
			if  imgui.Button("Drop LOAD",100,20)  then
				set("ch47/anim/load/current",-1)
				set("ch47/anim/load_assist/show",0)
				set_array("ch47/system/doors_windows_req",1,0) -- bottom part of 1R door
				set_array("ch47/system/doors_windows_req",3,0) -- floor hatch
			end
		end
    end
		----------------------------------------------------------
end --function build_sges_menu

add_macro("Display the SGES window","sges_menu_toggle()")
--~ add_macro("SGES : display the VR window (beta)","create_VR_GUI()")
add_macro("Deploy an active SAM site (nearest airport)","show_Sam = true Sam_chg = true 	if show_Sam and not Threat_module_loaded then dofile (SCRIPT_DIRECTORY .. \"Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Threat.lua\") end","show_Sam = false Sam_chg = true","deactivate")
add_macro("Stop downed AI to respawn in battle","prevent_respawn = true 	if prevent_respawn and not sges_respawn_loaded then dofile (SCRIPT_DIRECTORY .. \"Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_AiDontReborn.lua\") end","prevent_respawn = false if sges_respawn_loaded then AcquireAircraft_sges()  ReleaseAircraft_sges() end","deactivate")
if sges_ahr == 1 then
    add_macro("Air to air refueling","show_AAR = true AAR_chg = true","show_AAR = false  AAR_chg = true","deactivate")
end
--~ add_macro("SGES : reload the Custom-2 battle (debug)","if sges_Load_locations == nil then 	dofile (SCRIPT_DIRECTORY .. 'Simple_Ground_Equipment_and_Services/Simple_Ground_Equipment_and_Services_Front_Line.lua') end  if  FrontLine_instance[1] ~= nil then show_Front_Line = false Front_Line_chg = true else show_Front_Line = true Front_Line_chg = true end")


--~ show_sges_menu()
if sges_framerate_period == nil then dataref("sges_framerate_period","sim/time/framerate_period") end
function execute_framerate_period() -- those ones needs to be available at any time
    sges_fps = 1/sges_framerate_period
end
do_often("execute_framerate_period()")
        
