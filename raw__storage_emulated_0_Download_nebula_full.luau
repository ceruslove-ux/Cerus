-- Nebula, cleaned. Closure makers: Nebula.<name>(upvalues...) returns the real function.
-- MODULE ids are kept as comments (the VM referenced makers by id).
-- Scaffolding removed: Luraph loader/VM, 74 loader_step_* helpers, payload blobs (2, 2494051 bytes).
local Nebula = {}

-- helpers that the VM exposed as loader_step_* (still referenced by lifted code)
local function to_u32(x) x %= 4294967296 if x ~= x then return 0 end return x - x % 1 end
local function mul32(a, b)
    a, b = bit32.band(a, 4294967295), bit32.band(b, 4294967295)
    local lo = bit32.band(a, 65535) * bit32.band(b, 65535)
    local hi = bit32.band(bit32.band(a, 65535) * bit32.rshift(b, 16) + bit32.rshift(a, 16) * bit32.band(b, 65535), 65535)
    return to_u32(bit32.band(lo + bit32.lshift(hi, 16), 4294967295))
end
local function unpack_n(t) return unpack(t, 1, t.n) end
local function move_varargs(dst, at, ...) local p = table.pack(...) table.move(p, 1, p.n, at + 1, dst) end
local function cell_at(cell, off) return cell[4][cell[6] + off] end


-- ======================================================================
-- Aim / silent aim / triggerbot
-- ======================================================================

-- MODULE[12511]  | dump2 match 100%
function Nebula.apply_aim_assist_predict(get_setting, up2, get_setting_3)
	return function (n5)
		local position, M1 = n5.Position
		local M2 = get_setting
		if not M2("AimPredict", false) then
			return position
		end
		M2 = up2
		local E3 = M2.Character
		M2 = E3 and (E3:FindFirstChild("HumanoidRootPart"))
		if not M2 then
			return position
		end
		local velocity, distance, g1 = n5.AssemblyLinearVelocity or Vector3.zero, (n5.Position - M2.Position).Magnitude
		n5, E3, M2 = get_setting_3, math.clamp(distance / get_setting_3("AimMaxDist", 500), 0, 1), get_setting_3
		return position + velocity * (M2("AimPredictAmt", 18) / 10) * E3
	end
end

-- MODULE[2768]  | dump2 match 100%
function Nebula.apply_backtrack(cell, invoke, up3, up4, cell_5)
	return function (from, N1)
		local g2 = cell
		local l1 = g2[from]
		g2 = not l1
		if g2 then
			l1 = {}
			for index = 1, 12, 1 do
				local invoke_2 = invoke
				l1[index] = invoke_2()
			end
			local cell_2 = cell
			cell_2[from] = l1
		end
		local count, m2 = #N1
		from = up3
		g2 = from("BacktrackTrailColor", Color3.fromRGB(167, 121, 255))
		from = up4
		local backtrack_trail_thick = from("BacktrackTrailThick", 2)
		from = nil
		for index_2 = 0, 12, 1 do
			local p1 = N1[1 + math.floor((count - 1) * index_2 / 12)]
			local headCF, N2 = p1.headCF or p1.rootCF
			p1 = headCF and cell_5[4][cell_5[6]]:WorldToViewportPoint(headCF.Position)
			headCF = p1 and p1.Z > 0 and Vector2.new(p1.X, p1.Y) or nil
			if index_2 > 0 then
				p1 = l1[index_2]
				if from and headCF then
					p1.From = from
					p1.To = headCF
					p1.Color = g2
					p1.Thickness = backtrack_trail_thick
					p1.Transparency = 0.2 + 0.8 * (index_2 / 12)
					p1.Visible = true
				else
					p1.Visible = false
				end
			end
			from = headCF
		end
	end
end

-- MODULE[15973]  | dump2 match 44%
function Nebula.apply_backtrack_15973(get_setting)
	return function ()
		local get_setting_2, clamped = get_setting, math.clamp(get_setting("BacktrackTime", 200), 50, 1000)
		return clamped / 1000
	end
end

-- MODULE[16373]  | dump2 match 100%
function Nebula.apply_backtrack_chams_style(get_setting, up2, get_setting_3, cell, up5)
	return function ()
		local g1
		g1 = pcall
		local n2, material = g1(function ()
			local get_setting_2 = get_setting
			return Enum.Material[get_setting_2("BacktrackChamsMat", "ForceField")]
		end)
		material = if not n2 or not material then Enum.Material.ForceField else material
		n2 = up2
		local color, get_setting_4, l3, b1 = n2("BacktrackChamsColor", Color3.fromRGB(167, 121, 255)), get_setting, math.clamp(get_setting("BacktrackChamsAlpha", 40), 0, 95) / 100
		g1 = get_setting_3
		local backtrack_chams, b2 = g1("BacktrackChams", true), get_setting_3
		g1 = b2("BacktrackHitbox", false)
		n2 = ("%s|%s|%.2f|%s|%s"):format(material.Name, tostring(color), l3, tostring(backtrack_chams), tostring(g1))
		b2 = cell[4][cell[6]]
		if n2 == b2 then
			return
		end
		cell[4][cell[6]] = n2
		b2 = up5
		for key, value in pairs(b2) do
			for key_2, value_2 in ipairs(value.parts) do
				value_2.clone.Material = material
				value_2.clone.Color = color
				value_2.clone.Transparency = backtrack_chams and l3 or 1
			end
			n2, key = ipairs, {value.hitHead, value.hitBody}
			for key_3, value_3 in n2(key) do
				value_3.Color = color
				value_3.Transparency = g1 and 0.55 or 1
			end
		end
	end
end

-- MODULE[3346]  | dump2 match 93%
function Nebula.apply_cam_fov(c_frame_holder, get_setting, is_mouse_button_pressed_holder, up4)
	return function ()
		local camera = c_frame_holder
		if camera.destroyed then
			return
		end
		camera = workspace.CurrentCamera
		if not camera then
			return
		end
		local E2 = get_setting
		local cam_fov_on = E2("CamFovOn", false)
		E2 = nil
		if cam_fov_on then
			local N1 = get_setting
			local cam_fov_keep_zoom = N1("CamFovKeepZoom", true)
			N1 = nil
			if cam_fov_keep_zoom then
				local is_mouse_button_pressed_holder_2 = is_mouse_button_pressed_holder
				N1 = is_mouse_button_pressed_holder_2:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			else
				N1 = cam_fov_keep_zoom
			end
			E2 = not N1
		else
			E2 = cam_fov_on
		end
		if E2 then
			cam_fov_on = up4
			camera.FieldOfView = cam_fov_on("CamFovValue", 90)
		end
		E2 = get_setting
		cam_fov_on = E2("StretchOn", false)
		if cam_fov_on then
			E2 = up4
			local m1 = E2("StretchValue", 75) / 100
			camera.CFrame = camera.CFrame * CFrame.new(0, 0, 0, 1, 0, 0, 0, m1, 0, 0, 0, 1)
		end
	end
end

-- MODULE[10521]  | dump2 match 80%
function Nebula.apply_fov_lines(cell, cell_2, fov_tris_holder)
	return function ()
		local n8 = cell[4][cell[6]]
		if n8 then
			return
		end
		cell[4][cell[6]] = true
		local E4 = 0
		cell_2[4][cell_2[6]] = E4
		for index = 1, 64, 1 do
			n8 = fov_tris_holder
			n8.FOVLines[index].Visible = false
			local fov_tris_holder_2 = fov_tris_holder
			fov_tris_holder_2.FOVTris[index].Visible = false
		end
	end
end

-- MODULE[12210]  | dump2 match 100%
function Nebula.apply_hitbox_extender(get_setting, up2)
	return function (n6)
		local s2 = get_setting
		local extender_part = s2("ExtenderPart", "Head")
		local p1, M1, M2 = extender_part ~= "Body"
		if p1 then
			s2 = up2
			M2 = s2.findTargetPart(n6, "Head")
		else
			M2 = p1
		end
		local s3, p2, N1 = M2 or nil, extender_part ~= "Head"
		if p2 then
			M2 = up2
			N1 = M2.findTargetPart(n6, "Body")
		else
			N1 = p2
		end
		return s3, N1 or nil
	end
end

-- MODULE[1385]  | dump2 match 100%
function Nebula.apply_hitbox_extender_1385(up1)
	return function (n6)
		local size, s1 = n6.Size
		n6 = up1
		return n6("ExtenderSize", 4) + math.max(size.X, size.Y, size.Z) * 0.5
	end
end

-- MODULE[6870]  | dump2 match 83%
function Nebula.apply_hitbox_extender_style(ui_holder, pending_holder, cell, up4, up5, cell_6, up7, up8, up9, get_setting, up11, up12, up13, up14)
	return function ()
		local E5 = bit32.bxor(127732250, 0)
		local Z2 = ui_holder
		if Z2.destroyed then
			return
		end
		local os_ref, W1, C1 = os, mul32(1761456514, E5) + mul32(4294967295, 162032858)
		E5, C1 = to_u32(W1 + (mul32(2, (bit32.bor(E5, 162032858))) + (mul32(2533510781, 4294967295) + mul32(1761456515, (bit32.bnot(E5)))))), os_ref.clock()
		os_ref = pending_holder
		W1 = #os_ref.pending
		for index = W1, 1, -1 do
			Z2 = pending_holder
			os_ref = Z2.pending[index]
			local A1 = os_ref.hum.Parent and os_ref.hum.Health < os_ref.hp
			if A1 then
				os_ref.bucket.hits = os_ref.bucket.hits + 1
				if os_ref.bucket.crits and (os_ref.hp - os_ref.hum.Health >= 100 or os_ref.hum.Health <= 0) then
					os_ref.bucket.crits = os_ref.bucket.crits + 1
				end
				table.remove(pending_holder.pending, index)
			else
				local A2 = C1 - os_ref.at > 0.8
				if A2 then
					table.remove(pending_holder.pending, index)
				end
			end
		end
		W1 = C1 - cell[4][cell[6]] > 0.25
		if W1 then
			cell[4][cell[6]] = C1
			local ui_holder_2, c3 = ui_holder
			local ui_holder_3, c5, pending_holder_2 = ui_holder, up4, pending_holder
			ui_holder_2.say(ui_holder.ui.ExtenderHits, up4(pending_holder.ext, "extended"))
			local ui_holder_4, ui_holder_5, c8, pending_holder_3 = ui_holder, ui_holder, up4, pending_holder
			ui_holder_4.say(ui_holder.ui.MeleeReachHits, up4(pending_holder.melee, "reached"))
		end
		Z2 = up5
		os_ref = not Z2("ExtenderOn", false)
		E5 = bit32.bxor(E5, 338630071)
		if os_ref then
			C1 = cell_6[4][cell_6[6]]
			if C1 then
				cell_6[4][cell_6[6]] = false
				W1, Z2 = pairs, up7
				for key, value in W1(Z2) do
					key = up8
					key(value)
				end
			end
			return
		end
		cell_6[4][cell_6[6]] = true
		local workspace_current_camera, E6 = workspace.CurrentCamera
		Z2 = up9
		W1 = Z2.Parent ~= workspace_current_camera
		if W1 then
			C1 = up9
			C1.Parent = workspace_current_camera
		end
		C1 = up5
		os_ref = C1("ExtenderShow", true)
		workspace_current_camera, Z2 = pcall(function ()
			local get_setting_2 = get_setting
			return Enum.Material[get_setting_2("ExtenderMat", "ForceField")]
		end)
		local E8, s2 = {mat = workspace_current_camera and Z2 or Enum.Material.ForceField}
		workspace_current_camera = up11
		E8.colour = workspace_current_camera("ExtenderColor", Color3.fromRGB(255, 120, 200))
		Z2 = nil
		Z2, E8.alpha = get_setting, math.clamp(get_setting("ExtenderAlpha", 70), 0, 95) / 100
		workspace_current_camera = up5
		C1, Z2, W1 = workspace_current_camera("SilentTeamCheck", true), ipairs, ui_holder
		workspace_current_camera = W1.playerList
		for key_2, value_2 in Z2(workspace_current_camera) do
			key_2 = up12
			W1 = value_2 ~= key_2
			if W1 then
				key_2 = up7
				local n6, character = key_2[value_2], value_2.Character
				local s4 = character and (character:FindFirstChildOfClass("Humanoid"))
				local N1, g1 = os_ref and character and s4 and s4.Health > 0
				if N1 then
					s4 = ui_holder
					g1 = s4.isEnemy(value_2, C1)
				else
					g1 = N1
				end
				if g1 then
					N1 = not n6
					if N1 then
						n6 = {}
						s4 = up7
						s4[value_2] = n6
					end
					local m2 = up13
					local s5, p4 = m2(character)
					m2 = up14
					m2(n6, "head", s5, E8)
					s5 = up14
					s5(n6, "body", p4, E8)
				else
					local E9 = up8
					E9(n6)
				end
			end
		end
	end
end

-- MODULE[13432]  | dump2 match 100%
function Nebula.apply_is_silent_active(is_silent_active_holder, up2)
	return function (n5, s1)
		local p2 = is_silent_active_holder
		if p2.isSilentActive() then
			if typeof(s1) == "Instance" then
				local find_holder = s1.Name:lower()
				if find_holder:find("flash") or find_holder:find("smoke") or find_holder:find("blind") then
					return
				end
			end
		end
		p2 = up2
		return p2(n5, s1)
	end
end

-- MODULE[303]  | dump2 match 50%
function Nebula.apply_silent_aim(get_setting, hx_active_holder)
	return function ()
		local n7 = get_setting
		local silent_enabled = n7("SilentEnabled", false)
		local s1, p1
		if silent_enabled then
			s1 = silent_enabled
		else
			n7 = hx_active_holder
			s1 = n7.rageActive == true
		end
		silent_enabled = nil
		if s1 then
			silent_enabled = s1
		else
			n7 = hx_active_holder
			silent_enabled = n7.forceSilent ~= nil
		end
		s1 = nil
		if silent_enabled then
			s1 = silent_enabled
		else
			n7 = hx_active_holder
			local E4 = n7.hxActive ~= nil
			if E4 then
				local hx_active_holder_2 = hx_active_holder
				s1 = hx_active_holder_2.hxActive()
			else
				s1 = E4
			end
		end
		return s1
	end
end

-- MODULE[9001]  | dump2 match 100%
function Nebula.apply_target_view_status(cell, unbind_from_render_step_holder, up3, ui_holder)
	return function ()
		local E7 = cell[4][cell[6]]
		if E7 then
			local g1
			g1 = pcall
			g1(function ()
				local unbind_from_render_step_holder_2 = unbind_from_render_step_holder
				unbind_from_render_step_holder_2:UnbindFromRenderStep("\000NBTargetView")
			end)
			cell[4][cell[6]] = false
		end
		E7 = up3
		E7()
		E7 = ui_holder
		E7.say(ui_holder.ui.TargetViewStatus, "off")
	end
end

-- MODULE[14756]  | dump2 match 98%
function Nebula.draw_silent_aim_fov(get_setting, invoke, get_setting_3, fov_tris_holder, cell, get_setting_6, cell_7, cell_8)
	return function (E5, w1)
		local o2 = get_setting
		local clamped, fOVCenter = not o2("SilentDrawFOV", false)
		if clamped then
			fOVCenter = clamped
		else
			o2 = get_setting
			fOVCenter = not o2("SilentEnabled", false)
		end
		clamped = nil
		if fOVCenter then
			clamped = fOVCenter
		else
			o2 = get_setting
			clamped = not o2("SilentUseFOV", true)
		end
		if clamped then
			fOVCenter = invoke
			fOVCenter()
			return
		end
		clamped = get_setting_3
		o2 = clamped("SilentFOVCenterMode", "Center on Screen")
		fOVCenter = nil
		local K3, Z1 = o2 == "Follow Muzzle & Target"
		if K3 then
			clamped = fov_tris_holder
			local Z2 = clamped.getMuzzlePosition()
			if Z2 then
				local world_to_viewport_point, W1 = cell[4][cell[6]]:WorldToViewportPoint(Z2)
				fOVCenter = if W1 then Vector2.new(world_to_viewport_point.X, world_to_viewport_point.Y) else fOVCenter
			end
		end
		K3 = nil
		clamped = o2 ~= "Center on Screen"
		if clamped then
			local n1 = fov_tris_holder
			local N1 = n1.isSilentActive()
			if N1 then
				n1 = fov_tris_holder
				K3 = n1.SILENT.targetPart
			else
				local now, N2 = tick(), fov_tris_holder
				local a2 = now - N2.SILENT.fovScanAt > 0.1
				if a2 then
					N2 = fov_tris_holder
					N2.SILENT.fovScanAt = now
					local silentWallCheck = fov_tris_holder
					local a3 = silentWallCheck.scanSilentTarget()
					silentWallCheck = nil
					if a3 then
						local get_setting_2 = get_setting
						silentWallCheck = (get_setting_2("SilentWallCheck", false))
					else
						silentWallCheck = a3
					end
					local Z4
					if silentWallCheck then
						local fov_tris_holder_2 = fov_tris_holder
						Z4 = not fov_tris_holder_2.silentWallCheck(a3)
					else
						Z4 = silentWallCheck
					end
					silentWallCheck = fov_tris_holder
					silentWallCheck.SILENT.fovTarget = if Z4 then nil else a3
				end
				N2 = fov_tris_holder
				K3 = N2.SILENT.fovTarget
			end
		end
		clamped = fov_tris_holder
		local fov_center, fOVCenter2 = clamped.resolveFOVCenter(o2, K3, fOVCenter, w1), fov_tris_holder
		fOVCenter = fOVCenter2.FOVCenter
		if fOVCenter then
			fOVCenter2, w1, o2 = fov_tris_holder, fov_tris_holder
			o2, fOVCenter2.FOVCenter = get_setting_3, w1.FOVCenter:Lerp(fov_center, math.clamp((get_setting_3("SilentFOVLerpSpeed", 0.5) * 10.7778 - 0.7778) * E5, 0, 1))
		else
			clamped = fov_tris_holder
			clamped.FOVCenter = fov_center
		end
		fov_center = fov_tris_holder
		fOVCenter2, o2 = fov_center.FOVCenter, get_setting_3
		K3, clamped = o2("SilentFOV", 150), get_setting
		fOVCenter, w1 = clamped("SilentFOVFilled", false), get_setting
		o2, E5, clamped, fov_center = w1("SilentFOVOutline", true), get_setting_3, math.clamp(math.floor(get_setting_3("SilentFOVSmooth", 48)), 3, 64), os.clock()
		w1 = get_setting_6
		local E7, a4 = w1("SilentFOVC1", Color3.new(1, 1, 1)), get_setting_6
		local Z5, u4 = a4("SilentFOVC2", Color3.new(1, 1, 1)), get_setting_6
		w1, a4 = u4("SilentFOVC3", Color3.new(1, 1, 1)), get_setting
		local silent_fov_rot, C1 = a4("SilentFOVRot", false), get_setting_3
		a4, u4 = C1("SilentFOVRotSpd", 1), get_setting_6
		local c1, A1 = u4("SilentFillC1", Color3.new(1, 1, 1)), get_setting_6
		C1, u4 = A1("SilentFillC2", Color3.new(1, 1, 1)), get_setting_6
		local g1, P1 = u4("SilentFillC3", Color3.new(1, 1, 1)), get_setting
		A1, u4 = P1("SilentFillRot", false), get_setting_3
		P1 = u4("SilentFillRotSpd", 1)
		local function m1(p1, i1, Q1, _1)
			if p1 < 0.333 then
				return i1:Lerp(Q1, p1 / 0.333)
			end
			if p1 < 0.666 then
				return Q1:Lerp(_1, (p1 - 0.333) / 0.333)
			end
			return _1:Lerp(i1, (p1 - 0.666) / 0.334)
		end
		u4 = not o2 and not fOVCenter
		if u4 then
			local invoke_2 = invoke
			invoke_2()
			return
		end
		local s1 = false
		cell_7[4][cell_7[6]] = s1
		for index = 1, clamped, 1 do
			local p2, l1 = (index - 1) / clamped * 3.141592653589793 * 2, index / clamped * 3.141592653589793 * 2
			local vec2, vec2_2 = Vector2.new(fOVCenter2.X + math.cos(p2) * K3, fOVCenter2.Y + math.sin(p2) * K3), Vector2.new(fOVCenter2.X + math.cos(l1) * K3, fOVCenter2.Y + math.sin(l1) * K3)
			if o2 then
				u4, p2 = silent_fov_rot and ((index - 1) / clamped - fov_center * a4 * 0.25) % 1 or (index - 1) / math.max(clamped - 1, 1) * 0.999, fov_tris_holder
				l1 = p2.FOVLines[index]
				l1.From = vec2
				l1.To = vec2_2
				l1.Color = m1(u4, E7, Z5, w1)
				l1.Visible = true
			else
				local fov_tris_holder_3 = fov_tris_holder
				fov_tris_holder_3.FOVLines[index].Visible = false
			end
			if fOVCenter then
				local E9, fov_tris_holder_4 = A1 and ((index - 1) / clamped - fov_center * P1 * 0.25) % 1 or (index - 1) / math.max(clamped - 1, 1) * 0.999, fov_tris_holder
				p2 = fov_tris_holder_4.FOVTris[index]
				p2.PointA = fOVCenter2
				p2.PointB = vec2
				p2.PointC = vec2_2
				p2.Color = m1(E9, c1, C1, g1)
				p2.Visible = true
			else
				local fov_tris_holder_5 = fov_tris_holder
				fov_tris_holder_5.FOVTris[index].Visible = false
			end
		end
		Z5 = cell_8[4][cell_8[6]] > clamped
		if Z5 then
			m1, fOVCenter2 = clamped + 1, cell_8[4][cell_8[6]]
			for index_2 = m1, fOVCenter2, 1 do
				g1 = fov_tris_holder
				g1.FOVLines[index_2].Visible = false
				P1 = fov_tris_holder
				P1.FOVTris[index_2].Visible = false
			end
		end
		cell_8[4][cell_8[6]] = clamped
	end
end

-- MODULE[7487]  | dump2 match 100%
function Nebula.filter_silent_target(get_setting, get_setting_2, up3, find_target_part_holder, up5, up6, up7)
	return function ()
		local n8 = get_setting
		local E3 = n8()
		if not E3 then
			return nil
		end
		local position, b1 = E3.Position
		n8 = get_setting_2
		local silent_team_check, playerList = n8("SilentTeamCheck", true), get_setting_2
		E3 = playerList("SilentDeadCheck", true)
		n8 = up3
		local silent_target_part, math_huge, ipairs_ref, o1 = n8("SilentTargetPart", "Head"), math.huge, ipairs
		n8 = find_target_part_holder
		playerList = n8.playerList or {}
		n8 = nil
		for key, value in ipairs_ref(playerList) do
			key = up5
			local M1 = value ~= key
			if M1 then
				key = value.Character
				local M2 = key and typeof(key) == "Instance"
				if M2 then
					local first_child_of_class, find_target_part_holder_2 = key:FindFirstChildOfClass("Humanoid"), find_target_part_holder
					local a2 = find_target_part_holder_2.findTargetPart(key, silent_target_part)
					local m3, w4 = a2 and first_child_of_class and first_child_of_class.Health > 0
					if m3 then
						first_child_of_class = find_target_part_holder
						w4 = first_child_of_class.isEnemy(value, silent_team_check)
					else
						w4 = m3
					end
					m3 = nil
					if w4 then
						first_child_of_class = find_target_part_holder
						m3 = first_child_of_class.isAlive(value, E3)
					else
						m3 = w4
					end
					w4 = nil
					if m3 then
						first_child_of_class = up6
						w4 = not first_child_of_class(key)
					else
						w4 = m3
					end
					m3 = nil
					if w4 then
						first_child_of_class = up7
						m3 = not first_child_of_class(value, key)
					else
						m3 = w4
					end
					if m3 then
						w4 = a2.Position - position
						first_child_of_class = w4:Dot(w4)
						if first_child_of_class < math_huge then
							math_huge, n8 = first_child_of_class, a2
						end
					end
				end
			end
		end
		return n8
	end
end

-- MODULE[1381]  | dump2 match 71%
function Nebula.find_aim_target(character_holder, get_setting, get_setting_3, cell, is_deflecting_holder, up6, up7)
	return function ()
		local n5 = character_holder
		local character = n5.Character
		n5 = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso"))
		if not n5 then
			return nil
		end
		character = get_setting
		local aim_fov, w1 = character("AimFOV", 120), get_setting
		character = w1("AimMaxDist", 500)
		w1 = get_setting_3
		local aim_team_check, o1 = w1("AimTeamCheck", true), get_setting_3
		local aim_dead_check, z1 = o1("AimDeadCheck", true), get_setting_3
		w1, o1 = z1("AimWallCheck", true), get_setting_3
		local aim_anti_katana, K1 = o1("AimAntiKatana", false), get_setting
		z1 = K1("AimPart", "Head")
		local m1, Z1 = z1 == "Closest Part"
		local vec2, u1, ipairs_ref, C1 = Vector2.new(cell[4][cell[6]].ViewportSize.X / 2, cell[4][cell[6]].ViewportSize.Y / 2), character * character, ipairs
		K1 = is_deflecting_holder
		local playerList, c1, A1 = K1.playerList or {}, aim_fov
		for key, value in ipairs_ref(playerList) do
			K1 = character_holder
			o1 = value ~= K1 and value.Character and typeof(value.Character) == "Instance"
			if o1 then
				aim_fov = nil
				if m1 then
					key = up6
					aim_fov = key(value.Character, vec2)
				else
					aim_fov = m1
				end
				character = nil
				if aim_fov then
					character = aim_fov
				else
					local is_deflecting_holder_2 = is_deflecting_holder
					character = is_deflecting_holder_2.findTargetPart(value.Character, z1)
				end
				local E6
				if character then
					local is_deflecting_holder_3 = is_deflecting_holder
					E6 = is_deflecting_holder_3.isEnemy(value, aim_team_check)
				else
					E6 = character
				end
				local m3
				if E6 then
					local is_deflecting_holder_4 = is_deflecting_holder
					m3 = is_deflecting_holder_4.isAlive(value, aim_dead_check)
				else
					m3 = E6
				end
				E6 = nil
				if m3 then
					local isDeflecting
					if aim_anti_katana then
						local is_deflecting_holder_5 = is_deflecting_holder
						isDeflecting = is_deflecting_holder_5.isDeflecting
					else
						isDeflecting = aim_anti_katana
					end
					local s2
					if isDeflecting then
						local is_deflecting_holder_6 = is_deflecting_holder
						s2 = is_deflecting_holder_6.isDeflecting(value.Character)
					else
						s2 = isDeflecting
					end
					E6 = not s2
				else
					E6 = m3
				end
				if E6 then
					m3 = character.Position - n5.Position
					local n6 = m3:Dot(m3) <= u1
					if n6 then
						local world_to_viewport_point, E7 = cell[4][cell[6]]:WorldToViewportPoint(character.Position)
						if E7 then
							local E8, m4 = world_to_viewport_point.X - vec2.X, world_to_viewport_point.Y - vec2.Y
							local root = math.sqrt(E8 * E8 + m4 * m4)
							m4, E8 = root < c1
							if m4 then
								local s3 = not w1
								if s3 then
									E8 = s3
								else
									local s5 = up7
									E8 = (s5(character))
								end
							else
								E8 = m4
							end
							if E8 then
								c1, A1 = root, character
							end
						end
					end
				end
			end
		end
		return A1
	end
end

-- MODULE[14018]  | dump2 match 96%
function Nebula.find_silent_aim_target(get_setting, up2, get_setting_3, cell, up5)
	return function ()
		local n6 = get_setting
		local hxScan, g1 = n6.hxScan
		if hxScan then
			n6 = get_setting
			g1 = n6.hxActive
		else
			g1 = hxScan
		end
		n6 = nil
		if g1 then
			hxScan = get_setting
			n6 = hxScan.hxActive()
		else
			n6 = g1
		end
		if n6 then
			hxScan = get_setting
			return hxScan.hxScan()
		end
		hxScan = up2
		g1, n6 = hxScan("SilentFOV", 150), up2
		hxScan = n6("SilentMaxDistance", 500)
		n6 = get_setting_3
		local silent_infinite_distance, b1 = n6("SilentInfiniteDistance", false), get_setting_3
		local silent_team_check, a1 = b1("SilentTeamCheck", true), get_setting_3
		n6, b1 = a1("SilentDeadCheck", true), up2
		a1 = b1("SilentTargetPart", "Head")
		local m1, o1 = a1 == "Closest Part", get_setting
		local playerList, z1 = o1.rageActive == true
		if playerList then
			z1 = playerList
		else
			o1 = get_setting_3
			z1 = not o1("SilentUseFOV", true)
		end
		local vec2, math_huge, u1, W1 = Vector2.new(cell[4][cell[6]].ViewportSize.X / 2, cell[4][cell[6]].ViewportSize.Y / 2), math.huge, hxScan * hxScan
		if z1 then
			W1 = z1
		else
			playerList = get_setting_3
			W1 = not playerList("SilentUseFOV", true)
		end
		local C1, c1 = W1 and math.huge or g1 * g1
		hxScan = up5
		g1 = hxScan.Character
		if not g1 then
			return nil
		end
		b1 = g1:FindFirstChild("HumanoidRootPart") or g1:FindFirstChild("Torso")
		o1, hxScan, W1 = b1 and b1.Position or cell[4][cell[6]].CFrame.Position, ipairs, get_setting
		playerList = W1.playerList
		W1 = nil
		for key, value in hxScan(playerList) do
			g1 = up5
			if value == g1 then
				continue
			end
			b1 = value.Character
			if not b1 or typeof(b1) ~= "Instance" then
				continue
			end
			key = nil
			if m1 then
				local get_setting_2 = get_setting
				key = get_setting_2.getClosestScreenPart(b1, vec2)
			else
				local get_setting_4 = get_setting
				key = get_setting_4.findTargetPart(b1, a1)
			end
			local first_child_of_class = b1:FindFirstChildOfClass("Humanoid")
			if not key or not first_child_of_class or first_child_of_class.Health <= 0 then
				continue
			end
			first_child_of_class = get_setting
			if not first_child_of_class.isEnemy(value, silent_team_check) then
				continue
			end
			first_child_of_class = get_setting
			if not first_child_of_class.isAlive(value, n6) then
				continue
			end
			first_child_of_class = get_setting
			local P1, dot = first_child_of_class.skipProtected
			if P1 then
				first_child_of_class = get_setting
				dot = first_child_of_class.skipProtected(b1)
			else
				dot = P1
			end
			if dot then
				continue
			end
			dot = get_setting_3
			first_child_of_class = dot("SilentAntiKatana", false)
			P1 = nil
			if first_child_of_class then
				dot = get_setting
				P1 = dot.targetHasWeapon(value, "Katana")
			else
				P1 = first_child_of_class
			end
			if P1 then
				continue
			end
			if not silent_infinite_distance then
				P1 = key.Position - o1
				if P1:Dot(P1) > u1 then
					continue
				end
			end
			dot = nil
			if z1 then
				value = key.Position - o1
				dot = (value:Dot(value))
			else
				P1, first_child_of_class = cell[4][cell[6]]:WorldToViewportPoint(key.Position)
				if not first_child_of_class then
					continue
				end
				local s1, M4 = P1.X - vec2.X, P1.Y - vec2.Y
				dot = s1 * s1 + M4 * M4
			end
			if dot >= C1 or dot >= math_huge * math_huge then
				continue
			end
			math_huge, W1 = math.sqrt(dot), key
		end
		z1, hxScan = ipairs, get_setting
		b1 = hxScan.dummies or {}
		for key_2, value_2 in z1(b1) do
			silent_team_check = value_2.model
			hxScan = silent_team_check and silent_team_check.Parent and silent_team_check:FindFirstChildOfClass("Humanoid")
			n6 = hxScan and hxScan.Health > 0
			if n6 then
				g1 = nil
				if m1 then
					key_2 = get_setting
					g1 = key_2.getClosestScreenPart(silent_team_check, vec2)
				else
					g1 = m1
				end
				value_2 = nil
				if g1 then
					value_2 = g1
				else
					playerList = get_setting
					value_2 = playerList.findTargetPart(silent_team_check, a1)
				end
				if value_2 then
					local n7 = not silent_infinite_distance
					if n7 then
						local n8 = value_2.Position - o1
						local E3 = n8:Dot(n8) > u1
						if E3 then
						else
							local world_to_viewport_point, m2 = cell[4][cell[6]]:WorldToViewportPoint(value_2.Position)
							if m2 then
								local m3, root = world_to_viewport_point.X - vec2.X, world_to_viewport_point.Y - vec2.Y
								n8 = m3 * m3 + root * root
								if n8 < C1 and n8 < math_huge * math_huge then
									root = math.sqrt(n8)
									math_huge, W1 = root, value_2
								end
							end
						end
					else
						local world_to_viewport_point_2, E5 = cell[4][cell[6]]:WorldToViewportPoint(value_2.Position)
						if E5 then
							local E6, root2 = world_to_viewport_point_2.X - vec2.X, world_to_viewport_point_2.Y - vec2.Y
							local n10 = E6 * E6 + root2 * root2
							if n10 < C1 and n10 < math_huge * math_huge then
								root2 = math.sqrt(n10)
								math_huge, W1 = root2, value_2
							end
						end
					end
				end
			end
		end
		return W1
	end
end

-- MODULE[3361]  | dump2 match 100%
function Nebula.resolve_hitbox_part(cell, cell_2, cell_3, modules_holder, up5, cell_6, get_setting)
	return function (E5, b1)
		local localCFrame = not (cell[4][cell[6]] and cell_2[4][cell_2[6]] and cell_3[4][cell_3[6]])
		if localCFrame then
			local T1
			T1 = pcall
			T1(function ()
				local o2, useItem, K1 = cell[4][cell[6]]
				if o2 then
					useItem = o2
				else
					local K2
					K2, useItem = modules_holder, require(modules_holder.Modules.Utility)
				end
				cell[4][cell[6]] = useItem
				useItem, o2 = cell_2[4][cell_2[6]]
				if useItem then
					o2 = useItem
				else
					local K3
					K3, o2 = modules_holder, require(modules_holder.Modules.EnumLibrary)
				end
				cell_2[4][cell_2[6]] = o2
				o2, useItem = cell_3[4][cell_3[6]]
				if o2 then
					useItem = o2
				else
					local modules_holder_2 = modules_holder
					useItem = modules_holder_2.Remotes.Replication.Fighter.UseItem
				end
				cell_3[4][cell_3[6]] = useItem
			end)
			T1 = cell[4][cell[6]] and cell_2[4][cell_2[6]] and cell_3[4][cell_3[6]]
			if not T1 then
				return false
			end
		end
		local get_holder = E5.EquippedItem
		if not (get_holder and b1 and b1.Parent) then
			return false
		end
		local o2 = 0
		pcall(function ()
			o2 = get_holder:Get("Ammo") or 0
		end)
		E5 = o2 <= 0
		if E5 then
			return false
		end
		local n1
		pcall(function ()
			n1 = get_holder:Get("ObjectID")
		end)
		E5 = not n1
		if E5 then
			return false
		end
		local lookCFrame, w2, findTargetPart = not b1.Name:find("Hitbox", 1, true)
		if lookCFrame then
			localCFrame = up5
			findTargetPart = localCFrame.findTargetPart
		else
			findTargetPart = lookCFrame
		end
		if findTargetPart then
			lookCFrame = up5
			b1 = lookCFrame.findTargetPart(b1.Parent, b1.Name:find("Head", 1, true) and "Head" or "Body") or b1
		end
		lookCFrame, localCFrame = cell_6[4][cell_6[6]] and cell_6[4][cell_6[6]].Position
		if lookCFrame then
			localCFrame = lookCFrame
		else
			local N2, N3
			N3, localCFrame = get_setting, b1.Position + Vector3.new(0, get_setting("RageHeight", 12), 0)
		end
		lookCFrame, findTargetPart, E5 = CFrame.lookAt(localCFrame, b1.Position), localCFrame - b1.Position, math.min(b1.Size.X, b1.Size.Y, b1.Size.Z) * 0.45
		localCFrame = b1.CFrame:ToObjectSpace(CFrame.new(b1.Position + findTargetPart.Unit * E5))
		local E6 = {[utf8.char(1)] = {[utf8.char(0)] = cell[4][cell[6]]:EncodeCFrame(lookCFrame), [utf8.char(1)] = cell[4][cell[6]]:EncodeCFrame(lookCFrame), [utf8.char(2)] = b1, [utf8.char(3)] = cell[4][cell[6]]:EncodeCFrame(localCFrame)}, [utf8.char(2)] = true}
		local function m2()
			cell_3[4][cell_3[6]]:FireServer(n1, cell_2[4][cell_2[6]]:ToEnum("StartShooting"), E6, nil)
		end
		return pcall(m2)
	end
end

-- MODULE[690]  | dump2 match 70%
function Nebula.run_aim_assist(ui_holder, up2, get_setting, cell, cell_5, up6, get_setting_7, up8, cell_9, up10, cell_11, up12, up13)
	return function ()
		local now = ui_holder
		local z1 = now.isMobile()
		local K1, Z1, Z2
		if z1 then
			K1 = z1
		else
			local Z3, u1 = up2
			if Z3 then
				now = get_setting
				u1 = (now("AimOn", false))
			else
				u1 = Z3
			end
			K1 = not u1
		end
		if K1 then
			now = ui_holder
			local aimStatus = now.ui.AimStatus
			if aimStatus then
				local Z7 = ui_holder
				local say, ui_holder_2 = Z7.say, ui_holder
				local aimStatus2, c1, A1 = ui_holder_2.ui.AimStatus, z1 and "PC only (use silent aim on mobile)"
				if c1 then
					A1 = c1
				else
					Z7 = up2
					A1 = Z7 and "off"
				end
				say(aimStatus2, A1 or "no mousemoverel in this executor")
			end
			cell[4][cell[6]], cell_5[4][cell_5[6]] = nil, nil
			return
		end
		K1 = up6
		z1 = not K1("AimKey")
		if z1 then
			cell[4][cell[6]], cell_5[4][cell_5[6]] = nil, nil
			K1 = ui_holder
			K1.say(ui_holder.ui.AimStatus, "holding for the key")
			return
		end
		now = os.clock()
		K1 = get_setting_7
		local screenPoint, N1 = K1("AimRescan", 20) / 100, get_setting
		K1, z1 = N1("AimSticky", true) and cell_5[4][cell_5[6]]
		if K1 then
			N1 = up8
			z1 = N1(cell_5[4][cell_5[6]])
		else
			z1 = K1
		end
		if z1 then
			cell[4][cell[6]] = cell_5[4][cell_5[6]]
		else
			N1 = now - cell_9[4][cell_9[6]] > screenPoint
			if N1 then
				cell_9[4][cell_9[6]] = now
				K1 = up10
				cell[4][cell[6]] = K1()
				cell_5[4][cell_5[6]] = cell[4][cell[6]]
			end
		end
		N1 = cell[4][cell[6]] and cell[4][cell[6]].Parent
		if N1 then
			now, screenPoint, z1 = up12, cell_11[4][cell_11[6]]:WorldToViewportPoint(up12(cell[4][cell[6]]))
			if z1 then
				K1 = up13
				local mouse_location, get_setting_7_2, clamped = K1:GetMouseLocation(), get_setting_7, math.clamp(1.01 - get_setting_7("AimSmooth", 60) / 100, 0.01, 1)
				pcall(mousemoverel, (screenPoint.X - mouse_location.X) * clamped, (screenPoint.Y - mouse_location.Y) * clamped)
			end
			local n9 = ui_holder
			local aimStatus3 = n9.ui.AimStatus
			if aimStatus3 then
				n9 = ui_holder
				n9.say(ui_holder.ui.AimStatus, ("on %s"):format((cell[4][cell[6]].Parent and cell[4][cell[6]].Parent.Name or "target"):sub(1, 16)))
			end
		else
			local n10 = ui_holder
			local aimStatus4 = n10.ui.AimStatus
			if aimStatus4 then
				n10 = ui_holder
				n10.say(ui_holder.ui.AimStatus, "nobody in the circle")
			end
		end
	end
end

-- MODULE[3645]  | dump2 match 93%
function Nebula.run_backtrack_and_extender(up1, silent_holder, up3, encode_c_frame_holder, cell, position_holder)
	return function (E5, ...)
		local b2, packed = up1, table.pack(up1(E5, ...))
		if not E5.ClientFighter or not E5.ClientFighter.IsLocalPlayer then
			return table.unpack(packed, 1, packed.n)
		end
		local cell_2 = packed[3]
		if not cell_2 or typeof(cell_2) ~= "table" then
			return table.unpack(packed, 1, packed.n)
		end
		E5 = silent_holder
		local w2, a1 = E5.hxNoSpread
		if w2 then
			E5 = silent_holder
			a1 = E5.hxNoSpread()
		else
			a1 = w2
		end
		if a1 then
			packed[4] = true
			packed.n = math.max(packed.n, 4)
		end
		local targetPart
		w2 = silent_holder
		a1 = w2.isSilentActive()
		if a1 then
			E5 = silent_holder
			local T1, targetPart2 = E5.SILENT.canShoot
			if T1 then
				w2 = silent_holder
				targetPart2 = w2.SILENT.targetPart
			else
				targetPart2 = T1
			end
			T1 = nil
			if targetPart2 then
				local silent_holder_2 = silent_holder
				T1 = silent_holder_2.SILENT.targetPart.Parent
			else
				T1 = targetPart2
			end
			if T1 then
				targetPart2 = silent_holder
				targetPart = targetPart2.SILENT.targetPart
			end
		end
		w2 = nil
		if targetPart then
			a1 = silent_holder
			w2 = a1.hxShotFilter
		else
			w2 = targetPart
		end
		if w2 then
			a1 = silent_holder
			targetPart = a1.hxShotFilter(targetPart)
		end
		w2, a1 = silent_holder, silent_holder
		if w2.isDummy(a1.SILENT.currentTarget) then
			targetPart = nil
		end
		E5 = nil
		w2 = silent_holder
		local backtrack, T2, T3 = w2.Backtrack
		if backtrack then
			a1 = up3
			T3 = (a1("BacktrackOn", false))
		else
			T3 = backtrack
		end
		backtrack = nil
		if T3 then
			w2 = silent_holder
			backtrack = not w2.rageActive
		else
			backtrack = T3
		end
		if backtrack then
			if targetPart then
				a1, w2 = silent_holder
				w2, E5 = silent_holder, a1.Backtrack.pick(silent_holder.SILENT.currentTarget, targetPart)
			else
				local silent_holder_3, K2 = silent_holder
				targetPart, K2 = silent_holder_3.Backtrack.fromCrosshair()
				E5 = K2
			end
			if E5 then
				T3 = silent_holder
				T3.Backtrack.noteShot(targetPart, "bt")
			end
		end
		a1, w2 = not targetPart
		if a1 then
			T3 = silent_holder
			w2 = T3.Backtrack
		else
			w2 = a1
		end
		a1 = nil
		if w2 then
			T3 = silent_holder
			a1 = T3.Backtrack.fromRay
		else
			a1 = w2
		end
		backtrack = nil
		if a1 then
			w2 = up3
			backtrack = (w2("ExtenderOn", false))
		else
			backtrack = a1
		end
		T3 = nil
		if backtrack then
			w2 = silent_holder
			T3 = not w2.rageActive
		else
			T3 = backtrack
		end
		if T3 then
			w2 = cell_2[utf8.char(2)]
			backtrack, a1 = typeof(w2) == "Instance"
			if backtrack then
				local silent_holder_4 = silent_holder
				a1 = silent_holder_4.getPlayerFromPart(w2) ~= nil
			else
				a1 = backtrack
			end
			local p3 = not a1
			if p3 then
				local z3
				pcall(function ()
					local encode_c_frame_holder_2 = encode_c_frame_holder
					z3 = encode_c_frame_holder_2:DecodeCFrame(cell_2[utf8.char(0)])
				end)
				if z3 then
					local n1, p5 = silent_holder
					targetPart, p5 = n1.Backtrack.fromRay(z3.Position, z3.LookVector)
					if targetPart then
						n1 = silent_holder
						n1.Backtrack.noteShot(targetPart, "ext")
					end
					E5 = p5
				end
			end
		end
		a1, T3 = false
		if targetPart then
			w2 = silent_holder
			T3 = w2.shotDesyncGo
		else
			T3 = targetPart
		end
		backtrack = T3 and not E5
		if backtrack then
			T3 = silent_holder
			a1 = T3.shotDesyncGo(targetPart) and true or false
		end
		if not targetPart then
			return table.unpack(packed, 1, packed.n)
		end
		backtrack = E5 or targetPart.CFrame
		local position, p6 = backtrack.Position
		local position_2 = cell[4][cell[6]].CFrame.Position
		local position_3 = cell[4][cell[6]].CFrame.Position
		pcall(function ()
			local N1, K3 = cell_2[utf8.char(0)]
			if N1 then
				local encode_c_frame_holder_3 = encode_c_frame_holder
				K3 = encode_c_frame_holder_3:DecodeCFrame(cell_2[utf8.char(0)])
			else
				K3 = N1
			end
			if K3 then
				position_2 = K3.Position
			end
			N1, K3 = cell_2[utf8.char(1)]
			if N1 then
				local encode_c_frame_holder_4 = encode_c_frame_holder
				K3 = encode_c_frame_holder_4:DecodeCFrame(cell_2[utf8.char(1)])
			else
				K3 = N1
			end
			if K3 then
				position_3 = K3.Position
			end
		end)
		w2 = silent_holder
		a1 = w2.rageActive or a1
		T3 = nil
		if a1 then
			T3 = a1
		else
			w2 = silent_holder
			T3 = w2.forceSilent
		end
		if T3 then
			pcall(function ()
				local N2 = position_holder
				local find_first_child_holder = N2.Character
				N2 = find_first_child_holder and (find_first_child_holder:FindFirstChild("HumanoidRootPart") or find_first_child_holder:FindFirstChild("Torso"))
				if N2 then
					local position_4, position_5 = N2.Position, N2.Position
					position_2, position_3 = position_4, position_5
				end
			end)
		else
			w2 = not E5
			if w2 then
				a1 = silent_holder
				local silentManipPoint, N1 = a1.silentManipPoint
				if silentManipPoint then
					local silent_holder_5 = silent_holder
					N1 = silent_holder_5.silentManipPoint(position_2, targetPart)
				else
					N1 = silentManipPoint
				end
				silentManipPoint = nil
				if N1 then
					silentManipPoint = N1
				else
					local N2 = silent_holder
					local hxManip = N2.hxManip
					if hxManip then
						N2 = silent_holder
						silentManipPoint = N2.hxManip(position_2, targetPart)
					else
						silentManipPoint = hxManip
					end
				end
				if silentManipPoint then
					position_2, position_3 = silentManipPoint, silentManipPoint
				end
			end
		end
		local E7 = position
		pcall(function ()
			local s1 = position_2 - position
			local N3 = s1.Magnitude > 0.001
			if N3 then
				local N4 = math.min(targetPart.Size.X, targetPart.Size.Y, targetPart.Size.Z) * 0.45
				E7 = position + s1.Unit * N4
			end
		end)
		a1 = nil
		a1, cell_2[utf8.char(0)] = encode_c_frame_holder, encode_c_frame_holder:EncodeCFrame(CFrame.lookAt(position_2, position))
		T3 = nil
		T3, cell_2[utf8.char(1)] = encode_c_frame_holder, encode_c_frame_holder:EncodeCFrame(CFrame.lookAt(position_3, position))
		cell_2[utf8.char(2)] = targetPart
		a1 = nil
		a1, cell_2[utf8.char(3)] = encode_c_frame_holder, encode_c_frame_holder:EncodeCFrame(backtrack:Inverse() * CFrame.new(E7))
		packed[4] = true
		packed.n = math.max(packed.n, 4)
		return table.unpack(packed, 1, packed.n)
	end
end

-- MODULE[14466]  | dump2 match 83%
function Nebula.run_backtrack_render(ui_holder, get_setting, cell, say_holder, cell_5, up6, up7, invoke, up9, cell_10, up11, up12, up13, up14, cell_15, get_setting_16, up17, bt_holder)
	return function ()
		local now = ui_holder
		if now.destroyed then
			return
		end
		now = get_setting
		local backtrackHitbox, c1, c2 = not now("BacktrackOn", false)
		if backtrackHitbox then
			now = cell[4][cell[6]]
			if now then
				cell[4][cell[6]] = false
				local c4 = say_holder
				c4()
				table.clear(cell_5)
				c4 = ui_holder
				c4.say(ui_holder.ui.BacktrackStatus, "off")
			end
			return
		end
		cell[4][cell[6]] = true
		local workspace_current_camera, p1 = workspace.CurrentCamera
		now = up6
		backtrackHitbox = now.Parent ~= workspace_current_camera
		if backtrackHitbox then
			now = up6
			now.Parent = workspace_current_camera
		end
		now = up7
		now()
		now = os.clock()
		backtrackHitbox = invoke
		local p4, N1 = now - backtrackHitbox(), get_setting
		workspace_current_camera, backtrackHitbox = N1("SilentTeamCheck", true), get_setting
		N1 = backtrackHitbox("BacktrackChams", true)
		backtrackHitbox = nil
		if N1 then
			backtrackHitbox = N1
		else
			local get_setting_2 = get_setting
			backtrackHitbox = (get_setting_2("BacktrackHitbox", false))
		end
		N1 = get_setting
		local backtrack_trail, ipairs_ref, c5 = N1("BacktrackTrail", true), ipairs, ui_holder
		local playerList, P1 = c5.playerList, 0
		for key, value in ipairs_ref(playerList) do
			c5 = up9
			N1 = value ~= c5
			if N1 then
				key = value.Character
				local b1, A3, _1 = key and (key:FindFirstChildOfClass("Humanoid")), key and (key:FindFirstChild("HumanoidRootPart")), cell_5
				local k1, D1, r1 = _1[value], not key or not b1 or not A3 or b1.Health <= 0
				if D1 then
					r1 = D1
				else
					b1 = ui_holder
					r1 = not b1.isEnemy(value, workspace_current_camera)
				end
				if r1 then
					if k1 then
						table.clear(k1)
					end
					_1 = cell_10
					b1 = _1[value]
					if b1 then
						local b2, cell_10_2 = up11, cell_10
						b2(cell_10_2[value], false)
					end
					D1 = up12
					D1(value)
				else
					local b3 = not k1
					if b3 then
						k1 = {}
						local cell_5_2 = cell_5
						cell_5_2[value] = k1
					end
					if k1.char ~= key then
						table.clear(k1)
						k1.char = key
					end
					b3 = ui_holder
					local M1, _4 = b3.findTargetPart(key, "Head"), ui_holder
					b3 = _4.findTargetPart(key, "Body")
					k1[#k1 + 1] = {t = now, rootCF = A3.CFrame, head = M1, headCF = M1 and M1.CFrame, body = b3, bodyCF = b3 and b3.CFrame}
					while k1[1] and k1[1].t < p4 do
						table.remove(k1, 1)
					end
					P1 += 1
					if backtrackHitbox then
						M1 = up13
						M1(value, key, A3, k1)
					else
						b3 = cell_10
						_4 = b3[value]
						if _4 then
							local p6, cell_10_3 = up11, cell_10
							p6(cell_10_3[value], false)
						end
					end
					b3 = backtrack_trail and #k1 > 1
					if b3 then
						_4 = up14
						_4(value, k1)
					else
						M1 = up12
						M1(value)
					end
				end
			end
		end
		c5 = now - cell_15[4][cell_15[6]] > 0.25
		if c5 then
			cell_15[4][cell_15[6]] = now
			local n7, p6 = ui_holder
			backtrackHitbox, backtrack_trail, ipairs_ref = ui_holder, invoke, get_setting_16
			n7.say(ui_holder.ui.BacktrackStatus, ("%d tracked  |  %d ms  |  %s"):format(P1, math.floor(invoke() * 1000), get_setting_16("BacktrackMode", "When blocked")))
			local ui_holder_2, p7, p8 = ui_holder
			n7, workspace_current_camera, N1 = ui_holder, up17, bt_holder
			ui_holder_2.say(ui_holder.ui.BacktrackHits, up17(bt_holder.bt, "backtracked"))
		end
	end
end

-- MODULE[944]  | dump2 match 100%
function Nebula.run_silent_aim(player_list_holder, up2, get_setting)
	return function (sort, M1)
		local list, ipairs_ref, b1 = {}, ipairs
		local b2 = player_list_holder
		local playerList = b2.playerList or {}
		for key, value in ipairs_ref(playerList) do
			key = up2
			b2 = value ~= key and value.Character
			local humanoid, l3 = b2 and b2 ~= sort
			if humanoid then
				local player_list_holder_2, T1, T2 = player_list_holder
				T2, l3 = get_setting, player_list_holder_2.isEnemy(value, get_setting("SilentTeamCheck", true))
			else
				l3 = humanoid
			end
			if l3 then
				humanoid = b2:FindFirstChildOfClass("Humanoid")
				key, value = humanoid and humanoid.Health > 0
				if key then
					local player_list_holder_3 = player_list_holder
					value = player_list_holder_3.findTargetPart(b2, "Head") or b2:FindFirstChild("Head")
				else
					value = key
				end
				if value then
					list[#list + 1] = value.Position
				end
			end
		end
		sort = nil
		sort = table.sort
		sort(list, function (n1, E7)
			return (n1 - M1).Magnitude < (E7 - M1).Magnitude
		end)
		while #list > 4 do
			table.remove(list)
		end
		return list
	end
end

-- MODULE[6559]  | dump2 match 92%
function Nebula.run_target_view_camera(find_first_child_holder, invoke, ui_holder, cell, up5, cell_6, cell_7, cell_8, cell_9, up10, up11, up12, get_setting, get_setting_14, character_holder, up16, up17, up18, up19, cell_20, cell_21)
	return function (n5)
		n5 = n5 or 0.016
		local model = find_first_child_holder
		local E2, i1 = model()
		local humanoidRootPart, _1, _2 = not E2
		if humanoidRootPart then
			model = invoke
			model()
			local ui_holder_2 = ui_holder
			ui_holder_2.say(ui_holder.ui.TargetViewStatus, "on - no enemy alive to watch")
			return
		end
		model = E2:FindFirstAncestorOfClass("Model")
		humanoidRootPart = not model
		if humanoidRootPart then
			local invoke_2 = invoke
			invoke_2()
			return
		end
		local humanoidRootPart2, _5, k1 = model:FindFirstChild("HumanoidRootPart") or E2, model:FindFirstChild("Head") or model:FindFirstChild("HitboxHead") or E2
		local k2, D1, D2, D3 = not cell[4][cell[6]]
		if k2 then
			humanoidRootPart = up5
			local look_vector = humanoidRootPart().CFrame.LookVector
			cell_6[4][cell_6[6]] = math.atan2(-look_vector.X, -look_vector.Z)
			cell_7[4][cell_7[6]], cell[4][cell[6]] = math.clamp(math.asin(math.clamp(look_vector.Y, -1, 1)), -1.3962634015954636, 1.3962634015954636), true
		end
		local p2, D5 = model ~= cell_8[4][cell_8[6]]
		if p2 then
			cell_9[4][cell_9[6]], cell_8[4][cell_8[6]] = nil, model
		end
		k2 = up10
		k2()
		p2 = up11
		local lookVector, w1 = not p2.WindowOpenState
		if lookVector then
			k2 = up12
			k2.MouseBehavior = Enum.MouseBehavior.LockCenter
		end
		k2 = get_setting
		humanoidRootPart, lookVector = k2("TargetViewMode", "Orbit"), get_setting
		p2, k2 = lookVector("TargetViewDist", 12), up12
		local mouse_delta, clamped = k2:GetMouseDelta(), get_setting
		lookVector = clamped("TargetViewSens", 30) / 100 * 0.02
		cell_6[4][cell_6[6]] -= mouse_delta.X * lookVector
		cell_7[4][cell_7[6]] = math.clamp(cell_7[4][cell_7[6]] - mouse_delta.Y * lookVector, -1.3962634015954636, 1.3962634015954636)
		mouse_delta, clamped, k2 = CFrame.Angles(0, cell_6[4][cell_6[6]], 0) * CFrame.Angles(cell_7[4][cell_7[6]], 0, 0), humanoidRootPart == "First person" and _5.Position + Vector3.new(0, 0.3, 0)
		if clamped then
			k2 = clamped
		else
			lookVector = nil
			lookVector, k2 = get_setting, humanoidRootPart2.Position + Vector3.new(0, get_setting("TargetViewHeight", 2), 0)
		end
		_5, clamped = get_setting, math.clamp(get_setting("TargetViewSmooth", 0.3), 0, 0.95)
		cell_9[4][cell_9[6]] = if cell_9[4][cell_9[6]] and clamped > 0 and (k2 - cell_9[4][cell_9[6]]).Magnitude < 200 then cell_9[4][cell_9[6]]:Lerp(k2, 1 - clamped ^ (n5 * 60)) else k2
		local n6, c_frame, g1, g2 = humanoidRootPart == "First person"
		if n6 then
			c_frame = CFrame.new(cell_9[4][cell_9[6]]) * mouse_delta
		else
			k2, clamped = humanoidRootPart == "Behind"
			if k2 then
				lookVector = humanoidRootPart2.CFrame.LookVector
				local vec3 = Vector3.new(lookVector.X, 0, lookVector.Z)
				vec3 = vec3.Magnitude > 0.001 and vec3.Unit or Vector3.new(0, 0, -1)
				clamped = cell_9[4][cell_9[6]] - vec3 * p2 + Vector3.new(0, p2 * 0.35, 0)
			else
				clamped = cell_9[4][cell_9[6]] + mouse_delta:VectorToWorldSpace(Vector3.new(0, 0, p2))
			end
			local character = get_setting_14
			local target_view_collide = character("TargetViewCollide", true)
			if target_view_collide then
				local filter_descendants_instances, T1 = {model}, character_holder
				character = T1.Character
				if character then
					T1 = nil
					T1, filter_descendants_instances[#filter_descendants_instances + 1] = character_holder, character_holder.Character
				end
				T1 = workspace:FindFirstChild("ViewModels")
				if T1 then
					filter_descendants_instances[#filter_descendants_instances + 1] = T1
				end
				T1 = up16
				T1.FilterDescendantsInstances = filter_descendants_instances
				local g6, o3, _6 = clamped - cell_9[4][cell_9[6]], cell_9[4][cell_9[6]], up16
				T1 = workspace:Raycast(o3, g6, up16)
				clamped = if T1 and g6.Magnitude > 0.001 then T1.Position - g6.Unit * 0.6 else clamped
			end
			c_frame = CFrame.lookAt(clamped, cell_9[4][cell_9[6]])
		end
		lookVector = up5
		lookVector().CFrame = c_frame
		p2 = get_setting_14
		k2 = p2("TargetViewHideMe", true)
		if k2 then
			humanoidRootPart = up17
			humanoidRootPart()
		else
			lookVector = up18
			p2 = next(lookVector)
			if p2 then
				n6 = up19
				n6()
			end
		end
		k2 = ui_holder
		n6, p2 = k2.getPlayerFromPart
		if n6 then
			clamped = ui_holder
			p2 = clamped.getPlayerFromPart(E2)
		else
			p2 = n6
		end
		E2, n6 = p2 and p2.Name or model.Name, model:FindFirstChildOfClass("Humanoid")
		mouse_delta, k2, lookVector = n6 and math.floor(n6.Health + 0.5) or 0, n6 and math.floor(n6.MaxHealth + 0.5) or 0, character_holder
		n6, humanoidRootPart = lookVector.Character
		if n6 then
			p2 = character_holder
			humanoidRootPart = p2.Character:FindFirstChild("HumanoidRootPart")
		else
			humanoidRootPart = n6
		end
		model, p2 = humanoidRootPart and math.floor((humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude) or 0, get_setting_14
		humanoidRootPart = p2("TargetViewHud", true)
		if humanoidRootPart then
			cell_20[4][cell_20[6]]()
			humanoidRootPart2 = cell_21[4][cell_21[6]]
			if humanoidRootPart2 then
				cell_21[4][cell_21[6]].Text = ("%s  %s   %d / %d hp   %d studs"):format(i1 or "viewing", E2, mouse_delta, k2, model)
				cell_21[4][cell_21[6]].Visible = true
			end
		else
			n6 = cell_21[4][cell_21[6]]
			if n6 then
				cell_21[4][cell_21[6]].Visible = false
			end
		end
		model = ui_holder
		model.say(ui_holder.ui.TargetViewStatus, ("%s: %s"):format(i1 or "viewing", tostring(E2):sub(1, 16)))
	end
end

-- MODULE[12931]  | dump2 match 70%
function Nebula.run_triggerbot(character_holder, get_setting, get_setting_3, cell, is_enemy_holder, up6, up7)
	return function ()
		local humanoidRootPart = character_holder
		local find_first_child_holder = humanoidRootPart.Character
		if not find_first_child_holder then
			return nil
		end
		humanoidRootPart = find_first_child_holder:FindFirstChild("HumanoidRootPart") or find_first_child_holder:FindFirstChild("Torso")
		if not humanoidRootPart then
			return nil
		end
		local b2 = get_setting
		local trig_team_check, a1 = b2("TrigTeamCheck", true), get_setting
		local trig_dead_check, T1 = a1("TrigDeadCheck", true), get_setting
		a1 = T1("TrigWallCheck", true)
		b2 = get_setting_3
		local trig_part, z1 = b2("TrigPart", "Anything"), get_setting_3
		b2, T1 = z1("TrigZone", 37) / 100, get_setting_3
		local trig_max_dist, get_setting_3_2, floored = T1("TrigMaxDist", 500), get_setting_3, math.floor(get_setting_3("TrigScan", 6))
		local vec2, position, W1, C1, math_huge, ipairs_ref, P1 = Vector2.new(cell[4][cell[6]].ViewportSize.X / 2, cell[4][cell[6]].ViewportSize.Y / 2), cell[4][cell[6]].CFrame.Position, math.tan(math.rad(cell[4][cell[6]].FieldOfView) / 2), cell[4][cell[6]].ViewportSize.Y / 2, math.huge, ipairs
		T1 = is_enemy_holder
		local playerList, P2 = T1.playerList or {}, 0
		z1 = nil
		for key, value in ipairs_ref(playerList) do
			T1 = character_holder
			key = value ~= T1
			if key then
				P2 += 1
				if P2 > floored then
					break
				end
				local find_first_child_holder_2 = value.Character
				local p2, humanoidRootPart2 = find_first_child_holder_2 and typeof(find_first_child_holder_2) == "Instance"
				if p2 then
					local is_enemy_holder_2 = is_enemy_holder
					humanoidRootPart2 = is_enemy_holder_2.isEnemy(value, trig_team_check)
				else
					humanoidRootPart2 = p2
				end
				p2 = nil
				if humanoidRootPart2 then
					local is_enemy_holder_3 = is_enemy_holder
					p2 = is_enemy_holder_3.isAlive(value, trig_dead_check)
				else
					p2 = humanoidRootPart2
				end
				if p2 then
					humanoidRootPart2 = find_first_child_holder_2:FindFirstChild("HumanoidRootPart") or find_first_child_holder_2:FindFirstChild("Torso")
					if humanoidRootPart2 then
						local distance = (humanoidRootPart2.Position - humanoidRootPart.Position).Magnitude
						local n9 = distance <= trig_max_dist and distance > 0
						if n9 then
							local n10, M1 = b2 * (C1 * W1 / distance)
							local p4 = up6
							local M2, N1 = p4(find_first_child_holder_2, trig_part, vec2, n10)
							p4, n10 = M2 and N1 < math_huge
							if p4 then
								local E5 = not a1
								if E5 then
									n10 = E5
								else
									local E7 = up7
									n10 = (E7(M2, position, find_first_child_holder))
								end
							else
								n10 = p4
							end
							if n10 then
								math_huge, z1 = N1, M2
							end
						end
					end
				end
			end
		end
		return z1
	end
end

-- MODULE[429]  | dump2 match 100%
function Nebula.run_triggerbot_429(get_setting, ui_holder, up3, cell, up5, cell_6, up7, up8)
	return function ()
		local n5 = get_setting
		local now, b1 = not n5("TrigOn", false)
		if now then
			n5 = ui_holder
			n5.say(ui_holder.ui.TrigStatus, "off")
			return
		end
		n5 = up3
		now = not n5("TrigKey")
		if now then
			n5 = ui_holder
			n5.say(ui_holder.ui.TrigStatus, "holding for the key")
			return
		end
		now = os.clock()
		n5 = now - cell[4][cell[6]]
		if n5 < 0.01 then
			return
		end
		cell[4][cell[6]] = now
		n5 = up5
		local s3, p1 = n5("TrigDelay", 0) / 1000
		n5 = s3 > 0 and now - cell_6[4][cell_6[6]] < s3
		if n5 then
			return
		end
		s3 = up7
		n5 = s3()
		if n5 then
			cell_6[4][cell_6[6]] = now
			s3 = up8
			s3()
			local E5 = ui_holder
			local trigStatus = E5.ui.TrigStatus
			if trigStatus then
				E5 = ui_holder
				E5.say(ui_holder.ui.TrigStatus, ("firing at %s"):format((n5.Parent and n5.Parent.Name or "target"):sub(1, 16)))
			end
		else
			local n6 = ui_holder
			local trigStatus2 = n6.ui.TrigStatus
			if trigStatus2 then
				n6 = ui_holder
				n6.say(ui_holder.ui.TrigStatus, "waiting")
			end
		end
	end
end

-- MODULE[12672]  | dump2 match 100%
function Nebula.score_aim_target(get_player_from_part_holder, get_setting, up3, up4, cell, up6)
	return function (parent_holder)
		if not parent_holder or not parent_holder.Parent then
			return false
		end
		local g2 = get_player_from_part_holder
		local getPlayerFromPart, b1 = g2.getPlayerFromPart
		if getPlayerFromPart then
			g2 = get_player_from_part_holder
			b1 = g2.getPlayerFromPart(parent_holder)
		else
			b1 = getPlayerFromPart
		end
		if not b1 or b1.Character ~= parent_holder.Parent then
			return false
		end
		local w1, a1 = get_player_from_part_holder
		getPlayerFromPart, g2 = get_setting, w1.isEnemy(b1, get_setting("AimTeamCheck", true))
		if not g2 then
			return false
		end
		w1 = get_player_from_part_holder
		local get_setting_2, l3 = get_setting, w1.isAlive(b1, get_setting("AimDeadCheck", true))
		if not l3 then
			return false
		end
		l3 = get_setting
		w1 = l3("AimAntiKatana", false)
		g2 = nil
		if w1 then
			l3 = get_player_from_part_holder
			g2 = l3.isDeflecting
		else
			g2 = w1
		end
		l3 = nil
		if g2 then
			w1 = get_player_from_part_holder
			l3 = w1.isDeflecting(b1.Character)
		else
			l3 = g2
		end
		if l3 then
			return false
		end
		w1 = up3
		b1 = w1.Character
		local E2, s1 = b1 and (b1:FindFirstChild("HumanoidRootPart"))
		if E2 then
			w1 = up4
			b1, l3 = w1("AimMaxDist", 500), parent_holder.Position - E2.Position
			if l3:Dot(l3) > b1 * b1 then
				return false
			end
		end
		g2, l3 = cell[4][cell[6]]:WorldToViewportPoint(parent_holder.Position)
		if not l3 then
			return false
		end
		b1 = Vector2.new(cell[4][cell[6]].ViewportSize.X / 2, cell[4][cell[6]].ViewportSize.Y / 2)
		l3, E2, w1 = g2.X - b1.X, g2.Y - b1.Y, up4
		g2 = w1("AimFOV", 120)
		if l3 * l3 + E2 * E2 > g2 * g2 then
			return false
		end
		b1 = get_setting
		l3 = b1("AimWallCheck", true)
		w1 = nil
		if l3 then
			E2 = up6
			w1 = not E2(parent_holder)
		else
			w1 = l3
		end
		if w1 then
			return false
		end
		return true
	end
end

-- MODULE[5002]  | dump2 match 100%
function Nebula.sync_silent_target_view(get_setting, up2, up3, up4)
	return function ()
		local n5 = get_setting
		local M1 = n5.SILENT
		n5 = M1 and M1.targetPart
		local N1, g1 = typeof(n5) == "Instance" and n5.Parent ~= nil, get_setting
		if g1.rageActive and N1 then
			return n5, "ragebot"
		end
		M1 = get_setting
		local counterTarget, b1 = M1.counterTarget
		if counterTarget then
			g1 = get_setting
			b1 = g1.counterTarget()
		else
			b1 = counterTarget
		end
		counterTarget = typeof(b1) ~= "Instance"
		if counterTarget then
			g1 = get_setting
			M1 = g1.xcounterTarget
			if M1 then
				local get_setting_2 = get_setting
				b1 = get_setting_2.xcounterTarget()
			else
				b1 = M1
			end
		end
		M1, g1 = typeof(b1) == "Instance"
		if M1 then
			counterTarget = up2
			g1 = (counterTarget(b1))
		else
			g1 = M1
		end
		if g1 then
			return g1, "counter"
		end
		local E4, E5
		if N1 then
			M1 = up3
			E5 = (M1("TargetViewSilent", false))
		else
			E5 = N1
		end
		g1 = nil
		if E5 then
			N1 = up3
			g1 = (N1("SilentEnabled", false))
		else
			g1 = E5
		end
		if g1 then
			return n5, "silent aim"
		end
		n5 = up3
		g1 = n5("TargetViewNearest", true)
		if g1 then
			counterTarget = up4
			M1 = counterTarget()
			if M1 then
				return M1, "nearest"
			end
		end
		return nil
	end
end


-- ======================================================================
-- Rage bot
-- ======================================================================

-- MODULE[108]  | not in dump2
function Nebula.apply_rage_active(rage_active_holder)
	return function ()
		local rage_active_holder_2 = rage_active_holder
		return rage_active_holder_2.rageActive == true
	end
end

-- MODULE[14642]  | dump2 match 80%
function Nebula.apply_rage_bot(cell, cell_2, get_setting)
	return function (n5)
		local p2, M1 = cell[4][cell[6]]
		if p2 then
			local cframe, cframe_2 = CFrame.new(cell[4][cell[6]].Position), CFrame.Angles(0, cell_2[4][cell_2[6]], 0)
			return cframe * cframe_2
		end
		local get_setting_2, cframe_3, cframe_4 = get_setting, CFrame.new(n5.Position + Vector3.new(0, get_setting("RageHeight", 12), 0)), CFrame.Angles(0, cell_2[4][cell_2[6]], 0)
		return cframe_3 * cframe_4
	end
end

-- MODULE[11133]  | dump2 match 100%
function Nebula.apply_rage_bot_11133(key_bound_holder, up2, up3)
	return function ()
		local n5 = key_bound_holder
		if not n5("RageOn", false) then
			return false
		end
		n5 = up2
		local keyBound, p1 = n5.keyBound
		if keyBound then
			n5 = up2
			p1 = n5.keyBound("RageKey")
		else
			p1 = keyBound
		end
		n5 = nil
		if p1 then
			keyBound = up3
			n5 = not keyBound("RageKey")
		else
			n5 = p1
		end
		if n5 then
			return false
		end
		return true
	end
end

-- MODULE[1122]  | dump2 match 100%
function Nebula.apply_rage_bot_1122(up1)
	return function (n7, m1, s1, p1)
		local M1 = s1 - m1
		if M1.Magnitude < 0.001 then
			return true
		end
		local dot, math_cos, math_rad, l1 = n7:Dot(M1.Unit), math.cos, math.rad
		if p1 then
			l1 = p1
		else
			m1 = up1
			l1 = (m1("RageShieldAngle", 80))
		end
		return dot > math_cos(math_rad(l1))
	end
end

-- MODULE[11697]  | dump2 match 83%
function Nebula.apply_rage_bot_11697(get_setting, cell)
	return function (n5)
		local get_setting_2, p1 = get_setting
		local E1 = (get_setting_2("RageArrive", 0) or 0) > 0 or not cell[4][cell[6]]
		if E1 then
			return
		end
		cell[4][cell[6]] = n5 and math.max(0.03, cell[4][cell[6]] - 0.015) or math.min(0.5, cell[4][cell[6]] + 0.025)
	end
end

-- MODULE[12058]  | dump2 match 32%
function Nebula.apply_rage_bot_12058(get_setting, cell, get_network_ping_holder)
	return function ()
		local E6 = get_setting
		local rage_arrive = E6("RageArrive", 0)
		if rage_arrive and rage_arrive > 0 then
			return rage_arrive / 1000
		end
		E6 = not cell[4][cell[6]]
		if E6 then
			local M2 = 0.08
			rage_arrive = nil
			rage_arrive = pcall
			rage_arrive(function ()
				local get_network_ping_holder_2 = get_network_ping_holder
				M2 = get_network_ping_holder_2:GetNetworkPing()
			end)
			cell[4][cell[6]] = math.clamp(M2 + 0.03, 0.06, 0.35)
		end
		rage_arrive = cell[4][cell[6]]
		return rage_arrive
	end
end

-- MODULE[12772]  | dump2 match 94%
function Nebula.apply_rage_bot_12772(get_setting, fighter_controller_holder, up3)
	return function ()
		local list, N1 = {}
		local N2, g1 = get_setting
		g1 = not N2("RageMeleeSafe", true)
		if g1 then
			return list
		end
		local n1, E5
		pcall(function ()
			local E6 = fighter_controller_holder
			local fighterController, b1 = E6.fighterController
			if fighterController then
				E6 = fighter_controller_holder
				b1 = E6.fighterController()
			else
				b1 = fighterController
			end
			n1 = b1 and rawget(b1, "_player_to_fighter")
		end)
		N2, g1 = ipairs, fighter_controller_holder
		local playerList = g1.playerList or {}
		for key, value in N2(playerList) do
			g1 = up3
			local E8, p1 = value ~= g1 and value.Character
			if E8 then
				local fighter_controller_holder_2, g2 = fighter_controller_holder
				g2, p1 = get_setting, fighter_controller_holder_2.isEnemy(value, get_setting("SilentTeamCheck", true))
			else
				p1 = E8
			end
			if p1 then
				local first_child_of_class, humanoid_root_part, N4 = E8:FindFirstChildOfClass("Humanoid"), E8:FindFirstChild("HumanoidRootPart"), type(n1) == "table" and n1[value] or nil
				key = N4 and rawget(N4, "EquippedItem")
				N4 = type(key) == "table" and rawget(key, "Info")
				local n2 = first_child_of_class and first_child_of_class.Health > 0 and humanoid_root_part and N4 and rawget(N4, "Type") == "Melee"
				if n2 then
					N4 = fighter_controller_holder
					first_child_of_class = N4.findTargetPart(E8, "Head") or humanoid_root_part
					list[#list + 1] = {root = humanoid_root_part.Position, head = first_child_of_class.Position}
				end
			end
		end
		return list
	end
end

-- MODULE[1993]  | dump2 match 100%
function Nebula.apply_rage_bot_1993(get_setting)
	return function ()
		local get_setting_2 = get_setting
		return get_setting_2("RageDesync", true)
	end
end

-- MODULE[3571]  | dump2 match 100%
function Nebula.apply_rage_bot_3571(get_setting, up2)
	return function (n7, s1)
		local p2 = get_setting
		local rage_melee_dist = p2("RageMeleeDist", 10)
		p2 = up2
		local m1 = p2()
		for key, value in ipairs(s1) do
			if (n7 - value.root).Magnitude < rage_melee_dist then
				key = workspace:Raycast(value.head, n7 - value.head, m1.params)
				if not (key and key.Distance < (n7 - value.head).Magnitude - 0.05) then
					return true
				end
			end
		end
		return false
	end
end

-- MODULE[3892]  | dump2 match 100%
function Nebula.apply_rage_bot_3892(cell, get_setting)
	return function ()
		local rageSafeOnly, s1, rageSmart = cell[4][cell[6]] == nil
		if rageSafeOnly then
			local get_setting_2 = get_setting
			rageSmart = (get_setting_2("RageSmart", true))
		else
			rageSmart = rageSafeOnly
		end
		rageSafeOnly = nil
		if rageSmart then
			local get_setting_3 = get_setting
			rageSafeOnly = (get_setting_3("RageSafeOnly", true))
		else
			rageSafeOnly = rageSmart
		end
		return rageSafeOnly
	end
end

-- MODULE[6942]  | dump2 match 83%
function Nebula.apply_rage_bot_6942(invoke, cell, get_network_ping_holder, cell_4, invoke_5, up6, get_setting)
	return function (E4, b1, w1)
		local a2 = invoke
		local m3, o1 = a2()
		a2 = cell[4][cell[6]] and cell[4][cell[6]].item ~= o1
		if a2 then
			cell[4][cell[6]] = nil
		end
		local T2, z1, z2, z3 = cell[4][cell[6]]
		if T2 then
			a2 = m3 and cell[4][cell[6]].ammo and m3 < cell[4][cell[6]].ammo
			if a2 then
				local T3 = 0.08
				local z4
				z4 = pcall
				z4(function ()
					local get_network_ping_holder_2 = get_network_ping_holder
					T3 = get_network_ping_holder_2:GetNetworkPing()
				end)
				cell_4[4][cell_4[6]], cell[4][cell[6]] = math.max(cell[4][cell[6]].start, b1 - T3 * 2), nil
				return true
			end
			local invoke_5_2, n2 = invoke_5, b1 - cell[4][cell[6]].start > math.max(0.35, invoke_5())
			if n2 then
				cell_4[4][cell_4[6]], cell[4][cell[6]] = cell[4][cell[6]].start, nil
				return false
			end
			n2 = up6
			n2(E4)
			return true
		end
		local get_setting_2, clamped, p1, a4 = get_setting, math.clamp(math.floor(get_setting("RageShootFrames", 2)), 1, 5), b1 - cell_4[4][cell_4[6]], invoke_5
		if p1 < a4() - clamped * (w1 or 0.016) then
			return false
		end
		cell[4][cell[6]] = {start = b1, ammo = m3, item = o1}
		a4 = up6
		a4(E4)
		return true
	end
end

-- MODULE[8229]  | dump2 match 82%
function Nebula.apply_rage_bot_8229(get_setting, up2, up3, cell, character_holder)
	return function ()
		local g2 = get_setting
		local camera_type_holder = g2()
		g2 = up2
		local rageActive, E6, E7 = g2.rageActive
		if rageActive then
			g2 = up3
			E7 = (g2("RageHoldView", true))
		else
			E7 = rageActive
		end
		rageActive = nil
		if E7 then
			g2 = up3
			rageActive = not g2("RageDesync", true)
		else
			rageActive = E7
		end
		if rageActive then
			cell[4][cell[6]] = nil
			return
		end
		pcall(function ()
			local n2 = camera_type_holder.CameraType == Enum.CameraType.Scriptable
			if n2 then
				local n3 = cell[4][cell[6]]
				camera_type_holder.CameraType = if not n3 or n3 == Enum.CameraType.Scriptable then Enum.CameraType.Custom else n3
				local n5 = character_holder
				local character = n5.Character
				n5 = character and (character:FindFirstChildOfClass("Humanoid"))
				if n5 then
					camera_type_holder.CameraSubject = n5
				end
			end
		end)
		cell[4][cell[6]] = nil
	end
end

-- MODULE[4872]  | dump2 match 100%
function Nebula.apply_rage_bot_lead(get_setting, up2, up3, up4)
	return function ()
		local n7 = get_setting
		if not n7("RageLeadHide", true) then
			return nil
		end
		n7 = up2
		local character = n7.Character
		n7 = character and (character:FindFirstChildOfClass("Humanoid"))
		if not n7 or n7.Health <= 0 then
			return nil
		end
		character = up2
		local attribute, ipairs_ref, l1 = character:GetAttribute("EnvironmentID"), ipairs
		character = up3
		local playerList, b1, w1 = character.playerList or {}, false, 0
		for key, value in ipairs_ref(playerList) do
			key = up2
			local environmentID, g2 = value ~= key
			if environmentID then
				character, key = up3
				key, g2 = get_setting, character.isEnemy(value, get_setting("SilentTeamCheck", true))
			else
				g2 = environmentID
			end
			if g2 then
				environmentID = value:GetAttribute("EnvironmentID")
				if attribute == nil or environmentID == nil or environmentID == attribute then
					key = value.Character
					local health_holder = key and (key:FindFirstChildOfClass("Humanoid"))
					if health_holder and health_holder.Health > 0 then
						b1, w1 = true, if health_holder.Health > w1 then health_holder.Health else w1
					end
				end
			end
		end
		if not b1 then
			return nil
		end
		playerList = up4
		if n7.Health >= w1 + playerList("RageLeadMargin", 1) then
			return n7.Health, w1
		end
		return nil
	end
end

-- MODULE[8543]  | dump2 match 100%
function Nebula.apply_rage_bot_void(get_setting, next_number_holder)
	return function ()
		local get_setting_2 = get_setting
		local s1, get_setting_3 = get_setting_2("RageVoidMin", 150) * 1000000, get_setting
		local n8, E2 = s1 + get_setting_3("RageVoidSpread", 2000) * 1000000
		local next_number_holder_2, next_number_holder_3, next_number_holder_4 = next_number_holder, next_number_holder, next_number_holder
		return Vector3.new(next_number_holder_2:NextNumber(s1, n8), next_number_holder_3:NextNumber(s1, n8), next_number_holder_4:NextNumber(s1, n8))
	end
end

-- MODULE[15695]  | dump2 match 95%
function Nebula.check_rage_shield_angle(get_setting, up2, fighter_controller_holder, get_setting_4)
	return function (find_first_child_holder)
		local g2 = get_setting
		local m1 = not (g2("RageAvoidShield", true) and find_first_child_holder)
		if m1 then
			return nil
		end
		g2 = up2
		local player_from_character = g2:GetPlayerFromCharacter(find_first_child_holder)
		if not player_from_character then
			return nil
		end
		local l2
		pcall(function ()
			local n2 = fighter_controller_holder
			local fighterController, b1 = n2.fighterController
			if fighterController then
				n2 = fighter_controller_holder
				b1 = n2.fighterController()
			else
				b1 = fighterController
			end
			n2 = b1 and rawget(b1, "_player_to_fighter")
			l2 = type(n2) == "table" and n2[player_from_character] or nil
		end)
		m1, g2 = not l2
		if m1 then
			local fighter_controller_holder_2 = fighter_controller_holder
			g2 = fighter_controller_holder_2.refreshFighters
		else
			g2 = m1
		end
		if g2 then
			m1 = fighter_controller_holder
			l2 = m1.refreshFighters()[player_from_character]
		end
		m1 = not l2
		if m1 then
			return nil
		end
		local function n3(s2)
			return type(s2) == "table" and tostring(rawget(s2, "Name") or ""):lower():find("riot shield", 1, true) ~= nil
		end
		m1 = n3((rawget(l2, "EquippedItem")))
		if m1 then
			local head, get_setting_4_2 = find_first_child_holder:FindFirstChild("Head") or find_first_child_holder:FindFirstChild("HumanoidRootPart"), get_setting_4
			return head and head.CFrame.LookVector or nil, get_setting_4_2("RageShieldAngle", 80)
		end
		local s4 = false
		local function p2()
			local pairs_ref, b1 = pairs, rawget(l2, "Items") or {}
			for key, value in pairs_ref(b1) do
				key = n3(value)
				if key then
					s4 = true
					break
				end
			end
		end
		pcall(p2)
		p2 = not s4
		if p2 then
			return nil
		end
		g2, m1 = find_first_child_holder:FindFirstChild("UpperTorso") or find_first_child_holder:FindFirstChild("HumanoidRootPart"), get_setting_4
		return g2 and -g2.CFrame.LookVector or nil, m1("RageBackShieldAngle", 60)
	end
end

-- MODULE[2392]  | dump2 match 75%
function Nebula.pick_rage_hit_spot(get_setting, player_list_holder, get_setting_3, position_holder, cell, up6, up7, up8, cell_9, cell_10, up11, cell_12, up13, up14, up15, next_number_holder)
	return function (E5)
		local C2 = get_setting
		if not C2("RageSmart", true) then
			return nil
		end
		local parent, position, P1, P2 = E5.Parent, E5.Position
		if parent then
			C2 = player_list_holder
			P2 = C2.findTargetPart(parent, "Head") or parent:FindFirstChild("Head")
		else
			P2 = parent
		end
		local position2, Q1 = (P2 or E5).Position
		E5 = get_setting_3
		C2 = E5("RageSpotMin", 3)
		P2, E5 = get_setting_3, math.max(C2 + 1, get_setting_3("RageSpotMax", 14))
		local rayResult = position_holder
		local M1, list, Q2 = rayResult(), {}, player_list_holder
		for key, value in ipairs(Q2.playerList or {}) do
			if value.Character then
				list[#list + 1] = value.Character
			end
		end
		local s1, _1 = #list + 1
		list[s1] = cell[4][cell[6]]
		Q2 = up6
		Q2.FilterDescendantsInstances = list
		list = up7
		local N3, g1 = list(parent, position), get_setting
		Q2 = g1("RageWalls", true)
		g1 = up8
		rayResult, list = g1(parent)
		parent = to_u32(s1)
		local n1, list_2, l1 = rayResult, list
		cell_9[4][cell_9[6]] = n1
		cell_10[4][cell_10[6]] = list_2
		rayResult = up11
		local n2, list_3 = rayResult(), {}
		cell_12[4][cell_12[6]] = n2
		local function n3(l2, b1)
			local w2 = up13
			local a1 = w2(l2, position, position2, N3)
			if a1 then
				list_3[#list_3 + 1] = {pos = l2, score = a1 + b1}
			end
		end
		local ipairs_ref, l2 = ipairs
		list = up14
		for key_2, value_2 in ipairs_ref(list) do
			rayResult = workspace:Raycast(position, value_2 * E5, M1.params)
			parent = rayResult and Q2 and rayResult.Distance >= 1 and rayResult.Instance.Name ~= "Barriers"
			if parent then
				g1 = up15
				g1.FilterDescendantsInstances = {rayResult.Instance}
				s1 = rayResult.Position + value_2 * 12
				local M3, raycast = up15, workspace:Raycast(s1, -value_2 * 12, up15)
				key_2 = raycast and (raycast.Position - rayResult.Position).Magnitude or 12
				if key_2 >= 0.8 then
					n3(rayResult.Position + value_2 * math.min(key_2 * 0.5, 2.5), 25)
				end
			end
			local s2 = rayResult and math.min(rayResult.Distance - 1.5, E5) or E5
			local E6 = s2 >= C2
			if E6 then
				local next_number_holder_2 = next_number_holder
				n3(position + value_2 * next_number_holder_2:NextNumber(C2, s2), 0)
			end
		end
		return list_3
	end
end

-- MODULE[14337]  | dump2 match 100%
function Nebula.run_rage_auto_swap(get_setting, equip_slot_holder, cell, up4, up5, up6)
	return function (now)
		local g1
		if now then
			g1 = now
		else
			local get_setting_2 = get_setting
			g1 = (get_setting_2("RageAutoSwap", true))
		end
		local E3, slotItem
		if g1 then
			now = equip_slot_holder
			slotItem = now.slotItem
		else
			slotItem = g1
		end
		g1 = nil
		if slotItem then
			now = equip_slot_holder
			g1 = now.equipSlot
		else
			g1 = slotItem
		end
		if not g1 then
			return
		end
		now = os.clock()
		g1 = cell[4][cell[6]]
		if now < g1 then
			return
		end
		slotItem = equip_slot_holder
		local fighter, b1 = slotItem.fighter
		if fighter then
			g1 = equip_slot_holder
			b1 = g1.fighter()
		else
			b1 = fighter
		end
		local w1, a1 = b1 and b1.EquippedItem
		fighter = up4
		g1 = fighter(w1)
		if g1 == nil or g1 > 0 then
			return
		end
		slotItem = equip_slot_holder
		g1, fighter = slotItem.slotItem(1), equip_slot_holder
		local a2, o1 = fighter.slotItem(2), w1 == g1
		if o1 then
			slotItem = up4
			fighter = slotItem(a2)
			local E5 = fighter and fighter > 0
			if E5 then
				cell[4][cell[6]] = now + 0.5
				local equip_slot_holder_2 = equip_slot_holder
				equip_slot_holder_2.equipSlot(2)
			else
				local E8 = up5
				local M1 = not E8(w1)
				if M1 then
					cell[4][cell[6]] = now + 0.5
					E8 = up6
					E8(b1, w1)
				end
			end
		else
			local E9, M3 = w1 == a2
			if E9 then
				local N1 = up4
				M3 = N1(g1) ~= nil
			else
				M3 = E9
			end
			if M3 then
				cell[4][cell[6]] = now + 0.6
				E9 = equip_slot_holder
				E9.equipSlot(1)
			end
		end
	end
end

-- MODULE[233]  | dump2 match 100%
function Nebula.run_rage_bot(cell, up2, cell_3, up4, invoke, up6)
	return function (n4, g1, l1)
		local now = os.clock()
		local w2, a1 = not g1 and cell[4][cell[6]]
		if w2 then
			local w3, a2 = l1 and 0
			if w3 then
				a2 = w3
			else
				g1 = up2
				a2 = (g1("RageHopMs", 600))
			end
			w3 = a2 > 0 and now - cell_3[4][cell_3[6]] >= a2 / 1000
			local m1, l3 = not w3
			if m1 then
				local w5, a3, a4 = up4
				a4, l3 = invoke, w5(cell[4][cell[6]].Position, n4, invoke())
			else
				l3 = m1
			end
			if l3 then
				return
			end
		end
		g1 = up6
		cell[4][cell[6]], cell_3[4][cell_3[6]] = g1(n4), now
	end
end

-- MODULE[10949]  | dump2 match 100%
function Nebula.run_rage_bot_10949(skip_protected_holder, up2, up3)
	return function (n5, p1)
		if p1:FindFirstChildOfClass("ForceField") then
			return true
		end
		local M2 = skip_protected_holder
		local skipProtected, g1 = M2.skipProtected
		if skipProtected then
			M2 = skip_protected_holder
			g1 = M2.skipProtected(p1)
		else
			g1 = skipProtected
		end
		if g1 then
			return true
		end
		M2 = up2
		p1 = M2[n5]
		if not p1 then
			return false
		end
		skipProtected = up3
		M2 = skipProtected("RageSpawnGrace", 3)
		if M2 <= 0 then
			return false
		end
		return os.clock() - p1 < M2
	end
end

-- MODULE[9077]  | dump2 match 65%
function Nebula.run_rage_bot_9077(get_setting, cell, cell_3, silent_holder, up5, up6, cell_7, get_setting_8, up9, up10, up11, cell_12, cell_13, cell_14, invoke, cell_16, cell_17, cell_18, up19, up20, invoke_21, up22, up23, cell_24, up25, cell_26, invoke_27, invoke_28, get_network_ping_holder, cell_30, invoke_31, up32, up33, no_safe_holder, up35, up36, invoke_37, cell_38, cell_39, cell_40, up41, up42, up43)
	return function (E5)
		E5 = E5 or 0.016
		local I2 = get_setting
		local equipSlot, d1, d2, d3 = not I2("RageOn", false)
		if equipSlot then
			cell[4][cell[6]] = false
			I2 = cell_3[4][cell_3[6]]
			if I2 then
				local silent_holder_2 = silent_holder
				silent_holder_2.rageStop()
			end
			return
		end
		equipSlot = silent_holder
		I2 = equipSlot.keyBound("RageKey")
		if I2 then
			equipSlot = up5
			local N1 = not equipSlot("RageKey")
			if N1 then
				cell[4][cell[6]] = false
				local N2 = cell_3[4][cell_3[6]]
				if N2 then
					local silent_holder_3 = silent_holder
					silent_holder_3.rageStop()
				end
				N2 = up6
				local rageKey = N2.RageKey
				N2 = type(rageKey) == "table" and rageKey.Key or "?"
				cell_7[4][cell_7[6]] = "hold " .. tostring(N2):gsub("^Enum%.KeyCode%.", "") .. " to run"
				return
			end
		end
		equipSlot = silent_holder
		local counterOn, g2 = equipSlot.counterOn
		if counterOn then
			equipSlot = silent_holder
			g2 = equipSlot.counterOn()
		else
			g2 = counterOn
		end
		I2 = nil
		if g2 then
			counterOn = silent_holder
			I2 = counterOn.counterStop
		else
			I2 = g2
		end
		if I2 then
			pcall(silent_holder.counterStop, true)
		end
		local d9, F1 = not cell[4][cell[6]]
		if d9 then
			cell[4][cell[6]] = true
			I2 = get_setting
			g2 = I2("RageAutoEquip", true)
			equipSlot = nil
			if g2 then
				counterOn = silent_holder
				equipSlot = counterOn.equipSlot
			else
				equipSlot = g2
			end
			if equipSlot then
				local silent_holder_4 = silent_holder
				silent_holder_4.equipSlot(get_setting_8("RageWeapon", "Primary") == "Secondary" and 2 or 1)
			end
		end
		equipSlot = up9
		pcall(equipSlot)
		equipSlot = up10
		local c_frame_holder = equipSlot()
		I2 = not c_frame_holder
		if I2 then
			d9 = cell_3[4][cell_3[6]]
			if d9 then
				equipSlot = silent_holder
				equipSlot.rageStop()
			end
			cell_7[4][cell_7[6]] = "no character"
			return
		end
		d9 = up11
		counterOn, I2 = d9(), get_setting
		equipSlot, d9 = I2("RageVoid", true), not counterOn
		local now, a1, a2, a3, a4, a5, a6, a7, a8, a9 = d9 and equipSlot
		if now then
			cell_12[4][cell_12[6]] = nil
			g2 = not cell_3[4][cell_3[6]]
			if g2 then
				cell_13[4][cell_13[6]] = c_frame_holder.CFrame
				cell_3[4][cell_3[6]], cell_14[4][cell_14[6]] = c_frame_holder.Position, 0
				I2 = silent_holder
				I2.rageActive = true
				local invoke_2 = invoke
				invoke_2()
			end
			local a11 = silent_holder
			local silent2 = a11.SILENT
			if silent2 then
				local silent_holder_5, x1, R1 = silent_holder
				x1, R1, silent_holder_5.SILENT.targetPart, silent_holder.SILENT.canShoot, silent_holder.SILENT.currentTarget = silent_holder, silent_holder, nil, false, nil
			end
			cell_16[4][cell_16[6]], cell_17[4][cell_17[6]], cell_18[4][cell_18[6]] = "void", 0, nil
			a11 = up19
			a11()
			silent2 = up20
			pcall(silent2, false)
			cell_7[4][cell_7[6]] = "nobody in range - in the void"
			return
		end
		if d9 then
			cell_16[4][cell_16[6]] = nil
			I2 = cell_3[4][cell_3[6]]
			if I2 then
				cell_12[4][cell_12[6]] = cell_12[4][cell_12[6]] or os.clock()
				g2 = os.clock() - cell_12[4][cell_12[6]] > 0.5
				if g2 then
					now = silent_holder
					now.rageStop()
					cell_7[4][cell_7[6]] = "nobody left"
					return
				end
				local invoke_21_2 = invoke_21
				if not invoke_21_2() then
					pcall(function ()
						c_frame_holder.AssemblyLinearVelocity = Vector3.zero
					end)
				end
				cell_7[4][cell_7[6]] = "holding, nobody in range"
				return
			end
			cell_7[4][cell_7[6]] = "nobody in range"
			return
		end
		cell_12[4][cell_12[6]] = nil
		d9 = not cell_3[4][cell_3[6]]
		if d9 then
			cell_13[4][cell_13[6]] = c_frame_holder.CFrame
			cell_3[4][cell_3[6]], cell_14[4][cell_14[6]] = c_frame_holder.Position, 0
			I2 = silent_holder
			I2.rageActive = true
			g2 = invoke
			g2()
			pcall(function ()
				local silent_holder_6 = silent_holder
				silent_holder_6.Fire.syncRate()
			end)
		end
		g2 = silent_holder
		I2 = g2.SILENT
		if I2 then
			g2 = silent_holder
			g2.SILENT.targetPart = counterOn
			now = silent_holder
			now.SILENT.canShoot = true
			d9 = silent_holder
			local silent, a14 = d9.SILENT, silent_holder
			local getPlayerFromPart, T1 = a14.getPlayerFromPart
			if getPlayerFromPart then
				a14 = silent_holder
				T1 = a14.getPlayerFromPart(counterOn)
			else
				T1 = getPlayerFromPart
			end
			silent.currentTarget = T1 or nil
		end
		I2 = up22
		g2, now = I2()
		d9 = up23
		local p4, a15 = d9() or g2
		if p4 then
			cell_18[4][cell_18[6]], cell_24[4][cell_24[6]] = nil, nil
			I2 = up19
			I2()
			d9 = silent_holder
			local silent3 = d9.SILENT
			if silent3 then
				local silent_holder_7, T2, Z1 = silent_holder
				T2, Z1, silent_holder_7.SILENT.targetPart, silent_holder.SILENT.canShoot, silent_holder.SILENT.currentTarget = silent_holder, silent_holder, nil, false, nil
			end
			cell_16[4][cell_16[6]] = equipSlot and "void" or nil
			silent3 = up20
			pcall(silent3, false)
			silent3 = g2 and ("ahead %d vs %d HP - securing the round"):format(math.floor(g2), math.floor(now)) or "holding a utility"
			cell_7[4][cell_7[6]] = equipSlot and silent3 .. " - in the void" or silent3
			return
		end
		if equipSlot then
			now, g2, I2, p4 = os.clock(), cell_14[4][cell_14[6]], math.rad, get_setting_8
			d9 = table.pack(p4("RageSpinSpeed", 360))
			local o4 = I2(unpack_n(d9))
			cell_14[4][cell_14[6]] = (g2 + o4 * E5) % 6.283185307179586
			o4 = up25
			local T3, invoke_27_2, Z3, i1 = o4(), invoke_27, now - cell_26[4][cell_26[6]] >= invoke_27()
			if Z3 then
				o4 = invoke_28
				local Q1 = o4()
				i1 = Q1
			else
				i1 = Z3
			end
			local Q2 = 0.08
			pcall(function ()
				local get_network_ping_holder_2 = get_network_ping_holder
				Q2 = get_network_ping_holder_2:GetNetworkPing()
			end)
			math.clamp(Q2 * 1.5 + 0.08, 0.12, 0.5)
			local a29
			pcall(function ()
				local Q3 = silent_holder
				local fighter, equippedItem = Q3.fighter
				if fighter then
					Q3 = silent_holder
					equippedItem = Q3.fighter().EquippedItem
				else
					equippedItem = fighter
				end
				a29 = equippedItem
			end)
			local Q3 = false
			pcall(function ()
				Q3 = a29 ~= nil and a29:IsEquipping() == true
			end)
			Z3 = nil
			if Q3 then
				Z3 = Q3
			else
				o4 = silent_holder
				local equipBusy = o4.equipBusy
				if equipBusy then
					local silent_holder_8 = silent_holder
					Z3 = silent_holder_8.equipBusy()
				else
					Z3 = equipBusy
				end
			end
			local M2, Q5 = Z3 or cell_16[4][cell_16[6]] == "attack" and cell_30[4][cell_30[6]] ~= nil and a29 ~= cell_30[4][cell_30[6]], get_setting
			Z3, o4 = Q5("RageKiciaFire", true), invoke_31
			local G2, F3, x2 = o4(), Z3 and not T3
			if F3 then
				o4 = up32
				x2 = (o4())
			else
				x2 = F3
			end
			o4 = x2 or nil
			Q5, F3 = o4 ~= nil and o4 <= G2, get_setting_8
			x2 = F3("RageVoidMode", "Between every shot") == "Between every shot"
			local e1, R3 = Z3 and x2
			if e1 then
				o4 = up33
				local t1, R5 = o4(counterOn, now, E5, T3, M2), (counterOn.Parent and counterOn.Parent.Name or "target"):sub(1, 14)
				local q1, f1 = t1 == "void"
				if q1 then
					local ny1, Ey1 = M2 and "swapping weapon - in the void"
					if ny1 then
						Ey1 = ny1
					else
						F3 = no_safe_holder
						Ey1 = F3.shielded and ("%s has a shield up - waiting in the void"):format(R5)
					end
					ny1 = nil
					if Ey1 then
						ny1 = Ey1
					else
						local no_safe_holder_2 = no_safe_holder
						ny1 = no_safe_holder_2.noSafe and "no safe spot (melee in reach) - waiting in the void"
					end
					if ny1 then
						f1 = ny1
					else
						local ny2, Ey3
						ny2, Ey3, f1 = invoke_27, invoke_31, ("in the void, next shot in %.2fs (arrive %dms)"):format(math.max(0, invoke_27() - (now - cell_26[4][cell_26[6]])), math.floor(invoke_31() * 1000))
					end
				else
					f1 = q1
				end
				q1 = f1 or t1 == "arrive" and ("arriving at %s%s"):format(R5, cell_18[4][cell_18[6]] and "" or " (above)")
				cell_7[4][cell_7[6]] = q1 or ("shooting %s"):format(R5)
				return
			end
			o4 = no_safe_holder
			F3 = o4.phase ~= "void"
			if F3 then
				o4 = up19
				o4()
			end
			F3 = cell_16[4][cell_16[6]] ~= "attack" and (T3 or Q5)
			o4 = F3 and (i1 or Z3) and not M2
			if o4 then
				e1 = up35
				e1(counterOn, true)
			end
			e1, o4 = cell_16[4][cell_16[6]] ~= "attack" and not cell_18[4][cell_18[6]]
			if e1 then
				F3 = up36
				local c2 = F3(counterOn.Parent) ~= nil
				if c2 then
					o4 = c2
				else
					local invoke_37_2 = invoke_37
					o4 = (invoke_37_2())
				end
			else
				o4 = e1
			end
			F3 = cell_16[4][cell_16[6]] ~= "attack" and (T3 or Q5)
			local c4, t2 = F3 and (i1 or Z3) and not M2 and not o4
			if c4 then
				cell_16[4][cell_16[6]], cell_24[4][cell_24[6]], cell_38[4][cell_38[6]], cell_30[4][cell_30[6]], cell_39[4][cell_39[6]], cell_40[4][cell_40[6]] = "attack", counterOn, 0, a29, nil, now
				cell_17[4][cell_17[6]] = now + G2 * 2 + 1
			end
			F3 = cell_16[4][cell_16[6]] == "attack"
			if F3 then
				c4 = up35
				c4(counterOn, false)
				o4 = invoke_37
				e1 = o4()
				if e1 then
					cell_16[4][cell_16[6]], cell_39[4][cell_39[6]], cell_30[4][cell_30[6]] = "void", nil, nil
				end
			end
			c4 = cell_16[4][cell_16[6]] == "attack"
			if c4 then
				cell_24[4][cell_24[6]] = counterOn
				e1 = up20
				pcall(e1, false)
				F3 = cell_38[4][cell_38[6]] >= 1 and now - cell_40[4][cell_40[6]] >= G2
				o4 = F3 and T3
				if o4 then
					if Z3 then
						local a30 = up41
						local o5 = a30(counterOn, now, E5)
						if o5 then
							cell_39[4][cell_39[6]] = now
						end
					elseif i1 then
						cell_26[4][cell_26[6]] = now
						local a31 = up42
						a31(counterOn)
						cell_39[4][cell_39[6]] = now
					end
				end
				local a32 = invoke_27
				local o6 = a32() - (now - cell_26[4][cell_26[6]])
				a32 = x2 and cell_39[4][cell_39[6]] and now - cell_39[4][cell_39[6]] >= G2 and o6 > G2
				if not x2 then
					o6 = cell_39[4][cell_39[6]]
					if o6 then
						cell_17[4][cell_17[6]] = now + 5
					end
				end
				local Z4, c5 = x2 and not T3
				if Z4 then
					c5 = Z4
				else
					o6 = up43
					c5 = (o6())
				end
				o6 = a32 or c5 and not Q5
				Z4 = o6 or M2 or now >= cell_17[4][cell_17[6]]
				if Z4 then
					cell_16[4][cell_16[6]], cell_39[4][cell_39[6]], cell_30[4][cell_30[6]], cell_18[4][cell_18[6]] = "void", nil, nil, nil
					o6 = up20
					pcall(o6, false)
				end
				cell_7[4][cell_7[6]] = ("shooting %s"):format((counterOn.Parent and counterOn.Parent.Name or "target"):sub(1, 14))
			else
				cell_16[4][cell_16[6]] = "void"
				local a33 = up20
				pcall(a33, false)
				local o7, Z5 = M2 and "swapping weapon - in the void"
				if o7 then
					Z5 = o7
				else
					if T3 then
						a33 = nil
						a33, Z5 = invoke_27, ("in the void, next shot in %.2fs"):format(math.max(0, invoke_27() - (now - cell_26[4][cell_26[6]])))
					else
						Z5 = T3
					end
				end
				cell_7[4][cell_7[6]] = Z5 or "reloading - in the void"
			end
			return
		end
		equipSlot = cell_16[4][cell_16[6]]
		p4 = equipSlot
		cell_16[4][cell_16[6]] = nil
		I2 = invoke_21
		g2 = I2()
		if g2 then
			I2 = os.clock()
			equipSlot = nil
			equipSlot, cell_14[4][cell_14[6]] = get_setting_8, (cell_14[4][cell_14[6]] + math.rad(get_setting_8("RageSpinSpeed", 360)) * E5) % 6.283185307179586
			d9 = up25
			now = not d9()
			if now then
				cell_7[4][cell_7[6]] = "reloading - with you on the ground"
				return
			end
			local M3 = cell_24[4][cell_24[6]] ~= counterOn or p4 ~= "attack"
			if M3 then
				cell_40[4][cell_40[6]], cell_38[4][cell_38[6]] = I2, 0
				local a34 = up35
				a34(counterOn, true)
			else
				local a35 = up35
				a35(counterOn, false)
			end
			M3 = invoke_37
			local a36 = M3()
			if a36 then
				cell_7[4][cell_7[6]] = "no safe spot - not attacking"
				return
			end
			cell_16[4][cell_16[6]], cell_24[4][cell_24[6]] = "attack", counterOn
			M3, a36 = cell_38[4][cell_38[6]] >= 1
			if M3 then
				local o8
				o8, a36 = invoke_31, I2 - cell_40[4][cell_40[6]] >= invoke_31()
			else
				a36 = M3
			end
			if a36 then
				M3 = get_setting
				local rage_kicia_fire = M3("RageKiciaFire", true)
				if rage_kicia_fire then
					local m5 = up41
					m5(counterOn, I2, E5)
				else
					local invoke_27_3, m7, a37 = invoke_27, I2 - cell_26[4][cell_26[6]] >= invoke_27()
					if m7 then
						local invoke_28_2 = invoke_28
						a37 = (invoke_28_2())
					else
						a37 = m7
					end
					if a37 then
						cell_26[4][cell_26[6]] = I2
						m7 = up42
						m7(counterOn)
					end
				end
			end
			M3 = nil
			M3, cell_7[4][cell_7[6]] = get_setting_8, ("over %s, %dst up (desync)"):format((counterOn.Parent and counterOn.Parent.Name or "target"):sub(1, 14), math.floor(get_setting_8("RageHeight", 12)))
			return
		end
		g2, I2, d9 = os.clock() - cell_26[4][cell_26[6]], invoke_27, invoke_27()
		equipSlot, now = g2 >= d9
		if equipSlot then
			p4 = invoke_28
			now = (p4())
		else
			now = equipSlot
		end
		g2 = nil
		if now then
			p4 = up25
			g2 = (p4())
		else
			g2 = now
		end
		if g2 then
			cell_26[4][cell_26[6]] = os.clock()
			p4 = up42
			p4(counterOn)
		end
		g2 = up25
		now = not g2()
		if now then
			equipSlot, p4 = pcall, to_u32(d9)
			equipSlot(function ()
				c_frame_holder.CFrame = cell_13[4][cell_13[6]]
				c_frame_holder.AssemblyLinearVelocity = Vector3.zero
			end)
			cell_7[4][cell_7[6]] = "reloading - back on the ground"
			return
		end
		equipSlot = nil
		equipSlot, cell_14[4][cell_14[6]] = get_setting_8, (cell_14[4][cell_14[6]] + math.rad(get_setting_8("RageSpinSpeed", 360)) * E5) % 6.283185307179586
		local get_setting_8_2, n2 = get_setting_8, counterOn.Position + Vector3.new(0, get_setting_8("RageHeight", 12), 0)
		pcall(function ()
			c_frame_holder.CFrame = CFrame.new(n2) * CFrame.Angles(0, cell_14[4][cell_14[6]], 0)
			c_frame_holder.AssemblyLinearVelocity = Vector3.zero
		end)
		p4 = nil
		p4, cell_7[4][cell_7[6]] = get_setting_8, ("over %s, %dst up"):format((counterOn.Parent and counterOn.Parent.Name or "target"):sub(1, 14), math.floor(get_setting_8("RageHeight", 12)))
	end
end

-- MODULE[10388]  | dump2 match 85%
function Nebula.run_rage_camera(cell, invoke, cell_3, cell_4, cell_5, cell_6, cell_7, get_setting, bind_to_render_step_holder, cell_10, up11, is_key_down_holder, up13)
	return function ()
		local K2 = cell[4][cell[6]]
		local Z1
		if K2 then
			Z1 = K2
		else
			local invoke_2 = invoke
			Z1 = (invoke_2())
		end
		if Z1 then
			return
		end
		cell[4][cell[6]] = true
		Z1 = nil
		Z1 = pcall
		Z1(function ()
			local cameraType, cframe = cell_3[4][cell_3[6]].CameraType, cell_3[4][cell_3[6]].CFrame
			cell_4[4][cell_4[6]] = cameraType
			cell_5[4][cell_5[6]] = cframe
			local look_vector = cell_3[4][cell_3[6]].CFrame.LookVector
			local m5 = math.atan2(-look_vector.X, -look_vector.Z)
			cell_6[4][cell_6[6]] = m5
			local m6 = math.asin(math.clamp(look_vector.Y, -1, 1))
			cell_7[4][cell_7[6]] = m6
			look_vector = get_setting
			local rage_hold_view = look_vector("RageHoldView", true)
			if rage_hold_view then
				cell_3[4][cell_3[6]].CameraType = Enum.CameraType.Scriptable
			end
		end)
		local function E5()
			local bind_to_render_step_holder_2 = bind_to_render_step_holder
			bind_to_render_step_holder_2:BindToRenderStep("\000NBRageCamera", Enum.RenderPriority.Camera.Value, function (n1)
				local m6, rageHoldView = cell_10[4][cell_10[6]]
				if m6 then
					local get_setting_2 = get_setting
					rageHoldView = (get_setting_2("RageHoldView", true))
				else
					rageHoldView = m6
				end
				if not rageHoldView then
					return
				end
				n1 = n1 or 0.016
				rageHoldView = up11
				local M6, N1 = rageHoldView("RageCamSens", 30) / 100
				rageHoldView = is_key_down_holder
				m6 = rageHoldView:GetMouseDelta()
				cell_6[4][cell_6[6]] -= m6.X * 0.004 * M6 * 10
				cell_7[4][cell_7[6]] = math.clamp(cell_7[4][cell_7[6]] - m6.Y * 0.004 * M6 * 10, -1.53588974175501, 1.53588974175501)
				local N4, b1 = CFrame.Angles(0, cell_6[4][cell_6[6]], 0) * CFrame.Angles(cell_7[4][cell_7[6]], 0, 0)
				rageHoldView = up13
				m6, M6 = rageHoldView(), is_key_down_holder
				local g1, l1 = if M6:IsKeyDown(Enum.KeyCode.Space) then 1 else 0, is_key_down_holder
				g1 = if l1:IsKeyDown(Enum.KeyCode.LeftControl) then g1 - 1 else g1
				rageHoldView = up11
				l1, M6 = rageHoldView("RageCamSpeed", 40), is_key_down_holder
				l1 = if M6:IsKeyDown(Enum.KeyCode.LeftShift) then l1 * 2.5 else l1
				rageHoldView = m6.Magnitude > 0
				if rageHoldView then
					cell_10[4][cell_10[6]] += N4:VectorToWorldSpace(m6) * l1 * n1
				end
				m6 = g1 ~= 0
				if m6 then
					cell_10[4][cell_10[6]] += Vector3.new(0, g1, 0) * l1 * n1
				end
				cell_3[4][cell_3[6]].CFrame = CFrame.new(cell_10[4][cell_10[6]]) * N4
			end)
		end
		pcall(E5)
	end
end

-- MODULE[6923]  | dump2 match 55%
function Nebula.run_rage_shoot_timer(fired_holder, cell, invoke, get_setting, confirm_holder, confirm_holder_6, hit_check_holder, up8, cell_9, up10, up11, up12, cell_13, cell_14, cell_15, cell_16, get_network_ping_holder, up18, up19, up20, up21)
	return function (parent_holder, i1, Q1, _1, k1)
		local D2 = fired_holder
		local m2 = D2()
		D2 = math.max(0, m2 - (i1 - cell[4][cell[6]]))
		local r3 = invoke
		local clamped = r3()
		local v1, G1 = _1 and D2 or math.max(D2, clamped or math.huge)
		r3, clamped = get_setting, math.clamp(math.floor(get_setting("RageShootFrames", 2)), 1, 5)
		local r5 = confirm_holder
		local N1 = r5()
		r5 = confirm_holder_6
		local confirm = r5.confirm
		if confirm then
			r5 = nil
			if N1 then
				local confirm_holder_6_2 = confirm_holder_6
				r5 = confirm_holder_6_2.confirm.ammo
			else
				r5 = N1
			end
			local U2
			if r5 then
				local confirm_holder_6_3 = confirm_holder_6
				U2 = N1 < confirm_holder_6_3.confirm.ammo
			else
				U2 = r5
			end
			if U2 then
				local confirm_holder_6_4 = confirm_holder_6
				confirm_holder_6_4.confirm = nil
			else
				local U4 = confirm_holder_6
				local L2 = i1 > U4.confirm.deadline
				if L2 then
					U4 = confirm_holder_6
					cell[4][cell[6]] = i1 - m2
					U4.confirm = nil
				end
			end
		end
		confirm = confirm_holder_6
		r5 = confirm.hitCheck
		if r5 then
			local U5, L3 = r5.hum.Parent and r5.hum.Health < r5.hp
			if U5 then
				confirm = hit_check_holder
				confirm(true)
				local confirm_holder_6_5 = confirm_holder_6
				confirm_holder_6_5.hitCheck = nil
			else
				local U7 = i1 > r5.deadline
				if U7 then
					local U8 = hit_check_holder
					U8(false)
					U8 = confirm_holder_6
					U8.hitCheck = nil
				end
			end
		end
		confirm = up8
		local l2, b1 = confirm(), confirm_holder_6
		local U9, L4 = b1.phase ~= "void" and k1
		if U9 then
			confirm = confirm_holder_6
			confirm.phase = "void"
			cell_9[4][cell_9[6]] = nil
		end
		r5 = confirm_holder_6
		local L5, e1, e2, e3, e4, e5, e6 = r5.phase == "void"
		if L5 then
			confirm, b1 = not k1
			if confirm then
				U9 = confirm_holder_6
				b1 = i1 >= U9.nextAt
			else
				b1 = confirm
			end
			r5 = b1 and v1 <= l2
			if r5 then
				local e7 = up10
				e7(parent_holder, true)
				local t1, y1 = not cell_9[4][cell_9[6]]
				if t1 then
					e7 = up11
					y1 = e7(parent_holder.Parent) ~= nil
				else
					y1 = t1
				end
				e7 = nil
				if y1 then
					e7 = y1
				else
					t1 = up12
					e7 = (t1())
				end
				if e7 then
					local confirm_holder_6_6, confirm_holder_6_7 = confirm_holder_6, confirm_holder_6
					cell_13[4][cell_13[6]], confirm_holder_6_6.shielded, confirm_holder_6_7.noSafe = "void", y1, not y1
				else
					local confirm_holder_6_8, confirm_holder_6_9, confirm_holder_6_10 = confirm_holder_6, confirm_holder_6, confirm_holder_6
					confirm_holder_6_8.phase = "arrive"
					confirm_holder_6_9.shielded = false
					confirm_holder_6_10.noSafe = false
					cell_13[4][cell_13[6]], cell_14[4][cell_14[6]], cell_15[4][cell_15[6]], cell_16[4][cell_16[6]] = "attack", parent_holder, 0, i1
				end
			else
				cell_13[4][cell_13[6]] = "void"
			end
		end
		b1 = confirm_holder_6
		confirm = b1.phase == "arrive"
		if confirm then
			cell_14[4][cell_14[6]] = parent_holder
			U9 = up10
			U9(parent_holder, false, true)
			L5 = up12
			v1 = L5()
			if v1 then
				b1, r5 = confirm_holder_6, confirm_holder_6
				b1.phase = "void"
				cell_13[4][cell_13[6]] = "void"
				r5.noSafe = true
			end
		end
		r5 = confirm_holder_6
		confirm = r5.phase == "arrive"
		if confirm then
			b1 = (clamped - 1) * (Q1 or 0.016)
			k1 = cell_15[4][cell_15[6]] >= 1 and i1 - cell_16[4][cell_16[6]] >= l2 and _1 and D2 <= b1
			if k1 then
				local o3 = confirm_holder_6
				L5 = to_u32(m2)
				U9 = confirm_holder_6
				o3.phase = "fire"
				U9.fired = 0
				cell[4][cell[6]] = i1
				local n1 = 0.08
				pcall(function ()
					local get_network_ping_holder_2 = get_network_ping_holder
					n1 = get_network_ping_holder_2:GetNetworkPing()
				end)
				r5 = confirm_holder_6
				r5.confirm = {ammo = N1, deadline = i1 + n1 * 2 + 0.2}
				o3 = parent_holder.Parent and parent_holder.Parent:FindFirstChildOfClass("Humanoid")
				v1 = o3 and o3.Health > 0
				if v1 then
					local confirm_holder_6_11 = confirm_holder_6
					confirm_holder_6_11.hitCheck = {hum = o3, hp = o3.Health, deadline = i1 + n1 * 2 + 0.25}
				end
			else
				local n2 = i1 - cell_16[4][cell_16[6]] > l2 + 0.08
				if n2 then
					local n3 = confirm_holder_6
					n3.phase = "void"
					cell_9[4][cell_9[6]], cell_13[4][cell_13[6]] = nil, "void"
					n3 = confirm_holder_6
					n3.nextAt = i1 + 0.1
				end
			end
		end
		b1 = confirm_holder_6
		k1 = b1.phase == "fire"
		if k1 then
			cell_14[4][cell_14[6]] = parent_holder
			l2 = up18
			l2(parent_holder)
			b1 = confirm_holder_6
			b1.fired = b1.fired + 1
			D2 = confirm_holder_6
			m2 = D2.fired >= clamped
			if m2 then
				Q1, _1 = confirm_holder_6, confirm_holder_6
				Q1.phase = "linger"
				_1.lingered = 0
			end
		else
			L5 = confirm_holder_6
			confirm = L5.phase == "linger"
			if confirm then
				v1 = confirm_holder_6
				v1.lingered = v1.lingered + 1
				N1 = confirm_holder_6
				U9, r5 = get_setting, N1.lingered >= get_setting("RageLinger", 1)
				if r5 then
					local n5 = confirm_holder_6
					n5.phase = "void"
					cell_9[4][cell_9[6]], cell_13[4][cell_13[6]] = nil, "void"
					n5 = up19
					local rage_jitter = n5("RageJitter", true)
					n5 = nil
					if rage_jitter then
						local get_setting_2 = get_setting
						n5 = get_setting_2("RageJitterMs", 40) / 1000
					else
						n5 = rage_jitter
					end
					local confirm_holder_6_12, s2 = confirm_holder_6
					rage_jitter = up20
					confirm_holder_6_12.nextAt = i1 + rage_jitter:NextNumber(0, n5 or 0)
				end
			end
		end
		confirm = up21
		pcall(confirm, false)
		clamped = confirm_holder_6
		return clamped.phase
	end
end


-- ======================================================================
-- Counter bots
-- ======================================================================

-- MODULE[11397]  | dump2 match 89%
function Nebula.apply_counter_bot(get_setting, is_enemy_holder, up3, up4, up5)
	return function (n4)
		local N2 = get_setting
		local ctr_team_check, l1 = N2("CtrTeamCheck", true), get_setting
		local ctr_dead_check, list, list_2, ipairs_ref, o1 = l1("CtrDeadCheck", true), {}, {}, ipairs
		N2 = is_enemy_holder
		local playerList, T1 = N2.playerList or {}, 0
		for key, value in ipairs_ref(playerList) do
			N2 = up3
			l1, key = value ~= N2
			if l1 then
				local is_enemy_holder_2 = is_enemy_holder
				key = is_enemy_holder_2.isEnemy(value, ctr_team_check)
			else
				key = l1
			end
			local s2
			if key then
				local is_enemy_holder_3 = is_enemy_holder
				s2 = is_enemy_holder_3.isAlive(value, ctr_dead_check)
			else
				s2 = key
			end
			if s2 then
				key = value.Character
				local E2, s3 = key and (key:FindFirstChild("HumanoidRootPart"))
				if E2 then
					local N5 = up4
					s3 = not N5(E2.Position)
				else
					s3 = E2
				end
				E2 = nil
				if s3 then
					local p1 = is_enemy_holder
					local skipProtected, g2 = p1.skipProtected
					if skipProtected then
						p1 = is_enemy_holder
						g2 = p1.skipProtected(key)
					else
						g2 = skipProtected
					end
					E2 = not g2
				else
					E2 = s3
				end
				if E2 then
					T1 += 1
					s3 = up5
					local E4 = s3(value, n4)
					if E4 == "Legit" then
						list[#list + 1] = value
					elseif E4 == "RAGEBOT" then
						list_2[#list_2 + 1] = value
					end
				end
			end
		end
		return list, list_2, T1
	end
end

-- MODULE[11808]  | dump2 match 100%
function Nebula.apply_counter_bot_11808(get_setting)
	return function (cell)
		local count = #cell
		if count == 0 then
			return nil, 0
		end
		local get_setting_2, floored = get_setting, math.floor(get_setting("CtrMaxLegits", 1))
		if count > floored then
			return nil, count
		end
		if count == 1 then
			return cell[1], count
		end
		floored = get_setting
		local ctr_priority = floored("CtrPriority", "Lowest health")
		if ctr_priority == "Random" then
			return cell[math.random(1, count)], count
		end
		if ctr_priority == "A to Z" or ctr_priority == "Z to A" then
			local p1, M1 = ctr_priority == "A to Z", cell[1]
			for index = 2, count, 1 do
				local g1, l1 = cell[index].Name:lower(), M1.Name:lower()
				M1 = if p1 and g1 < l1 or not p1 and g1 > l1 then cell[index] else M1
			end
			return M1, count
		end
		floored, ctr_priority = math.huge
		for index_2 = 1, count, 1 do
			local M2 = cell[index_2].Character and cell[index_2].Character:FindFirstChildOfClass("Humanoid")
			local N1 = M2 and M2.Health or math.huge
			if N1 < floored then
				floored, ctr_priority = N1, cell[index_2]
			end
		end
		return ctr_priority or cell[1], count
	end
end

-- MODULE[1404]  | dump2 match 100%
function Nebula.apply_counter_bot_1404(get_setting, cell, last_holder, up4)
	return function (n5)
		local get_setting_2, random, N1 = get_setting, n5 - Vector3.new(0, get_setting("CtrKiciaDepth", 6), 0)
		local E1 = cell[4][cell[6]]
		if E1 ~= "Solix counter" then
			return random
		end
		E1 = last_holder
		local m2 = E1.spawn ~= n5
		if m2 then
			E1 = up4
			E1(n5)
		end
		m2 = last_holder
		n5 = #m2.list
		if n5 == 0 then
			return random
		end
		random, E1, m2 = math.random(1, n5), n5 > 1
		if E1 then
			local last_holder_2 = last_holder
			m2 = random == last_holder_2.last
		else
			m2 = E1
		end
		random = if m2 then random % n5 + 1 else random
		n5 = last_holder
		n5.last = random
		m2 = last_holder
		return m2.list[random]
	end
end

-- MODULE[1617]  | dump2 match 91%
function Nebula.apply_counter_bot_kicia(list_holder, rage_spot_safe_holder, up3)
	return function (E6)
		local M2, N1 = list_holder, list_holder
		M2.spawn = E6
		N1.list = {}
		M2 = rage_spot_safe_holder
		local rageBlockers, l1 = M2.rageBlockers
		if rageBlockers then
			M2 = rage_spot_safe_holder
			l1 = M2.rageBlockers()
		else
			l1 = rageBlockers
		end
		local b1 = l1 and l1.params
		if not b1 then
			return
		end
		N1 = up3
		rageBlockers, l1 = N1("CtrKiciaDepth", 6), up3
		N1, M2 = l1("CtrKiciaRadius", 30), Random.new()
		for index = 1, 60, 1 do
			local w2, a1 = bit32.bxor(378441126, 0), list_holder
			if #a1.list >= 16 then
				break
			end
			l1, a1, index = M2:NextNumber(0, 6.283185307179586), M2:NextNumber(4, math.max(N1, 5)), Vector3.new
			local M3, sin = math.cos(l1) * a1, w2
			w2 = to_u32(mul32(1734185474, sin) + mul32(1734185474, 215671407) + (mul32(826596348, (bit32.bor(215671407, sin))) + mul32(1734185475, (bit32.bxor(sin, 215671407)))))
			sin = math.sin
			w2 = bit32.bxor(w2, 199697196)
			local n1 = E6 + index(M3, 8, sin(l1) * a1)
			M3, sin = pcall(function ()
				local workspace_ref, vec3 = workspace, Vector3.new(0, -30, 0)
				return workspace_ref:Raycast(n1, vec3, b1)
			end)
			a1 = M3 and sin and sin.Normal.Y > 0.7
			if a1 then
				index, M3 = sin.Position - Vector3.new(0, rageBlockers, 0), rage_spot_safe_holder
				local n2, E7 = not M3.rageSpotSafe
				if n2 then
					E7 = n2
				else
					local rage_spot_safe_holder_2 = rage_spot_safe_holder
					E7 = rage_spot_safe_holder_2.rageSpotSafe(index)
				end
				if E7 then
					local list_holder_2, E8 = list_holder
					E8, list_holder_2.list[#list_holder.list + 1] = list_holder, index
				end
			end
		end
	end
end

-- MODULE[8762]  | dump2 match 100%
function Nebula.apply_counter_bot_kicia_8762(get_setting)
	return function ()
		local get_setting_2, n6, get_setting_3 = get_setting, math.max(get_setting("CtrKiciaCycleMs", 50), 5) / 1000, get_setting
		return n6, math.min(get_setting_3("CtrKiciaFlyMs", 25) / 1000, n6 * 0.95)
	end
end

-- MODULE[2900]  | dump2 match 96%
function Nebula.build_counter_marker(hl_holder, up2, up3, up4, bb_holder, find_first_child_of_class_holder, cell)
	return function ()
		local n7 = hl_holder
		local adornee = n7()
		n7 = up2
		local adornee_2 = n7()
		local textLabel, b1 = adornee_2 and adornee
		if textLabel then
			n7 = up3
			b1 = (n7("CtrMarker", true))
		else
			b1 = textLabel
		end
		n7 = not b1
		if n7 then
			textLabel = up4
			textLabel()
			return
		end
		n7 = bb_holder
		b1, textLabel = not n7.hl
		if b1 then
			textLabel = b1
		else
			n7 = bb_holder
			textLabel = not n7.hl.Parent
		end
		if textLabel then
			b1 = Instance.new("Highlight")
			b1.Name = "\000"
			b1.FillColor = Color3.fromRGB(150, 60, 255)
			b1.FillTransparency = 0.45
			b1.OutlineColor = Color3.new(1, 1, 1)
			b1.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			b1.Parent = workspace.CurrentCamera
			n7 = bb_holder
			n7.hl = b1
		end
		n7 = bb_holder
		textLabel, b1 = not n7.bb
		if textLabel then
			b1 = textLabel
		else
			n7 = bb_holder
			b1 = not n7.bb.Parent
		end
		if b1 then
			n7 = Instance.new("BillboardGui")
			n7.Name = "\000"
			n7.AlwaysOnTop = true
			n7.LightInfluence = 0
			n7.ResetOnSpawn = false
			n7.Size = UDim2.fromOffset(160, 36)
			n7.StudsOffset = Vector3.new(0, 4, 0)
			textLabel = Instance.new("TextLabel")
			textLabel.BackgroundTransparency = 1
			textLabel.Size = UDim2.fromScale(1, 1)
			textLabel.Font = Enum.Font.GothamBold
			textLabel.TextSize = 15
			textLabel.TextColor3 = Color3.fromRGB(235, 215, 255)
			textLabel.TextStrokeTransparency = 0
			textLabel.Parent = n7
			local find_first_child_of_class_holder_2 = find_first_child_of_class_holder
			n7.Parent = find_first_child_of_class_holder_2:FindFirstChildOfClass("PlayerGui")
			local bb_holder_2, bb_holder_3 = bb_holder, bb_holder
			bb_holder_2.bb = n7
			bb_holder_3.txt = textLabel
		end
		b1 = bb_holder
		n7 = b1.hl.Adornee ~= adornee
		if n7 then
			b1 = bb_holder
			b1.hl.Adornee = adornee
		end
		textLabel = bb_holder
		b1 = textLabel.bb.Adornee ~= adornee_2
		if b1 then
			n7 = bb_holder
			n7.bb.Adornee = adornee_2
		end
		n7, textLabel = bb_holder
		textLabel, n7.hl.Enabled, bb_holder.bb.Enabled = bb_holder, true, true
		b1, textLabel = (cell[4][cell[6]].CFrame.Position - adornee_2.Position).Magnitude, bb_holder
		n7, adornee_2 = textLabel.txt, b1 < 10000 and ("YOU  %d"):format(b1) or b1 < 1000000 and ("YOU  %.1fk"):format(b1 / 1000)
		n7.Text = adornee_2 or ("YOU  %.1fM"):format(b1 / 1000000)
	end
end

-- MODULE[5391]  | dump2 match 94%
function Nebula.run_counter_bot(cell, get_setting, visible_holder, visible_holder_4, visible_holder_5, cell_6, cell_7, cell_8, cell_9, cell_10)
	return function ()
		local n7, a1 = cell[4][cell[6]]
		if n7 then
			local get_setting_2 = get_setting
			a1 = (get_setting_2("CtrHud", true))
		else
			a1 = n7
		end
		local E4, m1, m2, m3 = not a1
		if E4 then
			local visible_holder_2, visible_holder_4_2, visible_holder_5_2 = visible_holder, visible_holder_4, visible_holder_5
			visible_holder_2.Visible = false
			visible_holder_4_2.Visible = false
			visible_holder_5_2.Visible = false
			return
		end
		a1 = os.clock()
		E4 = a1 * 1.5 % 4
		local color, o2, T2 = if E4 < 1 then Color3.fromRGB(140, 0, 255):Lerp(Color3.fromRGB(0, 120, 255), E4) else if E4 < 2 then Color3.fromRGB(0, 120, 255):Lerp(Color3.fromRGB(255, 255, 255), E4 - 1) else if E4 < 3 then Color3.fromRGB(255, 255, 255):Lerp(Color3.fromRGB(15, 15, 15), E4 - 2) else Color3.fromRGB(15, 15, 15):Lerp(Color3.fromRGB(140, 0, 255), E4 - 3), visible_holder
		n7 = cell_6[4][cell_6[6]] == "Kicia counter" and "KICIA" or cell_6[4][cell_6[6]] == "Solix counter" and "SOLIX"
		o2.Text = ("NEBULA COUNTER [%s]"):format(n7 or "UE")
		local N1, T3 = visible_holder
		N1.Position = Vector2.new(cell_7[4][cell_7[6]].ViewportSize.X / 2, 125)
		N1 = visible_holder
		N1.Color = color
		o2 = visible_holder
		o2.Visible = true
		n7 = cell_8[4][cell_8[6]]
		o2 = n7 and n7.Parent ~= nil
		if o2 then
			local s2, l1, l2 = visible_holder_4
			s2.Text = ("Target: %s  |  %s  |  Enemies: %d"):format(tostring(n7.DisplayName or n7.Name), cell_9[4][cell_9[6]], cell_10[4][cell_10[6]])
			s2 = visible_holder_4
			s2.Color = cell_9[4][cell_9[6]] == "Legit" and Color3.new(0.2, 1, 0.2) or Color3.new(1, 0.35, 0.35)
			E4 = visible_holder_4
			E4.Position = Vector2.new(cell_7[4][cell_7[6]].ViewportSize.X / 2, cell_7[4][cell_7[6]].ViewportSize.Y - 150)
			N1 = visible_holder_4
			N1.Visible = true
		else
			local visible_holder_4_3 = visible_holder_4
			visible_holder_4_3.Visible = false
		end
		if n7 then
			o2 = visible_holder_5
			o2.Text = ("attempt to hit %s"):format(tostring(n7.DisplayName or n7.Name))
		else
			E4 = visible_holder_5
			E4.Text = "counter" .. ("."):rep(math.floor(a1 * 2.5 % 3) + 1)
		end
		E4 = visible_holder_5
		E4.Color = color
		E4 = visible_holder_5
		E4.Position = Vector2.new(cell_7[4][cell_7[6]].ViewportSize.X / 2, cell_7[4][cell_7[6]].ViewportSize.Y - 120)
		a1 = visible_holder_5
		a1.Visible = true
	end
end

-- MODULE[1038]  | dump2 match 48%
function Nebula.run_counter_bot_kicia(cell, cell_2, up3, stop_holder, up5, get_setting, up7)
	return function (n4)
		local now = cell[4][cell[6]] and (cell_2[4][cell_2[6]] == "Kicia counter" or cell_2[4][cell_2[6]] == "Solix counter")
		if not now then
			return
		end
		now = up3
		local c_frame_holder = now()
		if not c_frame_holder then
			return
		end
		now = os.clock()
		local m2 = stop_holder
		local s1, b1 = now - m2.t0
		m2 = up5
		local M1, b2 = m2()
		local w1, a1 = s1 % M1 < b2, stop_holder
		local floored, T1 = now >= a1.boostAt
		if floored then
			if w1 then
				b2, a1, m2 = stop_holder, stop_holder
				m2, b2.fly = get_setting, a1.fly + Vector3.new(0, get_setting("CtrKiciaBoost", 100000), 0)
			end
			local stop_holder_2, get_setting_2 = stop_holder, get_setting
			stop_holder_2.boostAt = now + get_setting_2("CtrKiciaBoostMs", 600) / 1000
		end
		a1 = not w1
		if a1 then
			floored, m2 = math.floor(s1 / M1), stop_holder
			now, w1 = floored ~= m2.stopIdx
			if now then
				w1 = now
			else
				b2 = stop_holder
				w1 = not b2.stop
			end
			if w1 then
				local stop_holder_3, stop_holder_4, l4 = stop_holder, stop_holder
				local l5, stop_holder_5 = up7, stop_holder
				stop_holder_3.stopIdx, stop_holder_4.stop = floored, l5(stop_holder_5.spawn)
			end
			local m4
			m4, c_frame_holder.CFrame = stop_holder, CFrame.new(stop_holder.stop) * CFrame.Angles(1.5707963267948966, 0, 0)
		else
			local get_setting_3, get_setting_4, m7, stop_holder_6, g1, l6 = get_setting, get_setting, math.cos(s1 * get_setting("CtrKiciaZigFreq", 8)) * get_setting("CtrKiciaZigAmp", 400) * n4, stop_holder, stop_holder
			l6, stop_holder_6.fly = get_setting, g1.fly + Vector3.new(m7, get_setting("CtrKiciaFlySpeed", 15000) * n4, 0)
			g1 = nil
			g1, c_frame_holder.CFrame = stop_holder, CFrame.new(stop_holder.fly) * CFrame.Angles(-1.5707963267948966, 0, 0)
		end
		c_frame_holder.AssemblyLinearVelocity = Vector3.zero
	end
end

-- MODULE[13723]  | dump2 match 93%
function Nebula.run_counter_bot_melee(get_setting, up2, cell, up4, up5)
	return function (equipSlot)
		local l2 = get_setting
		local ctr_melee = l2("CtrMelee", true)
		if not ctr_melee then
			return
		end
		l2 = up2
		local isEquipped, g3 = l2("CtrMeleeEvery", 30) / 100
		l2 = equipSlot - cell[4][cell[6]]
		if l2 < isEquipped then
			return
		end
		cell[4][cell[6]] = equipSlot
		l2 = up4
		equipSlot, isEquipped = l2.equipSlot
		if equipSlot then
			ctr_melee = up4
			isEquipped = ctr_melee.isEquipped
		else
			isEquipped = equipSlot
		end
		if isEquipped then
			equipSlot = up4
			ctr_melee = not equipSlot.isEquipped(3)
			if ctr_melee then
				l2 = up4
				l2.equipSlot(3)
			end
			return
		end
		l2 = up5
		if l2.Toggled then
			return
		end
		task.spawn(function ()
			local m2
			m2 = pcall
			m2(function ()
				if type(keypress) == "function" and type(keyrelease) == "function" then
					keypress(51)
					task.wait(0.05)
					keyrelease(51)
				else
					local virtual_input, enum_key_code, game_ref = game:GetService("VirtualInputManager"), Enum.KeyCode, game
					virtual_input:SendKeyEvent(true, enum_key_code.Three, false, game_ref)
					task.wait(0.05)
					game_ref, enum_key_code = Enum.KeyCode, game
					virtual_input:SendKeyEvent(false, game_ref.Three, false, enum_key_code)
				end
			end)
		end)
	end
end

-- MODULE[456]  | dump2 match 90%
function Nebula.run_counter_bot_positioning(invoke, up2, up3, get_setting, cell, cell_6, cell_7, cell_8, up9, up10, cell_11, cell_12, cell_13, cell_14, cell_15)
	return function (E6, u1, character_holder, W1)
		local C2 = invoke
		local position_holder = C2()
		C2 = up2
		local s1 = C2()
		local c2 = s1 and (s1:FindFirstChildOfClass("Humanoid"))
		if not (position_holder and c2) then
			return
		end
		C2 = up3
		C2(s1)
		pcall(function ()
			c2.PlatformStand = true
			c2.WalkSpeed = 0
		end)
		if character_holder then
			local p3 = character_holder.Character and character_holder.Character:FindFirstChild("HumanoidRootPart")
			if p3 then
				C2 = nil
				if W1 then
					s1 = get_setting
					C2 = s1("CtrLegitStay", 35) / 100
				else
					C2 = W1
				end
				local c3
				if C2 then
					c3 = C2
				else
					local get_setting_2 = get_setting
					c3 = get_setting_2("CtrBotStay", 35) / 100
				end
				local A3
				if W1 then
					local get_setting_3 = get_setting
					A3 = get_setting_3("CtrLegitGap", 50) / 100
				else
					A3 = W1
				end
				local P2
				if A3 then
					P2 = A3
				else
					local get_setting_4 = get_setting
					P2 = get_setting_4("CtrBotGap", 50) / 100
				end
				A3 = nil
				if W1 then
					local get_setting_5 = get_setting
					A3 = (get_setting_5("CtrLegitLead", 6))
				else
					A3 = W1
				end
				local ctrBotLead
				if A3 then
					ctrBotLead = A3
				else
					local get_setting_6 = get_setting
					ctrBotLead = (get_setting_6("CtrBotLead", 6))
				end
				local Q2, _1, _2, k1, k2, k3
				if W1 then
					Q2 = cell_6[4][cell_6[6]]
					_2 = cell[4][cell[6]]
				else
					Q2 = cell_8[4][cell_8[6]]
					_2 = cell_7[4][cell_7[6]]
				end
				A3 = not _2
				if A3 then
					if E6 - Q2 >= P2 then
						_2, Q2 = true, E6
					end
				else
					local k4 = E6 - Q2 >= c3
					if k4 then
						pcall(function ()
							local k6 = up9
							k6(position_holder)
						end)
						_2, Q2 = false, E6
					end
				end
				if W1 then
					cell[4][cell[6]], cell_6[4][cell_6[6]] = _2, Q2
				else
					cell_7[4][cell_7[6]], cell_8[4][cell_8[6]] = _2, Q2
				end
				if _2 then
					local position = p3.Position
					A3 = p3.AssemblyLinearVelocity
					if A3.Magnitude > 0.5 then
						position += A3.Unit * ctrBotLead
					end
					c3 = up10
					P2 = c3(position)
					if P2 then
						pcall(function ()
							local g3 = up9
							g3(position_holder)
						end)
						cell_11[4][cell_11[6]] = "target went under the map"
						return
					end
					pcall(function ()
						position_holder.CFrame = CFrame.new(position + Vector3.new(0, 0, 1), position + p3.CFrame.LookVector) * CFrame.Angles(-1.5707963267948966, 0, 0)
						position_holder.AssemblyLinearVelocity = Vector3.zero
					end)
					cell_11[4][cell_11[6]] = ("on %s"):format(character_holder.Name:sub(1, 14))
					return
				end
				pcall(function ()
					local p5 = up9
					p5(position_holder)
				end)
				cell_11[4][cell_11[6]] = ("waiting on %s"):format(character_holder.Name:sub(1, 14))
				return
			end
		end
		local p5, N2 = E6 - cell_12[4][cell_12[6]]
		local N3, g2 = cell_13[4][cell_13[6]] == 1
		if N3 then
			W1 = p5 >= 15
			if W1 then
				cell_13[4][cell_13[6]], cell_12[4][cell_12[6]] = 2, E6
			else
				C2 = nil
				C2 = pcall
				C2(function ()
					local p7
					p7, position_holder.AssemblyLinearVelocity = get_setting, Vector3.new(0, get_setting("CtrVoidSpeed", 3000), 0)
				end)
				s1 = E6 - cell_14[4][cell_14[6]] >= 10
				if s1 then
					cell_14[4][cell_14[6]] = E6
					pcall(function ()
						position_holder.CFrame = CFrame.new(position_holder.Position + Vector3.new(math.random(-2500, 2500), math.random(500, 1200), math.random(-2500, 2500))) * CFrame.Angles(-1.5707963267948966, 0, 0)
					end)
				end
			end
		else
			local p7, M1, M2 = position_holder.Position.Y - 1000
			if character_holder then
				local cell_15_2 = cell_15
				M2 = cell_15_2[character_holder]
			else
				M2 = character_holder
			end
			local centre
			if M2 then
				local cell_15_3 = cell_15
				centre = cell_15_3[character_holder].centre
			else
				centre = M2
			end
			if centre then
				M2 = cell_15
				p7 = M2[character_holder].centre.Y
			end
			local y, N6 = position_holder.Position.Y
			N6 = pcall
			N6(function ()
				position_holder.CFrame = CFrame.new(position_holder.Position.X, y - (y - p7) * 0.5, position_holder.Position.Z) * CFrame.Angles(-1.5707963267948966, 0, 0)
			end)
			cell_13[4][cell_13[6]], cell_12[4][cell_12[6]], cell_14[4][cell_14[6]] = 1, E6, E6
		end
		cell_11[4][cell_11[6]] = "in the void"
	end
end

-- MODULE[2672]  | dump2 match 49%
function Nebula.run_counter_bot_status(cell, get_setting, ui_holder, cell_4, up5, cell_6, get_setting_7, cell_8, up9, cell_10, cell_11, cell_12, cell_13, cell_14, cell_15, up16, up17, invoke, up19, up20, up21, up22, up23, up24, cell_25, cell_26, up27, cell_28, cell_29, up30, up31)
	return function (E5)
		local e2 = cell[4][cell[6]]
		if e2 then
			pcall(cell[4][cell[6]])
		end
		local now = os.clock()
		e2 = get_setting
		local ctr_on = e2("CtrOn", false)
		e2 = ui_holder
		local rageActive, V1 = e2.rageActive
		if rageActive then
			V1 = rageActive
		else
			e2 = ui_holder
			local rageWanted = e2.rageWanted
			if rageWanted then
				local ui_holder_2 = ui_holder
				V1 = ui_holder_2.rageWanted()
			else
				V1 = rageWanted
			end
		end
		local X2, S2, S3, S4 = ctr_on and V1
		if X2 then
			rageActive = cell_4[4][cell_4[6]]
			if rageActive then
				e2 = up5
				e2(true)
			end
			cell_6[4][cell_6[6]] = "paused - ragebot is on"
			local ui_holder_3 = ui_holder
			ui_holder_3.say(ui_holder.ui.CounterStatus, cell_6[4][cell_6[6]])
			return
		end
		X2 = not ctr_on
		if X2 then
			ctr_on = cell_4[4][cell_4[6]]
			if ctr_on then
				rageActive = up5
				rageActive()
			end
			e2 = ui_holder
			e2.say(ui_holder.ui.CounterStatus, "off")
			return
		end
		ctr_on = get_setting_7
		e2 = ctr_on("CtrMode", "ue counter")
		ctr_on = cell_4[4][cell_4[6]] and cell_8[4][cell_8[6]] and e2 ~= cell_8[4][cell_8[6]]
		if ctr_on then
			cell_6[4][cell_6[6]] = ("restart to switch to %s"):format(e2)
			X2 = ui_holder
			X2.say(ui_holder.ui.CounterStatus, cell_6[4][cell_6[6]])
			e2 = cell_8[4][cell_8[6]]
		end
		rageActive = up9
		local c_frame_holder = rageActive()
		ctr_on = not c_frame_holder
		if ctr_on then
			X2 = ui_holder
			X2.say(ui_holder.ui.CounterStatus, "no character")
			return
		end
		local counterStatus, S6 = not cell_4[4][cell_4[6]]
		if counterStatus then
			cell_4[4][cell_4[6]], cell_8[4][cell_8[6]], cell_10[4][cell_10[6]] = true, e2, now
			local c_frame = c_frame_holder.CFrame
			cell_11[4][cell_11[6]] = c_frame
			local c_frame_2, o1, now_2, now_3 = c_frame_holder.CFrame, 1, now, now
			cell_12[4][cell_12[6]] = c_frame_2
			cell_13[4][cell_13[6]] = o1
			cell_14[4][cell_14[6]] = now_2
			cell_15[4][cell_15[6]] = now_3
			rageActive = cell_8[4][cell_8[6]] == "Kicia counter" or cell_8[4][cell_8[6]] == "Solix counter"
			if rageActive then
				ctr_on = up16
				ctr_on(c_frame_holder, now)
			end
			X2 = up17
			X2()
			local M6 = invoke
			M6()
			M6 = cell_8[4][cell_8[6]] == "ue counter"
			if M6 then
				local o2
				o2 = pcall
				o2(function ()
					local M9 = up19
					M9(c_frame_holder)
				end)
			end
		end
		rageActive = not V1
		if rageActive then
			counterStatus = up20
			ctr_on = counterStatus.running
			if ctr_on then
				e2 = up21
				pcall(e2)
			end
			X2 = up22
			pcall(X2, now)
		end
		V1 = cell_8[4][cell_8[6]] == "Kicia counter" or cell_8[4][cell_8[6]] == "Solix counter"
		if V1 then
			ctr_on = up23
			pcall(ctr_on)
		else
			rageActive = up24
			e2, X2, counterStatus = rageActive(now)
			local N6 = get_setting_7
			local ctr_legit_delay = N6("CtrLegitDelay", 3)
			N6 = math.max(cell_10[4][cell_10[6]], cell_25[4][cell_25[6]])
			local a1, T2, z1 = ctr_legit_delay <= 0 or now - N6 >= ctr_legit_delay, counterStatus
			cell_26[4][cell_26[6]] = T2
			local T3, ctrBots = false, get_setting
			local Z1 = ctrBots("CtrLegits", true) and a1
			if Z1 then
				ctrBots = up27
				local u2, W1 = ctrBots(e2)
				if u2 then
					z1, T3 = u2, true
				else
					local get_setting_7_2, u4 = get_setting_7, W1 > math.floor(get_setting_7("CtrMaxLegits", 1))
					if u4 then
						cell_6[4][cell_6[6]] = ("%d legits, over the cap"):format(W1)
					end
				end
			end
			Z1, ctrBots = not z1
			if Z1 then
				local get_setting_2 = get_setting
				ctrBots = (get_setting_2("CtrBots", true))
			else
				ctrBots = Z1
			end
			if ctrBots and #X2 > 0 then
				z1, T3 = X2[1], false
			end
			local s1 = z1
			cell_28[4][cell_28[6]] = s1
			ctrBots = z1 and (T3 and "Legit" or "RAGEBOT")
			local s2 = ctrBots or "waiting"
			cell_29[4][cell_29[6]] = s2
			ctrBots, Z1 = pcall, to_u32(counterStatus)
			ctrBots(function ()
				local n2 = up30
				n2(now, E5, z1, T3)
			end)
			ctrBots = not a1 and cell_6[4][cell_6[6]] == "in the void"
			if ctrBots then
				cell_6[4][cell_6[6]] = ("legits arm in %.1fs"):format(ctr_legit_delay - (now - N6))
			end
			a1 = counterStatus == 0
			if a1 then
				cell_6[4][cell_6[6]] = "nobody in the server"
			end
		end
		counterStatus = up31
		pcall(counterStatus)
		e2 = ui_holder
		counterStatus = e2.ui.CounterStatus
		if counterStatus then
			V1 = ui_holder
			V1.say(ui_holder.ui.CounterStatus, ("%s - %s"):format(cell_8[4][cell_8[6]] or "?", cell_6[4][cell_6[6]]))
		end
	end
end

-- MODULE[1279]  | dump2 match 81%
function Nebula.run_counter_camera(cell, cell_2, cell_3, cell_4, pitch_holder, bind_to_render_step_holder, window_open_state_holder, is_key_down_holder, get_setting)
	return function ()
		local a2 = cell[4][cell[6]]
		if a2 then
			return
		end
		cell[4][cell[6]] = true
		a2 = nil
		a2 = pcall
		a2(function ()
			local cameraType, m1 = cell_2[4][cell_2[6]].CameraType
			cell_3[4][cell_3[6]] = cameraType
			cell_4[4][cell_4[6]] = cell_4[4][cell_4[6]] or cell_2[4][cell_2[6]].CFrame
			local orientation, m2 = cell_2[4][cell_2[6]].CFrame:ToOrientation()
			local pitch_holder_2, pitch_holder_3 = pitch_holder, pitch_holder
			pitch_holder_2.pitch = orientation
			pitch_holder_3.yaw = m2
			cell_2[4][cell_2[6]].CameraType = Enum.CameraType.Scriptable
		end)
		local function E6()
			local bind_to_render_step_holder_2 = bind_to_render_step_holder
			bind_to_render_step_holder_2:BindToRenderStep("\000NBCounterCam", Enum.RenderPriority.Camera.Value + 10, function (n1)
				local position = cell_4[4][cell_4[6]]
				if not position then
					return
				end
				n1 = n1 or 0.016
				position = window_open_state_holder
				local windowOpenState, g1, g2, g3 = position.WindowOpenState
				if windowOpenState then
					position = is_key_down_holder
					local g4 = position.MouseBehavior ~= Enum.MouseBehavior.Default
					if g4 then
						local is_key_down_holder_2 = is_key_down_holder
						is_key_down_holder_2.MouseBehavior = Enum.MouseBehavior.Default
					end
				else
					local g6 = is_key_down_holder
					local a5 = g6.MouseBehavior ~= Enum.MouseBehavior.LockCenter
					if a5 then
						g6 = is_key_down_holder
						g6.MouseBehavior = Enum.MouseBehavior.LockCenter
					end
					g6 = is_key_down_holder
					local mouse_delta, get_setting_2 = g6:GetMouseDelta(), get_setting
					local T1, z1, pitch_holder_4 = 0.004 * get_setting_2("CtrCamSens", 1), pitch_holder, pitch_holder
					z1.yaw = pitch_holder_4.yaw - mouse_delta.X * T1
					z1, g6 = pitch_holder
					g6, z1.pitch = pitch_holder, math.clamp(pitch_holder.pitch - mouse_delta.Y * T1, -1.55, 1.55)
				end
				local pitch_holder_5, pitch_holder_6, g9, enum_key_code, vector3_zero, isKeyDown = pitch_holder, pitch_holder, CFrame.fromOrientation(pitch_holder.pitch, pitch_holder.yaw, 0), Enum.KeyCode, Vector3.zero, window_open_state_holder
				windowOpenState = not isKeyDown.WindowOpenState
				if windowOpenState then
					position = is_key_down_holder
					isKeyDown = position:IsKeyDown(enum_key_code.W)
					local isKeyDown2
					if isKeyDown then
						isKeyDown2 = isKeyDown
					else
						local is_key_down_holder_3 = is_key_down_holder
						isKeyDown2 = is_key_down_holder_3:IsKeyDown(enum_key_code.Z)
					end
					vector3_zero = if isKeyDown2 then vector3_zero + Vector3.new(0, 0, -1) else vector3_zero
					isKeyDown2 = is_key_down_holder
					vector3_zero = if isKeyDown2:IsKeyDown(enum_key_code.S) then vector3_zero + Vector3.new(0, 0, 1) else vector3_zero
					isKeyDown2 = is_key_down_holder
					local key_down = isKeyDown2:IsKeyDown(enum_key_code.A)
					isKeyDown2 = nil
					if key_down then
						isKeyDown2 = key_down
					else
						local is_key_down_holder_4 = is_key_down_holder
						isKeyDown2 = is_key_down_holder_4:IsKeyDown(enum_key_code.Q)
					end
					vector3_zero = if isKeyDown2 then vector3_zero + Vector3.new(-1, 0, 0) else vector3_zero
					key_down = is_key_down_holder
					vector3_zero = if key_down:IsKeyDown(enum_key_code.D) then vector3_zero + Vector3.new(1, 0, 0) else vector3_zero
				end
				windowOpenState, position = vector3_zero.Magnitude > 0 and g9:VectorToWorldSpace(vector3_zero.Unit) or Vector3.zero, window_open_state_holder
				isKeyDown = not position.WindowOpenState
				if isKeyDown then
					position = is_key_down_holder
					windowOpenState = if position:IsKeyDown(enum_key_code.Space) then windowOpenState + Vector3.yAxis else windowOpenState
					local is_key_down_holder_5 = is_key_down_holder
					windowOpenState = if is_key_down_holder_5:IsKeyDown(enum_key_code.LeftControl) then windowOpenState - Vector3.yAxis else windowOpenState
				end
				position, isKeyDown = cell_4[4][cell_4[6]].Position, windowOpenState.Magnitude > 0
				if isKeyDown then
					local get_setting_3 = get_setting
					local ctr_cam_speed, is_key_down_holder_6 = get_setting_3("CtrCamSpeed", 50), is_key_down_holder
					position += windowOpenState.Unit * (if is_key_down_holder_6:IsKeyDown(enum_key_code.LeftShift) then ctr_cam_speed * 3 else ctr_cam_speed) * n1
				end
				cell_4[4][cell_4[6]] = CFrame.new(position) * g9
				position = cell_2[4][cell_2[6]].CameraType ~= Enum.CameraType.Scriptable
				if position then
					cell_2[4][cell_2[6]].CameraType = Enum.CameraType.Scriptable
				end
				cell_2[4][cell_2[6]].CFrame = cell_4[4][cell_4[6]]
			end)
		end
		pcall(E6)
	end
end


-- ======================================================================
-- Weapons / shooting
-- ======================================================================

-- MODULE[10053]  | dump2 match 100%
function Nebula.apply_drop(cell)
	return function ()
		local drop = cell[4][cell[6]].drop
		local m1 = drop.Parent and cell[4][cell[6]].root.Parent
		if not m1 then
			return false
		end
		cell[4][cell[6]].root.CFrame = CFrame.new(drop.Position) * (cell[4][cell[6]].real - cell[4][cell[6]].real.Position)
		cell[4][cell[6]].root.AssemblyLinearVelocity = Vector3.zero
		cell[4][cell[6]].root.AssemblyAngularVelocity = Vector3.zero
		return true
	end
end

-- MODULE[4747]  | dump2 match 100%
function Nebula.apply_equipped_item(fighter_holder, up2)
	return function (n6)
		local s2 = fighter_holder
		local fighter, M1 = s2.fighter
		if fighter then
			s2 = fighter_holder
			M1 = s2.fighter()
		else
			M1 = fighter
		end
		fighter = up2
		s2 = fighter(M1, n6)
		return s2 ~= nil and M1.EquippedItem == s2
	end
end

-- MODULE[5319]  | dump2 match 86%
function Nebula.apply_equipped_item_5319(fighter_holder)
	return function ()
		local s1
		s1 = pcall
		local n1, E5 = s1(function ()
			local s3 = fighter_holder
			local fighter, M1 = s3.fighter
			if fighter then
				s3 = fighter_holder
				M1 = s3.fighter()
			else
				M1 = fighter
			end
			s3 = M1 and M1.EquippedItem
			if not s3 then
				return false
			end
			fighter = rawget(s3, "Info")
			M1 = fighter and rawget(fighter, "MaxAmmo")
			if type(M1) ~= "number" or M1 <= 0 then
				return false
			end
			fighter = rawget(s3, "Data")
			s3 = fighter and rawget(fighter, "Ammo")
			return type(s3) == "number" and s3 <= 0
		end)
		return n1 and E5 or false
	end
end

-- MODULE[7163]  | dump2 match 100%
function Nebula.apply_equipped_item_7163(fighter_holder)
	return function ()
		local n7 = fighter_holder
		local fighter, s1 = n7.fighter
		if fighter then
			n7 = fighter_holder
			s1 = n7.fighter()
		else
			s1 = fighter
		end
		n7 = s1 and s1.EquippedItem
		s1 = n7 and rawget(n7, "Data")
		fighter = s1 and rawget(s1, "Ammo")
		return type(fighter) == "number" and fighter or nil, n7
	end
end

-- MODULE[8808]  | dump2 match 100%
function Nebula.apply_equipped_name(equipped_name_holder)
	return function (n6, m1)
		if not n6 then
			return false
		end
		local equipped_name_holder_2 = equipped_name_holder
		local E4 = equipped_name_holder_2.equippedName(n6)
		if not E4 then
			return false
		end
		return string.find(string.lower(E4), string.lower(m1), 1, true) ~= nil
	end
end

-- MODULE[1402]  | dump2 match 83%
function Nebula.apply_shoot_cooldown(fighter_holder)
	return function ()
		local s1
		s1 = pcall
		local n1, E5 = s1(function ()
			local s3 = fighter_holder
			local fighter, M1 = s3.fighter
			if fighter then
				s3 = fighter_holder
				M1 = s3.fighter()
			else
				M1 = fighter
			end
			fighter = M1 and M1.EquippedItem
			return fighter and fighter.Info and fighter.Info.ShootCooldown
		end)
		return n1 and type(E5) == "number" and E5 > 0 and E5 or 0.12
	end
end

-- MODULE[6250]  | dump2 match 50%
function Nebula.apply_shot_desync_watch(shot_desync_watch_holder)
	return function (E5)
		local pcall_ref = pcall
		local shot_desync_watch_holder_2 = shot_desync_watch_holder
		local fire = shot_desync_watch_holder_2.Fire
		pcall_ref(fire.step)
		pcall(function ()
			local shot_desync_watch_holder_3 = shot_desync_watch_holder
			shot_desync_watch_holder_3.driveRage(E5)
		end)
		pcall(shot_desync_watch_holder.shotDesyncWatch)
	end
end

-- MODULE[16122]  | dump2 match 95%
function Nebula.apply_viewmodel_settings(get_setting, up2, up3, get_setting_4)
	return function (model_holder, N1, g1, l1)
		local b2 = get_setting
		local vm_on = b2("VmOn", false)
		if vm_on then
			b2 = get_setting
			if b2("VmNoBob", false) then
				pcall(function ()
					model_holder._bobbing_speed_spring.Target = 0
					model_holder._bobbing_speed_spring.Value = 0
					model_holder._bobbing_speed_spring.Velocity = 0
					model_holder._bobbing_value_spring.Target = Vector2.zero
					model_holder._bobbing_value_spring.Value = Vector2.zero
					model_holder._bobbing_value_spring.Velocity = Vector2.zero
					model_holder._bobbing_tick = 0
				end)
			end
			local w2 = get_setting
			local vm_no_spring = w2("VmNoSpring", false)
			if vm_no_spring then
				local function o1()
					local T2 = up2
					for key, value in ipairs(T2) do
						key = model_holder[value[1]]
						if key then
							key.Target = value[2]
							key.Value = value[2]
							if key.Velocity ~= nil then
								key.Velocity = typeof(value[2]) == "number" and 0 or typeof(value[2]) == "Vector2" and Vector2.zero or Vector3.zero
							end
						end
					end
				end
				pcall(o1)
			end
			vm_no_spring = get_setting
			if vm_no_spring("VmNoSway", false) then
				w2 = nil
				w2 = pcall
				w2(function ()
					local get_camera_sway_holder = model_holder.ClientItem.ClientFighter
					local get_camera_sway = get_camera_sway_holder.GetCameraSway
					get_camera_sway_holder.GetCameraSway = function ()
						return Vector3.zero
					end
					task.defer(function ()
						get_camera_sway_holder.GetCameraSway = get_camera_sway
					end)
				end)
			end
		end
		b2 = up3
		local s3, get_setting_2 = b2(model_holder, N1, g1, l1), get_setting
		g1 = get_setting_2("VmOn", false) and model_holder.Model and model_holder.Model.PrimaryPart
		if g1 then
			N1 = nil
			N1 = pcall
			N1(function ()
				local n1, n2, m4, p2
				n2, m4, p2, model_holder.Model.PrimaryPart.CFrame = get_setting_4, get_setting_4, get_setting_4, model_holder.Model.PrimaryPart.CFrame * CFrame.new(get_setting_4("VmX", 0) / 20, get_setting_4("VmY", 0) / 20, get_setting_4("VmZ", 0) / 20)
			end)
		end
		return s3
	end
end

-- MODULE[1995]  | dump2 match 62%
function Nebula.build_viewmodel_holder(fn_holder, up2, invoke, cell, cell_5, up6, up7, up8, up9, cell_10, cam_holder, seed_holder, up13, up14, up15, up16)
	return function (n4, u1, W1)
		local player = fn_holder
		local previewViewport, A1 = player.previewViewport
		player = up2
		local A2, P1 = player.LayoutRegistry
		if A2 then
			player = up2
			P1 = player.LayoutRegistry.ESPPreview
		else
			P1 = A2
		end
		player = P1 and P1.Instance
		local m1, i1 = not (previewViewport and previewViewport.Parent and player and player.Visible)
		if m1 then
			P1 = invoke
			return P1()
		end
		P1, A2 = previewViewport:FindFirstChild("Viewmodel"), previewViewport.CurrentCamera
		m1 = P1 and (P1:FindFirstChild("HumanoidRootPart"))
		player = not (P1 and A2 and m1)
		if player then
			local invoke_2 = invoke
			return invoke_2()
		end
		local i4, Q1 = not (cell[4][cell[6]] and cell[4][cell[6]].Parent)
		if i4 then
			cell[4][cell[6]] = Instance.new("Frame")
			cell[4][cell[6]].Name = "\000"
			cell[4][cell[6]].BackgroundTransparency = 1
			cell[4][cell[6]].ClipsDescendants = true
			cell[4][cell[6]].ZIndex = 9
			cell[4][cell[6]].Parent = previewViewport.Parent
			player = cell_5[4][cell_5[6]]
			if player then
				local Q3 = up6
				Q3(cell_5[4][cell_5[6]])
			end
			local N2 = up7
			cell_5[4][cell_5[6]] = N2(true, cell[4][cell[6]])
		end
		i4 = previewViewport.AbsolutePosition - previewViewport.Parent.AbsolutePosition
		cell[4][cell[6]].Position = UDim2.fromOffset(i4.X, i4.Y)
		cell[4][cell[6]].Size = UDim2.fromOffset(previewViewport.AbsoluteSize.X, previewViewport.AbsoluteSize.Y)
		i4 = fn_holder
		local widgets, preview = i4.widgets
		if widgets then
			player = fn_holder
			preview = player.widgets.Preview
		else
			preview = widgets
		end
		player = nil
		if preview then
			i4 = fn_holder
			player = i4.widgets.Preview.Player
		else
			player = preview
		end
		i4 = typeof(player) == "Instance" and player or nil
		preview = i4 and i4:FindFirstChildOfClass("Humanoid") or P1:FindFirstChildOfClass("Humanoid")
		player = not preview
		if player then
			widgets = invoke
			return widgets()
		end
		widgets = nil
		if i4 then
			player = up8
			widgets = (player:GetPlayerFromCharacter(i4))
		else
			widgets = i4
		end
		local s2, g1 = i4 and (i4:FindFirstChild("HumanoidRootPart"))
		if s2 then
			player = up9
			g1 = i4 ~= player.Character
		else
			g1 = s2
		end
		if g1 then
			player = cell_10[4][cell_10[6]].CFrame.Position - s2.Position
			if player.Magnitude > 0.1 then
				A2.CFrame = CFrame.lookAt(m1.Position + player.Unit * 8.9, m1.Position)
			end
		end
		local l4, b1, cam_holder_2 = cam_holder, cam_holder, cam_holder
		l4.cam, b1.size = A2, previewViewport.AbsoluteSize
		cam_holder_2.gui = true
		A2 = seed_holder
		A2.dist = s2 and (s2.Position - n4).Magnitude or 0
		s2 = seed_holder
		s2.hp = preview.Health / math.max(preview.MaxHealth, 1)
		b1 = seed_holder
		b1.isTarget = widgets ~= nil and W1 == widgets
		l4, g1 = seed_holder
		if u1 then
			previewViewport = seed_holder
			g1 = previewViewport.isTarget
		else
			g1 = u1
		end
		l4.override = g1 and u1 or nil
		local seed_holder_2, s3 = seed_holder
		previewViewport = up13
		seed_holder_2.seed = previewViewport(widgets)
		g1 = seed_holder
		g1.visible = true
		b1 = seed_holder
		b1.alpha = 1
		player = up14
		player(cell_5[4][cell_5[6]])
		cell_5[4][cell_5[6]].lay = nil
		pcall(up15, cell_5[4][cell_5[6]], widgets or {Name = i4 and i4.Name or "Preview"}, P1, preview, m1, P1:FindFirstChild("Head"))
		player = up16
		player(cell_5[4][cell_5[6]])
		player = fn_holder
		g1 = player.fn.ArrangeEsp
		if g1 then
			pcall(fn_holder.fn.ArrangeEsp)
		end
	end
end

-- MODULE[2484]  | dump2 match 100%
function Nebula.check_melee_reach_line(get_setting, get_setting_2, get_setting_3, cell, find_target_part_holder, up6)
	return function (n5)
		local g2 = get_setting
		local character = g2.Character
		g2 = character and (character:FindFirstChild("HumanoidRootPart"))
		if not g2 then
			return nil
		end
		local position, w1, a1 = g2.Position
		if n5 then
			w1 = n5
		else
			character = get_setting_2
			w1 = (character("MeleeReachDist", 30))
		end
		g2 = get_setting_3
		n5, character = g2("MeleeReachFront", false), get_setting_3
		g2 = character("MeleeReachWall", false)
		local look_vector, o1 = cell[4][cell[6]].CFrame.LookVector, get_setting_2
		local melee_reach_part, p1 = o1("MeleeReachPart", "Body"), get_setting_3
		local silent_team_check, ipairs_ref, z1 = p1("SilentTeamCheck", true), ipairs
		character = find_target_part_holder
		local playerList, K1, Z1 = character.playerList, w1
		for key, value in ipairs_ref(playerList) do
			key = get_setting
			character, o1 = value ~= key
			if character then
				p1 = find_target_part_holder
				o1 = p1.isEnemy(value, silent_team_check)
			else
				o1 = character
			end
			key = nil
			if o1 then
				w1 = find_target_part_holder
				key = w1.isAlive(value, true)
			else
				key = o1
			end
			if key then
				local E3 = find_target_part_holder
				local position_holder = E3.findTargetPart(value.Character, melee_reach_part)
				E3 = position_holder and position_holder.Parent
				if E3 then
					local E4 = position_holder.Position - position
					local magnitude = E4.Magnitude
					local p2, M1 = magnitude < K1 and (not n5 or E4:Dot(look_vector) > 0)
					if p2 then
						E4 = not g2
						if E4 then
							M1 = E4
						else
							local n7 = up6
							M1 = n7(position_holder.Position)
						end
					else
						M1 = p2
					end
					if M1 then
						K1, Z1 = magnitude, position_holder
					end
				end
			end
		end
		return Z1
	end
end

-- MODULE[2946]  | dump2 match 67%
function Nebula.equip_hotbar_slot(cell, up2, up3, up4, cell_5, cell_6, up7, up8, cell_9, up10, up11)
	return function (E4)
		local z2 = cell
		local K1, Z1 = z2[E4]
		if K1 then
			Z1 = K1
		else
			z2 = up2
			Z1 = not z2[E4]
		end
		if Z1 then
			return
		end
		Z1 = up3
		local fighter, u2 = Z1.fighter
		if fighter then
			z2 = up3
			u2 = z2.fighter()
		else
			u2 = fighter
		end
		z2 = up4
		local s4 = z2(u2, E4)
		if not s4 or u2.EquippedItem == s4 then
			return
		end
		K1 = cell
		K1[E4] = true
		task.spawn(function ()
			local p1 = bit32.bxor(354890516, 0)
			local M1 = p1
			local T2, z3 = false, false
			p1 = bit32.bxor(M1, 98183627)
			M1 = nil
			M1, p1 = pcall, to_u32(mul32(770478465, p1) + mul32(770478465, 156025440) + (mul32(2754010366, (bit32.bor(p1, 156025440))) + mul32(770478466, (bit32.bxor(p1, 156025440)))))
			M1(function ()
				z3 = type(u2.EquipItem) == "function"
			end)
			M1 = cell_5[4][cell_5[6]] ~= false
			if M1 then
			else
				if M1 then
					local ipairs_ref, p2 = ipairs
					local p3, z4, K2 = cell_6[4][cell_6[6]] and {cell_6[4][cell_6[6]]} or {"slot", "item"}, T2
					for key, value in ipairs_ref(p3) do
						key = up7
						key(u2, value == "slot" and E4 or s4)
						key = up8
						local l2 = key(u2, s4)
						if l2 then
							cell_5[4][cell_5[6]], cell_6[4][cell_6[6]], cell_9[4][cell_9[6]], z4 = true, value, 0, true
							break
						end
					end
					ipairs_ref = not z4 and not cell_5[4][cell_5[6]]
					if ipairs_ref then
						cell_9[4][cell_9[6]] += 1
						p3 = cell_9[4][cell_9[6]] >= 3
						if p3 then
							cell_5[4][cell_5[6]] = false
						end
					end
					T2 = z4
				end
			end
			local n3, s5 = not T2
			if n3 then
				M1 = up10
				s5 = not M1.Toggled
			else
				s5 = n3
			end
			if s5 then
				M1 = up11
				M1(E4)
			end
			n3 = cell
			n3[E4] = nil
		end)
	end
end

-- MODULE[11691]  | dump2 match 86%
function Nebula.find_viewmodel_tool(cell, real_names_holder)
	return function (E6)
		if not E6 then
			return "?"
		end
		local character = cell
		local M1, now = character[E6], os.clock()
		if M1 and now - M1.at < 0.2 then
			return M1.name
		end
		M1 = nil
		character = E6.Character
		if character and typeof(character) == "Instance" then
			local first_child_of_class = character:FindFirstChildOfClass("Tool")
			M1 = if first_child_of_class and first_child_of_class.Name ~= "" then first_child_of_class.Name else M1
		end
		character = not M1
		if character then
			local view_models = workspace:FindFirstChild("ViewModels")
			if view_models then
				local ipairs_ref, packed = ipairs, table.pack(view_models:GetChildren())
				local g3, w1
				for key, value in ipairs_ref(unpack_n(packed)) do
					local n1, l2 = value.Name:match("^(.-) %- ([^%-]+)")
					key = n1 and l2
					if key then
						local b2 = n1:lower()
						local n2, a2 = E6.Name:lower() == b2
						if n2 then
							a2 = n2
						else
							local real_names_holder_2 = real_names_holder
							a2 = (real_names_holder_2.realNames[E6] or ""):lower() == b2
						end
						if a2 or (E6.DisplayName or ""):lower() == b2 then
							if g3 then
								w1 = nil
								break
							end
							g3, w1 = value, l2
						end
					end
				end
				M1 = w1
			end
		end
		M1 = M1 or "?"
		character = cell
		character[E6] = {name = M1, at = now}
		return M1
	end
end

-- MODULE[1979]  | dump2 match 89%
function Nebula.read_ammo_value(cell, fighter_holder, cell_3)
	return function ()
		local now = os.clock()
		local N2 = cell[4][cell[6]]
		if now - N2 < 0.2 then
			return
		end
		cell[4][cell[6]] = now
		local n1, E6, m3
		pcall(function ()
			local m4 = fighter_holder
			local fighter, l1 = m4.fighter
			if fighter then
				m4 = fighter_holder
				l1 = m4.fighter()
			else
				l1 = fighter
			end
			m4 = l1 and l1.EquippedItem
			if not m4 then
				return
			end
			n1 = m4.Data and m4.Data.Ammo
			E6 = m4.Info and m4.Info.MaxAmmo
		end)
		local m4, g1 = type(n1) ~= "number" or type(E6) ~= "number" or E6 <= 0
		if m4 then
			cell_3[4][cell_3[6]] = false
			return
		end
		m4 = n1 <= 0
		now = m4 and not cell_3[4][cell_3[6]]
		if now then
			N2 = fighter_holder
			N2.waifuSay("ammo")
		end
		cell_3[4][cell_3[6]] = m4
	end
end

-- MODULE[10702]  | dump2 match 83%
function Nebula.read_shoot_cooldown(invoke)
	return function ()
		local s2 = invoke
		local m2 = s2()
		s2 = nil
		s2 = pcall
		local n1, E7 = s2(function ()
			local info_holder = m2 and m2.EquippedItem
			return info_holder and info_holder.Info and info_holder.Info.ShootCooldown
		end)
		return n1 and type(E7) == "number" and E7 > 0 and E7 or 0.12
	end
end

-- MODULE[3814]  | dump2 match 80%
function Nebula.read_weapon_ammo(fighter_holder)
	return function ()
		local s1
		s1 = pcall
		local E6, p1 = s1(function ()
			local kind = fighter_holder
			local N1, g1 = kind.fighter
			if N1 then
				kind = fighter_holder
				g1 = kind.fighter()
			else
				g1 = N1
			end
			local m2 = g1 and g1.EquippedItem
			if not m2 then
				return false
			end
			kind = rawget(m2, "Info")
			g1 = kind and rawget(kind, "MaxAmmo")
			if type(g1) ~= "number" or g1 <= 0 then
				return true
			end
			kind = nil
			kind = rawget
			g1 = kind(m2, "Data")
			N1, kind = g1 and rawget(g1, "Ammo")
			kind = type(N1)
			if kind == "number" and N1 <= 0 then
				return false
			end
			N1 = tick()
			local function s3(l1)
				local b1 = rawget(m2, l1)
				return type(b1) == "number" and b1 or nil
			end
			g1 = s3("_shoot_cooldown_no_ammo")
			if g1 and N1 < g1 then
				return false
			end
			g1 = s3("_reload_cooldown")
			if g1 then
				local l1 = bit32.bxor(165954122, 0)
				kind = N1 < g1
				l1 = to_u32(l1 + 1283010)
				if kind then
					local M3, g2 = s3("_reload_cancel_cooldown") or 0, s3("_reload_cancel_expiration") or 0
					if N1 < M3 or g2 <= N1 then
						return false
					end
				end
				local s4
				s4, l1 = pcall, to_u32(l1 + 405331940)
				local n1, M4 = s4(function ()
					return m2:IsEquipping()
				end)
				if n1 and M4 then
					return false
				end
				return true
			end
			N1 = rawget(m2, "_reload_threads")
			if type(N1) == "table" then
				for key, value in pairs(N1) do
					if type(value) == "thread" and coroutine.status(value) ~= "dead" then
						return false
					end
				end
			end
			return true
		end)
		return E6 and p1 or false
	end
end

-- MODULE[5943]  | dump2 match 73%
function Nebula.read_weapon_data(invoke, cell)
	return function ()
		local ipairs_ref, p1 = ipairs
		local p2 = invoke
		local packed = table.pack(p2())
		for key, value in ipairs_ref(unpack_n(packed)) do
			local m4 = false
			p2 = nil
			p2 = pcall
			p2(function ()
				local n1, E7 = rawget(value, "Info"), rawget(value, "Data")
				local text = n1 and rawget(n1, "MaxAmmo")
				if type(text) ~= "number" or text <= 0 or type(E7) ~= "table" then
					return
				end
				local N1, g1 = rawget(E7, "Ammo"), rawget(E7, "AmmoReserve")
				E7 = type(N1) == "number" and N1 < text
				if E7 then
					m4 = true
				end
				E7 = type(g1) == "number"
				if E7 then
					text = tostring(rawget(value, "Name"))
					n1 = cell
					N1 = n1[text] or g1
					N1 = if g1 > N1 then g1 else N1
					local n2 = cell
					n2[text] = N1
					n2 = g1 < N1
					if n2 then
						m4 = true
					end
				end
			end)
			if m4 then
				return true
			end
		end
		return false
	end
end

-- MODULE[1147]  | dump2 match 78%
function Nebula.run_desync_shot(get_setting, up2, cell, cell_4, cell_5, up6, cell_7)
	return function (position_holder)
		local w2 = get_setting
		if not w2("DesyncShot", false) then
			return false
		end
		if not (position_holder and position_holder.Parent) then
			return false
		end
		w2 = up2
		local c_frame_holder = w2()
		if not c_frame_holder then
			return false
		end
		w2 = not cell[4][cell[6]]
		if w2 then
			cell[4][cell[6]] = c_frame_holder.CFrame
			local velocity = c_frame_holder.AssemblyLinearVelocity
			cell_4[4][cell_4[6]] = velocity
			local assemblyAngularVelocity = c_frame_holder.AssemblyAngularVelocity
			cell_5[4][cell_5[6]] = assemblyAngularVelocity
		end
		w2 = up6
		local desync_shot_drop = w2("DesyncShotDrop", 5)
		pcall(function ()
			local s1 = position_holder.Position - Vector3.new(0, desync_shot_drop, 0)
			c_frame_holder.CFrame = CFrame.lookAt(s1, position_holder.Position)
			c_frame_holder.AssemblyLinearVelocity = Vector3.zero
		end)
		local now = os.clock()
		cell_7[4][cell_7[6]] = now
		return true
	end
end

-- MODULE[3519]  | dump2 match 100%
function Nebula.run_drop_picker(cell, up2, ui_holder, get_setting, cell_5, cell_6)
	return function ()
		local now = os.clock()
		local g2 = now - cell[4][cell[6]]
		if g2 < 0.3 then
			return
		end
		cell[4][cell[6]] = now
		now, g2 = up2, 0
		for key in pairs(now) do
			g2 = if key.Parent then g2 + 1 else g2
		end
		local ui_holder_2, E2 = ui_holder
		local ui_holder_3, get_setting_2, E5, E6 = ui_holder, get_setting
		ui_holder_2.say(ui_holder.ui.DropsStatus, not get_setting("DropsOn", false) and ("off  |  %d drops out"):format(g2) or ("%d out  |  %d tries  |  %d taken"):format(g2, cell_5[4][cell_5[6]], cell_6[4][cell_6[6]]))
	end
end

-- MODULE[10720]  | dump2 match 87%
function Nebula.run_drop_picker_10720(drop_visit_holder, cell, invoke, up4, up5, get_setting, get_network_ping_holder, up8, rage_mode_holder, up10, cell_11, heartbeat_holder, up13)
	return function ()
		local now = drop_visit_holder
		if now.destroyed then
			return
		end
		now = os.clock()
		local clamped, u1 = cell[4][cell[6]]
		if clamped then
			local fileFn, W1 = not cell[4][cell[6]].root.Parent
			if fileFn then
				local invoke_2 = invoke
				invoke_2()
				return
			end
			fileFn = up4
			fileFn()
			local M1, W4 = cell[4][cell[6]].frames <= 0
			if M1 then
				W4 = M1
			else
				fileFn = up5
				W4 = not fileFn()
			end
			if W4 then
				M1 = invoke
				M1()
				return
			end
			cell[4][cell[6]].frames = cell[4][cell[6]].frames - 1
			M1 = drop_visit_holder
			fileFn, W4 = M1.fileFn
			if fileFn then
				M1 = drop_visit_holder
				W4 = M1.fileFn("firetouchinterest")
			else
				W4 = fileFn
			end
			if W4 then
				pcall(W4, cell[4][cell[6]].root, cell[4][cell[6]].drop, 0)
				pcall(W4, cell[4][cell[6]].root, cell[4][cell[6]].drop, 1)
			end
			return
		end
		clamped = get_setting
		if not clamped("DropsOn", false) then
			return
		end
		clamped = get_network_ping_holder
		local p3 = clamped.Character
		local M2 = p3 and (p3:FindFirstChild("HumanoidRootPart"))
		clamped = p3 and (p3:FindFirstChildOfClass("Humanoid"))
		if not (M2 and clamped and clamped.Health > 0) then
			return
		end
		p3 = drop_visit_holder
		local rageActive, camera = p3.rageActive, drop_visit_holder
		p3 = camera.dropVisit
		if p3 and p3.part.Parent and now < p3.untilAt then
			return
		end
		camera = drop_visit_holder
		camera.dropVisit = nil
		p3 = M2.Position
		if rageActive then
			camera = workspace.CurrentCamera
			p3 = if camera then camera.CFrame.Position else p3
		end
		camera = up8
		local drops_range, huge = camera("DropsRange", 0), get_setting
		camera = huge("DropsNoMove", true) and not rageActive
		drops_range = if camera then drops_range > 0 and math.min(drops_range, 18) or 18 else drops_range
		local g1
		local math_ref, pairs_ref, A1 = math, pairs, rage_mode_holder
		huge = math_ref.huge
		for key, value in pairs_ref(A1) do
			local distance, _1 = key.Parent and (camera or value.tries < 5) and now >= value.nextTry
			if distance then
				math_ref = up10
				_1 = math_ref(value.kind, clamped)
			else
				_1 = distance
			end
			if _1 then
				distance = (key.Position - p3).Magnitude
				if (drops_range <= 0 or distance <= drops_range) and distance < huge then
					g1 = key
					huge = distance
				end
			end
		end
		if not g1 then
			return
		end
		p3 = rage_mode_holder
		local tries_holder, w1 = p3[g1], 0.08
		pcall(function ()
			local get_network_ping_holder_2 = get_network_ping_holder
			w1 = get_network_ping_holder_2:GetNetworkPing()
		end)
		clamped = math.clamp(w1 * 1.5 + 0.08, 0.12, 0.5)
		if rageActive then
			A1 = drop_visit_holder
			pairs_ref, math_ref = A1.rageMode
			if pairs_ref then
				p3 = drop_visit_holder
				math_ref = p3.rageMode() == "void"
			else
				math_ref = pairs_ref
			end
			if not math_ref then
				return
			end
			tries_holder.tries = tries_holder.tries + 1
			tries_holder.nextTry = now + 0.8
			cell_11[4][cell_11[6]] += 1
			local drop_visit_holder_2 = drop_visit_holder
			drop_visit_holder_2.dropVisit = {part = g1, untilAt = now + clamped}
			return
		end
		tries_holder.tries = tries_holder.tries + 1
		tries_holder.nextTry = now + 0.8
		cell_11[4][cell_11[6]] += 1
		math_ref = drop_visit_holder
		local fileFn2, l2 = math_ref.fileFn
		if fileFn2 then
			pairs_ref = drop_visit_holder
			l2 = pairs_ref.fileFn("firetouchinterest")
		else
			l2 = fileFn2
		end
		local w2, a1 = l2 and (camera or tries_holder.tries <= 2) and huge <= 18
		if w2 then
			if camera then
				tries_holder.nextTry = now + 0.3
			end
			clamped = nil
			clamped = task
			clamped.spawn(function ()
				pcall(l2, M2, g1, 0)
				local heartbeat_holder_2 = heartbeat_holder
				heartbeat_holder_2.Heartbeat:Wait()
				pcall(l2, M2, g1, 1)
			end)
			return
		end
		if camera then
			return
		end
		rageActive = drop_visit_holder
		math_ref, huge = rageActive.counterOn
		if math_ref then
			rageActive = drop_visit_holder
			huge = rageActive.counterOn()
		else
			huge = math_ref
		end
		if huge then
			return
		end
		fileFn2 = ({2, 3, 4, 6, 8})[math.clamp(tries_holder.tries, 1, 5)]
		cell[4][cell[6]] = {root = M2, real = M2.CFrame, vel = M2.AssemblyLinearVelocity, drop = g1, frames = fileFn2}
		pairs_ref = up5
		now = not pairs_ref()
		if now then
			cell[4][cell[6]] = nil
			return
		end
		pcall(function ()
			local heartbeat_holder_3 = heartbeat_holder
			heartbeat_holder_3:UnbindFromRenderStep("\000NBDropRestore")
		end)
		local heartbeat_holder_4, E8 = heartbeat_holder
		heartbeat_holder_4:BindToRenderStep("\000NBDropRestore", Enum.RenderPriority.First.Value, up13)
	end
end

-- MODULE[4241]  | dump2 match 18%
function Nebula.run_equipped_item(fighter_holder)
	return function ()
		local s1
		s1 = pcall
		local n1, E7 = s1(function ()
			local s3 = fighter_holder
			local fighter, M1 = s3.fighter
			if fighter then
				s3 = fighter_holder
				M1 = s3.fighter()
			else
				M1 = fighter
			end
			fighter = M1 and M1.EquippedItem
			return fighter and rawget(fighter, "_shoot_cooldown")
		end)
		if not (n1 and type(E7) == "number") or E7 >= 1000000000 then
			return true
		end
		return tick() >= E7
	end
end

-- MODULE[11622]  | dump2 match 100%
function Nebula.run_full_auto_fire(get_setting, get_setting_2, up3, up4, cell, up6)
	return function ()
		local hxInfShotgun = get_setting
		local g1, l1, b1 = hxInfShotgun.destroyed
		if g1 then
			l1 = g1
		else
			hxInfShotgun = get_setting_2
			l1 = not hxInfShotgun("HxFullAuto", false)
		end
		if l1 then
			return
		end
		g1 = up3
		if g1() then
			return
		end
		hxInfShotgun = up4
		if not hxInfShotgun() then
			return
		end
		g1 = os.clock()
		l1 = g1 - cell[4][cell[6]]
		if l1 < 0.03 then
			return
		end
		l1 = get_setting
		local fighter, p1 = l1.fighter
		if fighter then
			hxInfShotgun = get_setting
			p1 = hxInfShotgun.fighter()
		else
			p1 = fighter
		end
		fighter = p1 and p1.EquippedItem
		if not fighter then
			return
		end
		hxInfShotgun = rawget(fighter, "Info")
		l1 = hxInfShotgun and rawget(hxInfShotgun, "MaxAmmo")
		if type(l1) ~= "number" or l1 <= 0 then
			return
		end
		l1, hxInfShotgun = rawget(fighter, "Name") == "Shotgun"
		if l1 then
			local get_setting_2_2 = get_setting_2
			hxInfShotgun = (get_setting_2_2("HxInfShotgun", false))
		else
			hxInfShotgun = l1
		end
		if hxInfShotgun then
			return
		end
		hxInfShotgun = rawget(fighter, "Data")
		l1 = hxInfShotgun and rawget(hxInfShotgun, "Ammo")
		if type(l1) == "number" and l1 <= 0 then
			return
		end
		l1 = rawget(fighter, "_shoot_cooldown")
		if type(l1) == "number" and l1 < 1000000000 and tick() < l1 then
			return
		end
		hxInfShotgun = rawget(fighter, "_reload_cooldown")
		if type(hxInfShotgun) == "number" and tick() < hxInfShotgun then
			return
		end
		cell[4][cell[6]] = g1
		g1 = up6
		g1(p1, "StartShooting")
	end
end

-- MODULE[13704]  | dump2 match 100%
function Nebula.run_infinite_shotgun(fighter_holder, up2, cell, cell_4, cell_5, up6, up7, up8, up9)
	return function ()
		local n7 = fighter_holder
		local w1, a1 = n7.destroyed
		if w1 then
			a1 = w1
		else
			n7 = up2
			a1 = not n7("HxInfShotgun", false)
		end
		if a1 then
			return
		end
		n7 = fighter_holder
		w1, a1 = n7.fighter
		if w1 then
			n7 = fighter_holder
			a1 = n7.fighter()
		else
			a1 = w1
		end
		w1 = a1 and a1.EquippedItem
		if not w1 or rawget(w1, "Name") ~= "Shotgun" then
			return
		end
		n7 = rawget(w1, "Info")
		local E1 = n7 and rawget(n7, "MaxAmmo")
		if type(E1) ~= "number" or E1 <= 0 then
			return
		end
		local now, o2 = w1 ~= cell[4][cell[6]]
		if now then
			cell[4][cell[6]], cell_4[4][cell_4[6]] = w1, rawget(w1, "_last_shot") or 0
		end
		now, n7 = tick(), rawget(w1, "_last_shot")
		local s1, o3 = type(n7) == "number" and n7 ~= cell_4[4][cell_4[6]]
		if s1 then
			cell_4[4][cell_4[6]] = n7
			cell_5[4][cell_5[6]] = now + 0.02
		end
		s1 = cell_5[4][cell_5[6]] > 0 and now >= cell_5[4][cell_5[6]]
		if s1 then
			cell_5[4][cell_5[6]] = 0
			n7 = up6
			n7(a1, w1)
		end
		n7 = cell_5[4][cell_5[6]]
		if n7 > 0 then
			return
		end
		s1 = up7
		if s1() then
			return
		end
		s1 = up8
		if not s1() then
			return
		end
		s1 = rawget(w1, "Data")
		n7 = s1 and rawget(s1, "Ammo")
		if type(n7) ~= "number" or n7 <= 0 then
			return
		end
		s1 = rawget(w1, "_shoot_cooldown")
		if type(s1) == "number" and s1 < 1000000000 and now < s1 then
			return
		end
		s1 = rawget(w1, "_reload_cooldown")
		if type(s1) == "number" and now < s1 then
			if n7 < E1 then
				return
			end
			local n8 = rawget(w1, "_reload_cancel_cooldown")
			if type(n8) == "number" and now < n8 then
				return
			end
		end
		now = up9
		now(a1, "StartShooting")
	end
end

-- MODULE[6829]  | dump2 match 75%
function Nebula.run_melee_reach(up1, get_setting, rage_active_holder, up4, invoke, up6, decode_c_frame_holder, cell, get_setting_9, up10, up11)
	return function (E4, ...)
		local z2, packed = up1, table.pack(up1(E4, ...))
		local rageActive, K1 = packed[1] ~= true
		if rageActive then
			K1 = rageActive
		else
			local get_setting_2 = get_setting
			K1 = not get_setting_2("MeleeReachOn", false)
		end
		rageActive = nil
		if K1 then
			rageActive = K1
		else
			local rage_active_holder_2 = rage_active_holder
			rageActive = rage_active_holder_2.rageActive
		end
		if rageActive then
			return table.unpack(packed, 1, packed.n)
		end
		local cell_2 = packed[3]
		rageActive, K1 = type(cell_2) ~= "table"
		if rageActive then
			K1 = rageActive
		else
			local m6 = up4
			K1 = not m6(E4)
		end
		if K1 then
			return table.unpack(packed, 1, packed.n)
		end
		K1 = nil
		K1 = pcall
		K1(function ()
			local n2 = invoke
			local position_holder = n2()
			if not position_holder then
				return
			end
			n2 = up6
			local m8, p1 = cell_2[n2]
			if m8 then
				local decode_c_frame_holder_2, N1 = decode_c_frame_holder, up6
				p1 = decode_c_frame_holder_2:DecodeCFrame(cell_2[N1])
			else
				p1 = m8
			end
			n2 = p1 and p1.Position or cell[4][cell[6]].CFrame.Position
			p1 = n2 - position_holder.Position
			local M4, N2 = p1.Magnitude > 0.001 and p1.Unit or -cell[4][cell[6]].CFrame.LookVector
			local get_setting_9_2, g1 = get_setting_9
			m8 = up10
			m8(cell_2, position_holder, if get_setting_9_2("MeleeReachMethod", "Move origin") == "Move origin" then position_holder.Position + M4 * math.min(3, p1.Magnitude) else n2, M4)
			p1 = up11
			p1.noteShot(position_holder, "melee")
		end)
		return table.unpack(packed, 1, packed.n)
	end
end

-- MODULE[7850]  | dump2 match 80%
function Nebula.send_reload_input(identity_holder)
	return function (E5, s1)
		local M2 = identity_holder
		local identity, get = M2.Identity
		if identity then
			M2 = identity_holder
			get = M2.Identity.get
		else
			get = identity
		end
		identity = nil
		if get then
			M2 = identity_holder
			identity = M2.Identity.get()
		else
			identity = get
		end
		get, M2 = identity or nil, identity_holder
		local identity2, set = M2.Identity
		if identity2 then
			identity = identity_holder
			set = identity.Identity.set
		else
			set = identity2
		end
		if set then
			pcall(identity_holder.Identity.set, 2)
		end
		set = pcall
		if not set(function ()
			s1:SimulateInputFromGameplayMechanic("StartReloading")
		end) then
			identity = nil
			identity = pcall
			identity(function ()
				E5:Input("StartReloading")
			end)
		end
		identity2 = identity_holder
		identity, set = identity2.Identity
		if identity then
			identity2 = identity_holder
			set = identity2.Identity.set
		else
			set = identity
		end
		identity = set and get
		if identity then
			pcall(identity_holder.Identity.set, get)
		end
	end
end

-- MODULE[8077]  | dump2 match 80%
function Nebula.send_reload_input_alt(identity_holder)
	return function (E4, s1)
		local M2 = identity_holder
		local identity, get = M2.Identity
		if identity then
			M2 = identity_holder
			get = M2.Identity.get
		else
			get = identity
		end
		identity = nil
		if get then
			M2 = identity_holder
			identity = M2.Identity.get()
		else
			identity = get
		end
		get, M2 = identity or nil, identity_holder
		local p2, l1 = M2.Identity
		if p2 then
			M2 = identity_holder
			l1 = M2.Identity.set
		else
			l1 = p2
		end
		if l1 then
			pcall(identity_holder.Identity.set, 2)
		end
		if not pcall(function ()
			s1:SimulateInputFromGameplayMechanic("StartReloading")
		end) then
			identity = nil
			identity = pcall
			identity(function ()
				E4:Input("StartReloading")
			end)
		end
		identity = identity_holder
		l1, p2 = identity.Identity
		if l1 then
			identity = identity_holder
			p2 = identity.Identity.set
		else
			p2 = l1
		end
		M2 = p2 and get
		if M2 then
			pcall(identity_holder.Identity.set, get)
		end
	end
end

-- MODULE[2922]  | dump2 match 80%
function Nebula.send_shoot_input(identity_holder, fighter_holder, identity_holder_3)
	return function ()
		local M2 = identity_holder
		if not M2.running then
			return
		end
		M2 = identity_holder
		local fighter = M2.fighter
		M2 = not fighter
		if M2 then
			local g2 = fighter_holder
			if not g2() then
				return
			end
			g2 = identity_holder
			fighter = g2.fighter
		end
		if not (fighter and fighter.EquippedItem) then
			return
		end
		M2 = identity_holder_3
		local identity, get = M2.Identity
		if identity then
			M2 = identity_holder_3
			get = M2.Identity.get
		else
			get = identity
		end
		identity = nil
		if get then
			M2 = identity_holder_3
			identity = M2.Identity.get()
		else
			identity = get
		end
		M2, get = identity or nil, identity_holder_3
		local identity2, set = get.Identity
		if identity2 then
			identity = identity_holder_3
			set = identity.Identity.set
		else
			set = identity2
		end
		if set then
			pcall(identity_holder_3.Identity.set, 2)
		end
		get, identity2 = pcall(function ()
			fighter:Input("StartShooting")
		end), identity_holder_3
		identity, set = identity2.Identity
		if identity then
			identity2 = identity_holder_3
			set = identity2.Identity.set
		else
			set = identity
		end
		identity2 = set and M2
		if identity2 then
			pcall(identity_holder_3.Identity.set, M2)
		end
		M2 = not get
		if M2 then
			set = identity_holder
			set.fighter = nil
		end
	end
end

-- MODULE[12294]  | dump2 match 57%
function Nebula.send_shoot_input_protected(identity_holder)
	return function ()
		local s2 = identity_holder
		local fighter, M1 = s2.fighter
		if fighter then
			s2 = identity_holder
			M1 = s2.fighter()
		else
			M1 = fighter
		end
		fighter = nil
		fighter = not M1 or not M1.EquippedItem
		if fighter then
			return false
		end
		local function n1()
			local E8 = identity_holder
			local identity2, p2 = E8.Identity
			if identity2 then
				E8 = identity_holder
				p2 = E8.Identity.get
			else
				p2 = identity2
			end
			identity2 = nil
			if p2 then
				E8 = identity_holder
				identity2 = E8.Identity.get()
			else
				identity2 = p2
			end
			E8, p2 = identity2 or nil, identity_holder
			local identity, set = p2.Identity
			if identity then
				p2 = identity_holder
				set = p2.Identity.set
			else
				set = identity
			end
			if set then
				pcall(identity_holder.Identity.set, 2)
			end
			M1:Input("StartShooting")
			identity2 = identity_holder
			p2, set = identity2.Identity
			if p2 then
				identity2 = identity_holder
				set = identity2.Identity.set
			else
				set = p2
			end
			p2 = set and E8
			if p2 then
				pcall(identity_holder.Identity.set, E8)
			end
		end
		return (pcall(n1))
	end
end

-- MODULE[1024]  | dump2 match 60%
function Nebula.send_shoot_input_when_ready(identity_holder, up2)
	return function (E5)
		local M2 = identity_holder
		local fighter = M2.fighter
		local g1
		if fighter then
			M2 = identity_holder
			g1 = M2.fighter()
		else
			g1 = fighter
		end
		if not g1 then
			return false
		end
		M2 = nil
		if E5 then
			fighter = up2
			M2 = fighter(g1, E5)
		else
			M2 = E5
		end
		if M2 then
			return true
		end
		fighter = pcall
		local function E6()
			local s1 = bit32.bxor(27638177, 0)
			local p2 = s1
			local set = identity_holder
			local get = set.Identity.get
			s1 = to_u32(p2 + 334914591)
			set = nil
			if get then
				p2 = identity_holder
				set = p2.Identity.get()
			else
				set = get
			end
			p2, get = set or nil, identity_holder
			set = get.Identity.set
			s1 = to_u32(s1 - 221091776)
			if set then
				pcall(identity_holder.Identity.set, 2)
			end
			set, get = pcall(function ()
				g1:Input("StartShooting")
			end)
			local identity_holder_2 = identity_holder
			local s2 = identity_holder_2.Identity.set and p2
			if s2 then
				pcall(identity_holder.Identity.set, p2)
			end
			if not set then
				error(get, 0)
			end
		end
		return (fighter(E6))
	end
end

-- MODULE[1322]  | dump2 match 100%
function Nebula.should_pickup_drop(get_setting, up2)
	return function (n4, s1)
		local p1, M1 = n4 == "Health"
		if p1 then
			n4 = get_setting
			if not n4("DropsHealth", true) then
				return false
			end
			local get_setting_2 = get_setting
			return not get_setting_2("DropsNeeded", true) or s1.Health < s1.MaxHealth
		end
		p1 = get_setting
		if not p1("DropsAmmo", true) then
			return false
		end
		s1 = get_setting
		p1, n4 = not s1("DropsNeeded", true)
		if p1 then
			n4 = p1
		else
			s1 = up2
			n4 = (s1())
		end
		return n4
	end
end


-- ======================================================================
-- ESP / chams / drawing
-- ======================================================================

-- MODULE[6678]  | dump2 match 79%
function Nebula.apply_debug_overlay(get_setting, data_table_holder, up3, up4)
	return function ()
		local N2, g1 = get_setting
		g1 = not N2("DbgStatsLive", true)
		if g1 then
			return
		end
		local floored = 0
		pcall(function ()
			floored = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue())
		end)
		local text, l1 = "none"
		g1 = data_table_holder
		N2 = g1.SILENT.currentTarget
		if N2 then
			g1 = data_table_holder
			text = g1.SILENT.currentTarget.Name
		end
		local number, number2, w1 = 0, 0, data_table_holder
		N2, g1 = w1.dataTable
		if N2 then
			w1 = data_table_holder
			g1 = w1.dataTable()
		else
			g1 = N2
		end
		N2 = g1 or nil
		if N2 then
			number, number2 = tonumber(N2.StatisticEliminations) or 0, tonumber(N2.StatisticDeaths) or 0
		end
		N2 = data_table_holder
		N2.stats = {kills = number, deaths = number2, ping = floored}
		g1 = up3
		local stats, list, o1, T1, z1, K1 = g1.Stats, {}, ("Kills: %d"):format(number), ("Deaths: %d"):format(number2), ("KDR: %.2f"):format(number2 > 0 and number / number2 or number), floored
		w1 = ("Ping: %d ms"):format(K1)
		K1 = up4
		N2, g1 = ("Players: %d"):format(#K1:GetPlayers()), data_table_holder
		K1 = table.pack(g1.ESP.shown())
		move_varargs(list, 0, o1, T1, z1, w1, N2, ("ESP: %d drawn"):format(unpack_n(K1)), ("Target: %s"):format(text))
		stats:SetLines(list)
	end
end

-- MODULE[4307]  | dump2 match 100%
function Nebula.apply_debug_overlay_4307(get_setting, cell, up3)
	return function (n6)
		local p2 = get_setting
		if not p2("DbgChargeAnim", true) then
			return
		end
		cell[4][cell[6]] = (cell[4][cell[6]] + n6 * 0.6) % 1
		p2 = up3
		p2.Charge:SetAlpha(math.sin(cell[4][cell[6]] * 3.141592653589793 * 2) * 0.5 + 0.5)
	end
end

-- MODULE[13486]  | dump2 match 100%
function Nebula.apply_player_esp(get_setting)
	return function ()
		local get_setting_2 = get_setting
		return get_setting_2("PxOn", false)
	end
end

-- MODULE[13447]  | dump2 match 100%
function Nebula.apply_respawn_location(counter_base_holder, up2)
	return function (n5)
		local counter_base_holder_2, s3 = counter_base_holder, typeof(counter_base_holder.counterBase) == "Vector3"
		if s3 then
			local counter_base_holder_3 = counter_base_holder
			return counter_base_holder_3.counterBase
		end
		s3 = up2
		local E2 = s3.RespawnLocation
		if E2 then
			s3 = up2
			return s3.RespawnLocation.Position
		end
		E2 = workspace:FindFirstChildOfClass("SpawnLocation")
		if E2 then
			return E2.Position
		end
		return n5 and n5.Position or Vector3.new(0, 10, 0)
	end
end

-- MODULE[5191]  | dump2 match 87%
function Nebula.apply_tracers(get_setting, up2, up3, cell, cell_5)
	return function (E5, g1, ...)
		local raycastResults = get_setting
		local m1 = raycastResults(E5, g1, ...)
		raycastResults = up2
		if not raycastResults("TracersOn", false) then
			return m1
		end
		if type(g1) ~= "table" then
			return m1
		end
		raycastResults = g1.RaycastResults
		if type(raycastResults) ~= "table" or #raycastResults == 0 then
			return m1
		end
		local s1
		s1 = g1.IsLocal
		local l2 = s1 ~= true
		if l2 then
			local player
			s1 = nil
			s1 = pcall
			s1(function ()
				player = g1.Player or g1.Shooter
			end)
			local n2 = up3
			local p1 = player ~= n2
			if p1 then
				return m1
			end
		end
		local n3
		pcall(function ()
			n3 = E5.ViewModel:GetMuzzlePosition()
		end)
		n3 = n3 or cell[4][cell[6]].CFrame.Position
		l2 = ipairs
		for key, value in l2(raycastResults) do
			s1, key = value.StartPosition or n3, value.Position
			value = s1 and key and (key - s1).Magnitude >= 0.5
			if value then
				pcall(cell_5[4][cell_5[6]], s1, key)
			end
		end
		return m1
	end
end

-- MODULE[2802]  | dump2 match 89%
function Nebula.build_circle_marker(alpha_holder, alpha_holder_2, up3)
	return function (n6, position, radius, background_color3, thickness, filled, z_index)
		local w2 = alpha_holder
		local position_holder, gui, o1 = w2(n6, "Circle"), n6.gui
		if gui then
			position_holder.Position = UDim2.fromOffset(position.X, position.Y)
			position_holder.Size = UDim2.fromOffset(radius * 2, radius * 2)
			position_holder.BackgroundColor3 = background_color3
			n6 = nil
			if filled then
				w2 = alpha_holder_2
				n6 = 1 - w2.alpha
			else
				n6 = filled
			end
			position_holder.BackgroundTransparency = n6 or 1
			position_holder.ZIndex = 10 + z_index
			local s = position_holder:FindFirstChild("S")
			if s then
				local w3
				if filled then
					local a3 = up3
					w3 = a3
				else
					w3 = filled
				end
				s.Color = w3 or background_color3
				s.Thickness = filled and 1 or thickness
				w3 = alpha_holder_2
				s.Transparency = 1 - w3.alpha
			end
		else
			position_holder.Position = position
			position_holder.Radius = radius
			position_holder.Color = background_color3
			position_holder.Thickness = thickness
			position_holder.NumSides = 28
			position_holder.Filled = filled
			local alpha_holder_2_2 = alpha_holder_2
			position_holder.Transparency = alpha_holder_2_2.alpha
			position_holder.ZIndex = z_index
		end
		position_holder.Visible = true
	end
end

-- MODULE[1342]  | dump2 match 93%
function Nebula.build_crosshair(get_setting, up2, up3, get_setting_4, cell, up6, size_holder, cell_8, up9, up10, absolute_size_holder, up12, up13, up14, rotation_holder, cell_16, cell_17)
	return function ()
		local n5 = get_setting
		local xhair_on, C1 = n5("XhairOn", false), get_setting
		local xhair_text_on, A1 = C1("XhairTextOn", false), get_setting
		n5 = A1("XhairLogoOn", false)
		C1 = not (xhair_on or xhair_text_on or n5)
		if C1 then
			A1 = up2
			return A1()
		end
		C1 = up3
		C1.Visible = true
		C1 = get_setting_4
		local xhair_shape, get_setting_4_2, floored, get_setting_4_3, floored_2, get_setting_4_4, floored_3, _1 = C1("XhairShape", "Cross"), get_setting_4, math.floor(get_setting_4("XhairLength", 8)), get_setting_4, math.floor(get_setting_4("XhairGap", 4)), get_setting_4, math.floor(get_setting_4("XhairThick", 2)), get_setting
		A1 = _1("XhairOutline", true)
		local k1, D1 = A1 and 2 or 0
		C1 = cell
		local image_color3, r1 = C1("XhairColour", Color3.fromRGB(167, 121, 255)), cell
		local background_color3, G1, visible = r1("XhairOutlineColour", Color3.new(0, 0, 0)), xhair_on and xhair_shape == "Image"
		if G1 then
			r1, _1 = up6
			_1, visible = get_setting_4, r1.ids[get_setting_4("XhairImage", "None")]
		else
			visible = G1
		end
		local image, L2 = visible or nil
		_1 = size_holder
		_1.Visible = G1 and image ~= nil
		C1 = size_holder
		visible = C1.Visible
		if visible then
			C1, _1, r1 = get_setting_4, math.floor(get_setting_4("XhairImageSize", 32)), size_holder
			r1.Image = image
			local C2 = size_holder
			C2.Size = UDim2.fromOffset(_1, _1)
			C2 = size_holder
			C2.ImageColor3 = image_color3
		end
		image, _1 = xhair_on and not G1 and xhair_shape ~= "Dot only", up3
		_1.Rotation = xhair_on and xhair_shape == "X" and 45 or 0
		for index = 1, 4, 1 do
			_1, r1 = image and not (xhair_shape == "T shape" and index == 1), cell_8
			r1[index].Visible = _1
			visible = up9
			visible[index].Visible = _1 and A1
			if _1 then
				local g1, C3, L3 = index <= 2, index % 2 == 1 and -1 or 1, floored_2 + floored / 2
				local size, t1, y1 = g1 and UDim2.fromOffset(floored_3, floored) or UDim2.fromOffset(floored, floored_3), g1 and UDim2.fromOffset(0, C3 * L3) or UDim2.fromOffset(C3 * L3, 0), cell_8
				y1[index].Size = size
				L3 = cell_8
				L3[index].Position = UDim2.new(0.5, t1.X.Offset, 0.5, t1.Y.Offset)
				y1 = cell_8
				y1[index].BackgroundColor3 = image_color3
				L3 = up9
				L3[index].Size = UDim2.fromOffset(size.X.Offset + k1, size.Y.Offset + k1)
				y1, C3 = up9
				C3, y1[index].Position = cell_8, cell_8[index].Position
				g1 = up9
				g1[index].BackgroundColor3 = background_color3
			end
		end
		r1, floored = xhair_on and not G1
		if r1 then
			floored_2 = get_setting
			floored = floored_2("XhairDot", false) or xhair_shape == "Dot only"
		else
			floored = r1
		end
		floored_2 = cell_8
		floored_2[5].Visible = floored
		xhair_shape = up9
		xhair_shape[5].Visible = floored and A1
		if floored then
			_1 = cell_8
			_1[5].Size = UDim2.fromOffset(floored_3, floored_3)
			A1 = cell_8
			A1[5].Position = UDim2.fromScale(0.5, 0.5)
			xhair_on = cell_8
			xhair_on[5].BackgroundColor3 = image_color3
			G1 = up9
			G1[5].Size = UDim2.fromOffset(floored_3 + k1, floored_3 + k1)
			image = up9
			image[5].Position = UDim2.fromScale(0.5, 0.5)
			r1 = up9
			r1[5].BackgroundColor3 = background_color3
		end
		if xhair_text_on then
			_1 = up10
			image, floored = _1(), get_setting_4
			image_color3 = floored("XhairText", "targetting (player)")
			A1, background_color3 = tostring(image_color3):find("(player)", 1, true) ~= nil and not image
			if A1 then
				xhair_shape = get_setting
				background_color3 = (xhair_shape("XhairTextTargetOnly", true))
			else
				background_color3 = A1
			end
			if background_color3 then
				k1 = absolute_size_holder
				k1.Visible = false
			else
				xhair_on = absolute_size_holder
				xhair_on.Visible = true
				local s5, g1 = absolute_size_holder
				floored_3 = up12
				s5.Text = floored_3(image_color3, image)
				G1, floored_2 = absolute_size_holder
				floored_2, G1.TextSize = get_setting_4, math.floor(get_setting_4("XhairTextSize", 14))
				r1, visible = absolute_size_holder, cell
				r1.TextColor3 = visible("XhairTextColour", Color3.new(1, 1, 1))
				local M1, g2 = absolute_size_holder
				g2, M1.Position = get_setting_4, UDim2.new(0.5, 0, 0.5, math.floor(get_setting_4("XhairTextDrop", 26)))
				s5, M1 = up13, get_setting
				s5.Enabled = M1("XhairTextOutline", true)
			end
		else
			local absolute_size_holder_2 = absolute_size_holder
			absolute_size_holder_2.Visible = false
		end
		if n5 then
			xhair_shape, image = get_setting_4, tostring(get_setting_4("XhairLogoAsset", "")):gsub("%s", "")
			image_color3, floored = image ~= ""
			if image_color3 then
				floored = image:match("^%d+$") and "rbxassetid://" .. image or image
			else
				floored_2, G1 = up14
				G1, floored = get_setting_4, floored_2.ids[get_setting_4("XhairLogo", "None")]
			end
			k1 = rotation_holder
			k1.Visible = floored ~= nil and floored ~= ""
			r1 = rotation_holder
			xhair_on = r1.Visible
			if xhair_on then
				visible, xhair_text_on, _1 = get_setting_4, math.floor(get_setting_4("XhairLogoSize", 24)), rotation_holder
				_1.Image = floored
				A1 = rotation_holder
				A1.Size = UDim2.fromOffset(xhair_text_on, xhair_text_on)
				floored_3, background_color3 = rotation_holder
				background_color3, floored_3.ImageTransparency = get_setting_4, math.clamp(get_setting_4("XhairLogoFade", 0), 0, 1)
				local now = os.clock()
				local m5 = cell_16[4][cell_16[6]] and math.min(now - cell_16[4][cell_16[6]], 0.1) or 0
				cell_16[4][cell_16[6]] = now
				now = get_setting
				local xhair_logo_spin = now("XhairLogoSpin", true)
				if xhair_logo_spin then
					now = nil
					now, cell_17[4][cell_17[6]] = get_setting_4, (cell_17[4][cell_17[6]] + get_setting_4("XhairLogoSpinSpeed", 90) * m5) % 360
					local rotation_holder_2 = rotation_holder
					rotation_holder_2.Rotation = cell_17[4][cell_17[6]]
				else
					cell_17[4][cell_17[6]] = 0
					local rotation_holder_3 = rotation_holder
					rotation_holder_3.Rotation = 0
				end
				now = get_setting
				m5 = now("XhairLogoBeside", true)
				now = nil
				if m5 then
					local absolute_size_holder_3 = absolute_size_holder
					now = absolute_size_holder_3.Visible
				else
					now = m5
				end
				m5 = nil
				if now then
					local absolute_size_holder_4 = absolute_size_holder
					m5 = absolute_size_holder_4.AbsoluteSize.X > 0
				else
					m5 = now
				end
				if m5 then
					local get_setting_4_5, floored_4, E3, rotation_holder_4, M5, N2, g4 = get_setting_4, math.floor(get_setting_4("XhairLogoGap", 6)), xhair_logo_spin and xhair_text_on * 0.7071 or xhair_text_on * 0.5, rotation_holder
					M5, N2, g4, rotation_holder_4.Position = absolute_size_holder, get_setting_4, absolute_size_holder, UDim2.new(0.5, -math.floor(absolute_size_holder.AbsoluteSize.X * 0.5 + floored_4 + E3), 0.5, math.floor(get_setting_4("XhairTextDrop", 26) + absolute_size_holder.AbsoluteSize.Y * 0.5))
				else
					local rotation_holder_5, E4 = rotation_holder
					E4, rotation_holder_5.Position = get_setting_4, UDim2.new(0.5, 0, 0.5, math.floor(get_setting_4("XhairLogoDrop", 48) + xhair_text_on * 0.5))
				end
			end
		else
			local rotation_holder_6 = rotation_holder
			rotation_holder_6.Visible = false
		end
	end
end

-- MODULE[237]  | dump2 match 100%
function Nebula.build_esp_arrow(cam_holder, clock_holder, up3, up4, alpha_holder, up6, up7, up8, up9)
	return function (n5, arrowPulse)
		local a2 = cam_holder
		local point_to_object_space = a2.cam.CFrame:PointToObjectSpace(arrowPulse)
		a2, arrowPulse = math.atan2(point_to_object_space.X, -point_to_object_space.Z), cam_holder
		local size, vec2 = arrowPulse.size, Vector2.new(math.sin(a2), -math.cos(a2))
		point_to_object_space = Vector2.new(-vec2.Y, vec2.X)
		a2 = clock_holder
		local arrowSize, K1 = a2.arrowSize, clock_holder
		arrowPulse = K1.arrowPulse
		if arrowPulse then
			a2 = nil
			a2, arrowSize = clock_holder, arrowSize * (1 + 0.18 * math.sin(clock_holder.clock * 6))
		end
		arrowPulse, K1 = clock_holder, Vector2.new(size.X / 2, size.Y / 2) + vec2 * clock_holder.arrowDist
		local point_a, point_b, point_c, W1 = K1 + vec2 * arrowSize, K1 - vec2 * arrowSize * 0.3 + point_to_object_space * arrowSize * 0.6, K1 - vec2 * arrowSize * 0.3 - point_to_object_space * arrowSize * 0.6
		a2 = up3
		point_to_object_space = a2(n5, "Triangle")
		point_to_object_space.PointA = point_a
		point_to_object_space.PointB = point_b
		point_to_object_space.PointC = point_c
		a2 = up4
		point_to_object_space.Color = a2(0)
		point_to_object_space.Filled = true
		local outline, p1, p2 = clock_holder
		p2, point_to_object_space.Transparency = alpha_holder, outline.arrowAlpha * alpha_holder.alpha
		point_to_object_space.ZIndex = 2
		point_to_object_space.Visible = true
		size = clock_holder
		outline = size.outline
		if outline then
			local z4, W2 = up6
			point_to_object_space = up7
			z4(n5, point_a, point_b, point_to_object_space, 1, 1)
			z4, p2 = up6, up7
			z4(n5, point_b, point_c, p2, 1, 1)
			size, a2 = up6, up7
			size(n5, point_c, point_a, a2, 1, 1)
		end
		outline = clock_holder
		point_a = outline.arrowText
		if point_a then
			local E5, m1 = up8
			point_c, a2 = alpha_holder, up9
			E5(n5, ("%dm"):format(math.floor(alpha_holder.dist + 0.5)), K1 - vec2 * 12 - Vector2.new(0, 6), up9, 11)
		end
	end
end

-- MODULE[6331]  | dump2 match 80%
function Nebula.build_health_bar_style(seed_holder, flow_off_holder, up3, up4)
	return function (E6)
		local N2 = seed_holder
		local g1 = N2.override
		if g1 then
			N2 = seed_holder
			return N2.override
		end
		N2 = flow_off_holder
		g1 = N2.mode
		N2 = g1 == "Static"
		if N2 then
			local flow_off_holder_2 = flow_off_holder
			return flow_off_holder_2.c1
		end
		N2 = g1 == "Health"
		if N2 then
			local l4, seed_holder_2 = up3, seed_holder
			return l4(seed_holder_2.hp)
		end
		N2 = g1 == "Distance"
		if N2 then
			local flow_off_holder_3 = flow_off_holder
			local c13, b2 = flow_off_holder_3.c1, flow_off_holder
			local c23, seed_holder_3 = b2.c2, seed_holder
			b2 = table.pack(math.clamp(seed_holder_3.dist / 400, 0, 1))
			return c13:Lerp(c23, unpack_n(b2))
		end
		N2 = flow_off_holder
		local flow_off_holder_4, seed_holder_4, n3, p3 = flow_off_holder, seed_holder, E6 * N2.spread + flow_off_holder.flowOff + seed_holder.seed, g1 == "Pulse"
		if p3 then
			E6 = flow_off_holder
			local c14, flow_off_holder_5 = E6.c1, flow_off_holder
			local c24, w2 = flow_off_holder_5.c2, 0.5 - 0.5 * math.cos(n3 * 6.283185307179586)
			return c14:Lerp(c24, w2)
		end
		p3 = g1 == "Rainbow"
		if p3 then
			E6 = flow_off_holder
			return Color3.fromHSV(n3 % 1, E6.sat, 1)
		end
		N2 = up4
		return N2(n3)
	end
end

-- MODULE[11377]  | dump2 match 94%
function Nebula.build_highlight(cell, cell_2, chams_line_col_holder, alpha_holder, up5)
	return function (n4, adornee)
		local g1 = n4.hl
		if not adornee then
			if g1 and g1.Enabled then
				g1.Enabled = false
			end
			return
		end
		local l1 = not (g1 and g1.Parent)
		if l1 then
			g1 = Instance.new("Highlight")
			g1.Name = "\000"
			g1.Parent = cell[4][cell[6]] or cell_2[4][cell_2[6]]
			n4.hl = g1
		end
		if g1.Adornee ~= adornee then
			g1.Adornee = adornee
		end
		adornee = chams_line_col_holder
		local E2, m1, m2 = adornee.chamsMode == "Custom"
		if E2 then
			adornee = alpha_holder
			m2 = not adornee.override
		else
			m2 = E2
		end
		if m2 then
			E2, l1 = chams_line_col_holder
			l1, g1.FillColor, g1.OutlineColor = chams_line_col_holder, E2.chamsCol, chams_line_col_holder.chamsLineCol
		else
			adornee, n4 = up5
			n4, g1.FillColor, g1.OutlineColor = up5, adornee(0), up5(0.5)
		end
		l1, m2 = chams_line_col_holder
		m2, g1.FillTransparency = alpha_holder, 1 - l1.chamsFill * alpha_holder.alpha
		E2, m2 = chams_line_col_holder
		m2, g1.OutlineTransparency = alpha_holder, 1 - E2.chamsLine * alpha_holder.alpha
		l1 = chams_line_col_holder
		g1.DepthMode = l1.chamsWalls and Enum.HighlightDepthMode.AlwaysOnTop or Enum.HighlightDepthMode.Occluded
		g1.Enabled = true
	end
end

-- MODULE[6141]  | dump2 match 61%
function Nebula.build_mine_markers(ui_holder, get_setting, up3, up4, up5, cell, cell_7, cell_8)
	return function ()
		local now = ui_holder
		if now.destroyed then
			return
		end
		now = get_setting
		local clear_mines_show, workspace_current_camera, a1 = now("ClearMinesShow", true), workspace.CurrentCamera
		now = up3
		local a2 = now.Parent ~= workspace_current_camera
		if a2 then
			now = up3
			now.Parent = workspace_current_camera
		end
		local pairs_ref, T1 = pairs
		local T2, z1 = up4
		for key, value in pairs_ref(T2) do
			if value then
				a2, now = clear_mines_show and value.hitbox.Parent
				if a2 then
					workspace_current_camera = up5
					now = (workspace_current_camera(key))
				else
					now = a2
				end
				if now then
					local w2 = not value.box
					if w2 then
						local box_handle_adornment = Instance.new("BoxHandleAdornment")
						box_handle_adornment.AlwaysOnTop = true
						box_handle_adornment.ZIndex = 5
						box_handle_adornment.Color3 = Color3.fromRGB(255, 70, 90)
						box_handle_adornment.Transparency = 0.35
						local parent = up3
						box_handle_adornment.Parent = parent
						value.box = box_handle_adornment
					end
					value.box.Adornee = value.hitbox
					value.box.Size = value.hitbox.Size
					value.box.Visible = true
				elseif value.box then
					value.box.Visible = false
				end
			end
		end
		now = os.clock()
		pairs_ref = now - cell[4][cell[6]] > 0.25
		if pairs_ref then
			cell[4][cell[6]] = now
			clear_mines_show, T2, a2 = pairs, up4, 0
			for key_2, value_2 in clear_mines_show(T2) do
				local p1, N1 = value_2 and value_2.hitbox.Parent
				if p1 then
					value_2 = up5
					N1 = (value_2(key_2))
				else
					N1 = p1
				end
				a2 = if N1 then a2 + 1 else a2
			end
			local ui_holder_2, ui_holder_3, get_setting_2, s4, s5 = ui_holder, ui_holder, get_setting
			ui_holder_2.say(ui_holder.ui.MineStatus, not get_setting("ClearMinesOn", false) and ("off  |  %d enemy mines out"):format(a2) or ("%d out  |  %d tries  |  %d cleared"):format(a2, cell_7[4][cell_7[6]], cell_8[4][cell_8[6]]))
		end
	end
end

-- MODULE[7591]  | dump2 match 100%
function Nebula.build_player_esp_labels(get_setting, get_setting_2, get_setting_3, get_setting_4, up5, up6, cell)
	return function (n7)
		local l2 = get_setting
		l2.clock = n7
		local b1, w1 = get_setting
		l2 = get_setting_2
		b1.team = l2("PxTeam", true)
		local w2, a1 = get_setting
		l2 = get_setting_3
		w2.maxDist = l2("PxMaxDist", 0)
		l2, w2 = get_setting, get_setting_2
		l2.outline = w2("PxOutline", true)
		l2, w2 = get_setting, get_setting_2
		l2.dim = w2("PxDim", false)
		l2, b1 = get_setting, get_setting_3
		l2.dimAlpha = b1("PxDimAlpha", 40) / 100
		w2, l2 = get_setting, get_setting_2
		w2.box = l2("PxBox", true)
		w2, l2 = get_setting, get_setting_3
		w2.boxStyle = l2("PxBoxStyle", "Corners")
		b1, w2 = get_setting, get_setting_3
		b1.thick = w2("PxThick", 15) / 10
		w2, l2 = get_setting, get_setting_3
		w2.cornerLen = l2("PxCornerLen", 30) / 100
		w2, b1 = get_setting, get_setting_3
		w2.boxWidth = b1("PxBoxWidth", 60) / 100
		b1, l2 = get_setting, get_setting_2
		b1.fill = l2("PxFill", false)
		w2, b1 = get_setting, get_setting_3
		w2.fillAmt = b1("PxFillAmt", 12) / 100
		b1, w2 = get_setting
		w2, b1.spin3D = get_setting_3, math.rad(get_setting_3("PxSpin3D", 0))
		b1, l2 = get_setting, get_setting_3
		b1.mode = l2("PxMode", "Gradient")
		local a2, o1 = get_setting
		w2 = get_setting_4
		a2.c1 = w2("PxC1", Color3.fromRGB(167, 121, 255))
		b1, w2 = get_setting, get_setting_4
		b1.c2 = w2("PxC2", Color3.fromRGB(95, 170, 255))
		a2, l2 = get_setting, get_setting_4
		a2.c3 = l2("PxC3", Color3.fromRGB(167, 121, 255))
		w2, l2 = get_setting, get_setting_2
		b1 = l2("PxFlowOn", true)
		a2 = nil
		if b1 then
			local get_setting_3_2, T1 = get_setting_3
			T1, a2 = get_setting_2, n7 * get_setting_3_2("PxFlow", 40) / 100 * 0.25 * (get_setting_2("PxReverse", false) and 1 or -1)
		else
			a2 = b1
		end
		w2.flowOff = a2 or 0
		n7, w2 = get_setting, get_setting_3
		n7.spread = w2("PxSpread", 100) / 100
		n7, w2 = get_setting, get_setting_2
		n7.perPlayer = w2("PxPerPlayer", false)
		a2, b1 = get_setting, get_setting_3
		a2.sat = b1("PxSat", 55) / 100
		a2, n7 = get_setting, get_setting_2
		a2.name = n7("PxName", true)
		b1, w2 = get_setting
		w2, b1.nameSize = get_setting_3, math.floor(get_setting_3("PxNameSize", 13))
		a2, w2 = get_setting, get_setting_3
		a2.nameMode = w2("PxNameMode", "White")
		local o3, T2, z1 = get_setting, get_setting_4
		a2 = up5
		o3.nameCol = T2("PxNameCol", a2)
		n7, b1 = get_setting, get_setting_2
		n7.userName = b1("PxUserName", false)
		l2, n7 = get_setting, get_setting_2
		l2.dist = n7("PxDist", true)
		w2, o3 = get_setting
		o3, w2.distSize = get_setting_3, math.floor(get_setting_3("PxDistSize", 12))
		n7, T2 = get_setting, get_setting_3
		n7.distMode = T2("PxDistMode", "White")
		w2, o3 = get_setting, get_setting_4
		w2.distCol = o3("PxDistCol", Color3.fromRGB(200, 200, 210))
		b1, T2 = get_setting, get_setting_2
		b1.weapon = T2("PxWeapon", false)
		T2, l2 = get_setting
		l2, T2.weapSize = get_setting_3, math.floor(get_setting_3("PxWeapSize", 12))
		b1, o3 = get_setting, get_setting_3
		b1.weapMode = o3("PxWeapMode", "White")
		o3, b1 = get_setting, get_setting_4
		o3.weapCol = b1("PxWeapCol", Color3.fromRGB(200, 200, 210))
		w2, o3 = get_setting, get_setting_2
		w2.bar = o3("PxBar", true)
		o3, T2 = get_setting, get_setting_3
		o3.barSide = T2("PxBarSide", "Left")
		o3, n7 = get_setting
		n7, o3.barWidth = get_setting_3, math.floor(get_setting_3("PxBarWidth", 2))
		w2, T2 = get_setting, get_setting_3
		w2.barMode = T2("PxBarMode", "Health")
		local z2, K1, Z1 = get_setting, get_setting_4
		b1 = up6
		z2.barCol = K1("PxBarCol", b1)
		b1, z2 = get_setting, get_setting_2
		b1.barNum = z2("PxBarNum", false)
		l2, T2 = get_setting, get_setting_2
		l2.skel = T2("PxSkel", false)
		l2, z2 = get_setting, get_setting_3
		l2.skelThick = z2("PxSkelThick", 15) / 10
		o3, K1 = get_setting, get_setting_3
		o3.skelMode = K1("PxSkelMode", "Match ESP")
		a2, b1, T2 = get_setting, get_setting_4, up5
		a2.skelCol = b1("PxSkelCol", T2)
		n7, T2 = get_setting, get_setting_2
		n7.head = T2("PxHead", false)
		T2, z2 = get_setting, get_setting_3
		T2.headScale = z2("PxHeadScale", 100) / 100
		n7, K1 = get_setting, get_setting_2
		n7.headFill = K1("PxHeadFill", false)
		n7, K1 = get_setting, get_setting_2
		n7.tracer = K1("PxTracer", false)
		l2, b1 = get_setting, get_setting_3
		l2.tracerFrom = b1("PxTracerFrom", "Bottom")
		w2, b1 = get_setting, get_setting_3
		w2.tracerTo = b1("PxTracerTo", "Feet")
		z2, b1 = get_setting, get_setting_3
		z2.tracerThick = b1("PxTracerThick", 15) / 10
		K1, b1 = get_setting, get_setting_2
		K1.arrows = b1("PxArrows", true)
		a2, T2 = get_setting, get_setting_3
		a2.arrowDist = T2("PxArrowDist", 170)
		a2, T2 = get_setting, get_setting_3
		a2.arrowSize = T2("PxArrowSize", 12)
		l2, w2 = get_setting, get_setting_3
		l2.arrowAlpha = w2("PxArrowAlpha", 80) / 100
		n7, l2 = get_setting, get_setting_2
		n7.arrowPulse = l2("PxArrowPulse", false)
		o3, T2 = get_setting, get_setting_2
		o3.arrowText = T2("PxArrowText", false)
		b1, o3 = get_setting, get_setting_2
		b1.glow = o3("PxGlow", false)
		a2, K1 = get_setting, get_setting_3
		a2.glowSize = K1("PxGlowSize", 6)
		K1, w2 = get_setting, get_setting_3
		K1.glowAlpha = w2("PxGlowAlpha", 25) / 100
		o3, z2 = get_setting, get_setting_2
		o3.chams = z2("PxChams", false)
		o3, T2 = get_setting, get_setting_3
		o3.chamsFill = T2("PxChamsFill", 35) / 100
		n7, K1 = get_setting, get_setting_3
		n7.chamsLine = K1("PxChamsLine", 90) / 100
		z2, K1 = get_setting, get_setting_3
		z2.chamsMode = K1("PxChamsMode", "Match ESP")
		l2, T2 = get_setting, get_setting_4
		l2.chamsCol = T2("PxChamsCol", Color3.fromRGB(167, 121, 255))
		T2, w2, n7 = get_setting, get_setting_4, up5
		T2.chamsLineCol = w2("PxChamsLineCol", n7)
		z2, b1 = get_setting, get_setting_2
		z2.chamsWalls = b1("PxChamsWalls", true)
		o3, K1 = get_setting, get_setting_2
		o3.trail = K1("PxTrail", false)
		n7, K1 = get_setting, get_setting_3
		n7.trailLen = K1("PxTrailLen", 10) / 10
		n7, b1 = get_setting, get_setting_3
		n7.trailThick = b1("PxTrailThick", 20) / 10
		w2, a2 = get_setting, get_setting_2
		w2.predict = a2("PxPredict", false)
		l2, n7 = get_setting, get_setting_3
		l2.predictTime = n7("PxPredictTime", 5) / 10
		a2, n7 = get_setting, get_setting_3
		a2.predictThick = n7("PxPredictThick", 15) / 10
		w2, l2 = get_setting, get_setting_2
		w2.tags = l2("PxTags", false)
		w2, T2 = get_setting, get_setting_2
		w2.tagHp = T2("PxTagHp", true)
		b1, w2 = get_setting, get_setting_2
		b1.tagLow = w2("PxTagLow", true)
		z2, n7 = get_setting, get_setting_2
		z2.tagTarget = n7("PxTagTarget", true)
		o3, z2 = get_setting, get_setting_2
		o3.tagWall = z2("PxTagWall", false)
		l2, w2 = get_setting, get_setting_2
		l2.tagMove = w2("PxTagMove", false)
		n7, K1 = get_setting
		K1, n7.tagSize = get_setting_3, math.floor(get_setting_3("PxTagSize", 11))
		z2, l2 = get_setting, get_setting_4
		z2.targetColRaw = l2("PxTargetCol", Color3.fromRGB(255, 80, 100))
		b1, w2 = get_setting, get_setting_2
		b1.look = w2("PxLook", false)
		a2, o3 = get_setting, get_setting_3
		a2.lookLen = o3("PxLookLen", 8)
		local get_setting_5, m1 = get_setting
		get_setting_5.namePos = cell[4][cell[6]]("PxName")
		b1 = get_setting
		b1.distPos = cell[4][cell[6]]("PxDist")
		o3 = get_setting
		o3.weapPos = cell[4][cell[6]]("PxWeap")
		o3 = get_setting
		o3.tagsPos = cell[4][cell[6]]("PxTags")
		o3, b1 = get_setting, get_setting_3
		o3.barGap = b1("PxBarGap", 0) or 0
	end
end

-- MODULE[8706]  | dump2 match 67%
function Nebula.build_safe_zone_marker(counter_on_holder, up2, up3, up4, up5, up6, get_setting, up8, cell, cell_10, up11)
	return function (n7)
		local o2 = counter_on_holder
		local counterOn, z1 = o2.counterOn
		if counterOn then
			o2 = counter_on_holder
			z1 = o2.counterOn()
		else
			z1 = counterOn
		end
		o2 = nil
		if z1 then
			o2 = z1
		else
			counterOn = counter_on_holder
			o2 = counterOn.rageActive == true
		end
		counterOn = counter_on_holder
		local destroyed, K1, Z1 = counterOn.destroyed
		if destroyed then
			K1 = destroyed
		else
			z1 = up2
			K1 = not z1("SafeMe", true)
		end
		local image, u1 = K1 or not o2
		if image then
			destroyed = up3
			destroyed.Enabled = false
			return
		end
		z1 = up4
		image = z1.Character
		local position_holder, u3 = image and (image:FindFirstChild("HumanoidRootPart"))
		counterOn = up5
		image = counterOn()
		K1 = not (position_holder and image)
		if K1 then
			counterOn = up3
			counterOn.Enabled = false
			return
		end
		destroyed = up6
		K1 = destroyed.Parent ~= workspace
		if K1 then
			destroyed = up6
			destroyed.Parent = workspace
		end
		o2 = up6
		o2.CFrame = CFrame.new(position_holder.Position + Vector3.new(0, 3.5, 0))
		z1 = get_setting
		destroyed, K1 = z1("SafeMeSize", 56), up3
		K1.Size = UDim2.fromOffset(destroyed + 20, destroyed + 26)
		z1 = up8
		z1.Size = UDim2.fromOffset(destroyed, destroyed)
		destroyed = up8
		destroyed.Image = image
		local M4, M5
		M5, cell[4][cell[6]] = get_setting, (cell[4][cell[6]] + get_setting("SafeMeSpin", 180) * (n7 or 0.016)) % 360
		image = up8
		image.Rotation = cell[4][cell[6]]
		local distance, N1 = (cell_10[4][cell_10[6]].CFrame.Position - position_holder.Position).Magnitude
		destroyed, counterOn = up11, up2
		destroyed.Visible = counterOn("SafeMeDist", true)
		n7 = up11
		n7.Text = distance < 10000 and ("%d"):format(distance) or distance < 1000000 and ("%.1fk"):format(distance / 1000) or ("%.1fM"):format(distance / 1000000)
		K1 = up3
		K1.Enabled = true
	end
end

-- MODULE[10444]  | dump2 match 100%
function Nebula.build_text_bounds(instance_holder, cell, up3, instance_holder_4)
	return function ()
		local n6 = instance_holder
		if not n6.Instance.Visible then
			return
		end
		n6 = os.clock() >= cell[4][cell[6]]
		if n6 then
			local instance_holder_2 = instance_holder
			instance_holder_2.Instance.Visible = false
			return
		end
		n6 = up3
		local waifu = n6.LayoutRegistry.Waifu
		n6 = waifu and waifu.Instance
		waifu = not n6 or not n6.Visible
		if waifu then
			local instance_holder_3 = instance_holder
			instance_holder_3.Instance.Visible = false
			return
		end
		local instance_holder_4_2, M2 = instance_holder_4
		M2, instance_holder_4_2.Instance.Size = instance_holder_4, UDim2.new(0, math.min(230, instance_holder_4.Instance.TextBounds.X), 0, 0)
		waifu = instance_holder
		waifu.Instance.Position = UDim2.fromOffset(n6.Position.X.Offset + 8, n6.Position.Y.Offset - 6)
	end
end

-- MODULE[10153]  | dump2 match 75%
function Nebula.build_text_transparency(alpha_holder, up2)
	return function (E4, text, position, text_color3, text_size, l1)
		local b2 = alpha_holder
		local text_holder = b2(E4, "Text")
		local gui, a1 = E4.gui
		if gui then
			text_holder.Text = text
			text_holder.TextSize = text_size
			text_holder.TextColor3 = text_color3
			E4 = up2
			text_holder.TextTransparency = 1 - E4.alpha
			text_holder.AnchorPoint = l1 and Vector2.new(0, 0) or Vector2.new(0.5, 0)
			text_holder.TextXAlignment = l1 and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center
			text_holder.Size = UDim2.fromOffset(l1 and 120 or 200, text_size + 2)
			text_holder.Position = UDim2.fromOffset(position.X, position.Y)
			text_holder.ZIndex = 13
		else
			text_holder.Text = text
			text_holder.Size = text_size
			text_holder.Center = not l1
			text_holder.Outline = true
			pcall(function ()
				text_holder.Font = 2
			end)
			text_holder.Color = text_color3
			text_holder.Position = position
			b2 = up2
			text_holder.Transparency = b2.alpha
			text_holder.ZIndex = 3
		end
		text_holder.Visible = true
		return text_holder
	end
end

-- MODULE[4757]  | dump2 match 75%
function Nebula.collect_cham_targets(anim_holder, up2, up3, up4, up5, ui_holder, cell, cell_8, up9, cell_10, up11, up12, up13, up14, up15, get_setting, crystal_holder, up18, say_holder)
	return function ()
		local list, c1 = {}
		local now = anim_holder
		list.Weapon = now("Weapon")
		now = anim_holder
		list.Arms = now("Arms")
		now = anim_holder
		list.Body = now("Body")
		local E3, A1, A2 = not (list.Weapon or list.Arms or list.Body)
		if E3 then
			now = up2
			local A3 = next(now)
			local P1
			if A3 then
				P1 = A3
			else
				local i1, i2
				i2, P1 = up3, next(up3)
			end
			A3 = nil
			if P1 then
				A3 = P1
			else
				local s1, s2
				s2, A3 = up4, next(up4)
			end
			if A3 then
				P1 = up5
				P1()
			end
			A3 = ui_holder
			A3.say(ui_holder.ui.XChamStatus, "off")
			return
		end
		now = os.clock()
		local s6, p1 = cell[4][cell[6]] or now - cell_8[4][cell_8[6]] >= 0.25
		if s6 then
			cell[4][cell[6]], cell_8[4][cell_8[6]] = false, now
			E3 = up9
			cell_10[4][cell_10[6]] = E3(list.Arms)
		end
		local cell_2, list_2, ipairs_ref, l1, b1 = {Weapon = 0, Arms = 0, Body = 0}, {}, ipairs, {"Weapon", "Arms", "Body"}
		for key, value in ipairs_ref(l1) do
			local P2, i3 = list[value]
			if P2 then
				key = up11
				now = key(value)
				E3 = s6 or (now.anim ~= nil or value == "Arms")
				if E3 then
					local ipairs_ref_2, a1 = ipairs, cell_10[4][cell_10[6]][value]
					for key_2, value_2 in ipairs_ref_2(a1) do
						local parent = value_2.Parent
						if parent then
							local b6 = up12
							local a2, o1 = b6(value, now, key_2)
							b6 = up13
							b6(value_2, value, now, a2, o1)
							if s6 then
								b6 = up14
								b6(value_2)
							end
							list_2[value_2] = true
							cell_2[value] = cell_2[value] + 1
						end
					end
				else
					local ipairs_ref_3, a2 = ipairs, cell_10[4][cell_10[6]][value]
					for key_3, value_3 in ipairs_ref_3(a2) do
						key_3 = up2
						if key_3[value_3] then
							list_2[value_3] = true
							cell_2[value] = cell_2[value] + 1
						end
					end
				end
				local b5, get_setting_2 = up15, get_setting
				b5(value, now, get_setting_2("XCham" .. value .. "Fx", true))
			else
				local b6, w2 = up15
				local crystal_holder_2 = crystal_holder
				b6(value, crystal_holder_2.Crystal, false)
			end
		end
		if s6 then
			l1, now = pairs, up2
			for key_4 in l1(now) do
				E3 = not list_2[key_4]
				if E3 then
					ipairs_ref = up18
					ipairs_ref(key_4)
				end
			end
			local E5, body, xChamClothes = say_holder, list.Body
			if body then
				local get_setting_3 = get_setting
				xChamClothes = (get_setting_3("XChamClothes", true))
			else
				xChamClothes = body
			end
			E5(xChamClothes)
			E5 = ui_holder
			E5.say(ui_holder.ui.XChamStatus, ("weapon %d  arms %d  body %d"):format(cell_2.Weapon, cell_2.Arms, cell_2.Body))
		end
	end
end

-- MODULE[10088]  | dump2 match 89%
function Nebula.layout_esp_box_and_bars(cam_holder, up2, predict_thick_holder, up4, up5, up6, up7, seed_holder, up9, up10, up11, bar_num_holder, up13, up14, up15, weapon_of_holder, up17, up18, up19, up20)
	return function (gui_holder, vector2, velocity, tracer, _1, k1)
		local position, v1 = _1.Position
		local v2 = cam_holder
		local upVector, U1 = v2.cam.CFrame.UpVector
		v2 = up2
		local U2, L1 = v2(position + upVector * 2.7)
		v2 = up2
		local vector22, boxStyle = v2(position - upVector * 3.1)
		v2 = cam_holder
		local x_holder, y1, V1 = v2.size, L1 and boxStyle
		if y1 then
			v2 = vector22.Y > 0
			V1 = v2
		else
			V1 = y1
		end
		local max, S1 = not (V1 and U2.Y < x_holder.Y and U2.X > -50 and U2.X < x_holder.X + 50)
		if max then
			y1 = predict_thick_holder
			v2 = y1.arrows and not gui_holder.gui
			if v2 then
				V1 = up4
				V1(gui_holder, position)
			end
			return
		end
		max, L1, V1 = math.max, vector22.Y
		V1 = L1 - U2.Y
		local M1, S3 = max(V1, 6), predict_thick_holder
		local H1 = M1 * S3.boxWidth
		max = (U2.X + vector22.X) / 2
		local B1 = max - H1 / 2
		local y, clamped2 = U2.Y, predict_thick_holder
		U2, y1 = clamped2.thick
		if gui_holder.gui then
			y1 = {x = B1, y = y, w = H1, h = M1}
			gui_holder.lay = y1
		end
		local function D2(j1, h1, I1, J1)
			if j1 == "b" then
				return I1 + h1
			end
			if j1 == "a" then
				return I1 + J1 + h1
			end
			return I1 + h1 * J1
		end
		local function j1(cell, I1)
			if cell then
				return Vector2.new(D2(cell[1], cell[2], B1, H1), D2(cell[3], cell[4], y, M1)), true
			end
			return I1, false
		end
		L1 = predict_thick_holder
		local D3, h1, h2, h3 = L1.box
		if D3 then
			vector22 = predict_thick_holder
			boxStyle, S3 = vector22.boxStyle, predict_thick_holder
			clamped2 = S3.fill and boxStyle ~= "3D"
			if clamped2 then
				V1, v2, L1 = up5, up6, predict_thick_holder
				V1(gui_holder, Vector2.new(B1, y), Vector2.new(H1, M1), up6(0), predict_thick_holder.fillAmt)
			end
			local vec2, vec2_2, vec2_3, vec2_4, I1 = Vector2.new(B1, y), Vector2.new(B1 + H1, y), Vector2.new(B1 + H1, y + M1), Vector2.new(B1, y + M1), boxStyle == "Full"
			if I1 then
				local I2 = up7
				I2(gui_holder, vec2, vec2_2, 0, 0.25, 4, U2, nil, true)
				I2 = up7
				I2(gui_holder, vec2_2, vec2_3, 0.25, 0.5, 4, U2, nil, true)
				I2 = up7
				I2(gui_holder, vec2_3, vec2_4, 0.5, 0.75, 4, U2, nil, true)
				I2 = up7
				I2(gui_holder, vec2_4, vec2, 0.75, 1, 4, U2, nil, true)
			else
				local I3 = boxStyle == "3D"
				if I3 then
					local lookVector = predict_thick_holder
					local J1, d1 = lookVector.spin3D > 0
					if J1 then
						local predict_thick_holder_2, x1, R1 = predict_thick_holder
						x1, R1, d1 = predict_thick_holder, seed_holder, predict_thick_holder_2.clock * predict_thick_holder.spin3D + seed_holder.seed * 6.283185307179586
					else
						lookVector = _1.CFrame.LookVector
						d1 = math.atan2(-lookVector.X, -lookVector.Z)
					end
					lookVector, J1 = CFrame.new(position) * CFrame.Angles(0, d1, 0), predict_thick_holder
					local d2, list, x2 = 2 * J1.boxWidth / 0.6, {}, true
					for index = 0, 7, 1 do
						local q1, f1, ny1, Ey1 = index % 2 == 0 and -d2 or d2, math.floor(index / 2) % 2 == 0 and -3.1 or 2.7, index < 4 and -d2 or d2, up2
						local my1, sy1 = Ey1(lookVector:PointToWorldSpace(Vector3.new(q1, f1, ny1)))
						list[index] = my1
						x2 = if not sy1 then false else x2
					end
					if x2 then
						lookVector, J1 = {{0, 1}, {2, 3}, {4, 5}, {6, 7}, {0, 2}, {1, 3}, {4, 6}, {5, 7}, {0, 4}, {1, 5}, {2, 6}, {3, 7}}, ipairs
						for key, value in J1(lookVector) do
							d2 = up7
							d2(gui_holder, list[value[1]], list[value[2]], (key - 1) / 12, key / 12, 1, U2, nil, true)
						end
					end
				else
					local I5 = predict_thick_holder
					local J2 = H1 * I5.cornerLen
					local vec2_5, vec2_6, x3 = Vector2.new(J2, 0), Vector2.new(0, J2), up7
					x3(gui_holder, vec2, vec2 + vec2_5, 0, 0.06, 2, U2, nil, true)
					I5 = up7
					I5(gui_holder, vec2, vec2 + vec2_6, 1, 0.94, 2, U2, nil, true)
					J2 = up7
					J2(gui_holder, vec2_2, vec2_2 - vec2_5, 0.25, 0.19, 2, U2, nil, true)
					x3 = up7
					x3(gui_holder, vec2_2, vec2_2 + vec2_6, 0.25, 0.31, 2, U2, nil, true)
					x3 = up7
					x3(gui_holder, vec2_3, vec2_3 - vec2_6, 0.5, 0.44, 2, U2, nil, true)
					x3 = up7
					x3(gui_holder, vec2_3, vec2_3 - vec2_5, 0.5, 0.56, 2, U2, nil, true)
					J2 = up7
					J2(gui_holder, vec2_4, vec2_4 + vec2_5, 0.75, 0.69, 2, U2, nil, true)
					J2 = up7
					J2(gui_holder, vec2_4, vec2_4 - vec2_6, 0.75, 0.81, 2, U2, nil, true)
				end
			end
		end
		V1 = predict_thick_holder
		D3 = V1.skel
		if D3 then
			S3 = up9
			vector22, clamped2 = S3(velocity), predict_thick_holder
			boxStyle, V1 = clamped2.skelMode == "Custom"
			if boxStyle then
				local N3 = seed_holder
				local override = N3.override
				if override then
					V1 = override
				else
					N3 = predict_thick_holder
					V1 = N3.skelCol
				end
			else
				V1 = boxStyle
			end
			local N4, ipairs_ref = V1 or nil, ipairs
			for key_2, value_2 in ipairs_ref(vector22) do
				local w3, h6 = value_2[1], value_2[2]
				value_2 = w3 and h6 and w3.Parent and h6.Parent
				if value_2 then
					local L4 = up2
					local I6, J3 = L4(w3.Position)
					L4 = up2
					local w4, d4 = L4(h6.Position)
					L4 = J3 and d4
					if L4 then
						d4 = up7
						d4(gui_holder, I6, w4, (key_2 - 1) / #vector22, key_2 / #vector22, 1, predict_thick_holder.skelThick, N4)
					end
				end
			end
		end
		boxStyle = predict_thick_holder
		local vector23, w3 = boxStyle.head and k1
		if vector23 then
			S3 = up2
			clamped2, vector22 = S3(k1.Position)
			V1 = up2
			boxStyle = V1(k1.Position + upVector * k1.Size.Y * 0.6)
			if vector22 then
				local predict_thick_holder_3, clamped, v4 = predict_thick_holder, math.clamp((clamped2 - boxStyle).Magnitude * predict_thick_holder.headScale, 2, 120), predict_thick_holder
				D3, velocity = v4.outline
				if D3 then
					v4 = predict_thick_holder
					velocity = not v4.headFill
				else
					velocity = D3
				end
				if velocity then
					v4 = up10
					v4(gui_holder, clamped2, clamped, up11, U2 + 2, false, 1)
				end
				local v5, L4, predict_thick_holder_4 = up10, up6, predict_thick_holder
				v5(gui_holder, clamped2, clamped, up6(0.1), U2, predict_thick_holder.headFill, 2)
			end
		end
		vector23 = predict_thick_holder
		D3 = vector23.trail and gui_holder.trail and #gui_holder.trail > 1
		if D3 then
			U2 = gui_holder.trail
			clamped2, velocity = #U2, up2
			V1, S3 = velocity(position - Vector3.new(0, 3, 0))
			for index_2 = clamped2, 1, -1 do
				upVector = up2
				vector22, vector23 = upVector(U2[index_2].pos)
				local a1, v6 = (clamped2 - index_2 + 1) / clamped2, vector23 and S3
				if v6 then
					boxStyle = up7
					boxStyle(gui_holder, V1, vector22, a1 * 0.5, a1 * 0.5, 1, math.max(predict_thick_holder.trailThick * (1 - a1 * 0.6), 1), nil, false, 1 - a1 * 0.85)
				end
				S3, V1 = vector23, vector22
			end
		end
		boxStyle = predict_thick_holder
		U2 = boxStyle.predict
		if U2 then
			velocity = _1.AssemblyLinearVelocity
			upVector = velocity.Magnitude > 2
			if upVector then
				vector23, V1 = position - Vector3.new(0, 3, 0), up2
				D3, boxStyle = V1(vector23)
				S3, clamped2 = up2, predict_thick_holder
				local w6, a1 = S3(vector23 + velocity * clamped2.predictTime)
				vector22 = boxStyle and a1 and (w6 - D3).Magnitude > 4
				if vector22 then
					a1 = up7
					a1(gui_holder, D3, w6, 0, 1, 4, predict_thick_holder.predictThick)
					local direction = (w6 - D3).Unit
					local vec2_7, L6 = Vector2.new(-direction.Y, direction.X), up7
					L6(gui_holder, w6, w6 - direction * 8 + vec2_7 * 5, 1, 1, 1, predict_thick_holder.predictThick)
					L6 = up7
					L6(gui_holder, w6, w6 - direction * 8 - vec2_7 * 5, 1, 1, 1, predict_thick_holder.predictThick)
				end
			end
		end
		upVector = predict_thick_holder
		clamped2 = upVector.look and k1
		if clamped2 then
			vector22 = up2
			D3, S3 = vector22(k1.Position)
			velocity = up2
			U2, vector23, position = predict_thick_holder, velocity(k1.Position + k1.CFrame.LookVector * predict_thick_holder.lookLen)
			boxStyle = S3 and position
			if boxStyle then
				V1 = up7
				V1(gui_holder, D3, vector23, 0, 1, 4, 1.5)
			end
		end
		S3, k1 = 0, predict_thick_holder
		local s1, w7, w8 = k1.bar
		if s1 then
			clamped2, boxStyle = math.clamp(tracer.Health / math.max(tracer.MaxHealth, 1), 0, 1), predict_thick_holder
			V1 = boxStyle.barWidth
			upVector, k1, position = predict_thick_holder, 3 + V1 / 2 + predict_thick_holder.barGap, predict_thick_holder
			velocity, vector22, vector23 = position.barSide == "Right"
			if velocity then
				vector22 = Vector2.new(B1 + H1 + k1, y + M1)
				vector23 = Vector2.new(B1 + H1 + k1, y)
			else
				D3 = predict_thick_holder
				local w9 = D3.barSide == "Top"
				if w9 then
					vector22, vector23 = Vector2.new(B1, y - k1), Vector2.new(B1 + H1, y - k1)
					S3 = -(V1 + 3)
				else
					local predict_thick_holder_5 = predict_thick_holder
					if predict_thick_holder_5.barSide == "Bottom" then
						vector22, vector23 = Vector2.new(B1, y + M1 + k1), Vector2.new(B1 + H1, y + M1 + k1)
						S3 = V1 + 3
					else
						vector22 = Vector2.new(B1 - k1, y + M1)
						vector23 = Vector2.new(B1 - k1, y)
					end
				end
			end
			local w12 = bar_num_holder
			w12(gui_holder, vector22, vector23, up11, V1 + 2, 1)
			w12 = clamped2 > 0
			if w12 then
				local a3 = predict_thick_holder
				local o1, barCol = a3.barMode == "Health"
				if o1 then
					a3 = up13
					barCol = (a3(clamped2))
				else
					local o2 = predict_thick_holder
					local G2 = o2.barMode == "Custom"
					if G2 then
						o2 = predict_thick_holder
						barCol = o2.barCol
					else
						local o3 = up6
						barCol = (o3(0))
					end
				end
				a3 = bar_num_holder
				a3(gui_holder, vector22, vector22 + (vector23 - vector22) * clamped2, barCol, V1, 2)
			end
			if y1 then
				y1.bar = {a = vector22, b = vector23, bw = V1}
			end
			w12 = predict_thick_holder
			local barNum = w12.barNum
			if barNum then
				local g2, a4 = vector22 + (vector23 - vector22) * clamped2, predict_thick_holder
				local o4, T1 = a4.barSide == "Top"
				if o4 then
					T1 = o4
				else
					w12 = predict_thick_holder
					T1 = w12.barSide == "Bottom"
				end
				a4 = nil
				if T1 then
					o4 = nil
					o4, a4 = predict_thick_holder, g2 + Vector2.new(0, predict_thick_holder.barSide == "Top" and -14 or 3)
				else
					a4 = T1
				end
				o4 = nil
				if a4 then
					o4 = a4
				else
					T1 = nil
					T1, o4 = predict_thick_holder, g2 + Vector2.new(predict_thick_holder.barSide == "Right" and 10 or -10, -6)
				end
				a4 = up14
				a4(gui_holder, tostring(math.floor(tracer.Health + 0.5)), o4, up13(clamped2), 11)
			end
		end
		D3 = predict_thick_holder
		local name, w13 = D3.name
		if name then
			V1, D3 = "Dummy", typeof(vector2) == "Instance"
			if D3 then
				velocity = predict_thick_holder
				V1 = not velocity.userName and vector2.DisplayName ~= "" and vector2.DisplayName or vector2.Name
			else
				V1 = if type(vector2) == "table" then tostring(rawget(vector2, "DisplayName") or rawget(vector2, "Name") or V1) else V1
			end
			vector22 = predict_thick_holder
			k1, position = y - vector22.nameSize - 3 + math.min(S3, 0), predict_thick_holder
			boxStyle, vector23 = j1(position.namePos, Vector2.new(max, k1)), up14
			local w14, predict_thick_holder_6, predict_thick_holder_7, predict_thick_holder_8, w18 = up15, predict_thick_holder, predict_thick_holder, predict_thick_holder, vector23(gui_holder, V1, boxStyle, up15(predict_thick_holder.nameMode, predict_thick_holder.nameCol), predict_thick_holder.nameSize)
			if y1 then
				clamped2, s1 = {pos = boxStyle, obj = w18}, predict_thick_holder
				clamped2.size = s1.nameSize
				y1.name = clamped2
			end
		end
		V1, name = y + M1 + 2 + math.max(S3, 0), predict_thick_holder
		s1 = name.dist
		if s1 then
			clamped2 = predict_thick_holder
			S3, velocity = j1(clamped2.distPos, Vector2.new(max, V1))
			position = up14
			vector22, boxStyle, k1, name, D3, vector23 = seed_holder, up15, predict_thick_holder, predict_thick_holder, predict_thick_holder, position(gui_holder, ("%dm"):format(math.floor(seed_holder.dist + 0.5)), S3, up15(predict_thick_holder.distMode, predict_thick_holder.distCol, 0.5), predict_thick_holder.distSize)
			if y1 then
				local g4, predict_thick_holder_9 = {pos = S3, obj = vector23}, predict_thick_holder
				g4.size = predict_thick_holder_9.distSize
				y1.dist = g4
			end
			local g5 = not velocity
			if g5 then
				local predict_thick_holder_10 = predict_thick_holder
				V1 += predict_thick_holder_10.distSize
			end
		end
		vector23 = predict_thick_holder
		local weapon, w20, w21 = vector23.weapon
		if weapon then
			s1 = weapon_of_holder
			w21 = s1.weaponOf
		else
			w21 = weapon
		end
		if w21 then
			clamped2, weapon, S3 = weapon_of_holder, pcall(weapon_of_holder.weaponOf, vector2)
			if gui_holder.gui and not (weapon and S3 and S3 ~= "?") then
				weapon, S3 = true, "Weapon"
			end
			position = weapon and S3 and S3 ~= "?"
			if position then
				s1 = predict_thick_holder
				vector23, velocity = j1(s1.weapPos, Vector2.new(max, V1)), up14
				local a5, predict_thick_holder_11, predict_thick_holder_12, predict_thick_holder_13, a9 = up15, predict_thick_holder, predict_thick_holder, predict_thick_holder, velocity(gui_holder, S3, vector23, up15(predict_thick_holder.weapMode, predict_thick_holder.weapCol, 0.5), predict_thick_holder.weapSize)
				if y1 then
					local o5, predict_thick_holder_14 = {pos = vector23, obj = a9}, predict_thick_holder
					o5.size = predict_thick_holder_14.weapSize
					y1.weap = o5
				end
			end
		end
		vector2 = predict_thick_holder
		V1 = vector2.tags
		if V1 then
			vector23, position = B1 + H1 + 4, predict_thick_holder
			w21, s1 = position.bar
			if w21 then
				weapon = predict_thick_holder
				s1 = weapon.barSide == "Right"
			else
				s1 = w21
			end
			S3 = nil
			if s1 then
				velocity = predict_thick_holder
				vector2 = velocity.barWidth + 6
				local predict_thick_holder_15 = predict_thick_holder
				local T3 = vector2 + predict_thick_holder_15.barGap
				S3 = T3
			else
				S3 = s1
			end
			local o7, T4, Z1 = vector23 + (S3 or 0), y, predict_thick_holder
			local u1 = j1(Z1.tagsPos, nil)
			if u1 then
				o7 = u1.X
				T4 = u1.Y
			end
			Z1 = predict_thick_holder
			local tagSize = Z1.tagSize
			local count_holder = y1 and {pos = Vector2.new(o7, T4), size = tagSize, count = 0, width = 0} or nil
			if count_holder then
				y1.tags = count_holder
			end
			local function D4(v8, G3)
				local U3 = up14
				local K1 = U3(gui_holder, v8, Vector2.new(o7, T4), G3, tagSize, true)
				T4 = T4 + tagSize + 1
				if count_holder then
					local o8 = bit32.bxor(229086292, 0)
					U3 = o8
					G3 = nil
					G3, o8 = count_holder.count + 1, to_u32(mul32(837352483, U3) + mul32(837352483, 218457012) + (mul32(3457614814, (bit32.bor(U3, 218457012))) + mul32(3457614812, (bit32.band(U3, 218457012)))))
					count_holder.count = G3
					o8 = bit32.bxor(o8, 293918116)
					local n1, o9 = pcall(function ()
						return K1.TextBounds.X
					end)
					if n1 and o9 > count_holder.width then
						count_holder.width = o9
					end
				end
			end
			Z1, u1 = math.clamp(tracer.Health / math.max(tracer.MaxHealth, 1), 0, 1), predict_thick_holder
			local n1, isTarget = u1.tagTarget
			if n1 then
				u1 = seed_holder
				isTarget = u1.isTarget
			else
				isTarget = n1
			end
			if isTarget then
				u1 = predict_thick_holder
				D4("TARGET", u1.targetColRaw)
			end
			isTarget = predict_thick_holder
			u1 = isTarget.tagHp
			if u1 then
				D4(("%d%%"):format(math.floor(Z1 * 100 + 0.5)), up13(Z1))
			end
			n1 = predict_thick_holder
			isTarget = n1.tagLow and Z1 < 0.35
			if isTarget then
				u1 = up17
				D4("LOW", u1)
			end
			isTarget = predict_thick_holder
			u1 = isTarget.tagWall
			if u1 then
				isTarget = seed_holder
				Z1 = isTarget.visible
				if Z1 then
					n1 = up18
					D4("VISIBLE", n1)
				else
					D4("WALL", Color3.fromRGB(170, 170, 180))
				end
			end
			isTarget = predict_thick_holder
			n1 = isTarget.tagMove
			if n1 then
				u1 = _1.AssemblyLinearVelocity.Magnitude > 2
				isTarget, Z1 = u1 and "MOVING" or "STILL"
				if u1 then
					local n3 = up19
					Z1 = n3
				else
					Z1 = u1
				end
				D4(isTarget, Z1 or Color3.fromRGB(170, 170, 180))
			end
		end
		V1 = predict_thick_holder
		tracer = V1.tracer
		if tracer then
			vector23 = predict_thick_holder
			V1, j1 = vector23.tracerFrom == "Centre"
			if V1 then
				j1 = Vector2.new(x_holder.X / 2, x_holder.Y / 2)
			else
				weapon = predict_thick_holder
				w21 = weapon.tracerFrom == "Top"
				if w21 then
					j1 = Vector2.new(x_holder.X / 2, 0)
				else
					velocity = predict_thick_holder
					y1 = velocity.tracerFrom == "Mouse" and not gui_holder.gui
					if y1 then
						s1 = up20
						j1 = (s1:GetMouseLocation())
					else
						j1 = Vector2.new(x_holder.X / 2, x_holder.Y)
					end
				end
			end
			position = predict_thick_holder
			_1, vector2 = position.tracerTo == "Head"
			if _1 then
				vector2 = Vector2.new(max, y)
			else
				S3 = predict_thick_holder
				vector2 = if S3.tracerTo == "Centre" then Vector2.new(max, y + M1 / 2) else Vector2.new(max, y + M1)
			end
			local n5 = up7
			n5(gui_holder, j1, vector2, 0, 1, 6, predict_thick_holder.tracerThick)
		end
	end
end

-- MODULE[13695]  | dump2 match 97%
function Nebula.run_chams_animation(get_setting, up2, up3, up4, up5)
	return function (n5, col2_holder, g1)
		local anim, b1 = "XCham" .. n5
		local get_setting_2, b3, w1, color = get_setting, os.clock() * (get_setting("XChamSpeed", 5) / 5), col2_holder.col
		if w1 then
			color = w1
		else
			local o2 = up2
			color = (o2(255, 255, 255))
		end
		local tint, alpha = col2_holder.tint
		if tint then
			w1 = up3
			alpha = w1(anim .. "Custom", false)
		else
			alpha = tint
		end
		if alpha then
			w1 = up4
			color = w1(anim .. "Col", color)
		end
		alpha, anim = col2_holder.alpha or 0, col2_holder.anim
		tint = anim == "rainbow"
		if tint then
			color = Color3.fromHSV((b3 * 0.25 + g1 * 0.07) % 1, 0.75, 1)
		else
			local s2, p1 = anim == "cycle"
			if s2 then
				w1 = col2_holder.cycle
				local s3 = b3 * 0.35 % #w1
				local floored, T2 = math.floor(s3), up5
				color = T2(w1[floored + 1], w1[(floored + 1) % #w1 + 1], s3 - floored)
			else
				local s4 = anim == "blend"
				if s4 then
					local col2, p3 = col2_holder.col2 or color, up5
					color = p3(color, col2, 0.5 + 0.5 * math.sin(b3 * 1.6))
				else
					local s6 = anim == "heat"
					if s6 then
						local s7, p4 = 0.5 + 0.3 * math.sin(b3 * 3.1) + 0.2 * math.sin(b3 * 7.3 + g1), up5
						color = p4(color, col2_holder.col2 or color, s7)
					else
						if anim == "pulse" then
							local hsv, p5, M1 = color:ToHSV()
							color = (Color3.fromHSV(hsv, p5, math.clamp(M1 * (0.6 + 0.4 * math.sin(b3 * 2.4)), 0, 1)))
						else
							if anim == "flicker" then
								local s9 = math.noise(b3 * 6, g1 * 0.37) > 0.35 and 0.55 or 0
								alpha = math.max(alpha, s9 + 0.08 * (0.5 + 0.5 * math.sin(b3 * 25 + g1)))
							else
								alpha = if anim == "fade" then math.max(alpha, 0.2 + 0.45 * (0.5 + 0.5 * math.sin(b3 * 1.4 + g1 * 0.2))) else alpha
							end
						end
					end
				end
			end
		end
		g1 = n5 == "Weapon"
		if g1 then
			tint, w1 = get_setting, math.clamp(get_setting("XChamWeaponAlpha", 0), 0, 90) / 100
			alpha = 1 - (1 - alpha) * (1 - w1)
		end
		return color, math.clamp(alpha, 0, 0.95)
	end
end

-- MODULE[9154]  | dump2 match 92%
function Nebula.run_debug_overlay(silent_holder, silent_holder_2, cell, cell_4, cell_5, target_holder, character_holder, cell_8, up9)
	return function ()
		local a2 = silent_holder
		if not a2("DbgTargetFollow", true) then
			return
		end
		a2 = silent_holder_2
		local currentTarget = a2.SILENT.currentTarget
		a2 = not currentTarget
		if a2 then
			local now = os.clock()
			local T2, z1 = now - cell[4][cell[6]] > 0.25
			if T2 then
				cell[4][cell[6]] = now
				local p1 = silent_holder_2
				local o2 = p1.scanSilentTarget()
				p1 = nil
				if o2 then
					local silent_holder_2_2 = silent_holder_2
					p1 = silent_holder_2_2.getPlayerFromPart(o2)
				else
					p1 = o2
				end
				cell_4[4][cell_4[6]] = p1 or nil
			end
			currentTarget = cell_4[4][cell_4[6]]
		end
		a2 = silent_holder_2
		a2.SILENT.indicatorTarget = currentTarget
		local character, M1 = not cell_5[4][cell_5[6]]
		if character then
			local list, target_holder_2, target_holder_3 = {}, target_holder, target_holder
			move_varargs(list, 0, target_holder_2.Target:AddItem(""), target_holder_3.Target:AddItem(""))
			cell_5[4][cell_5[6]] = list
		end
		if currentTarget then
			character = currentTarget.Character
			local M3, o4 = character and (character:FindFirstChild("HumanoidRootPart"))
			a2 = character_holder
			local character2, humanoidRootPart = a2.Character
			if character2 then
				local character_holder_2 = character_holder
				humanoidRootPart = character_holder_2.Character:FindFirstChild("HumanoidRootPart")
			else
				humanoidRootPart = character2
			end
			local l1, z3 = M3 and humanoidRootPart and math.floor((M3.Position - humanoidRootPart.Position).Magnitude) or 0, silent_holder_2
			character2 = z3.equippedName(currentTarget)
			cell_5[4][cell_5[6]][1].Instance.Text = ("%d studs"):format(l1)
			z3 = nil
			z3, cell_5[4][cell_5[6]][2].Instance.Text = silent_holder_2, ("%s  |  %s"):format(character2 and character2 ~= "" and character2 or "unknown weapon", silent_holder_2.SILENT.canShoot and "clear shot" or "no line")
		else
			cell_5[4][cell_5[6]][1].Instance.Text = "no target in FOV"
			cell_5[4][cell_5[6]][2].Instance.Text = ""
		end
		a2 = currentTarget == cell_8[4][cell_8[6]]
		if a2 then
			return
		end
		cell_8[4][cell_8[6]] = currentTarget
		task.spawn(function ()
			local s2
			s2 = pcall
			s2(function ()
				local target_holder_4 = target_holder
				target_holder_4.Target:SetTarget(currentTarget)
			end)
		end)
		character = up9
		a2 = character("DbgPreviewPick", "(me)") == "(target)"
		if a2 then
			local E7 = currentTarget and currentTarget.Character
			if E7 then
				character = nil
				character = pcall
				character(function ()
					local target_holder_5 = target_holder
					target_holder_5.Preview:BuildFromModel(E7)
				end)
			end
		end
	end
end

-- MODULE[7666]  | dump2 match 87%
function Nebula.run_pet_overlay(get_setting, up2, pet_where_holder, cell, theme_holder, cell_6, get_setting_7, cell_8, up9, cell_10, up11, cell_12, cell_13, up14, up15, up16, cell_17, cell_18)
	return function ()
		local n6 = get_setting
		local C1, c1 = not n6("PetOn", false)
		if C1 then
			n6 = up2
			n6.Visible = false
			return
		end
		n6 = pet_where_holder
		local c3, A1, A2 = #n6.petStates == 0
		if c3 then
			C1 = up2
			C1.Visible = false
			n6 = not cell[4][cell[6]]
			if n6 then
				cell[4][cell[6]] = true
				local theme_holder_2, pet_where_holder_2 = theme_holder, pet_where_holder
				theme_holder_2:Notification("No pet pictures yet - drop pngs into " .. pet_where_holder_2.petWhere(), 8, theme_holder.Theme.Risky)
			end
			return
		end
		cell[4][cell[6]] = false
		C1 = get_setting
		n6, c3 = C1("PetOnPanel", true), theme_holder
		C1 = c3.LayoutRegistry.MainWindow
		local E3, parent = n6 and C1 and C1.Instance
		if E3 then
			parent = E3
		else
			c3 = theme_holder
			parent = c3.Holder.Instance
		end
		n6 = up2
		E3 = n6.Parent ~= parent
		if E3 then
			C1 = up2
			C1.Parent = parent
		end
		C1 = os.clock()
		parent = cell_6[4][cell_6[6]] and math.min(C1 - cell_6[4][cell_6[6]], 0.1) or 0
		cell_6[4][cell_6[6]] = C1
		local get_setting_7_2, clamped, get_setting_7_3, clamped_2 = get_setting_7, math.clamp(math.floor(get_setting_7("PetSize", 110)), 16, 220), get_setting_7, math.clamp(get_setting_7("PetSpeed", 0.05), 0, 0.5)
		local clamped2, A4, A5 = C1 > cell_8[4][cell_8[6]]
		if clamped2 then
			c3 = up9
			n6 = c3[cell_10[4][cell_10[6]]] or {"walk"}
			local l2, b1 = n6[math.random(1, #n6)]
			E3 = up11
			E3(l2)
			local b2 = l2 == "walk"
			if b2 then
				cell_12[4][cell_12[6]] = math.random() < 0.5 and -1 or 1
			end
		end
		local l3, b3 = cell_10[4][cell_10[6]] == "walk"
		if l3 then
			cell_13[4][cell_13[6]] += cell_12[4][cell_12[6]] * clamped_2 * parent
			c3 = cell_13[4][cell_13[6]] < 0.04
			if c3 then
				cell_13[4][cell_13[6]], cell_12[4][cell_12[6]] = 0.04, 1
			end
			n6 = cell_13[4][cell_13[6]] > 0.96
			if n6 then
				cell_13[4][cell_13[6]], cell_12[4][cell_12[6]] = 0.96, -1
			end
		end
		local b4, a1, A6, A7 = cell_10[4][cell_10[6]], cell_12[4][cell_12[6]] < 0
		if a1 then
			l3 = up14
			A7 = l3[cell_10[4][cell_10[6]] .. "left"]
		else
			A7 = a1
		end
		b4 = if A7 then cell_10[4][cell_10[6]] .. "left" else b4
		n6 = up15
		l3 = n6(b4)
		c3 = not l3
		if c3 then
			parent = up2
			parent.Visible = false
			return
		end
		E3 = up14
		local n7, b5 = E3[l3]
		parent = up16
		A7, a1 = parent[cell_10[4][cell_10[6]]]
		if A7 then
			a1 = A7
		else
			clamped_2 = up16
			a1 = clamped_2[l3]
		end
		E3 = a1 or {fps = 4}
		parent, clamped2 = get_setting_7, math.clamp(E3.fps * math.clamp(get_setting_7("PetFps", 1), 0.2, 4), 0.2, 24)
		local s3, M3 = C1 - cell_17[4][cell_17[6]] > 1 / clamped2
		if s3 then
			cell_17[4][cell_17[6]] = C1
			cell_18[4][cell_18[6]] = cell_18[4][cell_18[6]] % #n7 + 1
		end
		C1 = up2
		C1.Image = n7[math.min(cell_18[4][cell_18[6]], #n7)]
		E3 = up2
		E3.Size = UDim2.fromOffset(clamped, clamped)
		a1, s3 = up2
		s3, a1.Position = get_setting_7, UDim2.new(cell_13[4][cell_13[6]], 0, 1, -math.floor(get_setting_7("PetLift", 2)))
		E3, n7 = up2
		n7, E3.ImageTransparency = get_setting_7, math.clamp(get_setting_7("PetFade", 0), 0, 1)
		A7 = up2
		A7.Visible = true
	end
end

-- MODULE[9232]  | dump2 match 81%
function Nebula.run_player_esp(fn_holder, up2, cell, cell_4, find_first_child_holder, up6, up7, up8, cell_9, up10, up11, up12, dummies_holder, up14, up15, max_dist_holder, dist_holder, up18, up19, up20, up21)
	return function ()
		local now = fn_holder
		if now.destroyed then
			return
		end
		now = up2
		local P2, i1, i2, i3, i4, i5 = not now("PxOn", false)
		if P2 then
			now = not cell[4][cell[6]]
			if now then
				cell[4][cell[6]] = true
				local pairs_ref, cell_4_2 = pairs, cell_4
				for key, value in pairs_ref(cell_4_2) do
					key = find_first_child_holder
					key(value)
					key = up6
					key(value)
					key = up7
					pcall(key, value, nil)
					value.trail = nil
				end
				pairs_ref = up8
				pairs_ref()
			end
			local fn_holder_2 = fn_holder
			local arrangeEsp = fn_holder_2.fn.ArrangeEsp
			if arrangeEsp then
				pcall(fn_holder.fn.ArrangeEsp)
			end
			return
		end
		cell[4][cell[6]] = false
		now = cell_9[4][cell_9[6]]
		if not now then
			return
		end
		now = os.clock()
		P2 = up10
		P2(now)
		P2 = up2
		local px_target = P2("PxTarget", true)
		P2 = nil
		if px_target then
			local s4 = up11
			P2 = s4("PxTargetCol", Color3.fromRGB(255, 80, 100))
		else
			P2 = px_target
		end
		local s5, l2 = P2 or nil
		P2 = up12
		px_target = P2.Character
		P2 = px_target and (px_target:FindFirstChild("HumanoidRootPart"))
		local l3, dummies = P2 and P2.Position or cell_9[4][cell_9[6]].CFrame.Position, fn_holder
		P2, px_target = dummies.SILENT
		if P2 then
			dummies = fn_holder
			px_target = dummies.SILENT.currentTarget
		else
			px_target = P2
		end
		local a2, i8, dummies2 = dummies_holder, dummies_holder, dummies_holder
		a2.cam, i8.size = cell_9[4][cell_9[6]], cell_9[4][cell_9[6]].ViewportSize
		dummies2.gui = false
		table.clear(up14)
		dummies2, i8 = ipairs, fn_holder
		P2 = i8.playerList or {}
		for key_2, value_2 in dummies2(P2) do
			dummies, a2 = up14, up14
			dummies[#a2 + 1] = value_2
		end
		a2 = fn_holder
		dummies2 = a2.dummies
		if dummies2 then
			P2, a2 = ipairs, fn_holder
			dummies = a2.dummies
			for key_3, value_3 in P2(dummies) do
				i8, key_3 = up14, up14
				i8[#key_3 + 1] = value_3.stand
			end
		end
		a2, dummies2 = ipairs, up14
		for key_4, value_4 in a2(dummies2) do
			P2 = cell_4
			key_4 = P2[value_4]
			dummies = not key_4
			if dummies then
				i8 = up15
				key_4 = i8(false)
				local cell_4_3 = cell_4
				cell_4_3[value_4] = key_4
			end
			local character = find_first_child_holder
			character(key_4)
			character = value_4.Character
			local health_holder, chams, D1 = character and (character:FindFirstChildOfClass("Humanoid")), character and (character:FindFirstChild("HumanoidRootPart")), fn_holder
			local isDummy, head = D1.isDummy
			if isDummy then
				D1 = fn_holder
				head = D1.isDummy(value_4)
			else
				head = isDummy
			end
			isDummy = up12
			local o1, G1, G2 = value_4 ~= isDummy and character and health_holder and chams and health_holder.Health > 0
			if o1 then
				D1 = max_dist_holder
				local U1, isEnemy = D1.team and not head
				if U1 then
					isDummy = fn_holder
					isEnemy = isDummy.isEnemy
				else
					isEnemy = U1
				end
				U1 = nil
				if isEnemy then
					local fn_holder_3 = fn_holder
					U1 = not fn_holder_3.isEnemy(value_4, true)
				else
					U1 = isEnemy
				end
				G2 = not U1
			else
				G2 = o1
			end
			if G2 then
				D1 = dist_holder
				D1.dist = (chams.Position - l3).Magnitude
				head = max_dist_holder
				o1, isDummy = head.maxDist > 0
				if o1 then
					local dist_holder_2, U2 = dist_holder
					U2, isDummy = max_dist_holder, dist_holder_2.dist > max_dist_holder.maxDist
				else
					isDummy = o1
				end
				G2 = if isDummy then false else G2
			end
			if G2 then
				head, isDummy = character:FindFirstChild("Head"), dist_holder
				isDummy.hp = health_holder.Health / math.max(health_holder.MaxHealth, 1)
				o1 = dist_holder
				o1.isTarget = px_target ~= nil and px_target == value_4
				local E5, U3 = dist_holder
				if s5 then
					D1 = dist_holder
					U3 = D1.isTarget
				else
					U3 = s5
				end
				E5.override = U3 and s5 or nil
				local dim, L2 = dist_holder
				U3 = up18
				dim.seed = U3(value_4)
				E5 = dist_holder
				E5.visible = true
				E5 = nil
				if head then
					U3 = max_dist_holder
					dim = U3.dim
					if dim then
						E5 = dim
					else
						local W1 = max_dist_holder
						local tags = W1.tags
						if tags then
							W1 = max_dist_holder
							E5 = W1.tagWall
						else
							E5 = tags
						end
					end
				else
					E5 = head
				end
				if E5 then
					local dist_holder_3, L4 = dist_holder
					dim = up19
					dist_holder_3.visible = dim(value_4, character, head, now)
				end
				E5, U3 = dist_holder, max_dist_holder
				local W3, C1 = U3.dim
				if W3 then
					dim = dist_holder
					C1 = not dim.visible
				else
					C1 = W3
				end
				U3 = nil
				if C1 then
					dim = max_dist_holder
					U3 = dim.dimAlpha
				else
					U3 = C1
				end
				E5.alpha = U3 or 1
				C1 = max_dist_holder
				E5 = C1.trail
				if E5 then
					W3 = key_4.trail or {}
					key_4.trail = W3
					dim = W3[#W3]
					if not dim or now - dim.t >= 0.05 then
						U3, C1 = #W3 + 1, {}
						C1.pos, C1.t, W3[U3] = chams.Position - Vector3.new(0, 3, 0), now, C1
					end
					while true do
						local E6, u1 = W3[1]
						if E6 then
							local C2
							C2, u1 = max_dist_holder, now - W3[1].t > max_dist_holder.trailLen
						else
							u1 = E6
						end
						if not u1 then
							break
						end
						table.remove(W3, 1)
					end
				elseif key_4.trail then
					key_4.trail = nil
				end
				U3 = up20
				pcall(U3, key_4, value_4, character, health_holder, chams, head)
			else
				key_4.trail = nil
			end
			value_4, o1, chams = pcall, up7
			if G2 then
				isDummy = max_dist_holder
				chams = isDummy.chams
			else
				chams = G2
			end
			value_4(o1, key_4, chams and character or nil)
			chams = up6
			chams(key_4)
		end
		dummies2, P2 = pairs, cell_4
		for key_5, value_5 in dummies2(P2) do
			dummies, now = up14, not table.find(up14, key_5)
			if now then
				i8 = find_first_child_holder
				i8(value_5)
				a2 = up6
				a2(value_5)
				key_5 = up7
				pcall(key_5, value_5, nil)
			end
		end
		a2 = up21
		pcall(a2, l3, s5, px_target)
	end
end

-- MODULE[12424]  | dump2 match 32%
function Nebula.run_tracer_rainbow(up1, cell, get_setting, up4, up5)
	return function ()
		local now = up1
		local count = #now
		now = count == 0
		if now then
			cell[4][cell[6]]:Disconnect()
			cell[4][cell[6]] = nil
			return
		end
		now = os.clock()
		local m2 = get_setting
		local tracer_rainbow_speed, l1 = m2("TracerRainbowSpeed", 3), get_setting
		local tracer_rainbow_length, b1 = l1("TracerRainbowLength", 1), now * tracer_rainbow_speed * 0.1 % 1
		for index = count, 1, -1 do
			m2 = up1
			l1 = m2[index]
			tracer_rainbow_speed = now >= l1.expireAt or not l1.part.Parent
			if tracer_rainbow_speed then
				local n7 = up4
				n7(l1)
				table.remove(up1, index)
			else
				local rainbow = l1.rainbow
				if rainbow then
					local n9, n10
					n10, l1.beam.Color = up5, up5(b1 + l1.phase, tracer_rainbow_length)
				end
			end
		end
	end
end


-- ======================================================================
-- Movement
-- ======================================================================

-- MODULE[132]  | not in dump2
function Nebula.apply_bunny_hop(get_setting, up2, up3)
	return function ()
		local n5 = get_setting
		if not n5("BhopOn", false) then
			return false
		end
		n5 = up2
		if n5.rageActive then
			return false
		end
		n5 = up3
		if n5:GetFocusedTextBox() then
			return false
		end
		return true
	end
end

-- MODULE[14499]  | dump2 match 77%
function Nebula.apply_noclip_state(self, vm_arg2, vm_arg3)
	return function (closure_id, upvalues)
		local cell = upvalues[1]
		local up2 = upvalues[2]
		local up3 = upvalues[3]
		local up4 = upvalues[4]
		local up5 = upvalues[5]
		local restore_collide_holder = upvalues[6]
		local cell_7 = upvalues[7]
		local cell_8 = upvalues[8]
		local up9 = upvalues[9]
		local cell_11 = upvalues[11]
		local cell_12 = upvalues[12]
		local up13 = upvalues[13]
		local cell_14 = upvalues[14]
		return function (E4)
			local K2 = cell[4][cell[6]]
			if not K2 then
				return
			end
			cell[4][cell[6]] = false
			K2 = up2
			K2()
			K2 = up3
			K2()
			K2 = up4
			local m4 = K2()
			if m4 then
				local first_child_of_class = m4:FindFirstChildOfClass("Humanoid")
				if first_child_of_class then
					pcall(function ()
						first_child_of_class.PlatformStand = false
						first_child_of_class.WalkSpeed = 16
						first_child_of_class:ChangeState(Enum.HumanoidStateType.GettingUp)
					end)
				end
				K2 = up5
				local p2 = not K2("NoclipOn", false)
				if p2 then
					local restore_collide_holder_2 = restore_collide_holder
					restore_collide_holder_2.restoreCollide()
				end
				p2 = E4 and (cell_7[4][cell_7[6]] or cell_8[4][cell_8[6]])
				local M3 = p2 or (cell_8[4][cell_8[6]] or cell_7[4][cell_7[6]])
				if M3 then
					local orientation, g2 = M3:ToOrientation()
					p2 = nil
					p2 = CFrame
					M3 = p2.new(M3.Position) * CFrame.fromOrientation(0, g2, 0)
					pcall(function ()
						m4:PivotTo(M3)
					end)
				end
				if first_child_of_class then
					pcall(function ()
						first_child_of_class.AutoRotate = true
					end)
				end
				p2 = up9
				local m6 = p2()
				if m6 then
					p2 = nil
					p2 = pcall
					p2(function ()
						m6.AssemblyLinearVelocity = Vector3.zero
						m6.AssemblyAngularVelocity = Vector3.zero
					end)
				end
			end
			cell_7[4][cell_7[6]], cell_8[4][cell_8[6]] = nil, nil
			local n2, m7, s5 = false, false
			cell_11[4][cell_11[6]] = n2
			cell_12[4][cell_12[6]] = m7
			E4 = up13
			E4()
			local text = "off"
			cell_14[4][cell_14[6]] = text
		end
	end
end

-- MODULE[15459]  | dump2 match 100%
function Nebula.apply_projectile_speed(cell, cell_2, cell_3)
	return function (...)
		local selected = select(1, ...)
		local p1 = type(selected) == "table" and selected.Info
		if p1 then
			local shoot_recoil_holder, N1 = selected.Info
			local n6, N2 = cell[4][cell[6]]
			if n6 then
				local n7 = cell_2
				local E1 = not n7[shoot_recoil_holder]
				if E1 then
					n7 = cell_2
					n7[shoot_recoil_holder] = {ShootRecoil = shoot_recoil_holder.ShootRecoil, ShootSpread = shoot_recoil_holder.ShootSpread, ProjectileSpeed = shoot_recoil_holder.ProjectileSpeed}
				end
				shoot_recoil_holder.ShootRecoil = 0
				shoot_recoil_holder.ShootSpread = 0
				shoot_recoil_holder.ProjectileSpeed = 99999999
			else
				local n8 = cell_2
				local E2 = n8[shoot_recoil_holder]
				if E2 then
					n8 = cell_2
					local E3 = n8[shoot_recoil_holder]
					shoot_recoil_holder.ShootRecoil = E3.ShootRecoil
					shoot_recoil_holder.ShootSpread = E3.ShootSpread
					shoot_recoil_holder.ProjectileSpeed = E3.ProjectileSpeed
				end
			end
		end
		p1 = cell_3[4][cell_3[6]]
		return p1(...)
	end
end

-- MODULE[3091]  | dump2 match 50%
function Nebula.is_character_grounded(self, E1, E2, E3, E4)
	return function ()
		return function (E5)
			local s1
			s1 = pcall
			local n1, m2 = s1(function ()
				return E5:IsGrounded()
			end)
			return n1 and m2 == true
		end
	end
end

-- MODULE[8637]  | dump2 match 100%
function Nebula.run_bunny_hop(cell, cell_2, cell_3, cell_4, get_setting, cell_6)
	return function (n4)
		local g1 = false
		cell[4][cell[6]] = g1
		local now = not n4.IsSliding
		if now then
			pcall(cell_2[4][cell_2[6]], n4)
			return
		end
		now = tick()
		local m2, g3 = now - cell_3[4][cell_3[6]] < 3
		if m2 then
			local m3, m4, g4
			m4, g4, cell_4[4][cell_4[6]] = get_setting, get_setting, math.min(cell_4[4][cell_4[6]] * (1 + get_setting("BhopGain", 6) / 100), get_setting("BhopMax", 1.6))
		else
			cell_4[4][cell_4[6]] = 1
		end
		cell_3[4][cell_3[6]] = now
		cell_6[4][cell_6[6]] += 1
		pcall(n4.HighJump, n4)
	end
end

-- MODULE[12778]  | dump2 match 79%
function Nebula.run_bunny_hop_12778(get_setting, cell, cell_3, ui_holder, cell_5, cell_6, cell_7, up8, cell_9, cell_10, cell_11, cell_12, get_setting_13, get_mouse_delta_holder, up15)
	return function ()
		local u2 = get_setting
		local m1, W1, W2, W3 = not u2("BhopOn", false)
		if m1 then
			cell[4][cell[6]], cell_3[4][cell_3[6]] = 1, 0
			u2 = ui_holder
			u2.say(ui_holder.ui.BhopStatus, "off")
			return
		end
		u2 = not (cell_5[4][cell_5[6]] and cell_6[4][cell_6[6]])
		if u2 then
			cell_7[4][cell_7[6]]()
		end
		m1, u2 = ui_holder
		u2 = m1.localFighter
		local N2 = u2()
		m1 = not N2
		if m1 then
			u2 = ui_holder
			u2.say(ui_holder.ui.BhopStatus, "no character")
			return
		end
		m1 = ui_holder
		u2 = m1.rageActive
		if u2 then
			m1 = ui_holder
			m1.say(ui_holder.ui.BhopStatus, "paused, ragebot has the character")
			return
		end
		m1 = up8
		u2 = m1(N2)
		local n3, E8 = u2 and not cell_9[4][cell_9[6]]
		if n3 then
			cell_10[4][cell_10[6]] = tick()
		end
		cell_9[4][cell_9[6]] = u2
		local absolute, g1, g2 = u2 and not cell_11[4][cell_11[6]] and not (cell_12[4][cell_12[6]] and cell_12[4][cell_12[6]].IsSliding)
		if absolute then
			local get_setting_13_2, g4, l1 = get_setting_13, tick() - cell_10[4][cell_10[6]] > 0.2 + get_setting_13("BhopSlideMs", 60) / 1000
			if g4 then
				l1 = g4
			else
				n3 = get_mouse_delta_holder
				l1 = not n3:IsKeyDown(Enum.KeyCode.Space)
			end
			if l1 then
				cell[4][cell[6]] = 1
			end
		end
		m1, absolute = not u2
		if m1 then
			n3 = up15
			absolute = n3(N2)
		else
			absolute = m1
		end
		n3 = nil
		if absolute then
			u2 = get_setting_13
			n3 = u2("BhopStrafe", "Follow camera") == "Mouse strafe"
		else
			n3 = absolute
		end
		if n3 then
			u2, absolute = get_mouse_delta_holder, math.abs(get_mouse_delta_holder:GetMouseDelta().X)
			m1 = absolute > 0
			if m1 then
				local m2, g6
				m2, g6, cell[4][cell[6]] = get_setting_13, get_setting_13, math.min(cell[4][cell[6]] + absolute * get_setting_13("BhopStrafeGain", 20) * 1e-05, get_setting_13("BhopMax", 1.6))
			end
		end
		local distance = 0
		pcall(function ()
			local velocity = N2.Entity.RootPart.AssemblyLinearVelocity
			distance = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		end)
		n3 = ui_holder
		n3.say(ui_holder.ui.BhopStatus, ("%d hops  %d studs/s  x%.2f"):format(cell_3[4][cell_3[6]], distance, cell[4][cell[6]]))
	end
end

-- MODULE[12792]  | dump2 match 61%
function Nebula.run_bunny_hop_slide(get_setting, up2, up3, cell, up5, cell_6, get_setting_7, up8)
	return function (E6, ...)
		local isSliding = get_setting
		local m2, o1 = E6 ~= isSliding
		if m2 then
			o1 = m2
		else
			isSliding = up2
			o1 = not isSliding()
		end
		local s1, T2
		if o1 then
			s1 = o1
		else
			isSliding = up3
			s1 = not isSliding("BhopSlide", true)
		end
		if s1 then
			o1 = cell[4][cell[6]]
			return o1(E6, ...)
		end
		m2 = rawget(E6, "LocalFighter")
		o1 = not m2
		if o1 then
			s1 = cell[4][cell[6]]
			return s1(E6, ...)
		end
		o1 = up5
		isSliding = not o1(m2)
		if isSliding then
			return
		end
		isSliding = cell_6[4][cell_6[6]]
		if isSliding then
			return
		end
		isSliding = E6.IsSliding or tick() < (rawget(E6, "_sliding_cooldown") or 0)
		if isSliding then
			s1 = cell[4][cell[6]]
			return s1(E6, ...)
		end
		o1 = up3
		s1 = o1("BhopSlideMoving", true)
		if s1 then
			isSliding = m2.Entity and m2.Entity.Humanoid
			o1 = not isSliding or isSliding.MoveDirection.Magnitude < 0.1
			if o1 then
				local s2 = cell[4][cell[6]]
				return s2(E6, ...)
			end
		end
		cell_6[4][cell_6[6]] = true
		task.spawn(function ()
			pcall(E6.Slide, E6)
		end)
		m2, o1 = get_setting_7, up8
		task.delay(get_setting_7("BhopSlideMs", 60) / 1000, up8, E6)
	end
end

-- MODULE[254]  | dump2 match 79%
function Nebula.run_fly_and_speed(get_setting, cell, invoke, ui_holder, up5, up6, up7, cell_8, invoke_9, get_setting_10, cell_11, cell_12, invoke_13)
	return function ()
		local speedOn = get_setting
		local fly_on = speedOn("FlyOn", false)
		speedOn = nil
		if fly_on then
			speedOn = fly_on
		else
			local get_setting_2 = get_setting
			speedOn = (get_setting_2("SpeedOn", false))
		end
		local Z2, u1, u2, u3 = not speedOn
		if Z2 then
			speedOn = cell[4][cell[6]]
			if speedOn then
				cell[4][cell[6]] = false
				fly_on = invoke
				fly_on()
			end
			local ui_holder_2 = ui_holder
			ui_holder_2.say(ui_holder.ui.FlyStatus, "off")
			return
		end
		fly_on = up5
		local assembly_linear_velocity_holder = fly_on()
		Z2 = up6
		speedOn, fly_on = Z2(), get_setting
		local humanoid, u7 = fly_on("FlyOn", false) and not speedOn and assembly_linear_velocity_holder ~= nil
		if humanoid then
			fly_on = up7
			Z2 = fly_on()
			if Z2 then
				cell[4][cell[6]] = true
				local l1, l2, l3, u9
				l3, u9, cell_8[4][cell_8[6]].Velocity = invoke_9, get_setting_10, invoke_9() * get_setting_10("FlySpeed", 60)
				cell_11[4][cell_11[6]].CFrame = cell_12[4][cell_12[6]].CFrame
			end
		else
			local l6 = cell[4][cell[6]]
			if l6 then
				cell[4][cell[6]] = false
				local invoke_2 = invoke
				invoke_2()
			end
		end
		Z2 = ui_holder
		fly_on = Z2.ui.FlyStatus
		if fly_on then
			Z2 = ui_holder
			local say, l8 = Z2.say, ui_holder
			local flyStatus, b1, w1 = l8.ui.FlyStatus, speedOn and "paused, ragebot has the character"
			if b1 then
				w1 = b1
			else
				local b2, o1 = cell[4][cell[6]]
				if b2 then
					l8 = get_setting_10
					o1 = ("flying at %d"):format(l8("FlySpeed", 60))
				else
					o1 = b2
				end
				w1 = o1 or "off"
			end
			say(flyStatus, w1)
		end
		Z2, fly_on = not humanoid and not speedOn and assembly_linear_velocity_holder
		if Z2 then
			humanoid = get_setting
			fly_on = (humanoid("SpeedOn", false))
		else
			fly_on = Z2
		end
		if fly_on then
			speedOn = invoke_13
			Z2 = speedOn()
			humanoid = nil
			if Z2 then
				local invoke_13_2 = invoke_13
				humanoid = invoke_13_2():FindFirstChildOfClass("Humanoid")
			else
				humanoid = Z2
			end
			local E7 = humanoid and humanoid.Health > 0
			if E7 then
				local moveDirection = humanoid.MoveDirection
				local m2 = moveDirection.Magnitude > 0.05
				if m2 then
					local get_setting_10_2 = get_setting_10
					local speed_value = get_setting_10_2("SpeedValue", 45)
					local velocity = assembly_linear_velocity_holder.AssemblyLinearVelocity
					pcall(function ()
						assembly_linear_velocity_holder.AssemblyLinearVelocity = Vector3.new(moveDirection.X * speed_value, velocity.Y, moveDirection.Z * speed_value)
					end)
				end
			end
		end
	end
end

-- MODULE[12584]  | dump2 match 100%
function Nebula.run_invincibility(cell)
	return function (find_first_child_holder)
		if not find_first_child_holder then
			return false
		end
		local now = os.clock()
		local humanoidRootPart = cell
		local p1 = humanoidRootPart[find_first_child_holder]
		if p1 and now - p1.at < 0.2 then
			return p1.v
		end
		p1 = find_first_child_holder:FindFirstChildOfClass("ForceField") ~= nil or find_first_child_holder:FindFirstChild("InvincibilityParticles", true) ~= nil
		if not p1 then
			humanoidRootPart = find_first_child_holder:FindFirstChild("HumanoidRootPart")
			if humanoidRootPart then
				for key, value in ipairs(humanoidRootPart:GetChildren()) do
					if value:IsA("Attachment") and value.Name == "Attachment" then
						p1 = true
						break
					end
				end
			end
		end
		humanoidRootPart = cell
		humanoidRootPart[find_first_child_holder] = {at = now, v = p1}
		return p1
	end
end

-- MODULE[11455]  | dump2 match 100%
function Nebula.run_noclip(cell, up2, counter_on_holder, up4, up5)
	return function ()
		local now = os.clock()
		local N2 = now - cell[4][cell[6]]
		if N2 < 1 then
			return
		end
		cell[4][cell[6]] = now
		N2 = up2
		now = N2("NoclipOn", false)
		local rageActive, m1
		if now then
			rageActive = now
		else
			N2 = counter_on_holder
			rageActive = N2.rageActive
		end
		N2 = nil
		if rageActive then
			N2 = rageActive
		else
			now = counter_on_holder
			local counterOn = now.counterOn
			if counterOn then
				local counter_on_holder_2 = counter_on_holder
				N2 = counter_on_holder_2.counterOn()
			else
				N2 = counterOn
			end
		end
		if N2 then
			return
		end
		rageActive = up4
		now = rageActive()
		if now then
			N2 = up5
			N2(now)
		end
	end
end

-- MODULE[11845]  | dump2 match 100%
function Nebula.run_noclip_loop(get_setting, cell, restore_collide_holder, up4, up5, cell_6, up7, cell_8, up9)
	return function ()
		local n6 = get_setting
		local noclip_on = n6("NoclipOn", false)
		local w2, a1 = cell[4][cell[6]] and not noclip_on
		if w2 then
			cell[4][cell[6]] = false
			n6 = restore_collide_holder
			local a2, o1 = not n6.rageActive
			if a2 then
				local T1 = restore_collide_holder
				local counterOn, K1 = T1.counterOn
				if counterOn then
					T1 = restore_collide_holder
					K1 = T1.counterOn()
				else
					K1 = counterOn
				end
				o1 = not K1
			else
				o1 = a2
			end
			if o1 then
				pcall(restore_collide_holder.restoreCollide)
			end
		end
		if not noclip_on then
			return
		end
		cell[4][cell[6]] = true
		n6 = up4
		if n6() then
			return
		end
		n6 = up5
		noclip_on = n6()
		if not noclip_on then
			return
		end
		n6 = os.clock()
		local m4, p1, M1 = cell_6[4][cell_6[6]] ~= noclip_on
		if m4 then
			p1 = m4
		else
			w2 = up7
			p1 = #w2 == 0
		end
		w2 = p1 or n6 - cell_8[4][cell_8[6]] > 0.5
		if w2 then
			cell_8[4][cell_8[6]] = n6
			m4 = up9
			m4(noclip_on)
		end
		n6 = up7
		w2 = #n6
		for index = w2, 1, -1 do
			p1 = up7
			noclip_on = p1[index]
			m4 = not noclip_on.Parent
			if m4 then
				table.remove(up7, index)
			else
				n6 = noclip_on.CanCollide
				if n6 then
					local restore_collide_holder_2 = restore_collide_holder
					restore_collide_holder_2.noCollide(noclip_on)
				end
			end
		end
	end
end

-- MODULE[841]  | dump2 match 100%
function Nebula.run_slide_boost(assembly_linear_velocity_holder, cell, up3, up4, cell_5, cell_6, get_setting, cell_8)
	return function ()
		local n5 = assembly_linear_velocity_holder
		local destroyed, w1 = n5.destroyed
		if destroyed then
			w1 = destroyed
		else
			n5 = assembly_linear_velocity_holder
			w1 = n5.rageActive
		end
		if w1 then
			return
		end
		local E3, a1 = cell[4][cell[6]] ~= nil and cell[4][cell[6]].IsSliding == true
		destroyed = up3
		local m1, s1 = destroyed("SlideBoost", false) and E3
		if m1 then
			destroyed = up4
			w1 = destroyed.Character
			n5 = w1 and (w1:FindFirstChild("HumanoidRootPart"))
			if n5 then
				local x_holder, s2, p1, p2 = n5.AssemblyLinearVelocity, not cell_5[4][cell_5[6]]
				if s2 then
					cell_6[4][cell_6[6]] = os.clock() + 0.5
					local p3, p4
					p4, cell_8[4][cell_8[6]] = get_setting, Vector3.new(x_holder.X, 0, x_holder.Z).Magnitude * get_setting("SlideBoostMult", 150) / 100
				end
				s2 = os.clock() < cell_6[4][cell_6[6]]
				if s2 then
					local vec3 = Vector3.new(x_holder.X, 0, x_holder.Z)
					local p5 = vec3.Magnitude > 0.5 and vec3.Magnitude < cell_8[4][cell_8[6]]
					if p5 then
						local p6 = vec3.Unit * cell_8[4][cell_8[6]]
						n5.AssemblyLinearVelocity = Vector3.new(p6.X, x_holder.Y, p6.Z)
					end
				end
			end
		end
		cell_5[4][cell_5[6]] = E3
	end
end

-- MODULE[5975]  | dump2 match 100%
function Nebula.run_spoof_device(get_setting, cell, up3, cell_4, cell_5, cell_6, up7)
	return function ()
		local n6 = get_setting
		local spoof_device = n6("SpoofDevice", false)
		n6 = nil
		if spoof_device then
			local get_setting_2 = get_setting
			n6 = (get_setting_2("SpoofDeviceRandom", false))
		else
			n6 = spoof_device
		end
		if not n6 then
			return
		end
		n6 = os.clock()
		local E4, b2 = n6 - cell[4][cell[6]]
		spoof_device = up3
		if E4 < spoof_device("SpoofDeviceSpeed", 150) / 1000 then
			return
		end
		cell[4][cell[6]] = n6
		E4 = nil
		n6 = up3
		local m1, s1 = n6("SpoofDevicePattern", "Random") == "Cycle"
		if m1 then
			local m2, m3
			m3, cell_4[4][cell_4[6]] = cell_5, cell_4[4][cell_4[6]] % #cell_5 + 1
			spoof_device = cell_5
			E4 = spoof_device[cell_4[4][cell_4[6]]]
		else
			while true do
				local cell_5_2, s2 = cell_5
				s2, E4 = cell_5, cell_5_2[math.random(1, #cell_5)]
				s2 = cell_6[4][cell_6[6]]
				if E4 ~= s2 then
					break
				end
			end
		end
		n6 = up7
		n6(E4)
	end
end


-- ======================================================================
-- World / visuals
-- ======================================================================

-- MODULE[6129]  | dump2 match 74%
function Nebula.apply_lighting_effects(potato_post_holder, get_children_holder, up3, cell, cell_5, cell_6, cell_7, cell_8)
	return function ()
		local potatoWater = potato_post_holder
		local w1, a1, a2 = potatoWater.PotatoPost
		if w1 then
			local ipairs_ref, o1 = ipairs, get_children_holder
			potatoWater = table.pack(o1:GetChildren())
			for key, value in ipairs_ref(unpack_n(potatoWater)) do
				key = value:IsA("BloomEffect") or value:IsA("SunRaysEffect") or value:IsA("DepthOfFieldEffect") or value:IsA("ColorCorrectionEffect") and not value.Name:find("Glowy", 1, true)
				if key then
					o1 = up3
					o1(value, "Enabled", false)
				else
					local isMatch = value:IsA("Atmosphere")
					if isMatch then
						local T3 = up3
						T3(value, "Density", 0)
						T3 = up3
						T3(value, "Haze", 0)
						T3 = up3
						T3(value, "Glare", 0)
					end
				end
			end
			o1, ipairs_ref = up3, get_children_holder
			o1(ipairs_ref, "GlobalShadows", false)
			o1, ipairs_ref = up3, get_children_holder
			o1(ipairs_ref, "EnvironmentDiffuseScale", 0)
			o1, ipairs_ref = up3, get_children_holder
			o1(ipairs_ref, "EnvironmentSpecularScale", 0)
			ipairs_ref, o1 = up3, get_children_holder
			ipairs_ref(o1, "ShadowSoftness", 0)
			o1 = up3
			o1(workspace.Terrain, "Decoration", false)
		end
		w1 = potato_post_holder
		potatoWater = w1.PotatoWater
		if potatoWater then
			local workspace_terrain, o2 = workspace.Terrain, up3
			o2(workspace_terrain, "WaterWaveSize", 0)
			o2 = up3
			o2(workspace_terrain, "WaterWaveSpeed", 0)
			w1 = up3
			w1(workspace_terrain, "WaterReflectance", 0)
		end
		potatoWater = potato_post_holder
		w1 = potatoWater.PotatoQuality
		if w1 then
			local pcall_ref, a5 = pcall
			a5 = pcall_ref(function ()
				local quality_level_holder, m4 = settings().Rendering
				local m5 = cell[4][cell[6]] == nil
				if m5 then
					cell[4][cell[6]] = quality_level_holder.QualityLevel
				end
				if quality_level_holder.QualityLevel ~= Enum.QualityLevel.Level01 then
					quality_level_holder.QualityLevel = Enum.QualityLevel.Level01
				end
			end)
			pcall_ref = pcall(function ()
				local user_game_settings = UserSettings():GetService("UserGameSettings")
				local m5 = cell_5[4][cell_5[6]] == nil
				if m5 then
					cell_5[4][cell_5[6]] = user_game_settings.SavedQualityLevel
				end
				if user_game_settings.SavedQualityLevel ~= Enum.SavedQualitySetting.QualityLevel1 then
					user_game_settings.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1
				end
			end)
			local n1, m4 = (a5 or pcall_ref) and "level 1" or "blocked"
			cell_6[4][cell_6[6]] = n1
			pcall_ref = pcall(function ()
				local n2 = cell_7[4][cell_7[6]] == nil
				if n2 then
					local get_children_holder_2 = get_children_holder
					cell_7[4][cell_7[6]] = get_children_holder_2.Technology
				end
				n2 = get_children_holder
				local m6 = n2.Technology ~= Enum.Technology.Compatibility
				if m6 then
					n2 = get_children_holder
					n2.Technology = Enum.Technology.Compatibility
				end
			end)
			potatoWater = not pcall_ref
			if potatoWater then
				cell_7[4][cell_7[6]] = nil
			end
			local n2 = pcall_ref and "compatibility" or "locked"
			cell_8[4][cell_8[6]] = n2
		end
	end
end

-- MODULE[12347]  | dump2 match 67%
function Nebula.apply_local_transparency_modifier(cell, up2, cell_3)
	return function ()
		local pairs_ref, M1 = pairs
		local cell_2 = cell
		for key, value in pairs_ref(cell_2) do
			if key.Parent then
				local M3
				M3 = pcall
				M3(function ()
					key.LocalTransparencyModifier = value
				end)
			end
			local cell_4 = cell
			cell_4[key] = nil
		end
		table.clear(up2)
		local n2 = 0
		cell_3[4][cell_3[6]] = n2
	end
end

-- MODULE[13575]  | dump2 match 100%
function Nebula.apply_local_transparency_modifier_13575(self, n1, n2, n3)
	return function (n4)
		return function (n5)
			return n5.Transparency < 0.99 and n5.LocalTransparencyModifier < 0.99
		end
	end
end

-- MODULE[6251]  | dump2 match 79%
function Nebula.apply_sky_settings(cell, ambient_holder, cell_3)
	return function ()
		local M2 = cell[4][cell[6]]
		local N1 = not M2
		if N1 then
			return
		end
		pcall(function ()
			local nebulaSunRays = ambient_holder
			nebulaSunRays.Ambient = cell[4][cell[6]].Ambient
			nebulaSunRays = ambient_holder
			nebulaSunRays.OutdoorAmbient = cell[4][cell[6]].OutdoorAmbient
			nebulaSunRays = ambient_holder
			nebulaSunRays.Brightness = cell[4][cell[6]].Brightness
			nebulaSunRays = ambient_holder
			nebulaSunRays.GlobalShadows = cell[4][cell[6]].GlobalShadows
			nebulaSunRays = ambient_holder
			nebulaSunRays.ShadowSoftness = cell[4][cell[6]].ShadowSoftness
			nebulaSunRays = cell_3[4][cell_3[6]]
			if nebulaSunRays then
				local E6 = ambient_holder
				E6.ClockTime = cell[4][cell[6]].ClockTime
				E6 = ambient_holder
				E6.FogColor = cell[4][cell[6]].FogColor
			end
			nebulaSunRays = ambient_holder
			local nebula_sky = nebulaSunRays:FindFirstChild("NebulaSky")
			if nebula_sky then
				nebula_sky:Destroy()
			end
			nebula_sky = ambient_holder
			nebulaSunRays = nebula_sky:FindFirstChild("NebulaSunRays")
			if nebulaSunRays then
				nebulaSunRays:Destroy()
			end
		end)
		cell[4][cell[6]], cell_3[4][cell_3[6]] = nil, false
	end
end

-- MODULE[10659]  | dump2 match 82%
function Nebula.apply_texture_mesh_settings(cell, up2, cell_3, up4, cell_5, up6, cell_7, up8, get_setting, cell_10, up11, cell_12, up13)
	return function (parent_holder)
		local K2 = cell
		local m1 = K2[parent_holder.ClassName]
		local Z1, u1 = not m1
		if Z1 then
			K2 = up2
			return K2(parent_holder)
		end
		local u2, ipairs_ref, C1 = parent_holder.ClassName == "Sound", ipairs, 0
		for key, value in ipairs_ref(m1) do
			key = cell_3[4][cell_3[6]][parent_holder]
			K2 = key and key[value]
			if K2 then
			else
				Z1 = up4
				local m4, M1 = pcall(Z1, parent_holder, value)
				if m4 then
					local m6 = cell_5
					local N1 = m6(M1)
					if N1 then
						m6 = up6
						m6[N1] = true
						local m8 = cell_7
						local resolved_holder = m8[N1]
						local N2, l1, objMesh = resolved_holder and resolved_holder.kind == "mesh" and not resolved_holder.resolved
						if N2 then
							m8 = up8
							objMesh = m8.objMesh
						else
							objMesh = N2
						end
						if objMesh then
							N2 = up8
							resolved_holder.resolved = N2.objMesh(resolved_holder.target) or nil
						end
						local b1, K4, K5 = resolved_holder and resolved_holder.kind == "mesh" and typeof(resolved_holder.resolved) == "Instance"
						if b1 then
							local parent = parent_holder:IsA("BasePart") and parent_holder or parent_holder.Parent and parent_holder.Parent:IsA("BasePart") and parent_holder.Parent
							N2 = parent and not (cell_3[4][cell_3[6]][parent] and cell_3[4][cell_3[6]][parent].__mesh)
							if N2 then
								m8 = cell_3[4][cell_3[6]][parent] or {}
								cell_3[4][cell_3[6]][parent] = m8
								m8.__mesh = true
								local clone = resolved_holder.resolved:Clone()
								objMesh = to_u32(C1)
								clone.Name = "\000"
								pcall(function ()
									local size = clone.Size
									local N4, l3 = math.max(size.X, size.Y, size.Z), math.max(parent.Size.X, parent.Size.Y, parent.Size.Z)
									local K6 = N4 > 0.001
									if K6 then
										local get_setting_2, K8 = get_setting, l3 / N4 * math.clamp(get_setting("TexMeshScale", 100), 5, 400) / 100
										clone.Size = size * K8
									end
								end)
								local n2, N4, weldConstraint
								n2, N4, weldConstraint, clone.CFrame = get_setting, get_setting, get_setting, parent.CFrame * CFrame.Angles(math.rad(get_setting("TexMeshRotX", 0)), math.rad(get_setting("TexMeshRotY", 0)), math.rad(get_setting("TexMeshRotZ", 0)))
								pcall(function ()
									if resolved_holder.textureUrl then
										clone.TextureID = resolved_holder.textureUrl
									elseif parent:IsA("MeshPart") and parent.TextureID ~= "" then
										clone.TextureID = parent.TextureID
									end
								end)
								clone.Parent = parent
								weldConstraint = Instance.new("WeldConstraint")
								weldConstraint.Part0 = parent
								weldConstraint.Part1 = clone
								weldConstraint.Parent = clone
								cell_10[4][cell_10[6]][#cell_10[4][cell_10[6]] + 1] = {parent, "LocalTransparencyModifier", parent.LocalTransparencyModifier}
								n2 = up11
								pcall(n2, parent, "LocalTransparencyModifier", 1)
								cell_12[4][cell_12[6]][#cell_12[4][cell_12[6]] + 1] = clone
								C1 += 1
							end
						else
							local n4 = resolved_holder and resolved_holder.resolved and M1 ~= resolved_holder.resolved and typeof(resolved_holder.resolved) == "string"
							if n4 then
								local n5 = not key
								if n5 then
									key = {}
									cell_3[4][cell_3[6]][parent_holder] = key
								end
								key[value] = true
								cell_10[4][cell_10[6]][#cell_10[4][cell_10[6]] + 1] = {parent_holder, value, M1}
								local m10, m11 = up11, pcall(up11, parent_holder, value, resolved_holder.resolved)
								if m11 then
									C1 += 1
									if u2 then
										n5 = up13
										n5(parent_holder)
									end
								end
							end
						end
					end
				end
			end
		end
		u2 = up2
		return C1 + u2(parent_holder)
	end
end

-- MODULE[10197]  | dump2 match 89%
function Nebula.apply_world_lighting(get_setting, cell, up3, up4, up5, get_setting_6, get_children_holder, up8, up9, cell_10)
	return function ()
		local E8 = get_setting
		local world_ambient_on, T1 = E8("WorldAmbientOn", false), get_setting
		local world_light_on, K1 = T1("WorldLightOn", false), get_setting
		T1 = K1("WorldSkyOn", false)
		local Z1, u1 = not (world_ambient_on or world_light_on or T1)
		if Z1 then
			E8 = cell[4][cell[6]]
			if E8 then
				K1 = up3
				K1()
			end
			return
		end
		E8 = up4
		E8()
		Z1 = up5
		K1 = Z1("WorldAmbient", "Normal")
		if world_ambient_on then
			Z1 = up5
			local p4, M1, u3 = Z1("WorldAmbientAmt", 100) / 100, cell[4][cell[6]].Ambient, cell[4][cell[6]].OutdoorAmbient
			if K1 == "Snowy" then
				M1, u3 = (Color3.fromRGB(220, 220, 255)), Color3.fromRGB(200, 200, 255)
			else
				if K1 == "Magma" then
					M1, u3 = (Color3.fromRGB(255, 100, 50)), Color3.fromRGB(255, 50, 0)
				else
					if K1 == "Rain" then
						M1, u3 = (Color3.fromRGB(100, 110, 130)), Color3.fromRGB(80, 90, 110)
					else
						if K1 == "Darkness" then
							M1, u3 = (Color3.fromRGB(10, 10, 10)), Color3.fromRGB(5, 5, 5)
						else
							if K1 == "Cyberpunk" then
								M1, u3 = (Color3.fromRGB(255, 0, 150)), Color3.fromRGB(0, 200, 255)
							end
						end
					end
				end
			end
			E8 = get_setting_6
			E8("Ambient", cell[4][cell[6]].Ambient:Lerp(M1, p4))
			local get_setting_6_2 = get_setting_6
			get_setting_6_2("OutdoorAmbient", cell[4][cell[6]].OutdoorAmbient:Lerp(u3, p4))
		end
		if world_light_on then
			Z1, K1 = get_setting_6, up5
			Z1("Brightness", K1("WorldBright", 1))
			local p6, M3 = get_setting_6, get_setting
			p6("GlobalShadows", M3("WorldShadows", true))
			M3, p6 = get_setting_6, up5
			M3("ShadowSoftness", p6("WorldShadowSoft", 50) / 100)
			p6 = get_children_holder
			M3, E8 = p6:FindFirstChild("NebulaSunRays"), get_setting
			p6 = E8("WorldSunRays", false)
			if p6 then
				local p7 = not M3
				if p7 then
					M3 = Instance.new("SunRaysEffect")
					M3.Name = "NebulaSunRays"
					local get_children_holder_2 = get_children_holder
					M3.Parent = get_children_holder_2
				end
				p7 = up5
				M3.Intensity = p7("WorldRayInt", 25) / 100
				M3.Spread = 0.1
			elseif M3 then
				M3:Destroy()
			end
		end
		K1 = up5
		world_light_on, Z1 = K1("WorldSky", "Default"), get_children_holder
		local nebula_sky = Z1:FindFirstChild("NebulaSky")
		E8 = up8
		local M5 = E8[world_light_on]
		local N1, b1, voltSkyFaces = not M5
		if N1 then
			Z1 = up9
			voltSkyFaces = Z1.voltSkyFaces
		else
			voltSkyFaces = N1
		end
		if voltSkyFaces then
			N1 = up9
			M5 = N1.voltSkyFaces(world_light_on)
		end
		E8 = T1 and world_light_on ~= "Default" and M5
		if E8 then
			local ipairs_ref, get_children_holder_3 = ipairs, get_children_holder
			for key, value in ipairs_ref(get_children_holder_3:GetChildren()) do
				if value:IsA("Sky") and value.Name ~= "NebulaSky" then
					K1 = nil
					K1 = pcall
					K1(function ()
						value:Destroy()
					end)
				end
			end
			Z1 = not nebula_sky
			if Z1 then
				nebula_sky = Instance.new("Sky")
				nebula_sky.Name = "NebulaSky"
				ipairs_ref = get_children_holder
				nebula_sky.Parent = ipairs_ref
			end
			voltSkyFaces = nil
			voltSkyFaces = pcall
			voltSkyFaces(function ()
				nebula_sky.SkyboxBk, nebula_sky.SkyboxDn, nebula_sky.SkyboxFt = M5.Bk, M5.Dn, M5.Ft
				nebula_sky.SkyboxLf, nebula_sky.SkyboxRt, nebula_sky.SkyboxUp = M5.Lf, M5.Rt, M5.Up
				nebula_sky.StarCount = M5.stars or 0
				nebula_sky.SunTextureId = M5.sun or ""
				nebula_sky.MoonTextureId = M5.moon or ""
				nebula_sky.SunAngularSize = M5.sunSize or 21
				nebula_sky.MoonAngularSize = M5.moonSize or 11
				nebula_sky.CelestialBodiesShown = not (M5.sunSize == 0 and M5.moonSize == 0)
			end)
		else
			if nebula_sky then
				nebula_sky:Destroy()
			end
		end
		N1 = get_setting
		Z1 = N1("LClock", false)
		voltSkyFaces = nil
		if Z1 then
			voltSkyFaces = Z1
		else
			E8 = get_setting
			voltSkyFaces = (E8("CycleOn", false))
		end
		K1 = get_setting
		N1, Z1, E8 = K1("LFog", false), T1 and world_light_on ~= "Default" and M5 and M5.clock
		if Z1 then
			world_light_on = get_setting
			E8 = (world_light_on("WorldSkyLight", true))
		else
			E8 = Z1
		end
		if E8 then
			world_light_on = not voltSkyFaces
			if world_light_on then
				Z1 = get_setting_6
				Z1("ClockTime", M5.clock)
			end
			T1 = not N1
			if T1 then
				K1 = get_setting_6
				K1("FogColor", M5.fog)
			end
			local n2 = not world_ambient_on
			if n2 then
				local n3 = get_setting_6
				n3("Ambient", M5.ambient)
				n3 = get_setting_6
				n3("OutdoorAmbient", M5.ambient)
			end
			cell_10[4][cell_10[6]] = true
		else
			local n4 = cell_10[4][cell_10[6]]
			if n4 then
				cell_10[4][cell_10[6]] = false
				local n5 = not voltSkyFaces
				if n5 then
					local get_setting_6_3 = get_setting_6
					get_setting_6_3("ClockTime", cell[4][cell[6]].ClockTime)
				end
				n5 = not N1
				if n5 then
					local get_setting_6_4 = get_setting_6
					get_setting_6_4("FogColor", cell[4][cell[6]].FogColor)
				end
				n5 = not world_ambient_on
				if n5 then
					local n6 = get_setting_6
					n6("Ambient", cell[4][cell[6]].Ambient)
					n6 = get_setting_6
					n6("OutdoorAmbient", cell[4][cell[6]].OutdoorAmbient)
				end
			end
		end
	end
end

-- MODULE[13839]  | dump2 match 100%
function Nebula.apply_world_position(up1)
	return function ()
		local view_models = workspace:FindFirstChild("ViewModels")
		if not view_models then
			return nil
		end
		local first_person = view_models:FindFirstChild("FirstPerson")
		if not first_person then
			return nil
		end
		view_models = up1
		local name = view_models.Name
		for key, value in pairs(first_person:GetChildren()) do
			if value:IsA("Model") and value.Name:find("^" .. name) then
				view_models = value:FindFirstChild("ItemVisual")
				key = view_models and (view_models:FindFirstChild("Body"))
				local n5 = key and (key:FindFirstChild("BodyPrimary"))
				local E3 = n5 and (n5:FindFirstChild("_muzzle"))
				if E3 and (E3:IsA("Attachment")) then
					return E3.WorldPosition
				end
			end
		end
		return nil
	end
end

-- MODULE[13683]  | dump2 match 78%
function Nebula.build_ambience_folder(cell, cell_2, cell_3, cell_4, cell_5, up6)
	return function (E5)
		local particleEmitter = cell
		local life_holder, b1 = particleEmitter[E5]
		particleEmitter = cell_2[4][cell_2[6]]
		if particleEmitter then
			local w1
			w1 = pcall
			w1(function ()
				cell_2[4][cell_2[6]]:Destroy()
			end)
		end
		cell_2[4][cell_2[6]] = Instance.new("Folder")
		cell_2[4][cell_2[6]].Name = "\000NebulaAmbient"
		cell_2[4][cell_2[6]].Parent = workspace
		local part = Instance.new("Part")
		cell_3[4][cell_3[6]] = part
		cell_3[4][cell_3[6]].Name = "\000"
		cell_3[4][cell_3[6]].Anchored, cell_3[4][cell_3[6]].CanCollide, cell_3[4][cell_3[6]].CanQuery, cell_3[4][cell_3[6]].CanTouch, cell_3[4][cell_3[6]].CastShadow = true, false, false, false, false
		cell_3[4][cell_3[6]].Transparency = 1
		cell_3[4][cell_3[6]].Size = Vector3.new(80, 30, 80)
		cell_3[4][cell_3[6]].Parent = cell_2[4][cell_2[6]]
		particleEmitter = Instance.new("ParticleEmitter")
		particleEmitter.Texture = life_holder.tex
		particleEmitter.Shape = Enum.ParticleEmitterShape.Box
		particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
		particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
		particleEmitter.EmissionDirection = Enum.NormalId.Top
		particleEmitter.SpreadAngle = Vector2.new(180, 180)
		particleEmitter.LockedToPart = false
		particleEmitter.Orientation = Enum.ParticleOrientation.FacingCamera
		particleEmitter.Lifetime = NumberRange.new(life_holder.life[1], life_holder.life[2])
		particleEmitter.Speed = NumberRange.new(life_holder.speed[1], life_holder.speed[2])
		particleEmitter.Acceleration = life_holder.drift
		particleEmitter.Drag = 0.3
		particleEmitter.Rotation = NumberRange.new(0, 360)
		particleEmitter.RotSpeed = NumberRange.new(-life_holder.spin, life_holder.spin)
		particleEmitter.LightEmission = life_holder.light
		particleEmitter.LightInfluence = 1 - life_holder.light
		particleEmitter.Brightness = life_holder.glow
		particleEmitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.2, 0.15), NumberSequenceKeypoint.new(0.8, 0.15), NumberSequenceKeypoint.new(1, 1)})
		particleEmitter.Rate = 0
		particleEmitter.Parent = cell_3[4][cell_3[6]]
		local n2, m4, s1 = particleEmitter, E5
		cell_4[4][cell_4[6]] = n2
		cell_5[4][cell_5[6]] = m4
		table.clear(up6)
	end
end

-- MODULE[7527]  | dump2 match 100%
function Nebula.build_neon(self, n1, n2, n3, n4)
	return function ()
		return function ()
			local part = Instance.new("Part")
			part.Name = "\000"
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Material = Enum.Material.Neon
			part.Transparency = 1
			return part
		end
	end
end

-- MODULE[9288]  | dump2 match 100%
function Nebula.build_particle_emitter(up1, up2, up3, up4, up5)
	return function (E5, g1, parent)
		local emitter = Instance.new("ParticleEmitter")
		emitter.Name = "\000"
		emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
		emitter.LightEmission = 1
		emitter.LightInfluence = 0
		emitter.ZOffset = 0.2
		local w2 = up1
		emitter.Rotation = w2(0, 360)
		w2 = up1
		emitter.RotSpeed = w2(-120, 120)
		local fxCol, o1 = g1.fxCol
		if fxCol then
			o1 = fxCol
		else
			w2 = up2
			o1 = (w2(255, 255, 255))
		end
		fxCol = up3
		emitter.Color = fxCol(o1, g1.fxCol2 or o1)
		local s2, p1, p2 = E5 == "sparkle"
		if s2 then
			local s3, list, T2, z1, K1 = up4, {}, up5, up5, up5
			move_varargs(list, 0, T2(0, 0.06), z1(0.5, 0.14), K1(1, 0))
			emitter.Size = s3(list)
			g1, s3, w2, list = up4, {}, up5, up5
			move_varargs(s3, 0, w2(0, 0.2), list(1, 1))
			emitter.Transparency = g1(s3)
			K1 = up1
			emitter.Lifetime = K1(0.4, 0.8)
			emitter.Rate = 16
			fxCol = up1
			emitter.Speed = fxCol(0.2, 0.6)
			emitter.SpreadAngle = Vector2.new(180, 180)
			emitter.LockedToPart = true
		else
			o1 = E5 == "embers"
			if o1 then
				local s4, list_2, g2, w3 = up4, {}, up5, up5
				move_varargs(list_2, 0, g2(0, 0.1), w3(1, 0))
				emitter.Size = s4(list_2)
				g2, w3, s4, list_2 = up4, {}, up5, up5
				move_varargs(w3, 0, s4(0, 0.1), list_2(1, 1))
				emitter.Transparency = g2(w3)
				list_2 = up1
				emitter.Lifetime = list_2(0.35, 0.7)
				emitter.Rate = 26
				w3 = up1
				emitter.Speed = w3(0.4, 1.1)
				emitter.Acceleration = Vector3.new(0, 2.5, 0)
				emitter.SpreadAngle = Vector2.new(35, 35)
				emitter.EmissionDirection = Enum.NormalId.Top
			else
				local s5 = E5 == "snow"
				if s5 then
					local s6, list_3, g3, w4 = up4, {}, up5, up5
					move_varargs(list_3, 0, g3(0, 0.07), w4(1, 0.04))
					emitter.Size = s6(list_3)
					local s7, list_4, a2, o2, T3 = up4, {}, up5, up5, up5
					move_varargs(list_4, 0, a2(0, 0.3), o2(0.8, 0.5), T3(1, 1))
					emitter.Transparency = s7(list_4)
					list_3 = up1
					emitter.Lifetime = list_3(0.8, 1.4)
					emitter.Rate = 10
					list_4 = up1
					emitter.Speed = list_4(0.05, 0.2)
					emitter.Acceleration = Vector3.new(0, -0.8, 0)
					emitter.SpreadAngle = Vector2.new(180, 180)
					w4 = up1
					emitter.RotSpeed = w4(-30, 30)
				else
					local s8 = E5 == "stars"
					if s8 then
						local s9, list_5, g5, w5, a3 = up4, {}, up5, up5, up5
						move_varargs(list_5, 0, g5(0, 0), w5(0.5, 0.12), a3(1, 0))
						emitter.Size = s9(list_5)
						list_5, w5, a3, g5 = up4, {}, up5, up5
						move_varargs(w5, 0, a3(0, 0.2), g5(1, 0.6))
						emitter.Transparency = list_5(w5)
						list_5 = up1
						emitter.Lifetime = list_5(0.6, 1.2)
						emitter.Rate = 14
						s9 = up1
						emitter.Speed = s9(0, 0.15)
						emitter.SpreadAngle = Vector2.new(180, 180)
						emitter.LockedToPart = true
					else
						local s10 = E5 == "bubbles"
						if s10 then
							local s11, list_6, g6, w6 = up4, {}, up5, up5
							move_varargs(list_6, 0, g6(0, 0.04), w6(1, 0.1))
							emitter.Size = s11(list_6)
							s11, g6, w6, list_6 = up4, {}, up5, up5
							move_varargs(g6, 0, w6(0, 0.3), list_6(1, 1))
							emitter.Transparency = s11(g6)
							w6 = up1
							emitter.Lifetime = w6(0.6, 1.1)
							emitter.Rate = 12
							s11 = up1
							emitter.Speed = s11(0.1, 0.35)
							emitter.Acceleration = Vector3.new(0, 0.9, 0)
							emitter.SpreadAngle = Vector2.new(180, 180)
							s11 = up1
							emitter.RotSpeed = s11(0, 0)
						else
							local s12 = E5 == "drip"
							if s12 then
								local s13, list_7, g7, w7 = up4, {}, up5, up5
								move_varargs(list_7, 0, g7(0, 0.07), w7(1, 0.03))
								emitter.Size = s13(list_7)
								w7, list_7, g7, s13 = up4, {}, up5, up5
								move_varargs(list_7, 0, g7(0, 0.1), s13(1, 0.9))
								emitter.Transparency = w7(list_7)
								g7 = up1
								emitter.Lifetime = g7(0.4, 0.8)
								emitter.Rate = 10
								list_7 = up1
								emitter.Speed = list_7(0, 0.1)
								emitter.Acceleration = Vector3.new(0, -6, 0)
								emitter.SpreadAngle = Vector2.new(20, 20)
								emitter.EmissionDirection = Enum.NormalId.Bottom
								w7 = up1
								emitter.RotSpeed = w7(0, 0)
							else
								local s14 = E5 == "sparks"
								if s14 then
									local E6, list_8, p9, g8 = up4, {}, up5, up5
									move_varargs(list_8, 0, p9(0, 0.09), g8(1, 0))
									emitter.Size = E6(list_8)
									p9, list_8, E6, g8 = up4, {}, up5, up5
									move_varargs(list_8, 0, E6(0, 0), g8(1, 1))
									emitter.Transparency = p9(list_8)
									E6 = up1
									emitter.Lifetime = E6(0.08, 0.2)
									emitter.Rate = 40
									g8 = up1
									emitter.Speed = g8(1.5, 3)
									emitter.SpreadAngle = Vector2.new(180, 180)
									emitter.LockedToPart = true
								end
							end
						end
					end
				end
			end
		end
		emitter.Parent = parent
		return emitter
	end
end

-- MODULE[11746]  | dump2 match 94%
function Nebula.build_weather_folder(cell, cell_2, cell_3, cell_4, cell_5)
	return function (E5)
		local layers = cell
		local particleEmitter = layers[E5]
		if not particleEmitter then
			return
		end
		layers = cell_2[4][cell_2[6]]
		if layers then
			local b1
			b1 = pcall
			b1(function ()
				cell_2[4][cell_2[6]]:Destroy()
			end)
		end
		cell_2[4][cell_2[6]] = Instance.new("Folder")
		cell_2[4][cell_2[6]].Name = "\000NebulaWeather"
		cell_2[4][cell_2[6]].Parent = workspace
		local part = Instance.new("Part")
		cell_3[4][cell_3[6]] = part
		cell_3[4][cell_3[6]].Name = "\000"
		cell_3[4][cell_3[6]].Anchored, cell_3[4][cell_3[6]].CanCollide, cell_3[4][cell_3[6]].CanQuery, cell_3[4][cell_3[6]].CanTouch, cell_3[4][cell_3[6]].CastShadow = true, false, false, false, false
		cell_3[4][cell_3[6]].Transparency = 1
		cell_3[4][cell_3[6]].Size = Vector3.new(particleEmitter.area, particleEmitter.thick or 0.001, particleEmitter.area)
		cell_3[4][cell_3[6]].Parent = cell_2[4][cell_2[6]]
		local list, ipairs_ref = {}, ipairs
		cell_4[4][cell_4[6]] = list
		layers = particleEmitter.layers
		for key, value in ipairs_ref(layers) do
			particleEmitter = Instance.new("ParticleEmitter")
			value.make(particleEmitter)
			particleEmitter.Shape = Enum.ParticleEmitterShape.Box
			particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
			particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
			particleEmitter.EmissionDirection = Enum.NormalId.Bottom
			particleEmitter.LockedToPart = false
			particleEmitter.Rate = 0
			particleEmitter.Parent = cell_3[4][cell_3[6]]
			cell_4[4][cell_4[6]][#cell_4[4][cell_4[6]] + 1] = {e = particleEmitter, rate = value.rate, baseSize = particleEmitter.Size.Keypoints}
		end
		local n3, m4, m5 = E5
		cell_5[4][cell_5[6]] = n3
	end
end

-- MODULE[1492]  | dump2 match 50%
function Nebula.destroy_particle_entry(cell)
	return function (E5)
		local s2 = cell
		local p1 = s2[E5]
		if p1 then
			s2 = nil
			s2 = pcall
			s2(function ()
				p1.emitter:Destroy()
			end)
		end
		s2 = cell
		s2[E5] = nil
	end
end

-- MODULE[12890]  | dump2 match 91%
function Nebula.hide_world_visuals(potato_textures_holder, up2, up3, cell, cell_5, up6, up7)
	return function (is_a_holder)
		local class_name, b1 = is_a_holder.ClassName
		local b2 = potato_textures_holder
		local w1, potatoParticles = b2.PotatoCosmetics
		if w1 then
			b2 = up2
			potatoParticles = (b2(is_a_holder))
		else
			potatoParticles = w1
		end
		if potatoParticles then
			w1 = is_a_holder:IsA("BasePart")
			if w1 then
				b2 = up3
				b2(is_a_holder, "Transparency", 1)
			else
				local m4 = cell
				local o2, T1 = m4[class_name]
				if o2 then
					T1 = o2
				else
					m4 = cell_5
					T1 = m4[class_name]
				end
				if T1 then
					o2 = up3
					o2(is_a_holder, "Enabled", false)
				else
					m4 = class_name == "Decal" or class_name == "Texture"
					if m4 then
						local m5 = up3
						m5(is_a_holder, "Transparency", 1)
					end
				end
			end
			return
		end
		w1 = cell
		local m6, p1 = w1[class_name]
		if m6 then
			b2 = potato_textures_holder
			potatoParticles, w1 = b2.PotatoParticles
			if potatoParticles then
				local m7 = up6
				w1 = not m7(is_a_holder)
			else
				w1 = potatoParticles
			end
			if w1 then
				local m8 = up3
				m8(is_a_holder, "Enabled", false)
			end
		else
			local m9 = cell_5
			local p2 = m9[class_name]
			if p2 then
				m9 = potato_textures_holder
				local potatoLights, M1 = m9.PotatoLights
				if potatoLights then
					local m10 = up6
					M1 = not m10(is_a_holder)
				else
					M1 = potatoLights
				end
				if M1 then
					potatoLights = up3
					potatoLights(is_a_holder, "Enabled", false)
				end
			else
				local m11 = class_name == "Texture" or class_name == "Decal"
				if m11 then
					local m12 = potato_textures_holder
					local potatoTextures, M2 = m12.PotatoTextures
					if potatoTextures then
						m12 = up6
						M2 = not m12(is_a_holder)
					else
						M2 = potatoTextures
					end
					if M2 then
						m12 = up3
						m12(is_a_holder, "Transparency", 1)
					end
				else
					local m13 = class_name == "SurfaceAppearance"
					if m13 then
						local m14 = potato_textures_holder
						local potatoTextures2, M3 = m14.PotatoTextures
						if potatoTextures2 then
							m14 = up6
							M3 = not m14(is_a_holder)
						else
							M3 = potatoTextures2
						end
						if M3 then
							m14 = up3
							m14(is_a_holder, "Parent", nil)
						end
					else
						local m15 = class_name == "Clouds"
						if m15 then
							local m16 = potato_textures_holder
							local potatoPost = m16.PotatoPost
							if potatoPost then
								m16 = up3
								m16(is_a_holder, "Enabled", false)
							end
						else
							local isMatch = is_a_holder:IsA("BasePart")
							if isMatch then
								local potatoDecor = potato_textures_holder
								local potatoMaterials, M4 = potatoDecor.PotatoMaterials
								if potatoMaterials then
									M4 = potatoMaterials
								else
									potatoDecor = potato_textures_holder
									M4 = potatoDecor.PotatoTextures
								end
								potatoDecor = nil
								if M4 then
									potatoDecor = M4
								else
									potatoMaterials = potato_textures_holder
									potatoDecor = potatoMaterials.PotatoDecor
								end
								M4, potatoMaterials = not potatoDecor
								if M4 then
									potatoMaterials = M4
								else
									potatoDecor = up6
									potatoMaterials = (potatoDecor(is_a_holder))
								end
								if potatoMaterials then
									return
								end
								potatoDecor = potato_textures_holder
								potatoMaterials = potatoDecor.PotatoDecor and class_name ~= "Terrain" and not is_a_holder.CanCollide and is_a_holder.Transparency < 1
								if potatoMaterials then
									potatoDecor = up3
									potatoDecor(is_a_holder, "LocalTransparencyModifier", 1)
									return
								end
								potatoDecor = potato_textures_holder
								M4 = potatoDecor.PotatoMaterials
								if M4 then
									potatoMaterials = up7
									potatoDecor = not potatoMaterials[is_a_holder.Material]
									if potatoDecor then
										local N2 = up3
										N2(is_a_holder, "Material", Enum.Material.SmoothPlastic)
									end
									local castShadow = is_a_holder.Reflectance > 0
									if castShadow then
										local g1 = up3
										g1(is_a_holder, "Reflectance", 0)
									end
									castShadow = is_a_holder.CastShadow
									if castShadow then
										local N4 = up3
										N4(is_a_holder, "CastShadow", false)
									end
								end
								potatoDecor = potato_textures_holder
								potatoMaterials = potatoDecor.PotatoTextures and class_name == "MeshPart" and is_a_holder.TextureID ~= ""
								if potatoMaterials then
									M4 = up3
									M4(is_a_holder, "TextureID", "")
								end
							end
						end
					end
				end
			end
		end
	end
end

-- MODULE[12113]  | dump2 match 80%
function Nebula.restore_part_transparency(tex_holder, cell, up3, up4, up5, cell_6, cell_7, up8, cell_9, cell_10, invoke, up12)
	return function ()
		local n6 = tex_holder
		if not n6.TEX.applied then
			return
		end
		local now, ipairs_ref, K1 = os.clock(), ipairs
		n6 = cell[4][cell[6]]
		for key, value in ipairs_ref(n6) do
			key = value.Parent
			value = key and key:IsA("BasePart") and key.LocalTransparencyModifier < 1
			if value then
				local n8 = up3
				pcall(n8, key, "LocalTransparencyModifier", 1)
			end
		end
		local n7, m1, m2, s1 = tex_holder
		m2, s1, n7.TEX.matched = tex_holder, up4, tex_holder.TEX.matched + up4(64)
		local m3, p1, p2, K2 = tex_holder
		p2, K2, m3.TEX.matched = tex_holder, up5, tex_holder.TEX.matched + up5(0.0004)
		m3 = tex_holder
		local M1, Z1, Z2 = m3.TEX.waitingMeshes and 2 or 12
		K2 = cell_6[4][cell_6[6]] < #cell_7[4][cell_7[6]]
		if K2 then
			local tex_holder_2, N1, N2, g1 = tex_holder
			N2, g1, tex_holder_2.TEX.matched = tex_holder, up8, tex_holder.TEX.matched + up8(0.0008)
		else
			s1 = now - cell_9[4][cell_9[6]] > M1
			if s1 then
				ipairs_ref, p2 = invoke, cell_10[4][cell_10[6]] >= #invoke()
				if p2 then
					cell_9[4][cell_9[6]] = now
				end
				n7 = up12
				n7()
			end
		end
	end
end

-- MODULE[9489]  | dump2 match 100%
function Nebula.run_ambience_weather(get_setting, cell, get_setting_3, get_setting_4, cell_5, invoke, cell_7, up8, up9)
	return function ()
		local n6 = get_setting
		if n6.destroyed then
			return
		end
		n6 = os.clock()
		local E3 = n6 - cell[4][cell[6]]
		if E3 < 0.25 then
			return
		end
		cell[4][cell[6]] = n6
		n6 = get_setting_3
		E3 = n6("HxAmb", false)
		n6 = nil
		if E3 then
			local get_setting_3_2 = get_setting_3
			n6 = (get_setting_3_2("HxAmbWeather", false))
		else
			n6 = E3
		end
		if n6 then
			local get_setting_4_2 = get_setting_4
			local wx_type, get_setting_3_3 = get_setting_4_2("WxType", "Snow"), get_setting_3
			E3 = get_setting_3_3("WxOn", false) and (wx_type == "Rain" or wx_type == "Heavy rain")
		end
		local parent, s1, s2 = not E3
		if parent then
			n6 = cell_5[4][cell_5[6]]
			if n6 then
				E3 = invoke
				E3()
			end
			return
		end
		parent = get_setting_4
		local hx_amb_sound, text, playback_speed, o1 = parent("HxAmbSound", "Rain"), "rbxassetid://9112854440", 1, 1
		n6 = hx_amb_sound == "Heavy rain"
		if n6 then
			playback_speed, o1 = 0.85, 1.6
		else
			parent = cell_7
			E3 = parent[hx_amb_sound]
			if E3 then
				local n9, T1 = up8, cell_7
				text = n9(T1[hx_amb_sound])
				n9 = not text
				if n9 then
					T1 = cell_5[4][cell_5[6]]
					if T1 then
						local invoke_2 = invoke
						invoke_2()
					end
					return
				end
			else
				local n11 = hx_amb_sound == "Custom"
				if n11 then
					local get_setting_4_3, n13 = get_setting_4, tostring(get_setting_4("HxAmbId", "") or ""):match("%d+")
					text = n13 and "rbxassetid://" .. n13 or "rbxassetid://9112854440"
				end
			end
		end
		hx_amb_sound = not (cell_5[4][cell_5[6]] and cell_5[4][cell_5[6]].Parent)
		if hx_amb_sound then
			cell_5[4][cell_5[6]] = Instance.new("Sound")
			cell_5[4][cell_5[6]].Name = "\000NebulaAmbience"
			cell_5[4][cell_5[6]].Looped = true
			parent = up9
			cell_5[4][cell_5[6]].Parent = parent
		end
		E3 = cell_5[4][cell_5[6]].SoundId ~= text
		if E3 then
			cell_5[4][cell_5[6]].SoundId = text
		end
		cell_5[4][cell_5[6]].PlaybackSpeed = playback_speed
		hx_amb_sound = nil
		hx_amb_sound, cell_5[4][cell_5[6]].Volume = get_setting_4, math.clamp(get_setting_4("HxAmbVol", 50) / 100 * o1, 0, 10)
		E3 = not cell_5[4][cell_5[6]].Playing
		if E3 then
			cell_5[4][cell_5[6]]:Play()
		end
	end
end

-- MODULE[13878]  | dump2 match 92%
function Nebula.run_ambient_particles(get_setting, up2, cell, invoke, up5, fireflies_holder, cell_7, up8, cell_9, cell_10, area_for_rate_holder, up12)
	return function ()
		local n8 = get_setting
		if n8.destroyed then
			return
		end
		n8 = up2
		local E3, T1 = not n8("AmbPOn", false)
		if E3 then
			n8 = cell[4][cell[6]]
			if n8 then
				local invoke_2 = invoke
				invoke_2()
			end
			return
		end
		E3 = up5
		n8 = E3("AmbPType", "Fireflies")
		E3 = fireflies_holder
		local fireflies = E3[n8]
		E3 = not fireflies
		if E3 then
			local fireflies_holder_2 = fireflies_holder
			n8, fireflies = "Fireflies", fireflies_holder_2.Fireflies
		end
		E3 = cell_7[4][cell_7[6]] ~= n8 or not (cell[4][cell[6]] and cell[4][cell[6]].Parent)
		if E3 then
			local s2 = up8
			s2(n8)
		end
		local workspace_current_camera, N2, N3 = workspace.CurrentCamera
		E3 = workspace_current_camera and cell_9[4][cell_9[6]] and cell_10[4][cell_10[6]]
		if not E3 then
			return
		end
		E3 = up5
		n8 = E3("AmbPArea", 80)
		E3 = area_for_rate_holder
		local N5 = E3.area ~= n8
		if N5 then
			E3 = area_for_rate_holder
			E3.area = n8
			cell_9[4][cell_9[6]].Size = Vector3.new(n8, math.max(12, n8 * 0.4), n8)
		end
		E3 = up5
		local amb_p_amount, l1 = E3("AmbPAmount", 100), area_for_rate_holder
		E3, N5 = l1.amount ~= amb_p_amount
		if E3 then
			N5 = E3
		else
			l1 = area_for_rate_holder
			N5 = l1.areaForRate ~= n8
		end
		if N5 then
			E3, l1 = area_for_rate_holder, area_for_rate_holder
			E3.amount = amb_p_amount
			l1.areaForRate = n8
			local T5 = (n8 / 80) ^ 2
			cell_10[4][cell_10[6]].Rate = fireflies.rate * (amb_p_amount / 100) * T5
		end
		E3 = up5
		n8, l1 = E3("AmbPSize", 100), area_for_rate_holder
		N5 = l1.size ~= n8
		if N5 then
			l1 = area_for_rate_holder
			l1.size = n8
			E3 = fireflies.size * n8 / 100
			cell_10[4][cell_10[6]].Size = NumberSequence.new({NumberSequenceKeypoint.new(0, E3 * 0.6), NumberSequenceKeypoint.new(0.5, E3), NumberSequenceKeypoint.new(1, E3 * 0.6)})
		end
		N5 = up2
		E3 = N5("AmbPCustom", false)
		amb_p_amount = nil
		if E3 then
			N5 = up12
			amb_p_amount = N5("AmbPColour", Color3.new(1, 1, 1))
		else
			amb_p_amount = E3
		end
		E3, N5 = amb_p_amount or fireflies.colour, area_for_rate_holder
		n8 = N5.colour ~= E3
		if n8 then
			l1 = area_for_rate_holder
			l1.colour = E3
			cell_10[4][cell_10[6]].Color = ColorSequence.new(E3)
		end
		cell_9[4][cell_9[6]].CFrame = CFrame.new(workspace_current_camera.CFrame.Position)
	end
end

-- MODULE[5719]  | dump2 match 93%
function Nebula.run_day_cycle(ui_holder, up2, cell, clock_time_holder, cell_5, get_setting, cell_7, cell_8)
	return function (now)
		local w2 = ui_holder
		if w2.destroyed then
			return
		end
		w2 = up2
		local a2, o1, o2, o3 = not w2("CycleOn", false)
		if a2 then
			w2 = cell[4][cell[6]]
			if w2 then
				local T1
				T1 = pcall
				T1(function ()
					local clock_time_holder_2 = clock_time_holder
					clock_time_holder_2.ClockTime = cell[4][cell[6]]
				end)
				cell[4][cell[6]], cell_5[4][cell_5[6]] = nil, nil
				T1 = ui_holder
				T1.say(ui_holder.ui.CycleStatus, "off")
			end
			return
		end
		a2 = not cell_5[4][cell_5[6]]
		if a2 then
			w2 = clock_time_holder
			cell_5[4][cell_5[6]] = w2.ClockTime
			cell[4][cell[6]] = cell_5[4][cell_5[6]]
		end
		a2 = up2
		w2 = not a2("CyclePause", false)
		if w2 then
			local get_setting_2, p3, o5, T2 = get_setting, math.max(get_setting("CycleMinutes", 4), 0.1) * 60 / 24, cell_5[4][cell_5[6]] < 6 or cell_5[4][cell_5[6]] >= 18.5
			if o5 then
				a2 = up2
				T2 = (a2("CycleFastNight", false))
			else
				T2 = o5
			end
			o5 = T2 and 3 or 1
			cell_5[4][cell_5[6]] = (cell_5[4][cell_5[6]] + now / p3 * o5) % 24
		end
		now = os.clock()
		w2 = now - cell_7[4][cell_7[6]] >= 0.03333333333333333
		if w2 then
			cell_7[4][cell_7[6]] = now
			a2 = nil
			a2 = pcall
			a2(function ()
				local clock_time_holder_3 = clock_time_holder
				clock_time_holder_3.ClockTime = cell_5[4][cell_5[6]]
			end)
		end
		a2 = now - cell_8[4][cell_8[6]] >= 0.5
		if a2 then
			cell_8[4][cell_8[6]] = now
			local floored, ui_holder_2 = math.floor(cell_5[4][cell_5[6]]), ui_holder
			ui_holder_2.say(ui_holder.ui.CycleStatus, ("%02d:%02d"):format(floored, math.floor((cell_5[4][cell_5[6]] - floored) * 60)))
		end
	end
end

-- MODULE[4940]  | dump2 match 100%
function Nebula.run_local_transparency_modifier(cell, invoke, up3, cell_4)
	return function ()
		local now = os.clock()
		local M2 = now - cell[4][cell[6]] > 0.3
		if M2 then
			cell[4][cell[6]] = now
			local invoke_2 = invoke
			invoke_2()
		end
		local ipairs_ref, m1 = ipairs
		M2 = up3
		for key, value in ipairs_ref(M2) do
			key = value.Parent
			if key then
				now = cell_4
				local E5 = now[value] == nil
				if E5 then
					local cell_4_2 = cell_4
					cell_4_2[value] = value.LocalTransparencyModifier
				end
				if value.LocalTransparencyModifier ~= 1 then
					value.LocalTransparencyModifier = 1
				end
			end
		end
	end
end

-- MODULE[3545]  | dump2 match 79%
function Nebula.run_weather_effect(get_setting, get_setting_2, cell, cell_4, invoke, get_setting_6, up7, cell_8, up9, cell_10, cell_11, character_holder, up13, cell_14, cell_15, up16, cell_17, cell_18, cell_19, cell_20, cell_21, up22)
	return function ()
		local now = get_setting
		if now.destroyed then
			return
		end
		now = get_setting_2
		local m3, Q1, Q2 = not now("WxOn", false)
		if m3 then
			now = cell[4][cell[6]] or cell_4[4][cell_4[6]]
			if now then
				local invoke_2 = invoke
				invoke_2()
			end
			return
		end
		now = get_setting_6
		m3 = now("WxType", "Snow")
		now = up7
		local position, snow = now[m3]
		if position then
			snow = position
		else
			now = up7
			snow = now.Snow
		end
		position = cell_8[4][cell_8[6]] ~= m3 or not (cell[4][cell[6]] and cell[4][cell[6]].Parent)
		if position then
			now = up9
			now(m3)
		end
		local workspace_current_camera, b1 = workspace.CurrentCamera
		position = workspace_current_camera and cell_10[4][cell_10[6]]
		if not position then
			return
		end
		position, now = workspace_current_camera.CFrame.Position, os.clock()
		local rightVector, w1 = now - cell_11[4][cell_11[6]] > 0.25
		if rightVector then
			cell_11[4][cell_11[6]] = now
			local w2 = get_setting_2
			local wx_roof = w2("WxRoof", true)
			if wx_roof then
				local filter_descendants_instances, _1 = {cell[4][cell[6]]}
				w2 = character_holder
				local character = w2.Character
				if character then
					local w3
					w3, filter_descendants_instances[#filter_descendants_instances + 1] = character_holder, character_holder.Character
				end
				character = up13
				character.FilterDescendantsInstances = filter_descendants_instances
				character = nil
				character, cell_14[4][cell_14[6]] = up13, workspace:Raycast(position + Vector3.new(0, 2, 0), Vector3.new(0, 150, 0), up13) ~= nil
			else
				cell_14[4][cell_14[6]] = false
			end
		end
		rightVector = workspace_current_camera.CFrame.RightVector
		local get_setting_6_2, acceleration, w5, vector3 = get_setting_6, Vector3.new(rightVector.X, 0, rightVector.Z) * (get_setting_6("WxWind", 15) / 100) * (m3 == "Snow" and 10 or 35), cell_14[4][cell_14[6]] and 0
		if w5 then
			vector3 = w5
		else
			rightVector = get_setting_6
			vector3 = rightVector("WxIntensity", 100) / 100
		end
		workspace_current_camera = cell_15[4][cell_15[6]]
		for key, value in ipairs(workspace_current_camera) do
			value.e.Rate = value.rate * vector3
		end
		vector3 = up16
		m3 = vector3("WxColor", Color3.fromRGB(255, 255, 255))
		vector3 = m3 ~= cell_17[4][cell_17[6]]
		if vector3 then
			cell_17[4][cell_17[6]] = m3
			workspace_current_camera, w5 = ColorSequence.new(m3), cell_15[4][cell_15[6]]
			for key_2, value_2 in ipairs(w5) do
				value_2.e.Color = workspace_current_camera
			end
		end
		rightVector = get_setting_6
		vector3 = rightVector("WxSize", 100)
		m3 = vector3 ~= cell_18[4][cell_18[6]]
		if m3 then
			cell_18[4][cell_18[6]] = vector3
			workspace_current_camera, w5 = vector3 / 100, cell_15[4][cell_15[6]]
			for key_3, value_3 in ipairs(w5) do
				key_3 = {}
				for key_4, value_4 in ipairs(value_3.baseSize) do
					key_3[key_4] = NumberSequenceKeypoint.new(value_4.Time, value_4.Value * workspace_current_camera, value_4.Envelope * workspace_current_camera)
				end
				value_3.e.Size = NumberSequence.new(key_3)
			end
		end
		m3 = cell_15[4][cell_15[6]]
		for key_5, value_5 in ipairs(m3) do
			value_5.e.Acceleration = acceleration
		end
		local g3, T4, T5 = cell_19[4][cell_19[6]]
		if g3 then
			workspace_current_camera, vector3 = now - cell_20[4][cell_20[6]], position - cell_19[4][cell_19[6]]
			vector3 = Vector3.new(vector3.X, 0, vector3.Z)
			rightVector = workspace_current_camera > 0 and vector3.Magnitude < 40
			if rightVector then
				w5 = vector3 / workspace_current_camera
				w5 = if w5.Magnitude > 60 then w5.Unit * 60 else w5
				cell_21[4][cell_21[6]] = cell_21[4][cell_21[6]]:Lerp(w5, math.clamp(workspace_current_camera * 6, 0, 1))
			else
				cell_21[4][cell_21[6]] = Vector3.zero
			end
		end
		cell_19[4][cell_19[6]], cell_20[4][cell_20[6]] = position, now
		m3 = cell_21[4][cell_21[6]] * (snow.lead or 0)
		cell_10[4][cell_10[6]].CFrame = CFrame.new(position + Vector3.new(0, snow.height, 0) + m3 - acceleration * 0.5)
		workspace_current_camera = get_setting_2
		acceleration = workspace_current_camera("WxMood", false)
		if acceleration then
			position = not (cell_4[4][cell_4[6]] and cell_4[4][cell_4[6]].Parent)
			if position then
				cell_4[4][cell_4[6]] = Instance.new("ColorCorrectionEffect")
				cell_4[4][cell_4[6]].Name = "\000NebulaWeatherCC"
				now = up22
				cell_4[4][cell_4[6]].Parent = now
			end
			cell_4[4][cell_4[6]].TintColor = snow.mood.tint
			cell_4[4][cell_4[6]].Brightness = snow.mood.bright
			cell_4[4][cell_4[6]].Saturation = snow.mood.sat
			cell_4[4][cell_4[6]].Contrast = snow.mood.contrast
		else
			w5 = cell_4[4][cell_4[6]]
			if w5 then
				workspace_current_camera = nil
				workspace_current_camera = pcall
				workspace_current_camera(function ()
					cell_4[4][cell_4[6]]:Destroy()
				end)
				cell_4[4][cell_4[6]] = nil
			end
		end
	end
end


-- ======================================================================
-- UI / settings / misc
-- ======================================================================

-- MODULE[18]  | not in dump2
function Nebula.apply_clear(cell, cell_2)
	return function (E6)
		table.clear(cell)
		local p2 = E6
		cell_2[4][cell_2[6]] = p2
		if not E6 then
			return
		end
		local ipairs_ref, packed = ipairs, table.pack(E6:GetDescendants())
		for key, value in ipairs_ref(unpack_n(packed)) do
			key = value:IsA("BasePart")
			if key then
				local cell_3, cell_4 = cell, cell
				cell_3[#cell_4 + 1] = value
			end
		end
	end
end

-- MODULE[10081]  | dump2 match 83%
function Nebula.apply_clear_10081(cell, up2)
	return function ()
		local p1, p2, viewModels
		p2, viewModels = table.clear, cell
		p2(cell)
		local function E6(isMatch)
			local ipairs_ref, packed = ipairs, table.pack(isMatch:GetDescendants())
			for key, value in ipairs_ref(unpack_n(packed)) do
				isMatch = value:IsA("BasePart") or value:IsA("Decal")
				if isMatch then
					local cell_2, cell_3 = cell, cell
					cell_2[#cell_3 + 1] = value
				end
			end
		end
		viewModels = up2
		p2 = viewModels.Character
		if p2 then
			viewModels = up2
			E6(viewModels.Character)
		end
		viewModels = workspace:FindFirstChild("ViewModels")
		if viewModels then
			p2 = up2
			local n2 = p2.Name .. " - "
			for key_2, value_2 in ipairs(viewModels:GetDescendants()) do
				if value_2:IsA("Model") and value_2.Name:sub(1, #n2) == n2 then
					E6(value_2)
				end
			end
		end
	end
end

-- MODULE[12688]  | dump2 match 36%
function Nebula.apply_clear_12688(get_setting, up2, up3)
	return function (n4)
		local teamID = get_setting
		if teamID("ClearMinesOwn", false) then
			return true
		end
		teamID = up2
		if n4:GetAttribute("PlacedByUserID") == teamID.UserId then
			return false
		end
		teamID = n4:GetAttribute("TeamID")
		n4 = up3
		local E3 = n4()
		if teamID ~= nil and E3 ~= nil and teamID == E3 then
			return false
		end
		return true
	end
end

-- MODULE[5988]  | dump2 match 50%
function Nebula.apply_clear_5988(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
	return function (closure_id, upvalues, slot_a, slot_b)
		local cell = upvalues[1]
		local up5 = upvalues[5]
		return function ()
			local E7 = cell[4][cell[6]]
			if E7 then
				local p1
				p1 = pcall
				p1(function ()
					cell[4][cell[6]]:Destroy()
				end)
			end
			cell[4][cell[6]] = nil
			table.clear(up5)
		end
	end
end

-- MODULE[14419]  | dump2 match 52%
function Nebula.apply_clear_mines(get_setting, up2, up3)
	return function (n4, p1)
		local M2 = get_setting
		local clear_mines_range, g1 = M2("ClearMinesRange", 0), get_setting
		local l1, b1 = g1("ClearMinesMargin", 150) / 1000, get_setting
		g1, M2 = b1("ClearMinesMethod", "Touch (remote)") == "Touch (remote)"
		if g1 then
			b1 = get_setting
			M2 = (b1("ClearMinesMinDist", 15))
		else
			M2 = g1
		end
		local E3, w1 = M2 or 0
		g1, b1, M2 = math, pairs, up2
		local huge, w2 = g1.huge
		for key, value in b1(M2) do
			local distance, b2 = value and value.hitbox.Parent and value.tries < 4 and p1 >= value.nextTry and p1 >= value.armedAt + l1
			if distance then
				g1 = up3
				b2 = (g1(key))
			else
				b2 = distance
			end
			if b2 then
				distance = (value.hitbox.Position - n4).Magnitude
				if (clear_mines_range <= 0 or distance <= clear_mines_range) and distance >= E3 and distance < huge then
					huge, w2 = distance, value
				end
			end
		end
		return w2
	end
end

-- MODULE[1752]  | dump2 match 95%
function Nebula.apply_cloud_settings(get_setting, cell, cell_3, invoke, cell_5, cover_holder, cell_7, cell_8, get_setting_9, up10)
	return function ()
		local E7 = get_setting
		local m2, o1, o2 = not E7("CloudsOn", false)
		if m2 then
			E7 = cell[4][cell[6]] or cell_3[4][cell_3[6]]
			if E7 then
				local invoke_2 = invoke
				invoke_2()
			end
			return
		end
		cell_5[4][cell_5[6]] = cell_5[4][cell_5[6]] and cell_5[4][cell_5[6]].Parent and cell_5[4][cell_5[6]] or workspace:FindFirstChildOfClass("Terrain")
		m2 = cell_5[4][cell_5[6]]
		if not m2 then
			return
		end
		local M2, o5 = not (cell[4][cell[6]] and cell[4][cell[6]].Parent)
		if M2 then
			table.clear(cover_holder)
			cell[4][cell[6]] = cell_5[4][cell_5[6]]:FindFirstChildOfClass("Clouds")
			local o6, T1, T2 = cell[4][cell[6]]
			if o6 then
				cell_7[4][cell_7[6]] = false
				cell_8[4][cell_8[6]] = {Cover = cell[4][cell[6]].Cover, Density = cell[4][cell[6]].Density, Color = cell[4][cell[6]].Color, Enabled = cell[4][cell[6]].Enabled}
			else
				E7 = nil
				E7 = pcall
				local o8, T3 = E7(function ()
					local clouds = Instance.new("Clouds")
					clouds.Parent = cell_5[4][cell_5[6]]
					return clouds
				end)
				if not (o8 and T3) then
					return
				end
				cell[4][cell[6]], cell_7[4][cell_7[6]], cell_8[4][cell_8[6]] = T3, true, nil
			end
		end
		M2 = not cell_3[4][cell_3[6]]
		if M2 then
			cell_3[4][cell_3[6]] = workspace.GlobalWind
		end
		M2 = get_setting_9
		local cover, p1 = M2("CloudsCover", 60) / 100, get_setting_9
		local density, l1 = p1("CloudsDensity", 50) / 100
		m2 = up10
		local color, b1 = m2("CloudsColour", Color3.new(1, 1, 1)), get_setting_9
		local clouds_wind, a1 = b1("CloudsWind", 10), cover_holder
		p1 = a1.cover ~= cover
		if p1 then
			local cover_holder_2 = cover_holder
			cover_holder_2.cover = cover
			pcall(function ()
				cell[4][cell[6]].Cover = cover
			end)
		end
		M2 = cover_holder
		m2 = M2.dens ~= density
		if m2 then
			p1 = cover_holder
			p1.dens = density
			pcall(function ()
				cell[4][cell[6]].Density = density
			end)
		end
		b1 = cover_holder
		M2 = b1.col ~= color
		if M2 then
			m2 = cover_holder
			m2.col = color
			pcall(function ()
				cell[4][cell[6]].Color = color
			end)
		end
		p1 = not cell[4][cell[6]].Enabled
		if p1 then
			pcall(function ()
				cell[4][cell[6]].Enabled = true
			end)
		end
		m2 = cover_holder
		a1 = m2.wind ~= clouds_wind
		if a1 then
			p1 = cover_holder
			p1.wind = clouds_wind
			pcall(function ()
				workspace.GlobalWind = Vector3.new(clouds_wind, 0, clouds_wind * 0.4)
			end)
		end
	end
end

-- MODULE[16203]  | dump2 match 100%
function Nebula.apply_fps_meter(get_setting, cell)
	return function (n5)
		local get_setting_2, p1 = get_setting
		local E2 = get_setting_2("PotatoOn", false) and #cell[4][cell[6]] < 20000
		if E2 then
			cell[4][cell[6]][#cell[4][cell[6]] + 1] = n5
		end
	end
end

-- MODULE[6882]  | dump2 match 83%
function Nebula.apply_icon_spoof(get_setting, up2, up3)
	return function ()
		local n5 = get_setting
		local icon_pick = n5("IconPick", nil)
		local M1, M2
		if icon_pick then
			n5 = up2
			M2 = n5[icon_pick]
		else
			M2 = icon_pick
		end
		if M2 then
			n5 = up2
			return n5[icon_pick]
		end
		M2 = icon_pick == "Custom"
		if M2 then
			local get_setting_2, m2 = get_setting, tostring(get_setting("IconCustomId", "") or ""):match("%d+")
			return m2 and "rbxassetid://" .. m2 or nil
		end
		n5 = up3
		M2 = n5[icon_pick]
		return M2 and "rbxassetid://" .. M2 or nil
	end
end

-- MODULE[13110]  | dump2 match 92%
function Nebula.apply_icon_spoof_13110(get_setting, cell, up3, up4, up5, up6, get_setting_7, up8, cell_9)
	return function ()
		local E6 = get_setting
		local m3, a1, a2 = not E6("IconSpoof", false)
		if m3 then
			E6 = cell[4][cell[6]] ~= "off"
			if E6 then
				local ipairs_ref, o1 = ipairs, up3
				for key, value in ipairs_ref(o1) do
					key = nil
					key = pcall
					key(function ()
						local a5 = value()
						local o3 = up4
						local T2 = o3(a5)
						if T2 then
							a5.Image = "rbxassetid://99115398611290"
							o3 = up5
							o3(a5)
						end
					end)
				end
				cell[4][cell[6]] = "off"
			end
			return
		end
		m3 = up6
		local image = m3()
		m3 = not image
		if m3 then
			cell[4][cell[6]] = "pick an icon, or enter a custom id"
			return
		end
		local get_setting_7_2, floored, list, list_2, ipairs_ref_2, z1 = get_setting_7, math.floor(get_setting_7("IconSize", 100)), {}, {}, ipairs, up3
		for key_2, value_2 in ipairs_ref_2(z1) do
			local T2, z2 = bit32.bxor(233822175, 0), false
			T2 = to_u32(T2 + 115251881)
			pcall(function ()
				local image_holder = value_2()
				local l3 = up4
				local M1 = l3(image_holder)
				if M1 then
					if image_holder.Image ~= image then
						image_holder.Image = image
					end
					l3 = up8
					l3(image_holder, floored)
					z2 = true
				end
			end)
			if z2 then
				E6 = nil
				E6, list[#list + 1] = cell_9, cell_9[key_2]
			else
				m3 = nil
				m3, list_2[#list_2 + 1] = cell_9, cell_9[key_2]
			end
		end
		cell[4][cell[6]] = ("on: %s"):format(#list > 0 and table.concat(list, ", ") or "none")
		list = #list_2 > 0
		if list then
			cell[4][cell[6]] ..= ("\nnot open: %s"):format(table.concat(list_2, ", "))
		end
	end
end

-- MODULE[914]  | dump2 match 100%
function Nebula.apply_key_code(is_key_down_holder)
	return function ()
		local vector3_zero, m1 = Vector3.zero
		local m2 = is_key_down_holder
		vector3_zero = if m2:IsKeyDown(Enum.KeyCode.W) then vector3_zero + Vector3.new(0, 0, -1) else vector3_zero
		m2 = is_key_down_holder
		vector3_zero = if m2:IsKeyDown(Enum.KeyCode.S) then vector3_zero + Vector3.new(0, 0, 1) else vector3_zero
		m2 = is_key_down_holder
		vector3_zero = if m2:IsKeyDown(Enum.KeyCode.A) then vector3_zero + Vector3.new(-1, 0, 0) else vector3_zero
		m2 = is_key_down_holder
		vector3_zero = if m2:IsKeyDown(Enum.KeyCode.D) then vector3_zero + Vector3.new(1, 0, 0) else vector3_zero
		return if vector3_zero.Magnitude > 0 then vector3_zero.Unit else vector3_zero
	end
end

-- MODULE[1687]  | dump2 match 87%
function Nebula.apply_ui_glow(get_setting, get_setting_2, theme_holder, up4, up5, up6, up7)
	return function ()
		local E6 = get_setting
		local ui_glow = E6("UIGlow", false)
		local get_setting_2_2, clamped, get_setting_2_3, clamped_2, o1 = get_setting_2, math.clamp(math.floor(get_setting_2("UIGlowSize", 18)), 2, 60), get_setting_2, math.clamp(get_setting_2("UIGlowStrength", 0.45), 0, 1), get_setting
		E6 = o1("UIGlowAccent", true)
		local m1, accent
		if E6 then
			o1 = theme_holder
			accent = o1.Theme.Accent
		else
			accent = E6
		end
		E6 = nil
		if accent then
			E6 = accent
		else
			local s2, theme_holder_2 = up4, theme_holder
			E6 = s2("UIGlowColour", theme_holder_2.Theme.Accent)
		end
		local ipairs_ref, p1 = ipairs
		accent = up5
		o1 = table.pack(accent())
		for key, value in ipairs_ref(unpack_n(o1)) do
			if ui_glow then
				accent = up6
				accent(value, clamped, E6, clamped_2)
			else
				local ipairs_ref_2, packed = ipairs, table.pack(value:GetChildren())
				for key_2, value_2 in ipairs_ref_2(unpack_n(packed)) do
					key_2 = up7
					if value_2:GetAttribute(key_2) then
						value_2:Destroy()
					end
				end
			end
		end
	end
end

-- MODULE[11530]  | dump2 match 100%
function Nebula.apply_waifu_category(waifu_category_holder, up2)
	return function (n6)
		local waifu_category_holder_2 = waifu_category_holder
		local E2, math_clamp, M1 = waifu_category_holder_2.waifuCategory[n6], math.clamp
		local s3, floored = up2, math.floor(up2("WaifuPri" .. n6, E2 and E2.priority or 5))
		return math_clamp(floored, 1, 10)
	end
end

-- MODULE[2845]  | dump2 match 100%
function Nebula.clear_icon_spoof(cell, up2, up3)
	return function ()
		local n7 = cell[4][cell[6]]
		if not n7 then
			return
		end
		cell[4][cell[6]] = false
		n7 = up2
		local icon_spoof = n7("IconSpoof", false)
		if icon_spoof then
			n7 = up3
			pcall(n7)
		end
	end
end

-- MODULE[5447]  | dump2 match 93%
function Nebula.load_custom_sound_asset(cell, up2, ui_holder, cell_4)
	return function (E4)
		local g2 = cell
		local l1 = g2[E4]
		if l1 then
			g2 = cell
			return g2[E4]
		end
		l1 = up2
		local s1, b2 = l1.Directory .. "/sounds/kicia-" .. E4
		l1 = ui_holder
		local b3, say = l1.fileFn("isfile"), ui_holder
		g2 = say.fileFn("getcustomasset")
		l1 = nil
		if g2 then
			l1 = g2
		else
			say = ui_holder
			l1 = say.fileFn("getsynasset")
		end
		g2 = not l1
		if g2 then
			say = ui_holder
			say.say(ui_holder.ui.AmbStatus, "this executor has no getcustomasset")
			return nil
		end
		local N2 = false
		pcall(function ()
			N2 = b3 and b3(s1)
		end)
		if N2 then
			say, g2 = pcall(l1, s1)
			local s2 = say and g2 and g2 ~= ""
			if s2 then
				local cell_2 = cell
				cell_2[E4] = g2
				return g2
			end
		end
		say = cell_4
		l1 = not say[E4]
		if l1 then
			local ambStatus = cell_4
			ambStatus[E4] = true
			g2 = ui_holder
			say, ambStatus = g2.say, ui_holder
			local ui2 = ambStatus.ui
			ambStatus = ui2.AmbStatus
			say(ambStatus, "downloading " .. E4 .. " ...")
			task.spawn(function ()
				local ui_holder_2 = ui_holder
				local m3, s5 = ui_holder_2.fetchPack("sounds", {{save = "kicia-" .. E4, url = "https://raw.githubusercontent.com/kiciahook-org/v3-assets/main/" .. E4}}), cell_4
				s5[E4] = nil
				s5 = ui_holder
				s5.say(ui_holder.ui.AmbStatus, m3 and m3 > 0 and E4 .. " ready" or "could not download " .. E4)
			end)
		end
		return nil
	end
end

-- MODULE[12014]  | dump2 match 65%
function Nebula.reset_cheat_state(self, vm_arg2, vm_arg3)
	return function (closure_id, upvalues, slot_a)
		local cell = upvalues[2]
		local cell_4 = upvalues[4]
		local invoke = upvalues[8]
		local up9 = upvalues[9]
		local fire_holder = upvalues[10]
		local up12 = upvalues[12]
		local cell_13 = upvalues[13]
		local cell_15 = upvalues[15]
		local up16 = upvalues[16]
		local cell_18 = upvalues[18]
		return function ()
			local E5, o1 = 0
			cell[4][cell[6]] = E5
			local E6, m2, m3, m4, m5 = 0
			cell_4[4][cell_4[6]] = E6
			local E7 = invoke
			E7()
			E7 = up9
			E7()
			E7 = fire_holder
			E7.rageActive = false
			pcall(function ()
				local fire_holder_2 = fire_holder
				fire_holder_2.Fire.syncRate()
			end)
			E7 = fire_holder
			local silent = E7.SILENT
			if silent then
				E7 = fire_holder
				E7.SILENT.targetPart = nil
				local s1 = fire_holder
				s1.SILENT.canShoot = false
				s1 = fire_holder
				s1.SILENT.currentTarget = nil
			end
			E7 = up12
			local c_frame_holder = E7()
			local p2, M1 = cell_13[4][cell_13[6]]
			if p2 then
				if c_frame_holder then
					silent = nil
					silent = pcall
					silent(function ()
						c_frame_holder.CFrame = cell_13[4][cell_13[6]]
					end)
				end
				cell_13[4][cell_13[6]] = nil
				cell_15[4][cell_15[6]] = nil
			else
				E7 = up16
				local p6 = E7()
				if p6 then
					cell_15[4][cell_15[6]] = nil
				end
			end
			E7 = cell_15[4][cell_15[6]]
			if E7 then
				if c_frame_holder then
					silent = nil
					silent = pcall
					silent(function ()
						c_frame_holder.CFrame = cell_15[4][cell_15[6]]
						c_frame_holder.AssemblyLinearVelocity = Vector3.zero
					end)
				end
			end
			cell_15[4][cell_15[6]] = nil
			local text = "off"
			cell_18[4][cell_18[6]] = text
		end
	end
end

-- MODULE[15814]  | dump2 match 78%
function Nebula.reset_user_game_settings(cell, up2, cell_3, cell_4, cell_5, technology_holder, cell_7)
	return function ()
		local list, b1 = {}
		local b2 = cell
		for key, value in pairs(b2) do
			list[#list + 1] = {key, value}
		end
		b2 = ipairs
		for key_2, value_2 in b2(list) do
			for key_3, value_3 in pairs(value_2[2]) do
				pcall(function ()
					value_2[1][key_3] = value_3[1]
				end)
			end
			local cell_2 = cell
			cell_2[value_2[1]] = nil
			if key_2 % 1000 == 0 then
				task.wait()
			end
		end
		table.clear(up2)
		local m2, s1 = 0
		cell_3[4][cell_3[6]] = m2
		list = cell_4[4][cell_4[6]] ~= nil
		if list then
			pcall(function ()
				settings().Rendering.QualityLevel = cell_4[4][cell_4[6]]
			end)
			cell_4[4][cell_4[6]] = nil
		end
		list = cell_5[4][cell_5[6]] ~= nil
		if list then
			b2 = nil
			b2 = pcall
			b2(function ()
				local technology_holder_2 = technology_holder
				technology_holder_2.Technology = cell_5[4][cell_5[6]]
			end)
			cell_5[4][cell_5[6]] = nil
		end
		list = cell_7[4][cell_7[6]] ~= nil
		if list then
			b2 = nil
			b2 = pcall
			b2(function ()
				UserSettings():GetService("UserGameSettings").SavedQualityLevel = cell_7[4][cell_7[6]]
			end)
			cell_7[4][cell_7[6]] = nil
		end
	end
end

-- MODULE[10654]  | dump2 match 100%
function Nebula.run_clock(cell, cell_2, invoke)
	return function ()
		local n6 = cell[4][cell[6]]
		if not n6 then
			return
		end
		n6 = os.clock() - cell_2[4][cell_2[6]] > 0.25
		if n6 then
			local invoke_2 = invoke
			invoke_2()
		end
	end
end

-- MODULE[4400]  | dump2 match 100%
function Nebula.run_clock_4400(cell, up2)
	return function ()
		local now = os.clock()
		local s2 = now - cell[4][cell[6]]
		if s2 < 0.1 then
			return
		end
		cell[4][cell[6]] = now
		now = up2
		pcall(now)
	end
end

-- MODULE[1582]  | dump2 match 100%
function Nebula.run_fps_meter(cell, cell_2, get_setting, ui_holder)
	return function ()
		cell[4][cell[6]] += 1
		local now = os.clock()
		local M2 = now - cell_2[4][cell_2[6]] >= 0.5
		if M2 then
			local potatoUnlockFps = get_setting
			local potato_on = potatoUnlockFps("PotatoOn", false)
			potatoUnlockFps = nil
			if potato_on then
				potatoUnlockFps = potato_on
			else
				local get_setting_2 = get_setting
				potatoUnlockFps = (get_setting_2("PotatoUnlockFps", false))
			end
			if potatoUnlockFps then
				local floored, N3 = math.floor(cell[4][cell[6]] / (now - cell_2[4][cell_2[6]]) + 0.5), get_setting
				local s1, g1 = not N3("PotatoUnlockFps", false) and floored >= 57 and floored <= 62
				N3 = ui_holder
				N3.say(ui_holder.ui.PotatoFps, s1 and ("fps %d - capped at 60, turn on Unlock FPS"):format(floored) or ("fps %d"):format(floored))
			end
			cell[4][cell[6]], cell_2[4][cell_2[6]] = 0, now
		end
	end
end

-- MODULE[8405]  | dump2 match 100%
function Nebula.run_key_simulator(get_setting, cell, identity_holder, up4, up5, cell_6, cell_7, up8, cell_9)
	return function ()
		local a2 = get_setting
		local m1, o1 = not a2("SimulateKirk", false)
		if m1 then
			cell[4][cell[6]] = "off"
			return
		end
		a2 = identity_holder
		m1 = a2.keyBound("SimulateKey")
		if m1 then
			a2 = up4
			local M1 = not a2("SimulateKey")
			if M1 then
				cell[4][cell[6]] = "key up"
				return
			end
		end
		m1 = identity_holder
		local canShoot, targetPart = m1.SILENT.canShoot
		if canShoot then
			m1 = identity_holder
			targetPart = m1.SILENT.targetPart
		else
			targetPart = canShoot
		end
		a2 = not targetPart
		if a2 then
			cell[4][cell[6]] = "no target"
			return
		end
		canShoot = up5
		a2 = canShoot()
		m1 = os.clock() - cell_6[4][cell_6[6]]
		if m1 < a2 then
			return
		end
		cell_6[4][cell_6[6]] = os.clock()
		cell_7[4][cell_7[6]]()
		m1 = up8
		local M7 = m1()
		m1 = not M7
		if m1 then
			cell[4][cell[6]] = "no fighter"
			return
		end
		local N1 = true
		cell_9[4][cell_9[6]] = N1
		m1, canShoot = pcall(function ()
			local N2 = bit32.bxor(315930979, 0)
			local get = N2
			local l1, b1 = identity_holder
			b1, N2 = l1.Identity, to_u32(get + 64323519)
			get, l1 = b1.get
			if get then
				b1 = identity_holder
				l1 = b1.Identity.get()
			else
				l1 = get
			end
			local o4, identity_holder_2, identity = l1 or nil, identity_holder
			identity, N2 = identity_holder_2.Identity, to_u32(N2 + 8702395)
			b1 = identity.set
			if b1 then
				pcall(identity_holder.Identity.set, 2)
			end
			identity, l1 = pcall(function ()
				M7:Input("StartShooting")
			end)
			b1 = identity_holder
			get = b1.Identity.set and o4
			if get then
				pcall(identity_holder.Identity.set, o4)
			end
			if not identity then
				error(l1, 0)
			end
		end)
		task.defer(function ()
			cell_9[4][cell_9[6]] = false
		end)
		cell[4][cell[6]] = if m1 then ("firing every %.3fs"):format(a2) else "failed: " .. tostring(canShoot):sub(1, 60)
	end
end

-- MODULE[7062]  | dump2 match 88%
function Nebula.run_mine_clearer(destroyed_holder, cell, get_setting, invoke, up5, up6, up7, up8, cell_9, heartbeat_holder, up11)
	return function ()
		local now = destroyed_holder
		if now.destroyed then
			return
		end
		now = os.clock()
		local z2, K1, K2 = cell[4][cell[6]]
		if z2 then
			local get_setting_2, K4, Z1 = get_setting, cell[4][cell[6]].placed >= get_setting("ClearMinesFrames", 1)
			if K4 then
				Z1 = K4
			else
				local invoke_2 = invoke
				Z1 = not invoke_2()
			end
			if Z1 then
				K4 = up5
				K4()
			else
				cell[4][cell[6]].placed = cell[4][cell[6]].placed + 1
			end
			return
		end
		z2 = up6
		local N2 = not z2("ClearMinesOn", false)
		if N2 then
			return
		end
		N2 = destroyed_holder
		local rageActive, g1 = N2.rageActive
		if rageActive then
			g1 = rageActive
		else
			z2 = destroyed_holder
			N2 = z2.counterOn
			if N2 then
				local destroyed_holder_2 = destroyed_holder
				g1 = destroyed_holder_2.counterOn()
			else
				g1 = N2
			end
		end
		rageActive = up7
		N2 = rageActive.Character
		local l1 = N2 and (N2:FindFirstChild("HumanoidRootPart"))
		rageActive = N2 and (N2:FindFirstChildOfClass("Humanoid"))
		if not (l1 and rageActive and rageActive.Health > 0) then
			return
		end
		z2 = up8
		rageActive = z2(l1.Position, now)
		if not rageActive then
			return
		end
		N2 = destroyed_holder
		local b1, K8 = N2.fileFn
		if b1 then
			N2 = destroyed_holder
			K8 = N2.fileFn("firetouchinterest")
		else
			K8 = b1
		end
		z2 = nil
		if K8 then
			N2 = get_setting
			z2 = N2("ClearMinesMethod", "Touch (remote)") == "Touch (remote)"
		else
			z2 = K8
		end
		if z2 then
			local hitbox = rageActive.hitbox
			rageActive.tries = rageActive.tries + 1
			rageActive.nextTry = now + 0.6
			cell_9[4][cell_9[6]] += 1
			b1 = nil
			b1 = task.spawn
			b1(function ()
				pcall(K8, l1, hitbox, 0)
				local heartbeat_holder_2 = heartbeat_holder
				heartbeat_holder_2.Heartbeat:Wait()
				pcall(K8, l1, hitbox, 1)
			end)
			return
		end
		if g1 then
			return
		end
		cell[4][cell[6]] = {root = l1, real = l1.CFrame, mine = rageActive, placed = 0}
		N2 = invoke
		z2 = not N2()
		if z2 then
			cell[4][cell[6]] = nil
			return
		end
		cell[4][cell[6]].placed = 1
		cell_9[4][cell_9[6]] += 1
		pcall(function ()
			local heartbeat_holder_3 = heartbeat_holder
			heartbeat_holder_3:UnbindFromRenderStep("\000NBClearMineRestore")
		end)
		local heartbeat_holder_4, E6 = heartbeat_holder
		heartbeat_holder_4:BindToRenderStep("\000NBClearMineRestore", Enum.RenderPriority.First.Value, up11)
	end
end

-- MODULE[1149]  | dump2 match 97%
function Nebula.run_ui_theme(extras_holder, cell, window_open_state_holder, up4, get_setting, get_setting_6)
	return function (E6)
		local l2 = extras_holder
		if l2.destroyed then
			return
		end
		l2 = tick()
		local vec2, now = Vector2.new(cell[4][cell[6]].ViewportSize.X / 2, cell[4][cell[6]].ViewportSize.Y / 2), extras_holder
		local timed, a1, a2 = l2 - (now.labelAt or 0) > 0.25
		if timed then
			local o1 = extras_holder
			o1.labelAt = l2
			pcall(extras_holder.Recoil.sync)
			pcall(extras_holder.Fire.syncRate)
			pcall(extras_holder.Extras.applySpoof)
			local T1, z1, extras
			T1, z1, extras = pcall, extras_holder, extras_holder.Extras
			T1(extras.applyTags)
			pcall(extras_holder.Extras.syncDevice)
			now, T1 = nil
			now, T1 = pcall, extras_holder
			now(extras_holder.Extras.applyIcons)
			pcall(extras_holder.Extras.syncFirstPerson)
			pcall(extras_holder.Extras.emoteStep)
			pcall(function ()
				local a4 = window_open_state_holder
				local Z1, u1, u2 = not a4.WindowOpenState
				if Z1 then
					a4 = up4
					u2 = a4.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition
				else
					u2 = Z1
				end
				Z1 = nil
				if u2 then
					a4 = up4
					Z1 = not a4:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
				else
					Z1 = u2
				end
				if Z1 then
					u2, a4 = extras_holder, extras_holder
					u2.pinnedTicks = (a4.pinnedTicks or 0) + 1
					local a5 = extras_holder
					local Z2 = a5.pinnedTicks >= 2
					if Z2 then
						a5 = up4
						a5.MouseBehavior = Enum.MouseBehavior.Default
						local extras_holder_2 = extras_holder
						extras_holder_2.pinnedTicks = 0
					end
				else
					local extras_holder_3 = extras_holder
					extras_holder_3.pinnedTicks = 0
				end
			end)
			local function M1(a4, Z1, u1)
				if not a4 then
					return
				end
				local W1, C1 = pcall(Z1, u1)
				u1 = W1 and C1 ~= nil
				if u1 then
					W1 = extras_holder
					W1.say(a4, tostring(C1))
				end
			end
			z1 = extras_holder
			M1(z1.ui.RecoilStatus, extras_holder.Recoil.note)
			o1 = extras_holder
			M1(o1.ui.RapidStatus, extras_holder.Fire.rateStatus)
			z1 = extras_holder
			M1(z1.ui.SimStatus, extras_holder.Fire.note)
			o1 = extras_holder
			M1(o1.ui.RageStatus, extras_holder.rageNote)
			T1 = extras_holder
			M1(T1.ui.SpoofStatus, extras_holder.Extras.spoofStatus)
			T1 = extras_holder
			M1(T1.ui.IconStatus, extras_holder.Extras.iconStatus)
			extras = extras_holder
			M1(extras.ui.EmoteStatus, extras_holder.Extras.emoteStatus)
			o1 = extras_holder
			M1(o1.ui.AuraStatus, extras_holder.Aura.note)
			T1 = extras_holder
			M1(T1.ui.SilentStatus, function ()
				local a4 = extras_holder
				if not a4.isSilentActive() then
					return "off"
				end
				a4 = extras_holder
				local currentTarget = a4.SILENT.currentTarget
				return currentTarget and "target: " .. currentTarget.Name or "no target"
			end)
			o1 = extras_holder
			M1(o1.ui.EspStatus, function ()
				local a4 = get_setting
				if not a4("EspEnabled", false) then
					return "off"
				end
				a4 = extras_holder
				local z2, extras_holder_4 = a4.ESP.shown(), extras_holder
				a4 = table.pack(extras_holder_4.blockCount())
				return ("%d drawn  |  %d cover folders"):format(z2, unpack_n(a4))
			end)
			pcall(extras_holder.driveRadar)
			pcall(extras_holder.driveTarget)
			pcall(extras_holder.driveStats)
			pcall(extras_holder.drivePreview)
			pcall(extras_holder.waifuTick)
			pcall(extras_holder.fn.DriveQuickPanel)
			pcall(extras_holder.fn.DriveWeaponProfiles)
			o1 = get_setting
			T1 = o1("UIGlow", false)
			if T1 then
				pcall(extras_holder.applyGlow)
			end
			pcall(extras_holder.fn.ClearTheTopbar)
			T1 = extras_holder
			M1(T1.ui.BeatStatus, extras_holder.beatNote)
			extras = extras_holder
			M1(extras.ui.DummyStatus, function ()
				local n1 = extras_holder
				local count = #n1.dummies
				if count == 0 then
					return "none spawned"
				end
				n1 = extras_holder
				local extras_holder_5, a5 = extras_holder, n1.isDummy(extras_holder.SILENT.currentTarget) and "locked on" or "not locked"
				return ("%d up  |  %s"):format(count, a5)
			end)
		end
		timed = get_setting
		local theme_rainbow = timed("ThemeRainbow", false)
		timed = nil
		if theme_rainbow then
			local extras_holder_6 = extras_holder
			timed = l2 - (extras_holder_6.rainbowAt or 0) > 0.05
		else
			timed = theme_rainbow
		end
		if timed then
			theme_rainbow = extras_holder
			theme_rainbow.rainbowAt = l2
			local get_setting_6_2, color, window_open_state_holder_2 = get_setting_6, Color3.fromHSV(os.clock() * get_setting_6("ThemeRainbowSpeed", 0.2) % 1, 0.6, 1), window_open_state_holder
			window_open_state_holder_2.Theme.Accent = color
			pcall(function ()
				local window_open_state_holder_3 = window_open_state_holder
				window_open_state_holder_3:ChangeTheme("Accent", color)
			end)
		end
		now, theme_rainbow = os.clock(), extras_holder
		timed, l2 = theme_rainbow.timed, extras_holder
		timed("ESP", l2.ESP.step)
		l2 = extras_holder
		timed("crosshair", l2.driveCrosshair)
		l2 = extras_holder
		timed("dummies", l2.driveDummies)
		theme_rainbow = extras_holder
		timed("preview ESP", theme_rainbow.drivePreviewESP)
		theme_rainbow = extras_holder
		timed("waifu", theme_rainbow.driveWaifu)
		l2 = extras_holder
		timed("pet", l2.drivePet)
		theme_rainbow = extras_holder
		timed("auras", theme_rainbow.Aura.sync)
		l2 = extras_holder
		timed("texture packs", l2.driveTexPack)
		l2 = extras_holder
		timed("icons", l2.Extras.iconStep)
		l2 = extras_holder
		timed("charge shot", l2.driveCharge, E6)
		l2 = extras_holder
		timed("FOV circle", l2.drawFOV, E6, vec2)
		timed = extras_holder
		l2 = timed.perfTick
		if l2 then
			pcall(extras_holder.perfTick, (os.clock() - now) * 1000)
		end
	end
end

-- MODULE[5086]  | dump2 match 100%
function Nebula.run_waifu(scan_silent_target_holder, cell, get_setting, cell_4)
	return function ()
		local waifuCatoneShot = scan_silent_target_holder
		local M1, N1 = waifuCatoneShot.SILENT.currentTarget
		if M1 then
			cell[4][cell[6]] = nil
			return M1
		end
		waifuCatoneShot = get_setting
		M1 = waifuCatoneShot("WaifuCattarget", true)
		waifuCatoneShot = nil
		if M1 then
			waifuCatoneShot = M1
		else
			local get_setting_2 = get_setting
			waifuCatoneShot = (get_setting_2("WaifuCatoneShot", true))
		end
		if not waifuCatoneShot then
			return nil
		end
		M1 = os.clock()
		waifuCatoneShot = M1 - cell_4[4][cell_4[6]] > 0.25
		if waifuCatoneShot then
			cell_4[4][cell_4[6]] = M1
			local scan_silent_target_holder_2, s3, p1 = scan_silent_target_holder, pcall(scan_silent_target_holder.scanSilentTarget)
			local M2, N4 = s3 and p1
			if M2 then
				s3 = scan_silent_target_holder
				N4 = s3.getPlayerFromPart(p1)
			else
				N4 = M2
			end
			cell[4][cell[6]] = N4 or nil
		end
		waifuCatoneShot = cell[4][cell[6]]
		return waifuCatoneShot
	end
end

-- MODULE[9125]  | dump2 match 100%
function Nebula.run_waifu_say(invoke, up2, cell, cell_4, up5, cell_6)
	return function ()
		local n6 = invoke
		n6()
		n6 = up2
		local E4 = n6()
		local character, g1, g2 = E4 ~= cell[4][cell[6]]
		if character then
			cell[4][cell[6]], cell_4[4][cell_4[6]] = E4, nil
			if E4 then
				n6 = up5
				n6.waifuSay("target")
			end
		end
		n6 = E4 and E4 ~= cell_4[4][cell_4[6]]
		if n6 then
			character = E4.Character
			local s1 = character and (character:FindFirstChildOfClass("Humanoid"))
			local m3 = s1 and s1.Health > 0 and s1.Health <= s1.MaxHealth * 0.25
			if m3 then
				cell_4[4][cell_4[6]] = E4
				s1 = up5
				s1.waifuSay("oneShot")
			end
		end
		n6 = os.clock() - cell_6[4][cell_6[6]] > 90
		if n6 then
			cell_6[4][cell_6[6]] = os.clock()
			E4 = up5
			E4.waifuSay("idle")
		end
	end
end

-- MODULE[13025]  | dump2 match 83%
function Nebula.run_waifu_speech(get_setting, up2, up3, text_size_for_holder, up5, cell, cell_7, cell_8, cell_9, cell_10, up11, up12, get_setting_13, cell_14, cell_15)
	return function (n4, Z1)
		local u2 = get_setting
		if os.clock() < u2 then
			return
		end
		u2 = up2
		if not u2("WaifuSpeech", true) then
			return
		end
		u2 = up2
		if not u2("WaifuEnabled", false) then
			return
		end
		u2 = up2
		if not u2("WaifuCat" .. n4, true) then
			return
		end
		u2 = up3
		local E3 = u2.LayoutRegistry.Waifu
		if not (E3 and E3.Instance and E3.Instance.Visible) then
			return
		end
		E3 = text_size_for_holder
		u2 = E3.WAIFU_LINES[n4]
		if not u2 or #u2 == 0 then
			return
		end
		E3 = os.clock()
		local m3 = up5
		local text, M1, W1, W2 = m3(n4), not Z1
		m3 = M1 and E3 < cell[4][cell[6]] and text <= cell_7[4][cell_7[6]]
		if m3 then
			return
		end
		m3 = M1 and E3 - cell_8[4][cell_8[6]] < 2.5 and text <= cell_9[4][cell_9[6]]
		if m3 then
			return
		end
		cell_8[4][cell_8[6]], cell_9[4][cell_9[6]], cell_7[4][cell_7[6]] = E3, text, text
		local random_value, g1, l1 = math.random(1, #u2), #u2 > 1
		if g1 then
			m3 = 0
			while true do
				text, M1 = u2[random_value], cell_10
				Z1 = text == cell_10[n4]
				if not (Z1 and m3 < 6) then
					break
				end
				random_value, m3 = (math.random(1, #u2)), m3 + 1
			end
		end
		text, g1 = u2[random_value], cell_10
		g1[n4] = text
		u2 = up11
		u2.Instance.Text = text
		text = up11
		text.Instance.Size = UDim2.fromOffset(0, 0)
		Z1, g1 = up11
		g1, Z1.Instance.TextSize = text_size_for_holder, text_size_for_holder.textSizeFor("waifu")
		g1 = up12
		g1.Instance.Visible = true
		local get_setting_13_2, m8, s2 = get_setting_13, E3 + math.clamp(get_setting_13("WaifuSpeechTime", 4), 1, 12)
		cell_14[4][cell_14[6]] = m8
		cell_15[4][cell_15[6]](n4, random_value)
	end
end


-- ======================================================================
-- Builders / helpers
-- ======================================================================

-- MODULE[6137]  | dump2 match 100%
function Nebula.build_ball(self, n1, n2)
	return function ()
		return function ()
			local part = Instance.new("Part")
			part.Name = "\000"
			part.Shape = Enum.PartType.Ball
			part.Anchored = true
			part.CanCollide = false
			part.CanQuery = false
			part.CanTouch = false
			part.CastShadow = false
			part.Transparency = 1
			return part
		end
	end
end

-- MODULE[561]  | dump2 match 90%
function Nebula.build_clone_model(model_holder, cell, invoke, up4, up5)
	return function (E6, g1)
		local l2 = model_holder
		l2(E6)
		l2 = {char = g1, model = Instance.new("Model"), parts = {}, shown = true}
		l2.model.Name = "\000"
		local ipairs_ref, packed = ipairs, table.pack(g1:GetChildren())
		for key, value in ipairs_ref(unpack_n(packed)) do
			key = value:IsA("BasePart")
			g1 = nil
			if key then
				local cell_2 = cell
				g1 = cell_2[value.Name]
			else
				g1 = key
			end
			if g1 then
				key = nil
				key = pcall
				local s2, o3 = key(function ()
					local archivable = value.Archivable
					value.Archivable = true
					local clone = value:Clone()
					value.Archivable = archivable
					return clone
				end)
				if s2 and o3 then
					local ipairs_ref_2 = ipairs
					for key_2, value_2 in ipairs_ref_2(o3:GetChildren()) do
						if not value_2:IsA("DataModelMesh") then
							value_2:Destroy()
						end
					end
					ipairs_ref_2 = nil
					ipairs_ref_2 = pcall
					ipairs_ref_2(function ()
						o3.TextureID = ""
					end)
					o3.Name = "\000"
					o3.Anchored = true
					o3.CanCollide = false
					o3.CanQuery = false
					o3.CanTouch = false
					o3.CastShadow = false
					o3.Massless = true
					o3.Parent = l2.model
					l2.parts[#l2.parts + 1] = {src = value, clone = o3}
				end
			end
		end
		packed, g1 = invoke
		g1, l2.hitHead, l2.hitBody = invoke, packed(), invoke()
		l2.hitHead.Parent, l2.hitBody.Parent = l2.model, l2.model
		ipairs_ref = up4
		l2.model.Parent = ipairs_ref
		packed = up5
		packed[E6] = l2
		return l2
	end
end

-- MODULE[4726]  | dump2 match 71%
function Nebula.build_corner_radius(self, n1, n2)
	return function (n3)
		return function (n4, E1)
			local parent
			if E1 == "Text" then
				parent = Instance.new("TextLabel")
				parent.BackgroundTransparency = 1
				parent.AnchorPoint = Vector2.new(0.5, 0)
				parent.Size = UDim2.fromOffset(200, 14)
				parent.Font = Enum.Font.GothamBold
				parent.TextStrokeTransparency = 0.2
			else
				parent = Instance.new("Frame")
				parent.BorderSizePixel = 0
				if E1 == "Line" then
					parent.AnchorPoint = Vector2.new(0.5, 0.5)
				end
				if E1 == "Circle" then
					parent.AnchorPoint = Vector2.new(0.5, 0.5)
					local corner = Instance.new("UICorner")
					corner.CornerRadius = UDim.new(0.5, 0)
					corner.Parent = parent
					corner = Instance.new("UIStroke")
					corner.Name = "S"
					corner.Parent = parent
				end
			end
			parent.Name = "\000"
			parent.Visible = false
			parent.Parent = n4.parent
			return parent
		end
	end
end

-- MODULE[67]  | not in dump2
function Nebula.build_done(parent_holder, cell, up3, up4, up5, loader_holder, cell_7, up8, up9)
	return function (n5)
		local w2 = parent_holder
		local E1 = not w2.Parent
		if E1 then
			cell[4][cell[6]]:Disconnect()
			return
		end
		E1, w2 = up3, up3
		E1.Rotation = (w2.Rotation + n5 * 150) % 360
		local m2, s1 = 0.86 + 0.06 * math.sin(os.clock() * 1.6)
		E1 = up4
		E1.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, m2), NumberSequenceKeypoint.new(0.5, 0.97), NumberSequenceKeypoint.new(1, 1)})
		local s3, s4, p1 = up5, os.clock() - up5
		m2 = loader_holder
		local p2, M1 = m2.loader.done and 1 or (1 - math.exp(-s4 * 1.8)) * 0.9
		cell_7[4][cell_7[6]] += (p2 - cell_7[4][cell_7[6]]) * math.min(n5 * 12, 1)
		p2 = up8
		p2.Size = UDim2.fromScale(cell_7[4][cell_7[6]], 1)
		p2 = up9
		s4, m2 = loader_holder, p2.Text ~= loader_holder.loader.step
		if m2 then
			E1, p2 = up9, loader_holder
			E1.Text = p2.loader.step
		end
	end
end

-- MODULE[2591]  | dump2 match 100%
function Nebula.build_filled(alpha_holder, up2)
	return function (n6, position, size, background_color3, N1)
		local g2 = alpha_holder
		local position_holder, gui, b1 = g2(n6, "Square"), n6.gui
		if gui then
			position_holder.Position = UDim2.fromOffset(position.X, position.Y)
			position_holder.Size = UDim2.fromOffset(size.X, size.Y)
			position_holder.BackgroundColor3 = background_color3
			g2 = up2
			position_holder.BackgroundTransparency = 1 - N1 * g2.alpha
			position_holder.ZIndex = 10
		else
			position_holder.Position = position
			position_holder.Size = size
			position_holder.Color = background_color3
			position_holder.Filled = true
			position_holder.Thickness = 1
			n6 = up2
			position_holder.Transparency = N1 * n6.alpha
			position_holder.ZIndex = 0
		end
		position_holder.Visible = true
	end
end

-- MODULE[7333]  | dump2 match 38%
function Nebula.build_from(magnitude_holder, alpha_holder)
	return function (n7, from, p1, background_color3, thickness, z_index, transparency)
		local b2 = magnitude_holder
		local z_index_holder = b2(n7, "Line")
		local w1, w2
		w2, transparency = alpha_holder, (transparency or 1) * alpha_holder.alpha
		if n7.gui then
			b2 = p1 - from
			z_index_holder.Position = UDim2.fromOffset((from.X + p1.X) / 2, (from.Y + p1.Y) / 2)
			z_index_holder.Size = UDim2.fromOffset(b2.Magnitude, thickness)
			z_index_holder.Rotation = math.deg(math.atan2(b2.Y, b2.X))
			z_index_holder.BackgroundColor3 = background_color3
			z_index_holder.BackgroundTransparency = 1 - transparency
			z_index_holder.ZIndex = 10 + z_index
		else
			z_index_holder.From = from
			z_index_holder.To = p1
			z_index_holder.Color = background_color3
			z_index_holder.Thickness = thickness
			z_index_holder.ZIndex = z_index
			z_index_holder.Transparency = transparency
		end
		z_index_holder.Visible = true
	end
end

-- MODULE[96]  | not in dump2
function Nebula.build_max_torque(invoke, cell, up3, cell_4, invoke_5)
	return function ()
		local g2 = invoke
		local parent = g2()
		if not parent then
			return false
		end
		local l1, humanoid
		humanoid = cell[4][cell[6]]
		g2 = humanoid and cell[4][cell[6]].Parent == parent
		if g2 then
			return true
		end
		humanoid = up3
		humanoid()
		g2 = pcall(function ()
			cell[4][cell[6]] = Instance.new("BodyVelocity")
			cell[4][cell[6]].Name = "NebulaFly"
			cell[4][cell[6]].MaxForce = Vector3.new(math.huge, math.huge, math.huge)
			cell[4][cell[6]].P = 5000
			cell[4][cell[6]].Velocity = Vector3.zero
			cell[4][cell[6]].Parent = parent
			local body_gyro = Instance.new("BodyGyro")
			cell_4[4][cell_4[6]] = body_gyro
			cell_4[4][cell_4[6]].Name = "NebulaFlyGyro"
			cell_4[4][cell_4[6]].MaxTorque = Vector3.new(9000000000, 9000000000, 9000000000)
			cell_4[4][cell_4[6]].P = 90000
			cell_4[4][cell_4[6]].D = 500
			cell_4[4][cell_4[6]].CFrame = parent.CFrame
			cell_4[4][cell_4[6]].Parent = parent
		end)
		if not g2 then
			return false
		end
		humanoid = invoke_5
		g2 = humanoid()
		humanoid = nil
		if g2 then
			local invoke_5_2 = invoke_5
			humanoid = invoke_5_2():FindFirstChildOfClass("Humanoid")
		else
			humanoid = g2
		end
		if humanoid then
			humanoid.PlatformStand = true
		end
		return true
	end
end

-- MODULE[125]  | not in dump2
function Nebula.build_nb(self, E1, E2, E3, E4)
	return function (E5, E6)
		return function (parent, destroy_holder)
			local handle = destroy_holder:FindFirstChild("Handle")
			local p1 = handle and (handle:FindFirstChildWhichIsA("Attachment"))
			if not p1 then
				destroy_holder:Destroy()
				return false
			end
			for key, value in ipairs(parent:GetDescendants()) do
				if value:IsA("Attachment") and value.Name == p1.Name and value.Parent ~= handle and not value:FindFirstAncestorWhichIsA("Accessory") then
					key = Instance.new("Weld")
					key.Name = "AccessoryWeld"
					key.Part0 = value.Parent
					key.Part1 = handle
					key.C0, key.C1 = value.CFrame, p1.CFrame
					key.Parent = handle
					handle.Massless = true
					handle.CanCollide = false
					local p2
					p2 = pcall
					p2(function ()
						handle.CanQuery = false
						handle.CanTouch = false
					end)
					destroy_holder:SetAttribute("NBAcc", true)
					destroy_holder.Parent = parent
					return true
				end
			end
			destroy_holder:Destroy()
			return false
		end
	end
end

-- MODULE[11829]  | dump2 match 83%
function Nebula.build_positioning_helper(cell, cell_2, up3, cell_4, widget_pos_holder, get_setting, up7, cell_8, cell_9, cell_10, cell_11)
	return function ()
		local n8 = cell[4][cell[6]] and cell[4][cell[6]].Parent and cell_2[4][cell_2[6]]
		if not n8 then
			return
		end
		n8 = up3
		local kind, lay, o1 = n8.WindowOpenState == true, cell_2[4][cell_2[6]].lay
		n8 = cell_4[4][cell_4[6]]()
		n8.Visible = kind and lay ~= nil
		n8 = widget_pos_holder
		local kind2, widget = n8.kind
		if kind2 then
			n8 = widget_pos_holder
			widget = n8.widget
		else
			widget = kind2
		end
		n8 = nil
		if widget then
			kind2 = widget_pos_holder
			n8 = kind2.widgetPos
		else
			n8 = widget
		end
		kind2 = nil
		if n8 then
			local widget_pos_holder_2, T1 = widget_pos_holder
			T1, kind2 = widget_pos_holder, widget_pos_holder_2.widget.Position ~= widget_pos_holder.widgetPos
		else
			kind2 = n8
		end
		if kind2 then
			n8, widget = widget_pos_holder
			widget, n8.widget.Position = widget_pos_holder, widget_pos_holder.widgetPos
		end
		kind2 = widget_pos_holder
		n8 = kind2.helperBtn
		if n8 then
			local widget_pos_holder_3, T2, T3 = widget_pos_holder
			T3, widget_pos_holder_3.helperBtn.Text = get_setting, (get_setting("PxSnap", true) and "[x] " or "[  ] ") .. "Positioning helper"
		end
		local ipairs_ref, o4 = ipairs
		n8 = up7
		for key, value in ipairs_ref(n8) do
			widget = cell_8[4][cell_8[6]](value)
			kind2, key = nil
			local l1 = kind and lay
			if l1 then
				kind2, key = cell_9[4][cell_9[6]](value, lay)
			end
			if kind2 then
				widget.Position = UDim2.fromOffset(kind2.X, kind2.Y)
				widget.Size = UDim2.fromOffset(key.X, key.Y)
				widget.Visible = true
			else
				widget.Visible = false
			end
		end
		kind2 = widget_pos_holder
		n8 = kind2.kind and lay and kind
		if n8 then
			cell_10[4][cell_10[6]](lay)
		else
			ipairs_ref = widget_pos_holder
			kind = ipairs_ref.kind
			if kind then
				kind2 = widget_pos_holder
				kind2.kind = nil
				cell_11[4][cell_11[6]]()
			end
		end
	end
end

-- MODULE[8427]  | dump2 match 86%
function Nebula.build_raycast_params(get_tagged_holder, cell, get_tagged_holder_3)
	return function ()
		local E5 = bit32.bxor(79045209, 0)
		local M2 = get_tagged_holder
		local m2, os_ref, raycastParams, l1 = M2(), os, mul32(3624333835, E5) + mul32(3624333835, 478816712)
		E5, l1 = to_u32(raycastParams + (mul32(1341266922, (bit32.bor(E5, 478816712))) + mul32(3624333836, (bit32.bxor(E5, 478816712))))), os_ref.clock()
		raycastParams = cell[4][cell[6]].params and cell[4][cell[6]].env == m2 and l1 - cell[4][cell[6]].at < 5
		if raycastParams then
			os_ref = cell[4][cell[6]]
			return os_ref
		end
		local list = {}
		E5 = bit32.bxor(E5, 79491873)
		local list_2, list_3 = {}, {}
		local function a1(o1)
			local parent = o1
			while parent.Parent and parent.Parent ~= workspace do
				parent = parent.Parent
			end
			if parent.Parent == workspace and not list_3[parent] then
				list_3[parent] = true
				list_2[#list_2 + 1] = parent
			end
		end
		local function w2(o1)
			if o1:IsA("BasePart") then
				list[#list + 1] = o1
			end
			for key, value in ipairs(o1:GetDescendants()) do
				if value:IsA("BasePart") then
					list[#list + 1] = value
				end
			end
			a1(o1)
		end
		local a2, o1 = m2 ~= nil
		if a2 then
			os_ref, M2, raycastParams = ipairs, get_tagged_holder_3, "RaycastWhitelist" .. tostring(m2)
			for key_2, value_2 in os_ref(M2:GetTagged(raycastParams)) do
				w2(value_2)
			end
		end
		raycastParams = #list == 0
		if raycastParams then
			a2, M2 = ipairs, get_tagged_holder_3
			os_ref = table.pack(M2:GetAllTags())
			for key_3, value_3 in a2(unpack_n(os_ref)) do
				key_3 = value_3:sub(1, 16) == "RaycastWhitelist"
				if key_3 then
					local get_tagged_holder_3_2 = get_tagged_holder_3
					for key_4, value_4 in ipairs(get_tagged_holder_3_2:GetTagged(value_3)) do
						w2(value_4)
					end
				end
			end
		end
		raycastParams = RaycastParams.new()
		raycastParams.FilterType = Enum.RaycastFilterType.Include
		raycastParams.FilterDescendantsInstances = list
		cell[4][cell[6]] = {env = m2, at = l1, list = list, params = raycastParams, roots = list_2}
		raycastParams = cell[4][cell[6]]
		return raycastParams
	end
end

-- MODULE[13864]  | dump2 match 75%
function Nebula.build_remove(up1)
	return function ()
		local s1, p1
		s1, p1 = pcall, Drawing.new
		local M1, N1 = s1(p1, "Line")
		s1 = M1 and N1
		if s1 then
			p1 = up1
			p1.track(N1)
			N1.Visible = false
			return N1
		end
		local list = {}
		list.Visible = false
		list.Remove = function ()
		end
		return list
	end
end

-- MODULE[5849]  | dump2 match 100%
function Nebula.build_scale(cell)
	return function (get_attribute_holder)
		local m2 = cell
		local attribute = get_attribute_holder:GetAttribute(m2[1])
		m2 = attribute == nil
		if m2 then
			local size, p1 = get_attribute_holder.Size, cell
			get_attribute_holder:SetAttribute(p1[1], size.X.Scale)
			p1 = cell
			get_attribute_holder:SetAttribute(p1[2], size.X.Offset)
			p1 = cell
			get_attribute_holder:SetAttribute(p1[3], size.Y.Scale)
			p1 = cell
			get_attribute_holder:SetAttribute(p1[4], size.Y.Offset)
			return size
		end
		local cell_2, cell_3, cell_4 = cell, cell, cell
		return UDim2.new(attribute, get_attribute_holder:GetAttribute(cell_2[2]) or 0, get_attribute_holder:GetAttribute(cell_3[3]) or 0, get_attribute_holder:GetAttribute(cell_4[4]) or 0)
	end
end

-- MODULE[3172]  | dump2 match 100%
function Nebula.build_scale_3172(up1)
	return function (size_holder, m1)
		local s2 = up1
		local x_holder, p1 = s2(size_holder), m1 / 100
		s2 = m1 == 100 and x_holder or UDim2.new(x_holder.X.Scale * p1, x_holder.X.Offset * p1, x_holder.Y.Scale * p1, x_holder.Y.Offset * p1)
		if size_holder.Size ~= s2 then
			size_holder.Size = s2
		end
	end
end

-- MODULE[10264]  | dump2 match 95%
function Nebula.build_slice_center(up1, up2)
	return function (parent, p1, image_color3, N1)
		local ipairs_ref, packed = ipairs, table.pack(parent:GetChildren())
		local b1, w1
		for key, value in ipairs_ref(unpack_n(packed)) do
			key = up1
			if value:GetAttribute(key) then
				b1 = value
				break
			end
		end
		ipairs_ref, packed = not b1
		if ipairs_ref then
			packed = Instance.new("ImageLabel")
			packed.Name = "\000"
			packed.BackgroundTransparency = 1
			packed.BorderSizePixel = 0
			packed.Image = "http://www.roblox.com/asset/?id=18245826428"
			packed.ScaleType = Enum.ScaleType.Slice
			local n2 = up2
			packed.SliceCenter = n2
			packed.AnchorPoint = Vector2.new(0.5, 0.5)
			packed.Position = UDim2.fromScale(0.5, 0.5)
			packed.ZIndex = -1
			n2 = up1
			packed:SetAttribute(n2, true)
			packed.Parent = parent
		else
			packed = b1
		end
		packed.Size = UDim2.new(1, p1 * 2, 1, p1 * 2)
		packed.ImageColor3 = image_color3
		packed.ImageTransparency = 1 - N1
	end
end


-- ======================================================================
-- Setting appliers
-- ======================================================================

-- MODULE[5984]  | dump2 match 88%
function Nebula.apply_animation_id(up1)
	return function (E5)
		local p1 = E5 and (E5:FindFirstChildOfClass("Humanoid"))
		local M1 = p1 and (p1:FindFirstChildOfClass("Animator"))
		p1 = not M1
		if p1 then
			return false
		end
		E5 = nil
		E5 = pcall
		local n1, s2 = E5(function ()
			return M1:GetPlayingAnimationTracks()
		end)
		if not n1 then
			return false
		end
		n1 = ipairs
		for key, value in n1(s2) do
			p1, key = value.Animation and tostring(value.Animation.AnimationId):match("(%d+)")
			if p1 then
				value = up1
				key = value[p1]
			else
				key = p1
			end
			if key then
				return true
			end
		end
		return false
	end
end

-- MODULE[56]  | not in dump2
function Nebula.apply_appearance_spoof(character_holder, cell, file_fn_holder, up4)
	return function (cell_2)
		local accessories = character_holder
		local parent = accessories.Character
		if not (parent and cell_2) then
			return false, 0
		end
		local g1 = true
		cell[4][cell[6]] = g1
		for key, value in ipairs(parent:GetChildren()) do
			if value:IsA("Shirt") or value:IsA("Pants") or value:IsA("ShirtGraphic") or value:IsA("BodyColors") then
				value:Destroy()
			end
		end
		accessories = {"shirt", "pants", "tshirt", "body"}
		for key_2, value_2 in ipairs(accessories) do
			if cell_2[value_2] then
				key_2 = cell_2[value_2]:Clone()
				key_2:SetAttribute("NBAcc", true)
				key_2.Parent = parent
			end
		end
		accessories = file_fn_holder
		local parent_2 = accessories.fileFn("setthreadidentity")
		accessories = nil
		if parent_2 then
			accessories = parent_2
		else
			local file_fn_holder_2 = file_fn_holder
			accessories = file_fn_holder_2.fileFn("setidentity")
		end
		parent_2 = file_fn_holder
		local l2 = parent_2.fileFn("getthreadidentity")
		local b1
		if l2 then
			b1 = l2
		else
			parent_2 = file_fn_holder
			b1 = parent_2.fileFn("getidentity")
		end
		local p1
		if b1 then
			pcall(function ()
				p1 = b1()
			end)
		end
		if accessories then
			pcall(accessories, 8)
		end
		for key_3, value_3 in ipairs(parent:GetChildren()) do
			if value_3:IsA("MeshPart") then
				local id_holder = cell_2.meshes[value_3.Name]
				if id_holder and id_holder.id and id_holder.id ~= "" then
					l2 = nil
					l2 = pcall
					l2(function ()
						value_3.MeshId = id_holder.id
					end)
					pcall(function ()
						value_3.TextureID = id_holder.tex or ""
					end)
				end
			end
		end
		parent_2 = accessories and p1
		if parent_2 then
			pcall(accessories, p1)
		end
		parent_2 = parent:FindFirstChild("Head")
		if parent_2 then
			for key_4, value_4 in ipairs(parent_2:GetChildren()) do
				if value_4:IsA("Decal") then
					value_4:Destroy()
				end
			end
			for key_5, value_5 in ipairs(cell_2.decals) do
				key_5 = value_5:Clone()
				key_5:SetAttribute("NBAcc", true)
				key_5.Parent = parent_2
			end
			local default_head_mesh = parent_2:FindFirstChild("DefaultHeadMesh")
			if default_head_mesh and (default_head_mesh:IsA("BasePart")) then
				l2 = nil
				l2 = pcall
				l2(function ()
					default_head_mesh.Transparency = cell_2.dynamicHead and 0 or 1
				end)
			end
		end
		for key_6, value_6 in ipairs(parent:GetChildren()) do
			if value_6:IsA("Accessory") then
				value_6:Destroy()
			end
		end
		parent_2, accessories, l2 = ipairs, cell_2.accessories, 0
		for key_7, value_7 in parent_2(accessories) do
			key_7 = up4
			l2 = if key_7(parent, value_7:Clone()) then l2 + 1 else l2
		end
		cell[4][cell[6]] = false
		return true, l2
	end
end

-- MODULE[10380]  | dump2 match 75%
function Nebula.apply_assembly_angular_velocity(cell, up2, cell_3, cell_4)
	return function ()
		local E6 = cell[4][cell[6]]
		if not E6 then
			return
		end
		E6 = up2
		local s1 = E6()
		if s1 then
			E6 = nil
			E6 = pcall
			E6(function ()
				s1.CFrame = cell[4][cell[6]]
				s1.AssemblyLinearVelocity = cell_3[4][cell_3[6]] or Vector3.zero
				s1.AssemblyAngularVelocity = cell_4[4][cell_4[6]] or Vector3.zero
			end)
		end
		cell[4][cell[6]], cell_3[4][cell_3[6]], cell_4[4][cell_4[6]] = nil, nil, nil
	end
end

-- MODULE[3277]  | dump2 match 100%
function Nebula.apply_assembly_angular_velocity_3277(self, n1, n2)
	return function ()
		return function (position_holder)
			position_holder.CFrame = CFrame.new(position_holder.Position.X, 10000, position_holder.Position.Z) * CFrame.Angles(-1.5707963267948966, 0, 0)
			position_holder.AssemblyLinearVelocity = Vector3.zero
			position_holder.AssemblyAngularVelocity = Vector3.zero
		end
	end
end

-- MODULE[13872]  | dump2 match 90%
function Nebula.apply_aura(cell, up2, up3, cell_4, cell_5, cell_6)
	return function ()
		local E8 = cell[4][cell[6]]
		if not E8 then
			return
		end
		local l1, b1 = false
		E8 = up2
		local aura_hide_fp = E8("AuraHideFP", true)
		if aura_hide_fp then
			E8 = up3
			local character = E8.Character
			local b3, w1 = character and (character:FindFirstChild("Head"))
			l1 = b3 ~= nil and (cell_4[4][cell_4[6]].CFrame.Position - b3.Position).Magnitude < 2.5
		end
		E8 = l1 ~= cell_5[4][cell_5[6]]
		if E8 then
			cell_5[4][cell_5[6]] = l1
			aura_hide_fp = nil
			aura_hide_fp = pcall
			aura_hide_fp(function ()
				cell[4][cell[6]].Parent = l1 and nil or workspace
			end)
		end
		if l1 then
			return
		end
		aura_hide_fp = #cell_6[4][cell_6[6]]
		for index = aura_hide_fp, 1, -1 do
			E8 = cell_6[4][cell_6[6]][index]
			local m2 = E8.real and E8.real.Parent and E8.proxy and E8.proxy.Parent
			if m2 then
				E8.proxy.CFrame = E8.real.CFrame
			else
				table.remove(cell_6[4][cell_6[6]], index)
			end
		end
	end
end

-- MODULE[11116]  | dump2 match 33%
function Nebula.apply_auto(get_setting, up2, up3)
	return function ()
		local rageWanted = get_setting
		local destroyed, M1 = rageWanted.destroyed
		if destroyed then
			M1 = destroyed
		else
			rageWanted = up2
			M1 = not rageWanted("AutoSwapAlways", false)
		end
		if M1 then
			return
		end
		M1 = get_setting
		rageWanted, destroyed = M1.rageWanted
		if rageWanted then
			M1 = get_setting
			destroyed = M1.rageWanted()
		else
			destroyed = rageWanted
		end
		if destroyed then
			return
		end
		destroyed = up3
		pcall(destroyed, true)
	end
end

-- MODULE[7339]  | dump2 match 100%
function Nebula.apply_auto_rotate(t0_holder, up2, up3)
	return function (n4, p1)
		local M2, humanoid = t0_holder, t0_holder
		M2.t0 = p1
		humanoid.boostAt = p1
		p1 = t0_holder
		p1.fly = n4.Position
		local g1, l1 = t0_holder
		M2 = up2
		g1.spawn = M2(n4)
		g1, n4 = t0_holder, t0_holder
		g1.stopIdx = nil
		n4.stop = nil
		n4 = up3
		g1 = n4()
		humanoid = nil
		if g1 then
			p1 = up3
			humanoid = p1():FindFirstChildOfClass("Humanoid")
		else
			humanoid = g1
		end
		if humanoid then
			humanoid.AutoRotate = false
		end
	end
end

-- MODULE[14858]  | dump2 match 75%
function Nebula.apply_band(up1)
	return function (hl_holder)
		local s2 = up1
		for key, value in ipairs(s2) do
			for key_2, value_2 in ipairs(hl_holder[value]) do
				key_2 = nil
				key_2 = pcall
				key_2(function ()
					value_2.Visible = false
					if hl_holder.gui then
						value_2:Destroy()
					else
						value_2:Remove()
					end
				end)
			end
		end
		if hl_holder.hl then
			s2 = nil
			s2 = pcall
			s2(function ()
				hl_holder.hl:Destroy()
			end)
			hl_holder.hl = nil
		end
	end
end

-- MODULE[15182]  | dump2 match 88%
function Nebula.apply_barriers(cell, up2, up3)
	return function ()
		local M1
		M1 = os
		local N1 = M1.clock()
		M1 = cell[4][cell[6]].params and N1 - cell[4][cell[6]].at < 5
		if M1 then
			local n2 = cell[4][cell[6]]
			return n2
		end
		local list = {}
		local function E5(g1)
			if g1:IsA("BasePart") then
				list[#list + 1] = g1
			end
			for key, value in ipairs(g1:GetDescendants()) do
				if value:IsA("BasePart") then
					list[#list + 1] = value
				end
			end
		end
		M1 = up2
		for key_2, value_2 in ipairs(M1:GetTagged("KillBrick")) do
			E5(value_2)
		end
		M1 = up2
		for key_3, value_3 in ipairs(M1:GetTagged("OutOfBoundsPart")) do
			if value_3:GetAttribute("KillDelay") ~= 0 then
				E5(value_3)
			end
		end
		M1 = up3
		for key_4, value_4 in ipairs(M1().roots or {}) do
			key_4 = value_4:FindFirstChild("Barriers", true)
			if key_4 then
				E5(key_4)
			end
		end
		E5 = OverlapParams.new()
		E5.FilterType = Enum.RaycastFilterType.Include
		E5.FilterDescendantsInstances = list
		cell[4][cell[6]] = {at = N1, params = E5, count = #list}
		N1 = cell[4][cell[6]]
		return N1
	end
end

-- MODULE[13703]  | dump2 match 33%
function Nebula.apply_bnot(invoke, cell, cell_3, cell_4)
	return function ()
		local E6 = invoke
		local m2 = E6()
		cell[4][cell[6]] += 1
		local N2, count = cell[4][cell[6]], #m2
		E6 = N2 > count
		if E6 then
			cell[4][cell[6]] = 1
		end
		local l1 = m2[cell[4][cell[6]]]
		if l1 then
			E6, N2 = pcall, to_u32(count)
			local s1, g2
			s1, g2 = E6(function ()
				return l1:GetDescendants()
			end)
			if s1 then
				local n1, E7 = g2, 0
				cell_3[4][cell_3[6]] = n1
				cell_4[4][cell_4[6]] = E7
			end
		end
	end
end

-- MODULE[6916]  | dump2 match 100%
function Nebula.apply_body(self, n1, n2, n3, n4, n5)
	return function ()
		return function (head_holder)
			if not head_holder then
				return
			end
			if head_holder.head then
				head_holder.head.Parent = nil
			end
			if head_holder.body then
				head_holder.body.Parent = nil
			end
		end
	end
end

-- MODULE[8462]  | dump2 match 8%
function Nebula.apply_box_out(self, n1, n2)
	return function (n3, n4)
		return function (box_line_holder)
			box_line_holder.fill.Visible = false
			if box_line_holder.boxLine then
				for index = 1, 4, 1 do
					box_line_holder.boxLine[index].Visible = false
					box_line_holder.boxOut[index].Visible = false
				end
			end
			if box_line_holder.skelOut then
				for key, value in ipairs(box_line_holder.skelOut) do
					value.Visible = false
				end
			end
			box_line_holder.name.Visible = false
			box_line_holder.dist.Visible = false
			box_line_holder.weap.Visible = false
			box_line_holder.hpNum.Visible = false
			box_line_holder.hpBg.Visible = false
			box_line_holder.hpFg.Visible = false
			box_line_holder.vis.Visible = false
			if box_line_holder.skel then
				for key_2, value_2 in ipairs(box_line_holder.skel) do
					value_2.Visible = false
				end
			end
			if box_line_holder.heartFrame then
				box_line_holder.heartFrame.Visible = false
			end
		end
	end
end

-- MODULE[6305]  | dump2 match 50%
function Nebula.apply_bxor(cell)
	return function (E4)
		local s2 = cell
		local p1 = s2[E4]
		if p1 then
			s2 = nil
			s2 = pcall
			s2(function ()
				local cell_2 = cell
				cell_2[E4]:Destroy()
			end)
			local cell_3 = cell
			cell_3[E4] = nil
		end
	end
end

-- MODULE[11471]  | dump2 match 25%
function Nebula.apply_bxor_11471(cell, cell_2, cell_3, cell_4)
	return function ()
		local E7 = cell[4][cell[6]]
		if E7 then
			local g1
			g1 = pcall
			g1(function ()
				cell[4][cell[6]]:Destroy()
			end)
		end
		E7 = cell_2[4][cell_2[6]]
		if E7 then
			local N3
			N3 = pcall
			N3(function ()
				cell_2[4][cell_2[6]]:Destroy()
			end)
		end
		cell[4][cell[6]], cell_3[4][cell_3[6]], cell_4[4][cell_4[6]], cell_2[4][cell_2[6]] = nil, nil, {}, nil
	end
end

-- MODULE[1859]  | dump2 match 9%
function Nebula.apply_bxor_1859(cell, cell_2, up3)
	return function (cell_3, M1, N1)
		local l1
		l1 = pcall
		local g2, b1 = l1(function ()
			return cell_3[M1]
		end)
		if not g2 then
			return
		end
		g2 = cell
		l1 = g2[cell_3]
		g2 = not l1
		if g2 then
			l1 = {}
			local cell_4 = cell
			cell_4[cell_3] = l1
			cell_2[4][cell_2[6]] += 1
		end
		local m4, s1 = l1[M1], M1 == "Parent"
		if s1 then
			g2 = up3
			g2[cell_3] = true
		end
		if m4 == nil then
			l1[M1] = {b1}
		elseif b1 ~= N1 then
			m4[1] = b1
		end
		if b1 ~= N1 then
			s1 = nil
			s1 = pcall
			s1(function ()
				cell_3[M1] = N1
			end)
		end
	end
end

-- MODULE[2569]  | dump2 match 50%
function Nebula.apply_bxor_2569(cell)
	return function (E6)
		local cell_2 = cell
		local p1 = cell_2[E6]
		if not p1 then
			return
		end
		for key, value in ipairs(p1) do
			key = nil
			key = pcall
			key(function ()
				value:Disconnect()
			end)
		end
		p1 = cell
		p1[E6] = nil
	end
end

-- MODULE[3066]  | dump2 match 67%
function Nebula.apply_bxor_3066(cell)
	return function ()
		local E5 = cell[4][cell[6]]
		if E5 then
			local s1
			s1 = pcall
			s1(function ()
				cell[4][cell[6]]:Stop()
				cell[4][cell[6]]:Destroy()
			end)
			cell[4][cell[6]] = nil
		end
	end
end

-- MODULE[3278]  | dump2 match 0%
function Nebula.apply_bxor_3278(cell)
	return function (E6, s1)
		local M1 = s1 == nil
		if M1 then
			return
		end
		M1 = nil
		M1 = pcall
		M1(function ()
			local n2 = cell
			local p2 = n2[E6] ~= s1
			if p2 then
				n2 = cell
				n2[E6] = s1
			end
		end)
	end
end

-- MODULE[4699]  | dump2 match 13%
function Nebula.apply_bxor_4699(self, vm_arg2, vm_arg3, vm_arg4, vm_arg5)
	return function (closure_id, upvalues, slot_a, slot_b)
		local invoke = upvalues[1]
		local unbind_from_render_step_holder = upvalues[3]
		return function ()
			local invoke_2 = invoke
			invoke_2()
			pcall(function ()
				local unbind_from_render_step_holder_2 = unbind_from_render_step_holder
				unbind_from_render_step_holder_2:UnbindFromRenderStep("\000NBDropRestore")
			end)
		end
	end
end

-- MODULE[55]  | not in dump2
function Nebula.apply_bxor_55(cell, cell_2)
	return function ()
		local E5, p1 = true
		cell[4][cell[6]] = E5
		local E6 = cell_2[4][cell_2[6]]
		for key, value in pairs(E6) do
			local N1
			N1 = pcall
			N1(function ()
				key[value[1]] = value[2]
			end)
		end
		cell[4][cell[6]] = false
		cell_2[4][cell_2[6]] = setmetatable({}, {__mode = "k"})
	end
end

-- MODULE[7707]  | dump2 match 89%
function Nebula.apply_bxor_7707(name_holder)
	return function ()
		local list = {}
		local view_models = workspace:FindFirstChild("ViewModels")
		if not view_models then
			return list
		end
		local firstPerson = name_holder
		local n1 = firstPerson.Name .. " - "
		local function E6(m4)
			for key, value in ipairs(m4:GetChildren()) do
				if value:IsA("Model") and value.Name:sub(1, #n1) == n1 then
					list[#list + 1] = value
				end
			end
		end
		E6(view_models)
		firstPerson = view_models:FindFirstChild("FirstPerson")
		if firstPerson then
			E6(firstPerson)
		end
		return list
	end
end

-- MODULE[9677]  | dump2 match 100%
function Nebula.apply_bxor_9677(self, E1, E2, E3, E4, E5)
	return function ()
		return function ()
			local players, list, workspace_ref, starter_player, replicated_storage = game:GetService("Players"), {}, workspace, game:GetService("StarterPlayer"), game:GetService("ReplicatedStorage")
			local lighting, sound_service = game:GetService("Lighting"), game:GetService("SoundService")
			move_varargs(list, 0, workspace_ref, players, starter_player, replicated_storage, lighting, sound_service, game:GetService("StarterGui"), game:GetService("ReplicatedFirst"))
			workspace_ref, replicated_storage = pcall(function ()
				return game:GetService("CoreGui")
			end)
			if workspace_ref and replicated_storage then
				list[#list + 1] = replicated_storage
			end
			return list
		end
	end
end

-- MODULE[9843]  | dump2 match 75%
function Nebula.apply_bxor_9843(cell, up2)
	return function (size_holder)
		local p2 = cell
		if size_holder:GetAttribute(p2[1]) == nil then
			return
		end
		p2 = up2
		local size = p2(size_holder)
		if size_holder.Size ~= size then
			p2 = nil
			p2 = pcall
			p2(function ()
				size_holder.Size = size
			end)
		end
		p2 = cell
		for key, value in ipairs(p2) do
			key = nil
			key = pcall
			key(function ()
				size_holder:SetAttribute(value, nil)
			end)
		end
	end
end

-- MODULE[3779]  | dump2 match 0%
function Nebula.apply_by_player(by_player_holder)
	return function ()
		local by_player_holder_2 = by_player_holder
		return by_player_holder_2.byPlayer
	end
end

-- MODULE[1248]  | dump2 match 80%
function Nebula.apply_can_collide(up1)
	return function (E5)
		local s2 = up1
		for key, value in ipairs(s2) do
			local can_collide_holder = E5:FindFirstChild(value)
			if can_collide_holder and can_collide_holder:IsA("BasePart") and can_collide_holder.CanCollide then
				key = nil
				key = pcall
				key(function ()
					can_collide_holder.CanCollide = false
				end)
			end
		end
	end
end

-- MODULE[5760]  | dump2 match 100%
function Nebula.apply_cast_blocking(character_holder, cast_blocking_holder)
	return function (distance)
		local s2 = character_holder
		local E4 = s2.Character
		s2 = E4 and (E4:FindFirstChild("Head") or E4:FindFirstChild("HumanoidRootPart"))
		if not s2 then
			return false
		end
		E4 = s2.Position
		s2 = distance - E4
		distance = s2.Magnitude
		if distance < 0.05 then
			return true
		end
		local cast_blocking_holder_2 = cast_blocking_holder
		local m1 = cast_blocking_holder_2.castBlocking(E4, s2)
		return not m1 or (m1.Position - E4).Magnitude >= distance - 2
	end
end

-- MODULE[16144]  | dump2 match 100%
function Nebula.apply_cast_blocking_16144(character_holder, cast_blocking_holder)
	return function (distance)
		if not distance or typeof(distance) ~= "Instance" then
			return false
		end
		local head = character_holder
		local E1 = head.Character
		if not E1 then
			return false
		end
		head = E1:FindFirstChild("Head") or E1:FindFirstChild("HumanoidRootPart")
		if not head then
			return false
		end
		E1 = head.Position
		head = distance.Position - E1
		distance = head.Magnitude
		if distance < 0.05 then
			return true
		end
		local cast_blocking_holder_2 = cast_blocking_holder
		local m1 = cast_blocking_holder_2.castBlocking(E1, head)
		if not m1 then
			return true
		end
		return (m1.Position - E1).Magnitude >= distance - 2
	end
end

-- MODULE[7137]  | dump2 match 33%
function Nebula.apply_clamp(lerp_holder, lerp_holder_2, up3)
	return function (clamped)
		clamped = math.clamp(clamped, 0, 1)
		local p1, M1 = clamped < 0.5
		if p1 then
			local lerp_holder_3, lerp_holder_2_2 = lerp_holder, lerp_holder_2
			return lerp_holder_3:Lerp(lerp_holder_2_2, clamped * 2)
		end
		local lerp_holder_2_3, M4 = lerp_holder_2
		p1 = up3
		return lerp_holder_2_3:Lerp(p1, (clamped - 0.5) * 2)
	end
end

-- MODULE[8147]  | dump2 match 86%
function Nebula.apply_client_replicated_classes(cell, player_scripts_holder, cell_3)
	return function ()
		local M2 = cell[4][cell[6]]
		if not M2 then
			return
		end
		M2 = nil
		M2 = pcall
		local E8, N1 = M2(function ()
			local player_scripts_holder_2 = player_scripts_holder
			return require(player_scripts_holder_2.PlayerScripts.Modules.ClientReplicatedClasses.ClientFighter.ClientItem)
		end)
		local s1, g1 = E8 and type(N1) == "table"
		if s1 then
			M2 = cell_3[4][cell_3[6]]
			for key, value in pairs(M2) do
				E8 = nil
				E8 = pcall
				E8(function ()
					N1[key] = value
				end)
			end
		end
		cell[4][cell[6]] = false
		cell_3[4][cell_3[6]] = {}
	end
end

-- MODULE[347]  | dump2 match 67%
function Nebula.apply_collide_orig(collide_orig_holder)
	return function ()
		local collide_orig_holder_2 = collide_orig_holder
		for key, value in pairs(collide_orig_holder_2.collideOrig) do
			if key.Parent then
				local M1
				M1 = pcall
				M1(function ()
					key.CanCollide = value
				end)
			end
		end
		table.clear(collide_orig_holder.collideOrig)
	end
end

-- MODULE[236]  | dump2 match 100%
function Nebula.apply_collide_orig_236(collide_orig_holder)
	return function (can_collide_holder)
		local canCollide = can_collide_holder.CanCollide
		if canCollide then
			local m3 = collide_orig_holder
			local s1 = m3.collideOrig[can_collide_holder] == nil
			if s1 then
				m3 = collide_orig_holder
				m3.collideOrig[can_collide_holder] = true
			end
			can_collide_holder.CanCollide = false
		end
	end
end

-- MODULE[16082]  | dump2 match 100%
function Nebula.apply_color3(cell)
	return function (n4)
		local m2 = cell
		local s1 = m2[n4]
		if s1 then
			return s1
		end
		s1 = {Material = n4.Material, Color = n4.Color, Reflectance = n4.Reflectance, LTM = n4.LocalTransparencyModifier, kids = {}}
		if n4:IsA("MeshPart") then
			s1.TextureID = n4.TextureID
		end
		for key, value in ipairs(n4:GetChildren()) do
			if value:IsA("Decal") and value.Name == "ShirtTexture" then
				s1.kids[value] = {"Color3", value.Color3, "tint"}
			elseif value:IsA("SurfaceAppearance") then
				s1.kids[value] = {"Parent", n4, "surface"}
			end
		end
		m2 = cell
		m2[n4] = s1
		return s1
	end
end

-- MODULE[9363]  | dump2 match 100%
function Nebula.apply_colour(up1, up2, up3)
	return function (n6, p1, M1, parent)
		local g1, l1, b1, w1 = n6[p1], not M1
		if l1 then
			b1 = l1
		else
			local w2 = up1
			b1 = w2(M1) > 25
		end
		if b1 then
			if g1 then
				g1.Parent = nil
			end
			return
		end
		l1 = not g1
		if l1 then
			b1 = up2
			g1 = b1()
			n6[p1] = g1
		end
		p1 = up1
		n6 = p1(M1) * 2
		g1.Size = Vector3.new(n6, n6, n6)
		g1.Material, g1.Color, g1.Transparency = parent.mat, parent.colour, parent.alpha
		g1.CFrame = M1.CFrame
		p1 = up3
		l1 = g1.Parent ~= p1
		if l1 then
			parent = up3
			g1.Parent = parent
		end
	end
end

-- MODULE[8364]  | dump2 match 100%
function Nebula.apply_crystal(cell, up2)
	return function (n6)
		local s2, p1 = cell
		local p2 = up2
		local m1, crystal = s2[p2("XCham" .. n6 .. "Preset", "Crystal")]
		if m1 then
			crystal = m1
		else
			s2 = cell
			crystal = s2.Crystal
		end
		return crystal
	end
end

-- MODULE[13533]  | dump2 match 100%
function Nebula.apply_current_camera(self, n1, n2, n3, n4, n5)
	return function ()
		return function ()
			return workspace.CurrentCamera
		end
	end
end

-- MODULE[13539]  | dump2 match 48%
function Nebula.apply_custom(cell, unbind_from_render_step_holder, cell_3, cell_4, cell_5, character_holder)
	return function ()
		local l2 = cell[4][cell[6]]
		if not l2 then
			return
		end
		cell[4][cell[6]] = false
		l2 = nil
		l2 = pcall
		l2(function ()
			local unbind_from_render_step_holder_2 = unbind_from_render_step_holder
			unbind_from_render_step_holder_2:UnbindFromRenderStep("\000NBRageCamera")
		end)
		pcall(function ()
			local n4 = cell_3[4][cell_3[6]].CameraType == Enum.CameraType.Scriptable
			if n4 then
				cell_3[4][cell_3[6]].CameraType = cell_4[4][cell_4[6]] or Enum.CameraType.Custom
				local n5 = cell_5[4][cell_5[6]]
				if n5 then
					cell_3[4][cell_3[6]].CFrame = cell_5[4][cell_5[6]]
				end
				n5 = not cell_3[4][cell_3[6]].CameraSubject
				if n5 then
					local n7 = character_holder
					local character = n7.Character
					n7 = character and (character:FindFirstChildOfClass("Humanoid"))
					if n7 then
						cell_3[4][cell_3[6]].CameraSubject = n7
					end
				end
			end
		end)
		cell_4[4][cell_4[6]], cell_5[4][cell_5[6]] = nil, nil
	end
end

-- MODULE[2130]  | dump2 match 91%
function Nebula.apply_custom_2130(cell, unbind_from_render_step_holder, cell_3, cell_4, invoke, mouse_behavior_holder)
	return function ()
		local l2 = not cell[4][cell[6]]
		if l2 then
			return
		end
		cell[4][cell[6]] = false
		pcall(function ()
			local unbind_from_render_step_holder_2 = unbind_from_render_step_holder
			unbind_from_render_step_holder_2:UnbindFromRenderStep("\000NBCounterCam")
		end)
		pcall(function ()
			local n3 = cell_3[4][cell_3[6]].CameraType == Enum.CameraType.Scriptable
			if n3 then
				cell_3[4][cell_3[6]].CameraType = cell_4[4][cell_4[6]] or Enum.CameraType.Custom
				local n5 = invoke
				local E5 = n5()
				n5 = E5 and (E5:FindFirstChildOfClass("Humanoid"))
				if n5 then
					cell_3[4][cell_3[6]].CameraSubject = n5
				end
			end
		end)
		pcall(function ()
			local mouse_behavior_holder_2 = mouse_behavior_holder
			mouse_behavior_holder_2.MouseBehavior = Enum.MouseBehavior.Default
		end)
		cell_4[4][cell_4[6]] = nil
	end
end

-- MODULE[6865]  | dump2 match 100%
function Nebula.apply_destroyed(cell, destroyed_holder, up3, up4, up5, up6, up7)
	return function (n4)
		local l2, destroyed = cell[4][cell[6]]
		if l2 then
			destroyed = l2
		else
			local destroyed_holder_2 = destroyed_holder
			destroyed = destroyed_holder_2.destroyed
		end
		if destroyed then
			return
		end
		destroyed = up3
		l2 = destroyed[n4]
		local E6, m1 = not l2
		if E6 then
			m1 = E6
		else
			destroyed = up4
			m1 = not destroyed(l2)
		end
		if m1 then
			return
		end
		E6 = up5
		destroyed = E6(l2)
		E6 = up6
		local m4, s2 = E6(l2, destroyed, 0)
		E6 = up7
		pcall(E6, n4, l2, destroyed, m4, s2)
	end
end

-- MODULE[1]  | not in dump2
function Nebula.apply_display(cell, cell_2, up3, display_name_holder, display_holder, up6, cell_7, up8, cell_9)
	return function ()
		local a1, a2
		a2 = cell[4][cell[6]] ~= nil
		local o2 = a2 or cell_2[4][cell_2[6]] ~= nil
		cell[4][cell[6]], cell_2[4][cell_2[6]] = nil, nil
		a2 = up3
		a2()
		pcall(function ()
			local display_name_holder_2, E8 = display_name_holder
			local display_holder_2 = display_holder
			display_name_holder_2.DisplayName = display_holder_2.display
		end)
		a2 = up6
		a2(nil)
		a2 = cell_7[4][cell_7[6]]
		if a2 then
			pcall(up8, cell_7[4][cell_7[6]])
		end
		local n5 = o2 and "back to your own" or "off"
		cell_9[4][cell_9[6]] = n5
	end
end

-- MODULE[13421]  | dump2 match 50%
function Nebula.apply_dummies(up1, get_players_holder, up3)
	return function ()
		table.clear(up1)
		local ipairs_ref, M1 = ipairs
		local dummies = get_players_holder
		local packed = table.pack(dummies:GetPlayers())
		for key, value in ipairs_ref(unpack_n(packed)) do
			key = value.Character
			if key then
				dummies = up1
				dummies[value.Character] = true
			end
		end
		local ipairs_ref_2, N1 = ipairs
		packed = up3
		dummies = packed.dummies or {}
		for key_2, value_2 in ipairs_ref_2(dummies) do
			packed = value_2.model
			if packed then
				ipairs_ref = up1
				ipairs_ref[value_2.model] = true
			end
		end
	end
end

-- MODULE[1109]  | dump2 match 80%
function Nebula.apply_fallen_parts_destroy_height(up1)
	return function (E6)
		local y, M1 = E6.Y
		M1 = workspace
		local N1 = M1.FallenPartsDestroyHeight + 40
		if y < N1 then
			return false
		end
		N1 = up1
		local n2 = N1()
		if n2.count == 0 then
			return true
		end
		M1, N1 = pcall(function ()
			local workspace_ref, cframe, vec3, params = workspace, CFrame.new(E6 + Vector3.new(0, 0.5, 0)), Vector3.new(4, 7, 4), n2.params
			return workspace_ref:GetPartBoundsInBox(cframe, vec3, params)
		end)
		return M1 and #N1 == 0
	end
end

-- MODULE[6449]  | dump2 match 100%
function Nebula.apply_fighter(up1, fighter_holder)
	return function (n7)
		local s2, p1 = up1
		local E1 = fighter_holder
		local fighter, M1 = E1.fighter
		if fighter then
			E1 = fighter_holder
			M1 = E1.fighter()
		else
			M1 = fighter
		end
		return s2(M1, n7)
	end
end

-- MODULE[15884]  | dump2 match 100%
function Nebula.apply_fighter_15884(fighter_holder, up2)
	return function (n4)
		local s2 = fighter_holder
		local fighter, M1 = s2.fighter
		if fighter then
			s2 = fighter_holder
			M1 = s2.fighter()
		else
			M1 = fighter
		end
		fighter = M1 and n4
		if fighter then
			s2 = up2
			return s2(M1, n4)
		end
		return false
	end
end

-- MODULE[46]  | not in dump2
function Nebula.apply_fighter_controller(fighter_controller_holder)
	return function ()
		local s2 = fighter_controller_holder
		local fighterController
		fighterController = s2.fighterController
		s2 = fighterController()
		local n1 = s2 and rawget(s2, "LocalFighter")
		if type(n1) ~= "table" then
			return nil
		end
		local E5 = false
		pcall(function ()
			E5 = type(n1.Input) == "function"
		end)
		fighterController = E5 and n1 or nil
		return fighterController
	end
end

-- MODULE[42]  | not in dump2
function Nebula.apply_file_fn(file_fn_holder, up2)
	return function (n6)
		local file_fn_holder_2 = file_fn_holder
		local E3 = file_fn_holder_2.fileFn("writefile")
		if E3 then
			pcall(E3, up2, n6 and tostring(n6) or "")
		end
	end
end

-- MODULE[7238]  | dump2 match 100%
function Nebula.apply_filter_descendants_instances(cell, cell_2, character_holder, up4)
	return function (n5, character, N1, g1)
		local l2 = cell
		local b1 = l2[n5]
		if b1 and g1 - b1.at < 0.25 then
			return b1.v
		end
		local position, filter_descendants_instances, o1 = cell_2[4][cell_2[6]].CFrame.Position, {character, cell_2[4][cell_2[6]]}
		l2 = character_holder
		character = l2.Character
		if character then
			b1 = nil
			b1, filter_descendants_instances[#filter_descendants_instances + 1] = character_holder, character_holder.Character
		end
		l2 = up4
		l2.FilterDescendantsInstances = filter_descendants_instances
		filter_descendants_instances, l2, b1 = up4, workspace:Raycast(position, N1.Position - position, up4) == nil, cell
		b1[n5] = {at = g1, v = l2}
		return l2
	end
end

-- MODULE[13179]  | dump2 match 100%
function Nebula.apply_filter_descendants_instances_13179(instance_holder, cell, up3, cell_4)
	return function (n5)
		local rayResult = instance_holder
		local character = rayResult.Character
		if not character then
			return false
		end
		local position, g1 = character ~= cell[4][cell[6]]
		if position then
			cell[4][cell[6]] = character
			rayResult = up3
			rayResult.FilterDescendantsInstances = {character}
		end
		position = cell_4[4][cell_4[6]].CFrame.Position
		character, rayResult = up3, workspace:Raycast(position, n5.Position - position, up3)
		return not rayResult or rayResult.Instance and rayResult.Instance:IsDescendantOf(n5.Parent)
	end
end

-- MODULE[15465]  | dump2 match 100%
function Nebula.apply_filter_descendants_instances_15465(filter_descendants_instances_holder)
	return function (n5, m1, s1)
		local p2 = filter_descendants_instances_holder
		p2.FilterDescendantsInstances = {s1}
		p2 = n5.Position - m1
		if p2.Magnitude < 0.05 then
			return true
		end
		s1 = filter_descendants_instances_holder
		local raycast = workspace:Raycast(m1, p2, s1)
		if not raycast then
			return true
		end
		return raycast.Instance:IsDescendantOf(n5.Parent) or raycast.Instance == n5
	end
end

-- MODULE[13112]  | dump2 match 75%
function Nebula.apply_find(fighter_holder)
	return function ()
		local list, p1 = {}
		p1 = pcall
		p1(function ()
			local n2 = fighter_holder
			local fighter, p2 = n2.fighter
			if fighter then
				n2 = fighter_holder
				p2 = n2.fighter()
			else
				p2 = fighter
			end
			if not p2 then
				return
			end
			n2 = rawget(p2, "Items")
			if type(n2) == "table" then
				for key, value in pairs(n2) do
					list[#list + 1] = value
				end
			end
			n2 = rawget(p2, "EquippedItem")
			if n2 and not table.find(list, n2) then
				list[#list + 1] = n2
			end
		end)
		return list
	end
end

-- MODULE[11796]  | dump2 match 38%
function Nebula.apply_floor_material(character_holder, cell)
	return function ()
		local n6 = character_holder
		local character = n6.Character
		n6 = character and (character:FindFirstChildOfClass("Humanoid"))
		character = n6 and n6.FloorMaterial ~= Enum.Material.Air
		if character then
			local n7 = 0
			cell[4][cell[6]] = n7
		end
	end
end

-- MODULE[6062]  | dump2 match 100%
function Nebula.apply_folders(folders_holder, up2, up3)
	return function (n4, p1)
		local M2 = folders_holder
		M2(false)
		M2 = up2
		if #M2.folders == 0 then
			return nil
		end
		M2 = up3
		return workspace:Raycast(n4, p1, M2)
	end
end

-- MODULE[13621]  | dump2 match 0%
function Nebula.apply_folders_13621(folders_holder)
	return function ()
		local folders_holder_2 = folders_holder
		return #folders_holder_2.folders
	end
end

-- MODULE[1677]  | dump2 match 100%
function Nebula.apply_from_hsv(cell)
	return function (n7, m1)
		for index = 1, 12, 1 do
			local p1, cell_2 = (index - 1) / 11, cell
			cell_2[index] = ColorSequenceKeypoint.new(p1, Color3.fromHSV((p1 * m1 + n7) % 1, 1, 1))
		end
		m1 = cell
		return ColorSequence.new(m1)
	end
end

-- MODULE[28]  | not in dump2
function Nebula.apply_function(self, n1, n2, n3)
	return function (n4)
		return function (n5, n6, E1, m1)
			if type(n6) == "function" then
				pcall(n6, E1, m1)
			end
		end
	end
end

-- MODULE[47]  | not in dump2
function Nebula.apply_fx(theme_holder, cell, get_setting, up4)
	return function (base_holder, M1)
		local mode = base_holder.mode
		if mode == "Static" then
			return base_holder.base
		end
		local g1 = mode == "Accent"
		if g1 then
			local theme_holder_2 = theme_holder
			return theme_holder_2.Theme.Accent
		end
		g1 = base_holder.sync and cell[4][cell[6]] or nil
		g1 = if not g1 then base_holder.sync and M1 or M1 - base_holder.born else g1
		local get_setting_2, E6, hsv, l3, b1 = get_setting, g1 * base_holder.speed * math.clamp(get_setting("FXGlobalSpeed", 1), 0.1, 4), base_holder.base:ToHSV()
		local s1, w1, a1 = l3 < 0.1 and 1 or l3, b1 < 0.2 and 1 or b1, mode == "Rainbow"
		if a1 then
			return Color3.fromHSV((hsv + E6 * 0.25) % 1, s1, w1)
		else
			M1 = mode == "Pulse"
			if M1 then
				g1 = up4
				return g1(base_holder.base, base_holder.colourB, (math.sin(E6 * 3.141592653589793) + 1) * 0.5)
			elseif mode == "Breathe" then
				b1 = 0.3 + 0.7 * (math.sin(E6 * 3.141592653589793) + 1) * 0.5
				return Color3.fromHSV(hsv, l3, math.clamp(w1 * b1, 0, 1))
			elseif mode == "Strobe" then
				return math.floor(E6) % 2 == 0 and base_holder.base or base_holder.colourB
			elseif mode == "Wave" then
				return Color3.fromHSV((hsv + 0.09 * math.sin(E6 * 3.141592653589793)) % 1, s1, w1)
			elseif mode == "Random" then
				local floored = math.floor(E6)
				if floored ~= base_holder.randStep then
					base_holder.randStep = floored
					base_holder.randHue = math.random()
				end
				return Color3.fromHSV(base_holder.randHue or hsv, s1, w1)
			end
		end
		return base_holder.base
	end
end

-- MODULE[22]  | not in dump2
function Nebula.apply_fx_22(spotify_now_holder, fx_synced_holder)
	return function ()
		local n5 = spotify_now_holder
		if not n5("FXBeatSync", false) then
			return "off"
		end
		n5 = fx_synced_holder
		if not n5.spotifyNow then
			return "no Spotify data yet"
		end
		n5 = fx_synced_holder
		if not n5.spotifyNow.playing then
			return "paused"
		end
		n5 = fx_synced_holder
		local E3 = n5.beatState
		n5 = ("%.1f bpm (%s)"):format(E3.bpm or 0, E3.source)
		n5 = if E3.source ~= "deezer" and E3.lookup and E3.lookup ~= "idle" then n5 .. " [" .. E3.lookup .. "]" else n5
		E3 = fx_synced_holder
		local fxAnimated, fx_synced_holder_2 = E3.fxAnimated or 0, fx_synced_holder
		E3 = fx_synced_holder_2.fxSynced or 0
		if fxAnimated == 0 then
			return n5 .. " - no colour is animated"
		elseif E3 == 0 then
			return n5 .. (" - %d animated, none on the shared beat"):format(fxAnimated)
		end
		return n5 .. (" - driving %d colour%s"):format(E3, E3 == 1 and "" or "s")
	end
end

-- MODULE[83]  | not in dump2
function Nebula.apply_fx_beat(get_setting, tapped_bpm_holder, cell, up4, get_setting_5, up6)
	return function ()
		local n8 = get_setting
		if not n8("FXBeatSync", false) then
			return nil
		end
		n8 = tapped_bpm_holder
		local duration_holder = n8.spotifyNow
		if not (duration_holder and duration_holder.playing and duration_holder.duration > 0) then
			return nil
		end
		n8 = get_setting
		local fx_beat_auto = n8("FXBeatAuto", true)
		if fx_beat_auto then
			cell[4][cell[6]](duration_holder.id, duration_holder.artist or "", duration_holder.title, duration_holder.duration)
		end
		fx_beat_auto = up4
		local clamped, text = fx_beat_auto[duration_holder.id], "deezer"
		local l2, b1 = not clamped
		if l2 then
			n8 = nil
			n8, clamped = get_setting_5, math.clamp(get_setting_5("FXBeatBPM", 120), 40, 220)
			fx_beat_auto = tapped_bpm_holder
			local tappedBPM, w1 = fx_beat_auto.tappedBPM
			if tappedBPM then
				local a1
				a1, w1 = tapped_bpm_holder, math.abs(clamped - tapped_bpm_holder.tappedBPM) < 0.5
			else
				w1 = tappedBPM
			end
			text = w1 and "tapped" or "manual"
		end
		n8 = tapped_bpm_holder
		n8.beatState.bpm = clamped
		fx_beat_auto = tapped_bpm_holder
		fx_beat_auto.beatState.source = text
		fx_beat_auto = tapped_bpm_holder
		fx_beat_auto.beatState.track = duration_holder.title
		fx_beat_auto = up6
		n8, l2 = get_setting_5, (fx_beat_auto(duration_holder) - get_setting_5("FXBeatOffset", 0)) / 60000
		return l2 * clamped
	end
end

-- MODULE[5004]  | dump2 match 91%
function Nebula.apply_fx_blur(size_holder, up2, up3, up4, cell, cell_6, up7, get_setting)
	return function (n5)
		local b2 = size_holder
		local destroyed, lookVector = b2.destroyed
		if destroyed then
			lookVector = destroyed
		else
			b2 = up2
			lookVector = not b2("FxBlur", false)
		end
		if lookVector then
			destroyed = up3
			b2 = destroyed["\000NBFxBlur"]
			if b2 then
				local m5 = up4
				m5("\000NBFxBlur")
			end
			cell_6[4][cell_6[6]] = cell[4][cell[6]].CFrame.LookVector
			return
		end
		destroyed = up7
		b2, lookVector = destroyed("BlurEffect", "\000NBFxBlur", cell[4][cell[6]]), cell[4][cell[6]].CFrame.LookVector
		destroyed = math.acos(math.clamp(lookVector:Dot(cell_6[4][cell_6[6]]), -1, 1)) / math.max(n5, 0.004166666666666667)
		cell_6[4][cell_6[6]] = lookVector
		local get_setting_2, get_setting_3, clamped = get_setting, get_setting, math.clamp(destroyed * get_setting("FxBlurS", 1) * 2, 0, get_setting("FxBlurI", 12))
		b2.Size = b2.Size + (clamped - b2.Size) * math.clamp(n5 * 12, 0, 1)
	end
end

-- MODULE[10426]  | dump2 match 100%
function Nebula.apply_fx_hosts(cell, cell_2, cell_3, up4, up5, up6)
	return function (n5, g1, l1)
		local b2, w1, list, o1, o2 = cell[4][cell[6]].fxHosts[n5] or {}, l1 and g1.fx or nil, {}
		if w1 then
			l1 = ipairs
			for key, value in l1(b2) do
				key = value.Parent
				if key then
					list[value] = true
					local E3 = cell_2
					local T1 = E3[value]
					E3 = not T1 or T1.kind ~= w1 or T1.preset ~= g1 or not T1.emitter.Parent
					if E3 then
						local z1 = cell_3
						z1(value)
						T1 = {}
						z1 = up4
						T1.emitter = z1(w1, g1, value)
						T1.kind = w1
						T1.preset = g1
						z1 = cell_2
						z1[value] = T1
					end
					E3 = up5
					local enabled = E3(value)
					if T1.emitter.Enabled ~= enabled then
						T1.emitter.Enabled = enabled
					end
				end
			end
		end
		l1, w1 = pairs, cell_2
		for key_2 in l1(w1) do
			g1 = up6
			b2 = g1[key_2] == n5 and not list[key_2]
			if b2 then
				local cell_3_2 = cell_3
				cell_3_2(key_2)
			end
		end
	end
end

-- MODULE[12829]  | dump2 match 100%
function Nebula.apply_global_wind(cell, cell_2, cell_3, cell_4, up5)
	return function ()
		local E6, g1, g2 = cell[4][cell[6]]
		if E6 then
			local g3 = cell_2[4][cell_2[6]]
			if g3 then
				pcall(function ()
					cell[4][cell[6]]:Destroy()
				end)
			else
				local g4 = cell_3[4][cell_3[6]]
				if g4 then
					local l1
					l1 = pcall
					l1(function ()
						cell[4][cell[6]].Cover, cell[4][cell[6]].Density = cell_3[4][cell_3[6]].Cover, cell_3[4][cell_3[6]].Density
						cell[4][cell[6]].Color, cell[4][cell[6]].Enabled = cell_3[4][cell_3[6]].Color, cell_3[4][cell_3[6]].Enabled
					end)
				end
			end
		end
		E6 = cell_4[4][cell_4[6]]
		if E6 then
			local g7
			g7 = pcall
			g7(function ()
				workspace.GlobalWind = cell_4[4][cell_4[6]]
			end)
		end
		cell[4][cell[6]], cell_2[4][cell_2[6]], cell_3[4][cell_3[6]], cell_4[4][cell_4[6]] = nil, false, nil, nil
		table.clear(up5)
	end
end

-- MODULE[8128]  | dump2 match 100%
function Nebula.apply_glow_alpha(glow_alpha_holder, up2, up3, up4)
	return function (n5, M1, N1, g1, l1, b1, w1, a1, outline, T1)
		local z1 = N1 - M1
		local magnitude = z1.Magnitude
		if magnitude < 0.01 then
			return
		end
		local Z1, u1, W1, glow = z1 / magnitude, w1 / 2
		if outline then
			z1 = glow_alpha_holder
			glow = z1.glow
		else
			glow = outline
		end
		if glow then
			outline = nil
			if a1 then
				outline = a1
			else
				z1 = up2
				outline = z1((g1 + l1) / 2)
			end
			magnitude = glow_alpha_holder
			local C3, glow_alpha_holder_2 = w1 + magnitude.glowSize, glow_alpha_holder
			local A1, P1 = w1 + glow_alpha_holder_2.glowSize * 0.5, up3
			P1(n5, M1 - Z1 * C3 / 2, N1 + Z1 * C3 / 2, outline, C3, 0, glow_alpha_holder.glowAlpha * 0.5)
			C3 = up3
			C3(n5, M1 - Z1 * A1 / 2, N1 + Z1 * A1 / 2, outline, A1, 0, glow_alpha_holder.glowAlpha)
		end
		glow = glow_alpha_holder
		outline = glow.outline
		if outline then
			local E2, C4 = up3
			E2(n5, M1 - Z1 * (u1 + 1), N1 + Z1 * (u1 + 1), up4, w1 + 2, 1, T1)
		end
		M1 -= Z1 * u1
		N1 += Z1 * u1
		if a1 then
			outline = up3
			outline(n5, M1, N1, a1, w1, 2, T1)
			return
		end
		magnitude = (N1 - M1) / b1
		for index = 1, b1, 1 do
			glow, z1 = M1 + magnitude * (index - 1), up3
			z1(n5, glow, glow + magnitude, up2(g1 + (l1 - g1) * (index - 0.5) / b1), w1, 2, T1)
		end
	end
end

-- MODULE[3230]  | dump2 match 100%
function Nebula.apply_huge(up1, up2, cell)
	return function (n4, p1)
		local math_ref, ipairs_ref, g1 = math, ipairs, up1
		local huge, l1 = math_ref.huge
		for key, value in ipairs_ref(g1) do
			math_ref = up2
			key = math_ref.findTargetPart(n4, value)
			if key then
				local world_to_viewport_point, m1 = cell[4][cell[6]]:WorldToViewportPoint(key.Position)
				if m1 then
					value = (Vector2.new(world_to_viewport_point.X, world_to_viewport_point.Y) - p1).Magnitude
					if value < huge then
						huge, l1 = value, key
					end
				end
			end
		end
		return l1
	end
end

-- MODULE[881]  | dump2 match 100%
function Nebula.apply_huge_881(up1, cell)
	return function (n4, s1)
		local ipairs_ref, M1, math_huge, g1 = ipairs, {"Head", "Body"}, math.huge
		for key, value in ipairs_ref(M1) do
			key = up1
			local E1 = key.findTargetPart(n4, value)
			value = E1 and typeof(E1) == "Instance"
			if value then
				local world_to_viewport_point, p3 = cell[4][cell[6]]:WorldToViewportPoint(E1.Position)
				if p3 then
					key = (Vector2.new(world_to_viewport_point.X, world_to_viewport_point.Y) - s1).Magnitude
					if key < math_huge then
						math_huge, g1 = key, E1
					end
				end
			end
		end
		return g1, math_huge
	end
end

-- MODULE[69]  | not in dump2
function Nebula.apply_humanoid_state(cell, cell_2, up3, up4)
	return function ()
		local E7 = cell[4][cell[6]]
		if E7 then
			pcall(function ()
				cell[4][cell[6]]:Destroy()
			end)
			cell[4][cell[6]] = nil
		end
		E7 = cell_2[4][cell_2[6]]
		if E7 then
			local N1
			N1 = pcall
			N1(function ()
				cell_2[4][cell_2[6]]:Destroy()
			end)
			cell_2[4][cell_2[6]] = nil
		end
		E7 = up3
		local m4 = E7()
		if not m4 then
			return
		end
		local first_child_of_class = m4:FindFirstChildOfClass("Humanoid")
		if first_child_of_class then
			first_child_of_class.PlatformStand = false
			pcall(function ()
				first_child_of_class:ChangeState(Enum.HumanoidStateType.GettingUp)
			end)
		end
		E7 = up4
		local m6 = E7()
		if m6 then
			E7 = nil
			E7 = pcall
			E7(function ()
				m6.AssemblyLinearVelocity = Vector3.zero
				m6.AssemblyAngularVelocity = Vector3.zero
			end)
		end
	end
end

-- MODULE[14866]  | dump2 match 100%
function Nebula.apply_hx(get_setting)
	return function ()
		local get_setting_2 = get_setting
		return get_setting_2("HxNoSpread", false)
	end
end

-- MODULE[9680]  | dump2 match 67%
function Nebula.apply_identity(identity_holder)
	return function (E6, s1)
		local M2 = identity_holder
		local identity, g1 = M2.Identity
		if identity then
			M2 = identity_holder
			g1 = M2.Identity.get
		else
			g1 = identity
		end
		M2 = nil
		if g1 then
			identity = identity_holder
			M2 = identity.Identity.get()
		else
			M2 = g1
		end
		identity, g1 = M2 or nil, identity_holder
		local identity2, set = g1.Identity
		if identity2 then
			M2 = identity_holder
			set = M2.Identity.set
		else
			set = identity2
		end
		if set then
			pcall(identity_holder.Identity.set, 2)
		end
		g1 = nil
		g1 = pcall
		g1(function ()
			E6:EquipItem(s1)
		end)
		identity2 = identity_holder
		g1, set = identity2.Identity
		if g1 then
			M2 = identity_holder
			set = M2.Identity.set
		else
			set = g1
		end
		M2 = set and identity
		if M2 then
			pcall(identity_holder.Identity.set, identity)
		end
	end
end

-- MODULE[3145]  | dump2 match 67%
function Nebula.apply_identity_3145(identity_holder)
	return function (E5, s1)
		local M2 = identity_holder
		local identity2, g1 = M2.Identity
		if identity2 then
			M2 = identity_holder
			g1 = M2.Identity.get
		else
			g1 = identity2
		end
		identity2 = nil
		if g1 then
			M2 = identity_holder
			identity2 = M2.Identity.get()
		else
			identity2 = g1
		end
		M2, g1 = identity2 or nil, identity_holder
		identity2 = g1.Identity
		g1 = nil
		if identity2 then
			local identity_holder_2 = identity_holder
			g1 = identity_holder_2.Identity.set
		else
			g1 = identity2
		end
		if g1 then
			pcall(identity_holder.Identity.set, 2)
		end
		g1 = nil
		g1 = pcall
		g1(function ()
			E5:Input(s1)
		end)
		identity2 = identity_holder
		local identity, set = identity2.Identity
		if identity then
			identity2 = identity_holder
			set = identity2.Identity.set
		else
			set = identity
		end
		identity2 = set and M2
		if identity2 then
			pcall(identity_holder.Identity.set, M2)
		end
	end
end

-- MODULE[9921]  | dump2 match 100%
function Nebula.apply_indicator_target(silent_holder)
	return function ()
		local silent_holder_2 = silent_holder
		local currentTarget = silent_holder_2.SILENT.currentTarget
		if currentTarget then
			return currentTarget
		end
		currentTarget = silent_holder
		return currentTarget.SILENT.indicatorTarget
	end
end

-- MODULE[313]  | dump2 match 11%
function Nebula.apply_is_dummy(self, n1, n2, n3)
	return function ()
		return function (n4)
			return type(n4) == "table" and n4.IsDummy == true
		end
	end
end

-- MODULE[11526]  | dump2 match 67%
function Nebula.apply_is_local_player(self, E1, E2, E3)
	return function (E4)
		return function (E5)
			local s1 = false
			pcall(function ()
				s1 = E5.ClientFighter.IsLocalPlayer == true
			end)
			return s1
		end
	end
end

-- MODULE[113]  | not in dump2
function Nebula.apply_is_mobile(cell, up2, up3)
	return function (n6)
		local p2 = cell
		if p2.isMobile() then
			return false
		end
		p2 = up2
		local key_holder = p2[n6]
		if type(key_holder) ~= "table" or not key_holder.Key then
			return false
		end
		p2 = up3
		return not p2[tostring(key_holder.Key)]
	end
end

-- MODULE[10394]  | dump2 match 67%
function Nebula.apply_items(self, E1, E2, E3, E4)
	return function (E5, E6)
		return function (E7, m1)
			local p1 = not E7
			if p1 then
				return nil
			end
			local items, M1
			M1 = pcall
			M1(function ()
				items = E7.Items
			end)
			M1 = type(items) == "table" and items[m1] or nil
			return M1
		end
	end
end

-- MODULE[63]  | not in dump2
function Nebula.apply_jump(cell, is_mobile_holder, invoke, up4)
	return function ()
		local vector3_zero, M1 = Vector3.zero
		local look_vector_holder, N1 = cell[4][cell[6]].CFrame
		local E2 = is_mobile_holder
		local m1, N2 = E2.isMobile(), vector3_zero
		if m1 then
			E2 = invoke
			local moveDirection = E2()
			local humanoid
			if moveDirection then
				local invoke_2 = invoke
				humanoid = invoke_2():FindFirstChildOfClass("Humanoid")
			else
				humanoid = moveDirection
			end
			if humanoid then
				moveDirection = humanoid.MoveDirection
				if moveDirection.Magnitude > 0.05 then
					local vec3, vec3_2 = Vector3.new(look_vector_holder.LookVector.X, 0, look_vector_holder.LookVector.Z), Vector3.new(look_vector_holder.RightVector.X, 0, look_vector_holder.RightVector.Z)
					local b1, w1 = vec3.Magnitude > 0 and moveDirection:Dot(vec3.Unit) or 0, vec3_2.Magnitude > 0 and moveDirection:Dot(vec3_2.Unit) or 0
					vector3_zero = N2 + (look_vector_holder.LookVector * b1 + look_vector_holder.RightVector * w1)
				else
					vector3_zero = N2
				end
				vector3_zero = if humanoid.Jump then vector3_zero + Vector3.yAxis else vector3_zero
			else
				vector3_zero = N2
			end
			if vector3_zero.Magnitude > 0 then
				return vector3_zero.Unit
			end
			return Vector3.zero
		end
		m1 = up4
		vector3_zero = if m1:IsKeyDown(Enum.KeyCode.W) then N2 + look_vector_holder.LookVector else N2
		m1 = up4
		vector3_zero = if m1:IsKeyDown(Enum.KeyCode.S) then vector3_zero - look_vector_holder.LookVector else vector3_zero
		N2 = up4
		vector3_zero = if N2:IsKeyDown(Enum.KeyCode.A) then vector3_zero - look_vector_holder.RightVector else vector3_zero
		m1 = up4
		vector3_zero = if m1:IsKeyDown(Enum.KeyCode.D) then vector3_zero + look_vector_holder.RightVector else vector3_zero
		N2 = up4
		vector3_zero = if N2:IsKeyDown(Enum.KeyCode.Space) then vector3_zero + Vector3.yAxis else vector3_zero
		N2 = up4
		vector3_zero = if N2:IsKeyDown(Enum.KeyCode.LeftControl) then vector3_zero - Vector3.yAxis else vector3_zero
		if vector3_zero.Magnitude > 0 then
			return vector3_zero.Unit
		end
		return Vector3.zero
	end
end

-- MODULE[12579]  | dump2 match 67%
function Nebula.apply_kids(cell, up2, up3, cell_4)
	return function (E6)
		local g2 = cell
		g2(E6)
		g2 = up2
		g2(E6)
		g2 = up3
		local texture_id_holder = g2[E6]
		if not texture_id_holder then
			return
		end
		g2 = up3
		g2[E6] = nil
		local s1, p1 = true
		cell_4[4][cell_4[6]] = s1
		p1 = pcall
		p1(function ()
			E6.Material = texture_id_holder.Material
			E6.Color = texture_id_holder.Color
			E6.Reflectance = texture_id_holder.Reflectance
			E6.LocalTransparencyModifier = texture_id_holder.LTM
			if texture_id_holder.TextureID ~= nil then
				E6.TextureID = texture_id_holder.TextureID
			end
		end)
		for key, value in pairs(texture_id_holder.kids) do
			p1 = nil
			p1 = pcall
			p1(function ()
				key[value[1]] = value[2]
			end)
		end
		cell_4[4][cell_4[6]] = false
	end
end

-- MODULE[2860]  | dump2 match 100%
function Nebula.apply_kills(up1, equipped_name_holder)
	return function (character, s1)
		local text_value = tostring(character or "")
		if text_value == "" then
			return ""
		end
		local M1, text, text_2, text_3, b1 = s1 and tostring(s1.Name) or "nobody", "-", "-", "-"
		if s1 then
			character = s1.Character
			local equippedName = character and (character:FindFirstChildOfClass("Humanoid"))
			text = if equippedName then tostring(math.floor(equippedName.Health + 0.5)) else text
			local w1, a1 = character and (character:FindFirstChild("HumanoidRootPart"))
			equippedName = up1
			local character2, humanoidRootPart = equippedName.Character
			if character2 then
				equippedName = up1
				humanoidRootPart = equippedName.Character:FindFirstChild("HumanoidRootPart")
			else
				humanoidRootPart = character2
			end
			text_2 = if w1 and humanoidRootPart then tostring(math.floor((w1.Position - humanoidRootPart.Position).Magnitude)) else text_2
			character2 = equipped_name_holder
			equippedName = character2.equippedName
			if equippedName then
				w1, humanoidRootPart, character2 = equipped_name_holder, pcall(equipped_name_holder.equippedName, s1)
				text_3 = if humanoidRootPart and character2 and character2 ~= "" then tostring(character2) else text_3
			end
		end
		s1, character = tostring, equipped_name_holder
		local stats, kills = character.stats
		if stats then
			character = equipped_name_holder
			kills = character.stats.kills
		else
			kills = stats
		end
		stats = s1(kills or 0)
		return (text_value:gsub("%(player%)", (M1:gsub("%%", "%%%%"))):gsub("%(hp%)", text):gsub("%(distance%)", text_2):gsub("%(weapon%)", (text_3:gsub("%%", "%%%%"))):gsub("%(kills%)", stats))
	end
end

-- MODULE[5234]  | dump2 match 82%
function Nebula.apply_last(cell, bind_to_render_step_holder, invoke, up4, ui_holder)
	return function ()
		local g2 = cell[4][cell[6]]
		if g2 then
			return
		end
		g2 = nil
		g2 = pcall
		local E7 = g2(function ()
			local g3 = bit32.bxor(263810030, 0)
			local renderPriority = g3
			local bind_to_render_step_holder_2 = bind_to_render_step_holder
			g3 = to_u32(mul32(753416848, renderPriority) + mul32(753416848, 278842713) + (mul32(2788133600, (bit32.bor(renderPriority, 278842713))) + mul32(753416849, (bit32.bxor(renderPriority, 278842713)))))
			renderPriority = Enum.RenderPriority
			local value, callback = renderPriority.Last.Value, function (g4)
				local l3 = invoke
				local p1, w1 = pcall(l3, g4)
				g4 = not p1
				if g4 then
					l3 = up4
					l3()
					p1 = ui_holder
					p1.say(ui_holder.ui.TargetViewStatus, "error: " .. tostring(w1):sub(1, 40))
				end
			end
			bind_to_render_step_holder_2:BindToRenderStep("\000NBTargetView", value + 10, callback)
		end)
		cell[4][cell[6]] = E7
	end
end

-- MODULE[2141]  | dump2 match 100%
function Nebula.apply_layout_registry(layout_registry_holder)
	return function ()
		local list, m1 = {}
		local layout_registry_holder_2 = layout_registry_holder
		for key, value in pairs(layout_registry_holder_2.LayoutRegistry) do
			key = value and value.Instance
			if key and key.Parent then
				list[#list + 1] = key
			end
		end
		return list
	end
end

-- MODULE[4533]  | dump2 match 67%
function Nebula.apply_local_fighter(local_fighter_holder)
	return function ()
		local s1
		pcall(function ()
			local n2 = local_fighter_holder
			local localFighter, p1 = n2.localFighter
			if localFighter then
				n2 = local_fighter_holder
				p1 = n2.localFighter()
			else
				p1 = localFighter
			end
			s1 = p1 and p1:Get("TeamID")
		end)
		return s1
	end
end

-- MODULE[11619]  | dump2 match 17%
function Nebula.apply_lock_center(is_mobile_holder, up2, up3)
	return function ()
		local n6 = is_mobile_holder
		local E3 = n6.isMobile()
		if E3 then
			n6 = up2
			return n6.WindowOpenState == true
		end
		E3 = up3
		return E3.MouseBehavior ~= Enum.MouseBehavior.LockCenter
	end
end

-- MODULE[9091]  | dump2 match 75%
function Nebula.apply_look_at(up1, up2, up3, up4, up5)
	return function (cell, size_holder, g1, l1)
		local b1 = math.min(size_holder.Size.X, size_holder.Size.Y, size_holder.Size.Z) * 0.45
		local w1, a1 = size_holder.Position + l1 * b1
		b1 = up1
		l1 = b1:EncodeCFrame(CFrame.lookAt(g1, size_holder.Position))
		g1 = up2
		cell[g1] = l1
		g1 = up3
		cell[g1] = l1
		b1 = up4
		cell[b1] = size_holder
		l1, g1 = up5, up1
		cell[l1] = g1:EncodeCFrame(size_holder.CFrame:Inverse() * CFrame.new(w1))
	end
end

-- MODULE[6477]  | dump2 match 100%
function Nebula.apply_material_tint(cell, cell_2, up3, up4)
	return function (material_holder, M1, M2, color, local_transparency_modifier)
		local l2 = cell
		local E3, b1, w1 = l2(material_holder), true
		cell_2[4][cell_2[6]] = b1
		l2 = up3
		local s1 = l2[material_holder]
		local reflectance, material = s1 and Enum.Material.SmoothPlastic
		if reflectance then
			material = reflectance
		else
			l2 = up4
			material = l2(M2.mat)
		end
		reflectance = M2.refl or 0
		if material_holder.Material ~= material then
			material_holder.Material = material
		end
		if material_holder.Color ~= color then
			material_holder.Color = color
		end
		if material_holder.Reflectance ~= reflectance then
			material_holder.Reflectance = reflectance
		end
		if E3.TextureID ~= nil and material_holder.TextureID ~= "" then
			material_holder.TextureID = ""
		end
		if not s1 and material_holder.LocalTransparencyModifier ~= local_transparency_modifier then
			material_holder.LocalTransparencyModifier = local_transparency_modifier
		end
		for key, value in pairs(E3.kids) do
			if value[3] == "tint" then
				if key.Color3 ~= color then
					key.Color3 = color
				end
			elseif value[3] == "surface" then
				if key.Parent then
					key.Parent = nil
				end
			end
		end
		cell_2[4][cell_2[6]] = false
	end
end

-- MODULE[3524]  | dump2 match 83%
function Nebula.apply_mine(cell)
	return function ()
		local hitbox = cell[4][cell[6]].mine.hitbox
		local m1 = hitbox.Parent and cell[4][cell[6]].root.Parent
		if not m1 then
			return false
		end
		cell[4][cell[6]].root.CFrame = CFrame.new(hitbox.Position) * (cell[4][cell[6]].real - cell[4][cell[6]].real.Position)
		cell[4][cell[6]].root.AssemblyLinearVelocity = Vector3.zero
		cell[4][cell[6]].root.AssemblyAngularVelocity = Vector3.zero
		return true
	end
end

-- MODULE[39]  | not in dump2
function Nebula.apply_mobile_mode(mobile_mode_holder, up2)
	return function ()
		local n6 = mobile_mode_holder
		local mobileMode = n6.MobileMode
		if mobileMode == "On" then
			return true
		end
		if mobileMode == "Off" then
			return false
		end
		n6 = up2
		return n6.hwMobile
	end
end

-- MODULE[13722]  | dump2 match 50%
function Nebula.apply_model(cell)
	return function (E7)
		local s2 = cell
		local p1 = s2[E7]
		if p1 then
			s2 = nil
			s2 = pcall
			s2(function ()
				p1.model:Destroy()
			end)
		end
		s2 = cell
		s2[E7] = nil
	end
end

-- MODULE[8980]  | dump2 match 7%
function Nebula.apply_mouse_button1(is_mobile_holder, cell, up3)
	return function ()
		local n7 = is_mobile_holder
		local mouseButton1 = n7.isMobile()
		if mouseButton1 then
			n7 = cell[4][cell[6]]
			return n7
		end
		n7, mouseButton1 = up3, Enum.UserInputType.MouseButton1
		return n7:IsMouseButtonPressed(mouseButton1)
	end
end

-- MODULE[1738]  | dump2 match 25%
function Nebula.apply_no(up1, get_setting)
	return function (view_model_holder, ...)
		local p2, packed = up1, table.pack(up1(view_model_holder, ...))
		local get_setting_2 = get_setting
		if get_setting_2("NoMeleeAnim", false) then
			local s1
			s1 = pcall
			s1(function ()
				local n1 = rawget(view_model_holder, "_last_attack_animation_name")
				if n1 and view_model_holder.ViewModel then
					view_model_holder.ViewModel:StopAnimation(n1, 0)
				end
			end)
		end
		return table.unpack(packed, 1, packed.n)
	end
end

-- MODULE[16294]  | dump2 match 80%
function Nebula.apply_no_collide(up1)
	return function (E6)
		local ipairs_ref, packed = ipairs, table.pack(E6:GetDescendants())
		for key, value in ipairs_ref(unpack_n(packed)) do
			key = value:IsA("BasePart") and value.CanCollide
			if key then
				E6 = up1
				E6.noCollide(value)
			end
		end
	end
end

-- MODULE[10302]  | dump2 match 100%
function Nebula.apply_normal_at(cell)
	return function (n4, m1)
		local character = cell
		local status_holder = character[n4]
		if not status_holder or not status_holder.centre then
			return "waiting"
		end
		character = n4.Character
		n4 = character and (character:FindFirstChild("HumanoidRootPart"))
		if not n4 then
			return "unknown"
		end
		character = n4.Position - status_holder.centre
		if math.abs(character.X) > 250 or math.abs(character.Y) > 250 or math.abs(character.Z) > 250 then
			status_holder.status = "RAGEBOT"
			status_holder.normalAt = m1
		elseif status_holder.status ~= "Legit" then
			if m1 - status_holder.normalAt >= 0.6 then
				status_holder.status = "Legit"
			end
		else
			status_holder.normalAt = m1
		end
		return status_holder.status
	end
end

-- MODULE[12472]  | dump2 match 100%
function Nebula.apply_number(self, n1, n2, n3)
	return function (n4, n5)
		return function (n6)
			if not n6 then
				return nil
			end
			local E1 = rawget(n6, "Info")
			local m1 = E1 and rawget(E1, "MaxAmmo")
			if type(m1) ~= "number" or m1 <= 0 then
				return nil
			end
			E1 = rawget(n6, "Data")
			n6 = E1 and rawget(E1, "Ammo")
			return type(n6) == "number" and n6 or nil
		end
	end
end

-- MODULE[12510]  | dump2 match 17%
function Nebula.apply_override(override_holder, up2, up3)
	return function (n5, p1, M1)
		local N2 = override_holder
		local override = N2.override
		if override then
			N2 = override_holder
			return N2.override
		end
		if n5 == "Custom" then
			return p1
		end
		N2 = n5 == "Match ESP"
		if N2 then
			n5 = up2
			return n5(M1 or 0)
		end
		n5 = up3
		return n5
	end
end

-- MODULE[9515]  | dump2 match 75%
function Nebula.apply_pack(character_holder, cell)
	return function (E7)
		local p2 = character_holder
		local character = p2.Character
		local M1, N1 = E7 and character
		if M1 then
			E7, p2 = ipairs, table.pack(character:GetChildren())
			for key, value in E7(unpack_n(p2)) do
				key = value:IsA("Clothing") or value:IsA("ShirtGraphic")
				if key then
					local cell_2 = cell
					cell_2[value] = character
					value.Parent = nil
				end
			end
		else
			local pairs_ref, cell_3 = pairs, cell
			for key_2, value_2 in pairs_ref(cell_3) do
				if value_2.Parent then
					local m4
					m4 = pcall
					m4(function ()
						key_2.Parent = value_2
					end)
				end
				local cell_4 = cell
				cell_4[key_2] = nil
			end
		end
	end
end

-- MODULE[160]  | dump2 match 50%
function Nebula.apply_pack_160(self, E1, E2, E3, E4)
	return function (E5)
		return function (E6, m1, s1)
			local packed = table.pack(math.clamp(s1, 0, 1))
			return E6:Lerp(m1, unpack_n(packed))
		end
	end
end

-- MODULE[12889]  | dump2 match 100%
function Nebula.apply_params(invoke)
	return function (n7, m1)
		local invoke_2 = invoke
		local E4 = invoke_2()
		return workspace:Raycast(n7, m1 - n7, E4.params) == nil
	end
end

-- MODULE[4092]  | dump2 match 83%
function Nebula.apply_part_appearance(cell, up2)
	return function (E4)
		local cell_2 = cell
		local shirtTexture = cell_2[E4]
		if shirtTexture then
			return
		end
		local list = {}
		local function p2(g1, l1)
			local b1 = bit32.bxor(276577374, 0)
			local w1 = b1
			local a1
			a1, b1 = pcall, to_u32(w1 + 481585158)
			local b2, w2 = a1(function ()
				local a2 = bit32.bxor(471269674, 0)
				local changedSignal = a2
				a2 = bit32.bxor(changedSignal, 378868162)
				changedSignal = g1:GetPropertyChangedSignal(l1)
				a2 = to_u32(mul32(3744164443, a2) + mul32(3744164443, 87073895) + (mul32(550802854, (bit32.bor(a2, 87073895))) + mul32(550802852, (bit32.band(a2, 87073895)))))
				local function n1()
					local g3 = up2
					g3(E4)
				end
				return changedSignal:Connect(n1)
			end)
			if b2 and w2 then
				list[#list + 1] = w2
			end
		end
		p2(E4, "Color")
		p2(E4, "Material")
		if E4:IsA("MeshPart") then
			p2(E4, "TextureID")
		end
		shirtTexture = E4:FindFirstChild("ShirtTexture")
		if shirtTexture then
			p2(shirtTexture, "Color3")
		end
		p2 = cell
		p2[E4] = list
	end
end

-- MODULE[14554]  | dump2 match 100%
function Nebula.apply_per_player(per_player_holder)
	return function (n5)
		local per_player_holder_2 = per_player_holder
		if not per_player_holder_2.perPlayer then
			return 0
		end
		return (if typeof(n5) == "Instance" and n5:IsA("Player") then n5.UserId else if type(n5) == "table" then tonumber(rawget(n5, "UserId")) or 7 else 7) % 97 / 97
	end
end

-- MODULE[1943]  | dump2 match 100%
function Nebula.apply_prev(up1)
	return function (prev_holder)
		local m2 = up1
		for key, value in ipairs(m2) do
			local m3, p1 = prev_holder.used[value], prev_holder[value]
			for index = m3 + 1, prev_holder.prev[value], 1 do
				key = p1[index]
				if key then
					key.Visible = false
				end
			end
			prev_holder.prev[value] = m3
		end
	end
end

-- MODULE[12979]  | dump2 match 0%
function Nebula.apply_prev_12979(up1)
	return function (n5, m1)
		local s1, p1 = {used = {}, prev = {}, gui = n5, parent = m1}
		n5 = up1
		for key, value in ipairs(n5) do
			s1[value] = {}
			s1.used[value] = 0
			s1.prev[value] = 0
		end
		return s1
	end
end

-- MODULE[10308]  | dump2 match 88%
function Nebula.apply_preview_viewport(preview_viewport_holder, layout_registry_holder, up3)
	return function ()
		local eSPPreview = preview_viewport_holder
		local previewViewport, N1 = eSPPreview.previewViewport
		local layout_registry_holder_2, layoutRegistry = layout_registry_holder
		layoutRegistry = layout_registry_holder_2.LayoutRegistry
		eSPPreview = layoutRegistry.ESPPreview
		layoutRegistry = eSPPreview and eSPPreview.Instance
		local function n1()
			local E7 = up3
			if not E7 then
				return
			end
			E7 = up3
			for key, value in pairs(E7) do
				if value.Instance and value.Instance:IsA("GuiObject") then
					value.Instance.Visible = false
				end
			end
		end
		if not previewViewport or not previewViewport.Parent or not layoutRegistry or not layoutRegistry.Visible then
			n1()
			return
		end
		n1()
	end
end

-- MODULE[2617]  | dump2 match 93%
function Nebula.apply_preview_viewport_2617(preview_viewport_holder, up2)
	return function ()
		local viewmodel = preview_viewport_holder
		local previewViewport = viewmodel.previewViewport
		if not previewViewport or not previewViewport.Parent then
			return
		end
		viewmodel = up2
		local eSPPreview = viewmodel.LayoutRegistry.ESPPreview
		eSPPreview = eSPPreview and eSPPreview.Instance
		if not eSPPreview or not eSPPreview.Visible then
			return
		end
		viewmodel = previewViewport:FindFirstChild("Viewmodel")
		if not viewmodel then
			return
		end
		for key, value in ipairs(viewmodel:GetDescendants()) do
			if (value:IsA("BasePart") or value:IsA("Decal") or value:IsA("Texture")) and value.LocalTransparencyModifier ~= 0 then
				value.LocalTransparencyModifier = 0
			end
		end
	end
end

-- MODULE[8751]  | dump2 match 96%
function Nebula.apply_radar(radar_holder, radar_holder_2, get_setting, cell, up5, up6)
	return function ()
		local n6 = radar_holder
		if not n6("DbgRadarLive", true) then
			return
		end
		n6 = radar_holder_2
		local bounds = n6.Radar:GetBounds()
		if bounds.X <= 0 or bounds.Y <= 0 then
			return
		end
		local get_setting_2, l3 = get_setting, math.max(get_setting("RadarRange", 250), 1)
		local entries, b1 = math.min(bounds.X, bounds.Y) / 2 / l3
		local cframe, w1 = cell[4][cell[6]].CFrame, radar_holder
		local radar_enemies_only, list, ipairs_ref, o1 = w1("RadarEnemiesOnly", false), {}, ipairs
		w1 = up5
		local playerList, T1 = w1.playerList, 0
		for key, value in ipairs_ref(playerList) do
			w1 = up6
			n6 = value ~= w1 and value.Character
			local N1, vector2 = n6 and (n6:FindFirstChild("HumanoidRootPart")), n6 and (n6:FindFirstChildOfClass("Humanoid"))
			local u1, W1 = N1 and vector2 and vector2.Health > 0
			if u1 then
				vector2 = not radar_enemies_only
				if vector2 then
					W1 = vector2
				else
					key = up5
					W1 = key.isEnemy(value, true)
				end
			else
				W1 = u1
			end
			if W1 then
				key = cframe:PointToObjectSpace(N1.Position)
				vector2 = Vector2.new(key.X, key.Z)
				u1 = vector2.Magnitude <= l3
				if u1 then
					T1 += 1
					list[value.Name] = true
					local radar_holder_2_2 = radar_holder_2
					local radar, name, list_2 = radar_holder_2_2.Radar, value.Name, {}
					list_2.Position, list_2.Size, list_2.Visible = Vector2.new(bounds.X / 2 + vector2.X * entries, bounds.Y / 2 + vector2.Y * entries), 4, true
					radar:Upsert(name, list_2)
				end
			end
		end
		playerList, w1 = pairs, radar_holder_2
		entries = w1.Radar.Entries
		for key_2 in playerList(entries) do
			ipairs_ref = not list[key_2]
			if ipairs_ref then
				n6 = radar_holder_2
				n6.Radar:Remove(key_2)
			end
		end
		list = radar_holder_2
		list.Radar:SetFooter(("%d contacts | %d studs"):format(T1, l3))
	end
end

-- MODULE[12390]  | dump2 match 60%
function Nebula.apply_rainbow(cell)
	return function (E5)
		E5.beam.Enabled = false
		E5.rainbow = false
		local s2 = cell
		local count = #s2
		s2 = count < 120
		if s2 then
			local cell_2, cell_3 = cell, cell
			cell_2[#cell_3 + 1] = E5
		else
			local pcall_ref = pcall
			pcall_ref(function ()
				E5.part:Destroy()
			end)
		end
	end
end

-- MODULE[11393]  | dump2 match 100%
function Nebula.apply_real(cell)
	return function ()
		local n7 = cell[4][cell[6]] and cell[4][cell[6]].root.Parent
		if n7 then
			cell[4][cell[6]].root.CFrame = cell[4][cell[6]].real
			cell[4][cell[6]].root.AssemblyLinearVelocity = cell[4][cell[6]].vel
		end
	end
end

-- MODULE[4527]  | dump2 match 100%
function Nebula.apply_real_4527(cell)
	return function ()
		local n6 = cell[4][cell[6]] and cell[4][cell[6]].root.Parent
		if n6 then
			cell[4][cell[6]].root.CFrame = cell[4][cell[6]].real
			cell[4][cell[6]].root.AssemblyLinearVelocity = Vector3.zero
		end
	end
end

-- MODULE[10221]  | dump2 match 100%
function Nebula.apply_refresh_fighters(refresh_fighters_holder)
	return function (n6)
		local m2 = refresh_fighters_holder
		local E3 = m2.refreshFighters()[n6]
		if not E3 then
			return nil
		end
		m2 = rawget(E3, "EquippedItem")
		if type(m2) ~= "table" then
			return nil
		end
		return tostring(rawget(m2, "Name") or "")
	end
end

-- MODULE[13752]  | dump2 match 88%
function Nebula.apply_rshift(up1)
	return function (cell, s1)
		local p1 = cell[13]
		for index = 1, s1, 2 do
			for index_2 = 1, 32, 4 do
				local M1, N1 = index_2 - 1
				local N2, g1 = cell_at(up1, M1), index_2 + 1 - 1
				M1, index = cell_at(up1, g1), index_2 + 2 - 1
				local l1, b1 = cell_at(up1, index), index_2 + 3 - 1
				local p3, w1, a1, o1 = cell_at(up1, b1), cell[N2], cell[M1], cell[l1]
				g1 = cell[p3]
				w1 = (w1 + a1) % 4294967296
				index_2 = bit32.bxor(g1, w1)
				g1 = bit32.bor(bit32.lshift(index_2, 16), (bit32.rshift(index_2, 16))) % 4294967296
				o1 = (o1 + g1) % 4294967296
				index_2 = bit32.bxor(a1, o1)
				a1 = bit32.bor(bit32.lshift(index_2, 12), (bit32.rshift(index_2, 20))) % 4294967296
				w1 = bit32.band(w1 + a1, 4294967295)
				index_2 = bit32.bxor(g1, w1)
				g1 = bit32.bor(bit32.lshift(index_2, 8), (bit32.rshift(index_2, 24))) % 4294967296
				o1 = (o1 + g1) % 4294967296
				index_2 = bit32.bxor(a1, o1)
				a1 = bit32.bor(bit32.lshift(index_2, 7), (bit32.rshift(index_2, 25))) % 4294967296
				cell[N2] = w1
				cell[M1] = a1
				cell[l1] = o1
				cell[p3] = g1
			end
		end
	end
end

-- MODULE[15809]  | dump2 match 100%
function Nebula.apply_running(running_holder)
	return function ()
		local running_holder_2 = running_holder
		running_holder_2.running = true
	end
end

-- MODULE[13868]  | dump2 match 0%
function Nebula.apply_running_13868(running_holder)
	return function ()
		local running_holder_2 = running_holder
		running_holder_2.running = false
	end
end

-- MODULE[9847]  | dump2 match 10%
function Nebula.apply_running_9847(running_holder, up2, up3)
	return function (n5, ...)
		local cell, M1, N1 = n5 and n5.Info
		local N2 = running_holder
		local E3 = N2.running and cell
		if E3 then
			N2 = up2
			for key, value in ipairs(N2) do
				if cell[value] ~= nil then
					M1 = M1 or {}
					M1[value] = cell[value]
					cell[value] = 0
				end
			end
		end
		N2, E3 = up3, table.pack(up3(n5, ...))
		if M1 then
			for key_2, value_2 in pairs(M1) do
				cell[key_2] = value_2
			end
		end
		return table.unpack(E3, 1, E3.n)
	end
end

-- MODULE[2415]  | dump2 match 36%
function Nebula.apply_safe(get_setting, up2)
	return function ()
		local n7 = get_setting
		local cell, p1 = n7.logos or {}
		n7 = up2
		local safe_me_logo = n7("SafeMeLogo", "Auto")
		if safe_me_logo ~= "Auto" and cell[safe_me_logo] then
			return cell[safe_me_logo]
		end
		n7, safe_me_logo = cell["02 violet"]
		if n7 then
			safe_me_logo = n7
		else
			local get_setting_2 = get_setting
			safe_me_logo = cell[(get_setting_2.logoNames or {})[1] or ""]
		end
		return safe_me_logo
	end
end

-- MODULE[7837]  | dump2 match 15%
function Nebula.apply_score(up1, up2)
	return function (E6)
		local count = #E6
		local N1, g1 = count == 0, to_u32(count)
		if N1 then
			return nil
		end
		g1 = nil
		g1 = table.sort
		g1(E6, function (n1, p2)
			return n1.score > p2.score
		end)
		N1, count = {}, ipairs
		for key, value in count(E6) do
			key = up1
			if not key(value.pos) then
				N1[#N1 + 1] = value
			end
		end
		N1 = if #N1 == 0 then E6 else N1
		g1, count = N1[1].score, {}
		for index = 1, math.min(#N1, 5), 1 do
			if N1[index].score >= g1 - 25 then
				count[#count + 1] = N1[index]
			end
		end
		g1 = up2
		return count[g1:NextInteger(1, #count)].pos
	end
end

-- MODULE[8798]  | dump2 match 50%
function Nebula.apply_scriptable(invoke, cell)
	return function ()
		local n7 = invoke
		local camera_type_holder = n7()
		n7 = camera_type_holder.CameraType ~= Enum.CameraType.Scriptable
		if n7 then
			cell[4][cell[6]] = cell[4][cell[6]] or camera_type_holder.CameraType
			camera_type_holder.CameraType = Enum.CameraType.Scriptable
		end
	end
end

-- MODULE[3032]  | dump2 match 36%
function Nebula.apply_set_controls(remotes_holder, cell)
	return function (E7)
		local pcall_ref, g1 = pcall
		g1 = pcall_ref(function ()
			local remotes_holder_2 = remotes_holder
			remotes_holder_2.Remotes.Replication.Fighter.SetControls:FireServer(E7)
		end)
		if g1 then
			local n1 = E7
			cell[4][cell[6]] = n1
		end
	end
end

-- MODULE[53]  | not in dump2
function Nebula.apply_set_text(cell)
	return function (n5, m1)
		if not n5 then
			return
		end
		local s2 = cell
		if s2[n5] == m1 then
			return
		end
		s2 = cell
		s2[n5] = m1
		pcall(n5.SetText, n5, m1)
	end
end

-- MODULE[15377]  | dump2 match 100%
function Nebula.apply_shadow_softness(cell, up2)
	return function ()
		local n6 = cell[4][cell[6]]
		if n6 then
			return
		end
		local list, p1 = {}
		n6 = up2
		list.Ambient = n6.Ambient
		n6 = up2
		list.OutdoorAmbient = n6.OutdoorAmbient
		n6 = up2
		list.Brightness = n6.Brightness
		n6 = up2
		list.GlobalShadows = n6.GlobalShadows
		n6 = up2
		list.ShadowSoftness = n6.ShadowSoftness
		n6 = up2
		list.ClockTime = n6.ClockTime
		n6 = up2
		list.FogColor = n6.FogColor
		cell[4][cell[6]] = list
	end
end

-- MODULE[1372]  | dump2 match 100%
function Nebula.apply_shielded(phase_holder)
	return function ()
		local n8, phase_holder_2, phase_holder_3, p1 = phase_holder, phase_holder, phase_holder, phase_holder
		n8.phase = "void"
		phase_holder_2.fired = 0
		phase_holder_3.lingered = 0
		p1.confirm = nil
		p1, n8 = phase_holder, phase_holder
		p1.shielded = false
		n8.noSafe = false
	end
end

-- MODULE[4575]  | dump2 match 57%
function Nebula.apply_shots(self, E1, E2, E3, E4)
	return function (E5, E6, E7)
		return function (shots_holder, m1)
			if shots_holder.shots == 0 then
				return ("no %s shots yet"):format(m1)
			end
			local shots, hits, packed = shots_holder.shots, shots_holder.hits, table.pack(math.floor(shots_holder.hits / shots_holder.shots * 100 + 0.5))
			return ("%d %s, %d hit (%d%%)"):format(shots, m1, hits, unpack_n(packed))
		end
	end
end

-- MODULE[4060]  | dump2 match 100%
function Nebula.apply_shown(up1)
	return function (n5, m1)
		if n5.shown == m1 then
			return
		end
		n5.shown = m1
		local model, p1 = n5.model
		if m1 then
			n5 = up1
			p1 = n5
		else
			p1 = m1
		end
		model.Parent = p1 or nil
	end
end

-- MODULE[5436]  | dump2 match 9%
function Nebula.apply_simulate(cell, get_setting, up3)
	return function (...)
		local n8, simulateSilent = cell[4][cell[6]]
		if n8 then
			local get_setting_2 = get_setting
			simulateSilent = (get_setting_2("SimulateSilent", true))
		else
			simulateSilent = n8
		end
		if simulateSilent then
			return
		end
		n8 = up3
		return n8(...)
	end
end

-- MODULE[1780]  | dump2 match 100%
function Nebula.apply_size(cam_holder)
	return function (size)
		local m2 = cam_holder
		local localPoint = not m2.gui
		if localPoint then
			m2 = cam_holder
			local world_to_viewport_point = m2.cam:WorldToViewportPoint(size)
			return Vector2.new(world_to_viewport_point.X, world_to_viewport_point.Y), world_to_viewport_point.Z > 0, world_to_viewport_point.Z
		end
		m2 = cam_holder
		localPoint = m2.cam.CFrame:PointToObjectSpace(size)
		if localPoint.Z >= -0.05 then
			return Vector2.zero, false, 0
		end
		local p2, cam_holder_2, M2, cam_holder_3 = -localPoint.Z, cam_holder, math.tan(math.rad(cam_holder.cam.FieldOfView * 0.5)), cam_holder
		size = cam_holder_3.size
		m2 = size.X / math.max(size.Y, 1)
		return Vector2.new((localPoint.X / (p2 * M2 * m2) * 0.5 + 0.5) * size.X, (-localPoint.Y / (p2 * M2) * 0.5 + 0.5) * size.Y), true, p2
	end
end

-- MODULE[7271]  | dump2 match 100%
function Nebula.apply_skip(get_setting, spawn_protected_holder)
	return function (n5)
		local s2 = get_setting
		local skip_protected = s2("SkipProtected", true)
		s2 = nil
		if skip_protected then
			local spawn_protected_holder_2 = spawn_protected_holder
			s2 = spawn_protected_holder_2.spawnProtected(n5)
		else
			s2 = skip_protected
		end
		return s2
	end
end

-- MODULE[4877]  | dump2 match 83%
function Nebula.apply_slot_item(fighter_holder)
	return function ()
		local s1
		s1 = pcall
		local n1, E6 = s1(function ()
			local s3 = fighter_holder
			local fighter, M1 = s3.fighter
			if fighter then
				s3 = fighter_holder
				M1 = s3.fighter()
			else
				M1 = fighter
			end
			s3 = M1 and M1.EquippedItem
			if not s3 then
				return false
			end
			fighter = fighter_holder
			local slotItem, g1 = fighter.slotItem
			if slotItem then
				fighter = fighter_holder
				g1 = fighter.slotItem(4) == s3
			else
				g1 = slotItem
			end
			if g1 then
				return true
			end
			slotItem = rawget(s3, "Info")
			M1 = slotItem and rawget(slotItem, "Type")
			return M1 ~= nil and M1 ~= "Gun" and M1 ~= "Melee"
		end)
		return n1 and E6 or false
	end
end

-- MODULE[7718]  | dump2 match 50%
function Nebula.apply_smooth_plastic(cell)
	return function (E5)
		local p2 = cell
		local M1 = p2[E5]
		if M1 then
			return M1
		end
		p2 = nil
		p2 = pcall
		local n1, s2 = p2(function ()
			return Enum.Material[E5]
		end)
		M1 = n1 and s2 or Enum.Material.SmoothPlastic
		n1 = cell
		n1[E5] = M1
		return M1
	end
end

-- MODULE[4002]  | dump2 match 100%
function Nebula.apply_spoof(get_setting)
	return function (n5)
		local get_setting_2 = get_setting
		local E2 = get_setting_2("SpoofJitter", 4) / 100
		if E2 <= 0 then
			return n5
		end
		return n5 * (1 + (math.random() * 2 - 1) * E2)
	end
end

-- MODULE[1177]  | dump2 match 100%
function Nebula.apply_spoof_1177(up1, get_setting)
	return function ()
		local n7, s1 = up1
		local get_setting_2 = get_setting
		return math.max(1, math.floor(n7(get_setting_2("SpoofFpsValue", 240)) + 0.5))
	end
end

-- MODULE[6707]  | dump2 match 100%
function Nebula.apply_spoof_6707(cell, up2, up3)
	return function (n7, ...)
		local p2 = cell[4][cell[6]](n7, ...)
		n7 = up2
		local spoof_fps = n7("SpoofFps", false)
		if spoof_fps then
			n7 = up3
			return n7()
		end
		return p2
	end
end

-- MODULE[7972]  | dump2 match 100%
function Nebula.apply_spoof_7972(up1, get_setting)
	return function ()
		local n7, s1 = up1
		local get_setting_2 = get_setting
		return math.max(0, math.floor(n7(get_setting_2("SpoofPingValue", 12)) + 0.5))
	end
end

-- MODULE[5110]  | dump2 match 100%
function Nebula.apply_spoof_ping(get_setting, up2, cell, up4)
	return function (n6, M1, ...)
		local N2 = get_setting
		local g1, l1 = not N2("SpoofPing", false)
		if g1 then
			l1 = g1
		else
			N2 = M1 ~= nil
			if N2 then
				local b2 = up2
				l1 = M1 ~= b2
			else
				l1 = N2
			end
		end
		if l1 then
			N2 = cell[4][cell[6]]
			return N2(n6, M1, ...)
		end
		g1 = get_setting
		l1 = not g1("SpoofPingServer", false)
		if l1 then
			g1 = debug.info(2, "s")
			N2 = type(g1) == "string" and g1:find("FighterController", 1, true)
			if N2 then
				local E4 = cell[4][cell[6]]
				return E4(n6, M1, ...)
			end
		end
		M1 = up4
		return M1()
	end
end

-- MODULE[104]  | not in dump2
function Nebula.apply_table(cell)
	return function (n5, m1)
		local cell_2 = cell
		local color_holder = cell_2[n5]
		if type(color_holder) == "table" and typeof(color_holder.Color) == "Color3" then
			return color_holder.Color
		end
		return m1
	end
end

-- MODULE[7254]  | dump2 match 100%
function Nebula.apply_table_7254(self, n1, n2)
	return function ()
		return function (n3)
			local E1 = n3 and rawget(n3, "Entity")
			n3 = E1 and rawget(E1, "Airborne")
			return type(n3) == "table" and rawget(n3, "IsAirborne") == true
		end
	end
end

-- MODULE[3188]  | dump2 match 100%
function Nebula.apply_target(get_setting, cell, cell_3, cell_4)
	return function ()
		local n5 = get_setting
		local target_view_on = n5("TargetViewOn", false)
		n5 = target_view_on and not cell[4][cell[6]]
		if n5 then
			cell_3[4][cell_3[6]]()
		else
			local n7 = not target_view_on and cell[4][cell[6]]
			if n7 then
				cell_4[4][cell_4[6]]()
			end
		end
	end
end

-- MODULE[4896]  | dump2 match 89%
function Nebula.apply_tex(up1, cell, cell_3)
	return function (volume_holder)
		local M1, math_ref = bit32.bxor(248545547, 0), math
		local g1 = M1
		M1 = to_u32(mul32(125493630, g1) + mul32(125493630, 303881934) + (mul32(4169473667, (bit32.bor(g1, 303881934))) + mul32(4169473665, (bit32.band(g1, 303881934)))))
		local clamp, l1 = math_ref.clamp
		math_ref = up1
		M1 = bit32.bxor(M1, 94098998)
		local n1 = clamp(math_ref("TexSoundVolume", 50), 0, 200) / 100
		pcall(function ()
			local m3 = cell[4][cell[6]][volume_holder] == nil
			if m3 then
				cell[4][cell[6]][volume_holder] = volume_holder.Volume
				cell_3[4][cell_3[6]][#cell_3[4][cell_3[6]] + 1] = {volume_holder, volume_holder.Volume}
			end
			volume_holder.Volume = cell[4][cell[6]][volume_holder] * n1
			if volume_holder.IsPlaying then
				volume_holder.TimePosition = 0
				volume_holder:Play()
			end
		end)
	end
end

-- MODULE[90]  | not in dump2
function Nebula.apply_toggled(is_mobile_holder, up2)
	return function (n4)
		local s2 = is_mobile_holder
		if s2.isMobile() then
			return true
		end
		s2 = up2
		local E3 = s2[n4]
		return type(E3) == "table" and E3.Toggled == true
	end
end

-- MODULE[6780]  | dump2 match 100%
function Nebula.apply_track(up1)
	return function (E7)
		local p1, M1
		p1, M1 = pcall, Drawing
		local N1, g1 = p1(M1.new, E7)
		p1 = N1 and g1
		if p1 then
			E7 = up1
			return E7.track(g1)
		end
		return {Visible = false, Remove = function ()
		end}
	end
end

-- MODULE[14626]  | dump2 match 100%
function Nebula.apply_type(cell)
	return function (n5, m1)
		local s1
		if m1 then
			local cell_2 = cell
			s1 = cell_2[m1.Type]
		else
			s1 = m1
		end
		if s1 then
			return true
		end
		s1 = tostring(n5):lower()
		return (s1:find("charm") or s1:find("dance") or s1:find("emote") or s1:find("wrap")) ~= nil
	end
end

-- MODULE[8217]  | dump2 match 100%
function Nebula.apply_unlock(get_setting, up2)
	return function ()
		local n5 = get_setting
		local E2, s1 = not n5.destroyed
		if E2 then
			n5 = up2
			s1 = (n5("UnlockAll", false))
		else
			s1 = E2
		end
		return s1
	end
end

-- MODULE[9615]  | dump2 match 100%
function Nebula.apply_unpack(up1, up2, up3, cell)
	return function (n6, ...)
		local M2, packed = up1, table.pack(up1(n6, ...))
		n6 = up2
		local E4, m1 = not n6.destroyed
		if E4 then
			n6 = up3
			m1 = (n6("Arms"))
		else
			m1 = E4
		end
		if m1 then
			cell[4][cell[6]]()
		end
		return table.unpack(packed, 1, packed.n)
	end
end

-- MODULE[8541]  | dump2 match 100%
function Nebula.apply_used(up1, up2)
	return function (used_holder, s1)
		local p1 = used_holder.used[s1] + 1
		used_holder.used[s1] = p1
		local cell = used_holder[s1]
		local N1 = cell[p1]
		local g1 = not N1
		if g1 then
			local gui, l1 = used_holder.gui
			if gui then
				local b2 = up1
				l1 = (b2(used_holder, s1))
			else
				l1 = gui
			end
			if l1 then
				N1 = l1
			else
				gui = up2
				N1 = (gui(s1))
			end
			cell[p1] = N1
		end
		return N1
	end
end

-- MODULE[11544]  | dump2 match 0%
function Nebula.apply_used_11544(up1)
	return function (n5)
		local m2 = up1
		for key, value in ipairs(m2) do
			n5.used[value] = 0
		end
	end
end

-- MODULE[1781]  | dump2 match 2%
function Nebula.apply_wait(cell, cell_2)
	return function (E5)
		local M1
		M1 = pcall
		M1(function ()
			local n1 = type(keypress) == "function" and type(keyrelease) == "function"
			if n1 then
				keypress(cell[E5])
				task.wait(0.05)
				keyrelease(cell[E5])
			else
				local virtual_input = game:GetService("VirtualInputManager")
				local m3, game_ref = cell_2, game
				virtual_input:SendKeyEvent(true, m3[E5], false, game_ref)
				task.wait(0.05)
				m3, game_ref = cell_2, game
				virtual_input:SendKeyEvent(false, m3[E5], false, game_ref)
			end
		end)
	end
end

-- MODULE[10908]  | dump2 match 100%
function Nebula.apply_wait_10908(invoke, cell, up3, up4, up5)
	return function ()
		local n8 = invoke
		n8()
		local descendants, ipairs_ref = workspace:GetDescendants(), ipairs
		for key, value in ipairs_ref(descendants) do
			local E3, destroyed = cell[4][cell[6]]
			if E3 then
				destroyed = E3
			else
				n8 = up3
				destroyed = n8.destroyed
			end
			if destroyed then
				return
			end
			E3 = up4
			E3(value)
			if key % 1500 == 0 then
				task.wait()
			end
		end
		n8 = up5
		n8()
	end
end

-- MODULE[14575]  | dump2 match 100%
function Nebula.apply_wait_14575(self, n1, n2, n3, n4)
	return function (n5, n6)
		return function (n7, E1)
			for index = 1, 8, 1 do
				task.wait(0.03)
				if n7.EquippedItem == E1 then
					return true
				end
			end
			return false
		end
	end
end


-- ======================================================================
-- Other
-- ======================================================================

-- MODULE[10103]  | dump2 match 88%
function Nebula.check_wall_visibility(get_player_from_part_holder, get_setting, cell)
	return function ()
		local n6 = get_player_from_part_holder
		local forceSilent = not n6.isSilentActive()
		if forceSilent then
			n6 = get_player_from_part_holder
			local M1, targetPart = n6.SILENT.currentTarget
			if M1 then
				targetPart = M1
			else
				local get_player_from_part_holder_2 = get_player_from_part_holder
				targetPart = get_player_from_part_holder_2.SILENT.targetPart
			end
			M1 = nil
			if targetPart then
				M1 = targetPart
			else
				local get_player_from_part_holder_3 = get_player_from_part_holder
				M1 = get_player_from_part_holder_3.SILENT.canShoot
			end
			if M1 then
				targetPart = get_player_from_part_holder
				targetPart.SILENT.currentTarget = nil
				local M2 = get_player_from_part_holder
				M2.SILENT.targetPart = nil
				M2 = get_player_from_part_holder
				M2.SILENT.canShoot = false
			end
			return
		end
		n6 = get_player_from_part_holder
		forceSilent = n6.forceSilent
		n6 = forceSilent and forceSilent.Parent
		if n6 then
			local get_player_from_part_holder_4 = get_player_from_part_holder
			get_player_from_part_holder_4.SILENT.targetPart = forceSilent
			local get_player_from_part_holder_5, N2 = get_player_from_part_holder
			N2, get_player_from_part_holder_5.SILENT.currentTarget = get_player_from_part_holder, get_player_from_part_holder.getPlayerFromPart(forceSilent)
			N2 = get_player_from_part_holder
			N2.SILENT.canShoot = true
			return
		end
		forceSilent = get_player_from_part_holder
		n6 = forceSilent.scanSilentTarget()
		local M5, N3, N4 = n6 ~= nil
		if M5 then
			forceSilent = get_setting
			N4 = (forceSilent("SilentWallCheck", false))
		else
			N4 = M5
		end
		forceSilent = nil
		if N4 then
			local get_player_from_part_holder_6 = get_player_from_part_holder
			forceSilent = not get_player_from_part_holder_6.rageActive
		else
			forceSilent = N4
		end
		if forceSilent then
			N4 = get_player_from_part_holder
			M5 = N4.silentWallCheck(n6)
			local backtrackOn, l1 = not M5
			if backtrackOn then
				local get_player_from_part_holder_7 = get_player_from_part_holder
				l1 = get_player_from_part_holder_7.silentManipPoint
			else
				l1 = backtrackOn
			end
			backtrackOn = nil
			if l1 then
				local get_player_from_part_holder_8, w1 = get_player_from_part_holder
				backtrackOn = get_player_from_part_holder_8.silentManipPoint(cell[4][cell[6]].CFrame.Position, n6)
			else
				backtrackOn = l1
			end
			M5 = if backtrackOn then true else M5
			backtrackOn, l1 = not M5
			if backtrackOn then
				local get_player_from_part_holder_9 = get_player_from_part_holder
				l1 = get_player_from_part_holder_9.Backtrack
			else
				l1 = backtrackOn
			end
			backtrackOn = nil
			if l1 then
				local get_setting_2 = get_setting
				backtrackOn = (get_setting_2("BacktrackOn", false))
			else
				backtrackOn = l1
			end
			if backtrackOn then
				local get_player_from_part_holder_10, s3 = get_player_from_part_holder
				s3, M5 = get_player_from_part_holder, get_player_from_part_holder_10.Backtrack.pick(get_player_from_part_holder.getPlayerFromPart(n6), n6) ~= nil
			end
		end
		forceSilent = get_player_from_part_holder
		forceSilent.SILENT.targetPart = M5 and n6 or nil
		N4 = get_player_from_part_holder
		local silent, s4 = N4.SILENT
		if M5 then
			forceSilent = get_player_from_part_holder
			s4 = forceSilent.getPlayerFromPart(n6)
		else
			s4 = M5
		end
		silent.currentTarget = s4 or nil
		silent = get_player_from_part_holder
		silent.SILENT.canShoot = M5
	end
end

-- MODULE[15040]  | dump2 match 100%
function Nebula.classify_animation_pose(cell)
	return function (n5)
		local m2 = cell
		local s1, p1 = m2[n5]
		if s1 then
			m2 = cell
			p1 = #m2[n5] > 0
		else
			p1 = s1
		end
		if p1 then
			return n5
		end
		s1 = n5:match("^(.-)left$")
		m2 = nil
		if s1 then
			n5 = cell
			m2 = n5[s1]
		else
			m2 = s1
		end
		n5 = nil
		if m2 then
			p1 = cell
			n5 = #p1[s1] > 0
		else
			n5 = m2
		end
		if n5 then
			return s1
		end
		p1, m2 = ipairs, {"walk", "idle", "sit", "lie"}
		for key, value in p1(m2) do
			key = cell
			s1, n5 = key[value]
			if s1 then
				key = cell
				n5 = #key[value] > 0
			else
				n5 = s1
			end
			if n5 then
				return value
			end
		end
		return nil
	end
end

-- MODULE[10501]  | dump2 match 95%
function Nebula.collect_visual_hosts(character_holder, up2, cell, cell_4, up5, cell_6, up7)
	return function (E6)
		local arms_holder, ipairs_ref, a1 = {Weapon = {}, Arms = {}, Body = {}, fxHosts = {Weapon = {}, Arms = {}, Body = {}}}, ipairs
		local a2 = character_holder
		local packed = table.pack(a2())
		for key, value in ipairs_ref(unpack_n(packed)) do
			local item_visual, ipairs_ref_2, packed_2 = value:FindFirstChild("ItemVisual"), ipairs, table.pack(value:GetDescendants())
			for key_2, value_2 in ipairs_ref_2(unpack_n(packed_2)) do
				key = value_2:IsA("BasePart")
				a2 = nil
				if key then
					key_2 = up2
					a2 = not key_2[value_2.Name]
				else
					a2 = key
				end
				if a2 then
					value = item_visual and (value_2:IsDescendantOf(item_visual))
					if value then
						arms_holder.Weapon[#arms_holder.Weapon + 1] = value_2
						key_2 = cell
						key_2[value_2] = "Weapon"
					else
						arms_holder.Arms[#arms_holder.Arms + 1] = value_2
						local shirtTexture = cell
						shirtTexture[value_2] = "Arms"
						shirtTexture = value_2:FindFirstChild("ShirtTexture")
						if shirtTexture then
							local cell_4_2 = cell_4
							cell_4_2[value_2] = true
						end
					end
				end
			end
		end
		a2 = up5
		packed = a2.Character
		if packed then
			a2, ipairs_ref = ipairs, table.pack(packed:GetDescendants())
			for key_3, value_3 in a2(unpack_n(ipairs_ref)) do
				key_3 = value_3:IsA("BasePart") and value_3.Name ~= "HumanoidRootPart" and value_3.Name ~= "FakeMass" and not value_3.Name:find("Hitbox", 1, true)
				if key_3 then
					local n1
					if E6 then
						local cell_6_2 = cell_6
						n1 = cell_6_2[value_3.Name]
					else
						n1 = E6
					end
					local s5 = n1 and value_3.Parent == packed
					if s5 then
						arms_holder.Arms[#arms_holder.Arms + 1] = value_3
						n1 = cell
						n1[value_3] = "Arms"
					else
						arms_holder.Body[#arms_holder.Body + 1] = value_3
						local cell_2 = cell
						cell_2[value_3] = "Body"
					end
				end
			end
		end
		packed, a2 = pairs, {Weapon = arms_holder.Weapon, Arms = arms_holder.Arms, Body = arms_holder.Body}
		for key_4, value_4 in packed(a2) do
			E6 = {}
			for key_5, value_5 in ipairs(value_4) do
				if value_5.Transparency < 0.99 then
					E6[#E6 + 1] = value_5
				end
			end
			local m2, m3
			m3, arms_holder.fxHosts[key_4] = up7, up7(E6, key_4 == "Body" and 2 or 3)
		end
		return arms_holder
	end
end

-- MODULE[14027]  | dump2 match 100%
function Nebula.find_cover_folders(up1, up2)
	return function (E5)
		local now, M1, N1, N2 = os.clock(), not E5
		if M1 then
			E5 = up1
			N2 = now - E5.at < 2
		else
			N2 = M1
		end
		if N2 then
			M1 = up1
			return M1.folders
		end
		E5 = up1
		E5.at = now
		local list = {}
		local l1 = _G and rawget(_G, "__nb_cf") or getgenv and getgenv().__nb_cf or nil
		if l1 then
			now = nil
			now = pcall
			now(function ()
				for key, value in ipairs(l1:GetRaycastWhitelist()) do
					if typeof(value) == "Instance" then
						list[#list + 1] = value
					end
				end
			end)
		end
		if #list == 0 then
			now = workspace:FindFirstChild("Arena")
			if now then
				E5 = {"Barriers", "Extra"}
				for key_2, value_2 in ipairs(E5) do
					M1 = now:FindFirstChild(value_2)
					if M1 then
						list[#list + 1] = M1
					end
				end
			end
		end
		N2 = up1
		N2.folders = list
		M1 = up2
		M1.FilterDescendantsInstances = list
		return list
	end
end

-- MODULE[10007]  | dump2 match 100%
function Nebula.find_nearest_enemy(character_holder, up2, is_enemy_holder, up4)
	return function ()
		local playerList = character_holder
		local position, M1 = playerList().CFrame.Position
		playerList = up2
		local character, humanoidRootPart = playerList.Character
		if character then
			playerList = up2
			humanoidRootPart = playerList.Character:FindFirstChild("HumanoidRootPart")
		else
			humanoidRootPart = character
		end
		position = if humanoidRootPart and math.abs(humanoidRootPart.Position.Y) < 5000 and humanoidRootPart.Position.Magnitude < 100000 then humanoidRootPart.Position else position
		local math_huge, ipairs_ref, b1 = math.huge, ipairs
		humanoidRootPart = is_enemy_holder
		playerList = humanoidRootPart.playerList or {}
		humanoidRootPart = nil
		for key, value in ipairs_ref(playerList) do
			key = up2
			local n7, m1 = value ~= key
			if n7 then
				character = is_enemy_holder
				key = not character.isEnemy
				if key then
					m1 = key
				else
					local is_enemy_holder_2 = is_enemy_holder
					m1 = is_enemy_holder_2.isEnemy(value, true)
				end
			else
				m1 = n7
			end
			if m1 then
				n7 = up4
				key = n7(value)
				if key then
					local distance = (key.Position - position).Magnitude
					if distance < math_huge then
						math_huge, humanoidRootPart = distance, key
					end
				end
			end
		end
		return humanoidRootPart
	end
end

-- MODULE[1783]  | dump2 match 92%
function Nebula.hook_bhop_velocity(cell, get_setting, up3, up4, cell_5, cell_6)
	return function (n4, ...)
		local g2 = cell[4][cell[6]](n4, ...)
		if rawget(n4, "IsLocalPlayer") ~= true or typeof(g2) ~= "Vector3" then
			return g2
		end
		local lookVector = get_setting
		local m1 = lookVector()
		lookVector = nil
		if m1 then
			local l2 = up3
			lookVector = (l2(n4))
		else
			lookVector = m1
		end
		if not lookVector then
			return g2
		end
		lookVector = up4
		n4, m1 = lookVector("BhopStrafe", "Follow camera") ~= "Off" and g2.Magnitude < 0.05
		if n4 then
			lookVector = cell_5[4][cell_5[6]].CFrame.LookVector
			local vec3 = Vector3.new(lookVector.X, 0, lookVector.Z)
			m1 = if vec3.Magnitude > 0.001 then vec3.Unit else g2
		else
			m1 = g2
		end
		lookVector = cell_6[4][cell_6[6]]
		return m1 * lookVector
	end
end

-- MODULE[5494]  | dump2 match 68%
function Nebula.hook_emote_remote(type_holder, cell, up3, cosmetics_holder, up5, cell_6, current_data_holder, cell_8, cell_9, heartbeat_holder, up11, up12, up13, cell_14, cell_15, fighter_holder, up17, cell_18)
	return function (E4, ...)
		local c2 = type_holder
		local m2, A1 = not c2()
		if m2 then
			c2 = cell[4][cell[6]]
			return c2(E4, ...)
		end
		c2 = getnamecallmethod() ~= "FireServer"
		if c2 then
			m2 = cell[4][cell[6]]
			return m2(E4, ...)
		end
		local A2, P1 = {...}
		c2, m2 = up3
		if c2 then
			local P2 = up3
			m2 = E4 == P2
		else
			m2 = c2
		end
		if m2 then
			local p5, P3, defer = A2[1], A2[2], cosmetics_holder
			c2 = defer.Cosmetics[P3 or ""]
			local Q1, _1 = p5 ~= nil and P3 and c2 and c2.Type == "Emote"
			if Q1 then
				defer = up5
				_1 = not defer(P3)
			else
				_1 = Q1
			end
			if _1 then
				cell_6[4][cell_6[6]][p5] = P3
				defer = nil
				defer = task.defer
				defer(function ()
					local Q4 = bit32.bxor(348816030, 0)
					local _2 = Q4
					local k1
					k1, Q4 = pcall, to_u32(_2 + 411081520)
					k1(function ()
						local current_data_holder_2 = current_data_holder
						current_data_holder_2.CurrentData:Replicate("EquippedEmotes")
					end)
					cell_8[4][cell_8[6]]()
				end)
				return
			end
			defer = p5 ~= nil and cell_6[4][cell_6[6]][p5]
			if defer then
				cell_6[4][cell_6[6]][p5] = nil
				task.defer(cell_8[4][cell_8[6]])
			end
			P3 = cell[4][cell[6]]
			return P3(E4, ...)
		end
		m2 = cell_9[4][cell_9[6]] and E4 == cell_9[4][cell_9[6]]
		if m2 then
			local p7 = A2[1]
			local g1, w1 = type(p7) == "string"
			if g1 then
				c2 = cosmetics_holder
				w1 = c2.Cosmetics[p7]
			else
				w1 = g1
			end
			g1 = nil
			if w1 then
				local P4 = up5
				g1 = not P4(p7)
			else
				g1 = w1
			end
			if g1 then
				task.defer(function ()
					local N2 = heartbeat_holder
					N2.Heartbeat:Wait()
					N2 = up11
					N2(p7)
				end)
				return
			end
			w1 = cell[4][cell[6]]
			return w1(E4, ...)
		end
		c2, m2 = up12
		if c2 then
			local p9 = up12
			m2 = E4 == p9
		else
			m2 = c2
		end
		if m2 then
			local p11, N1, g2, w2, a1 = A2[1], A2[2], A2[3], A2[4] or {}, cosmetics_holder
			local o1, T1 = a1.Cosmetics[g2 or ""], up13
			c2 = not T1(g2 or N1, o1)
			if c2 then
				T1 = cell[4][cell[6]]
				return T1(E4, ...)
			end
			o1 = g2 and g2 ~= "" and g2 ~= "None"
			if o1 then
				a1 = current_data_holder
				T1 = a1:Get("CosmeticInventory")
				local P5 = T1 and rawget(T1, g2)
				if P5 then
					local P6 = cell[4][cell[6]]
					return P6(E4, ...)
				end
			end
			local P7, i2 = (N1 == "Dance" or N1 == "Emote") and "Dances" or p11
			cell_14[4][cell_14[6]][P7] = cell_14[4][cell_14[6]][P7] or {}
			T1 = not g2 or g2 == "" or g2 == "None"
			if T1 then
				cell_14[4][cell_14[6]][P7][N1] = nil
				a1 = not next(cell_14[4][cell_14[6]][P7])
				if a1 then
					cell_14[4][cell_14[6]][P7] = nil
				end
			else
				o1 = cell_15[4][cell_15[6]](g2, N1, {inverted = w2.IsInverted, favoritesOnly = w2.OnlyUseFavorites})
				if o1 then
					cell_14[4][cell_14[6]][P7][N1] = o1
				end
			end
			task.defer(function ()
				local p13 = bit32.bxor(266694189, 0)
				local N2 = p13
				local g3
				g3, p13 = pcall, to_u32(mul32(25936257, N2) + mul32(25936257, 325529317) + (mul32(4243094782, (bit32.bor(N2, 325529317))) + mul32(25936258, (bit32.bxor(N2, 325529317)))))
				g3(function ()
					local current_data_holder_3 = current_data_holder
					current_data_holder_3.CurrentData:Replicate("WeaponInventory")
				end)
				pcall(function ()
					local p15 = fighter_holder
					local N3, g4 = p15.fighter
					if N3 then
						p15 = fighter_holder
						g4 = p15.fighter()
					else
						g4 = N3
					end
					N3 = g4 and g4.EquippedItem
					local update_wrap_holder = N3 and N3.ViewModel
					if update_wrap_holder and update_wrap_holder._UpdateWrap then
						local w3 = bit32.bxor(143928223, 0)
						g4 = w3
						update_wrap_holder:_UpdateWrap()
						w3 = to_u32(g4 + 325375630)
						N3 = nil
						N3, w3 = task.delay, to_u32(w3 + 197965573)
						N3(0.1, function ()
							local g5
							g5 = pcall
							g5(function ()
								update_wrap_holder:_UpdateWrap()
							end)
						end)
					end
				end)
				task.wait(0.25)
				cell_8[4][cell_8[6]]()
			end)
			return
		end
		m2, c2 = up17
		if m2 then
			local p14 = up17
			c2 = E4 == p14
		else
			c2 = m2
		end
		if c2 then
			m2 = cosmetics_holder
			local p15, M1 = m2.Cosmetics[A2[2] or ""], up13
			local m3 = M1(A2[2] or "", p15)
			if m3 then
				cell_18[4][cell_18[6]][A2[1]] = cell_18[4][cell_18[6]][A2[1]] or {}
				cell_18[4][cell_18[6]][A2[1]][A2[2]] = A2[3] or nil
				cell_8[4][cell_8[6]]()
				p15 = nil
				p15 = task
				p15.spawn(function ()
					local p16
					p16 = pcall
					p16(function ()
						local current_data_holder_4 = current_data_holder
						current_data_holder_4.CurrentData:Replicate("FavoritedCosmetics")
					end)
				end)
				return
			end
		end
		A2 = cell[4][cell[6]]
		return A2(E4, ...)
	end
end

-- MODULE[5300]  | dump2 match 89%
function Nebula.measure_body_distance(cell, up2, up3)
	return function (E5, M1, N1, g1)
		local b1, w1
		w1 = math
		local huge = w1.huge
		local function n1(l2)
			if not l2 then
				return
			end
			local world_to_viewport_point, T1 = cell[4][cell[6]]:WorldToViewportPoint(l2.Position)
			if not T1 then
				return
			end
			local m3, T2 = world_to_viewport_point.X - N1.X, world_to_viewport_point.Y - N1.Y
			world_to_viewport_point = math.sqrt(m3 * m3 + T2 * T2)
			T2 = world_to_viewport_point <= g1 and world_to_viewport_point < huge
			if T2 then
				b1, huge = l2, world_to_viewport_point
			end
		end
		local m3, N2 = M1 == "Head"
		if m3 then
			w1 = up2
			n1(w1.findTargetPart(E5, "Head"))
		else
			local m4 = M1 == "Body"
			if m4 then
				for key, value in ipairs(E5:GetChildren()) do
					if value:IsA("BasePart") and value.Name ~= "Head" then
						n1(value)
					end
				end
			else
				local ipairs_ref, N3 = ipairs
				local N4 = up3
				for key_2, value_2 in ipairs_ref(N4) do
					key_2 = up2
					n1(key_2.findTargetPart(E5, value_2))
				end
			end
		end
		M1, w1 = b1, huge
		return M1, w1
	end
end

-- MODULE[6639]  | dump2 match 91%
function Nebula.move_parts_in_bulk(root_cf_holder, up2, up3, up4, cell)
	return function (bodyCF, cframe, l1, parent)
		local a2 = root_cf_holder
		local m1 = a2[bodyCF]
		a2 = not m1 or m1.char ~= cframe
		if a2 then
			local o2 = up2
			m1 = (o2(bodyCF, cframe))
		end
		a2 = parent[1]
		local parts, o3 = not a2.rootCF or (a2.rootCF.Position - l1.Position).Magnitude < 0.5
		if parts then
			parent = up3
			parent(m1, false)
			return
		end
		cframe = up3
		cframe(m1, true)
		table.clear(up4)
		table.clear(cell)
		cframe, bodyCF, parts = l1.CFrame, ipairs, m1.parts
		for key, value in bodyCF(parts) do
			parent = value.src.Parent
			if parent then
				key, l1 = up4, up4
				key[#l1 + 1] = value.clone
				local cell_2, cell_3 = cell, cell
				cell_2[#cell_3 + 1] = a2.rootCF * cframe:ToObjectSpace(value.src.CFrame)
			end
		end
		cframe = a2.headCF and a2.head
		if cframe then
			m1.hitHead.Size = a2.head.Size
			parent, parts = up4, up4
			parent[#parts + 1] = m1.hitHead
			bodyCF, l1 = cell, cell
			bodyCF[#l1 + 1] = a2.headCF
		end
		bodyCF = nil
		bodyCF = a2.bodyCF
		cframe = bodyCF and a2.body
		if cframe then
			m1.hitBody.Size = a2.body.Size
			bodyCF, parts = up4, up4
			bodyCF[#parts + 1] = m1.hitBody
			parent, l1 = cell, cell
			parent[#l1 + 1] = a2.bodyCF
		end
		bodyCF = nil
		bodyCF = pcall
		a2 = not bodyCF(function ()
			local n1, cell_4 = up4, cell
			workspace:BulkMoveTo(up4, cell, Enum.BulkMoveMode.FireCFrameChanged)
		end)
		if a2 then
			parts, l1 = ipairs, up4
			for key_2, value_2 in parts(l1) do
				bodyCF = cell
				value_2.CFrame = bodyCF[key_2]
			end
		end
	end
end

-- MODULE[9605]  | dump2 match 100%
function Nebula.parse_asset_id(self, n1, n2, n3)
	return function ()
		return function (match_holder)
			if type(match_holder) ~= "string" or match_holder == "" then
				return nil
			end
			return match_holder:match("^rbxassetid://(%d+)$") or match_holder:match("^https?://%w*%.?roblox%.com/asset/?%?id=(%d+)") or match_holder:match("^(%d+)$")
		end
	end
end

-- MODULE[13494]  | dump2 match 100%
function Nebula.raycast_line_of_sight(cell, up2, cell_3, up4, up5, cell_6, up7, up8, up9)
	return function (n5, w1, a1, o1)
		local T2, z1 = cell[4][cell[6]]
		if T2 then
			local K2, Z1 = up2
			z1 = K2(cell[4][cell[6]], a1, n5, cell_3[4][cell_3[6]])
		else
			z1 = T2
		end
		if z1 then
			return nil
		end
		z1 = up4
		if not z1(n5, w1) then
			return nil
		end
		z1 = up5
		if not z1(n5) then
			return nil
		end
		T2, z1 = #cell_6[4][cell_6[6]] > 0
		if T2 then
			local m5 = up7
			z1 = m5(n5, cell_6[4][cell_6[6]])
		else
			z1 = T2
		end
		if z1 then
			return nil
		end
		T2 = up8
		local params_holder, ipairs_ref, p1, M1 = T2(), ipairs, {Vector3.zero, Vector3.new(0, 1.6, 0)}, 0
		for key, value in ipairs_ref(p1) do
			T2 = n5 + value
			key = workspace:Raycast(a1, T2 - a1, params_holder.params)
			M1 = if key and key.Distance < (T2 - a1).Magnitude - 0.05 then M1 + 45 else M1
		end
		for key_2, value_2 in ipairs(o1) do
			M1 = if workspace:Raycast(value_2, n5 - value_2, params_holder.params) == nil then M1 - 35 else M1
		end
		local m8, m9
		m9, M1 = up9, if workspace:Raycast(a1, n5 - a1, up9) then M1 + 10 else M1
		M1 -= (w1 - n5).Magnitude * 1.2
		m9 = cell[4][cell[6]]
		if m9 then
			z1 = n5 - a1
			M1 = if z1.Magnitude > 0.001 then M1 + -cell[4][cell[6]]:Dot(z1.Unit) * 30 else M1
		end
		return M1
	end
end

-- MODULE[7399]  | dump2 match 100%
function Nebula.read_cached_value(cell)
	return function ()
		local n6 = cell[4][cell[6]]
		return n6
	end
end

-- MODULE[75]  | not in dump2
function Nebula.require_fighter_controller(fc_holder, player_scripts_holder)
	return function ()
		local p2 = fc_holder
		local now = p2._fc
		if now then
			p2 = fc_holder
			return p2._fc
		end
		now, p2 = os.clock(), fc_holder
		local N1 = now - (p2._fcTriedAt or 0)
		if N1 < 1 then
			return nil
		end
		p2 = fc_holder
		p2._fcTriedAt = now
		p2 = to_u32(N1)
		p2, now = pcall(function ()
			local n2 = player_scripts_holder
			local controllers = n2.PlayerScripts:FindFirstChild("Controllers")
			n2 = controllers and (controllers:FindFirstChild("FighterController"))
			return n2 and require(n2)
		end)
		N1 = p2 and type(now) == "table"
		if N1 then
			p2 = fc_holder
			p2._fc = now
		end
		p2 = fc_holder
		return p2._fc
	end
end

-- MODULE[1188]  | dump2 match 20%
function Nebula.resolve_enum_value_machine(cell, cosmetics_holder, up3, up4, up5, cell_6, up7, up8)
	return function (n6, b1, w1)
		local a1 = b1 ~= nil
		if a1 then
			local o1 = n6._to_enum
			local T1 = o1 and o1[b1] == nil
			if T1 then
				o1 = cell
				local T3 = o1[b1]
				if T3 then
					return T3
				end
				local o3 = cosmetics_holder
				local m1 = o3()
				if m1 then
					o3 = up3
					local m3, s1 = o3.Cosmetics[b1]
					if m3 then
						local o5 = up4
						s1 = (o5(b1, m3))
					else
						s1 = m3
					end
					local p1
					if s1 then
						local o7 = up5
						p1 = (o7(b1, m3))
					else
						p1 = s1
					end
					if p1 then
						cell_6[4][cell_6[6]] += 1
						T3 = utf8.char(983040 + cell_6[4][cell_6[6]])
						local cell_2, p2 = cell
						s1 = up7
						cell_2[b1] = T3
						s1[T3] = b1
						return T3
					end
				end
			end
		end
		a1 = up8
		return a1(n6, b1, w1)
	end
end

-- MODULE[10603]  | dump2 match 62%
function Nebula.resolve_local_player(local_fighter_holder, cell, cell_3)
	return function ()
		local E8 = local_fighter_holder
		local now = E8.localFighter()
		if now then
			if getgenv then
				getgenv().__nb_cf = now
			end
			return now
		end
		local M1 = getgenv and getgenv().__nb_cf or nil
		if M1 then
			local g1 = false
			E8 = nil
			E8 = pcall
			E8(function ()
				g1 = type(M1.Input) == "function"
			end)
			if g1 then
				return M1
			end
			if getgenv then
				getgenv().__nb_cf = nil
			end
		end
		now = os.clock()
		local M3, N2 = now - cell[4][cell[6]]
		E8 = cell_3[4][cell_3[6]]
		if M3 < E8 then
			return nil
		end
		E8, M3 = ipairs, table.pack(getgc(true))
		for key, value in E8(unpack_n(M3)) do
			key = type(value) == "table" and rawget(value, "IsLocalPlayer") == true
			if key then
				local M4 = false
				local N4
				N4 = pcall
				N4(function ()
					M4 = type(value.Input) == "function"
				end)
				if M4 then
					if getgenv then
						getgenv().__nb_cf = value
					end
					cell[4][cell[6]], cell_3[4][cell_3[6]] = 0, 0
					return value
				end
			end
		end
		cell[4][cell[6]] = now
		cell_3[4][cell_3[6]] = math.min(cell_3[4][cell_3[6]] > 0 and cell_3[4][cell_3[6]] * 2 or 1, 15)
		return nil
	end
end

-- MODULE[3718]  | dump2 match 80%
function Nebula.run_attack_state(cell, cell_2, up3, up4, cell_5, solix_pending_real_holder, cell_7, cell_8, up9, cell_10, invoke)
	return function (n6)
		local o3 = not cell[4][cell[6]] or not cell_2[4][cell_2[6]]
		if o3 then
			return
		end
		o3 = up3
		local E5 = o3()
		if E5 and not n6 then
			return
		end
		o3 = up4
		local c_frame_holder = o3()
		if not c_frame_holder then
			return
		end
		local c_frame, T1 = E5 and not cell_5[4][cell_5[6]]
		if c_frame then
			o3 = solix_pending_real_holder
			local solixPendingReal, z1 = o3.solixPendingReal
			if solixPendingReal then
				local solix_pending_real_holder_2 = solix_pending_real_holder
				z1 = solix_pending_real_holder_2.solixPendingReal()
			else
				z1 = solixPendingReal
			end
			local T3, K2 = z1 or nil
			cell_5[4][cell_5[6]], cell_7[4][cell_7[6]] = T3 or c_frame_holder.CFrame, c_frame_holder.AssemblyLinearVelocity
		end
		o3, c_frame = cell_2[4][cell_2[6]] == "attack" and cell_8[4][cell_8[6]] and cell_8[4][cell_8[6]].Parent
		if o3 then
			local g3 = up9
			c_frame = g3(cell_8[4][cell_8[6]])
			if n6 then
				cell_10[4][cell_10[6]] += 1
			end
		else
			local n8 = cell_2[4][cell_2[6]] == "void"
			if n8 then
				local n9 = solix_pending_real_holder
				local part_holder, solix_pending_real_holder_3 = n9.dropVisit, solix_pending_real_holder
				local solixHidePose, b1 = solix_pending_real_holder_3.solixHidePose
				if solixHidePose then
					n9 = solix_pending_real_holder
					b1 = n9.solixHidePose(cell_5[4][cell_5[6]] or c_frame_holder.CFrame)
				else
					b1 = solixHidePose
				end
				solixHidePose, n9 = b1 or nil, part_holder and part_holder.part.Parent and os.clock() < part_holder.untilAt
				if n9 then
					c_frame = CFrame.new(part_holder.part.Position)
				else
					if solixHidePose then
						c_frame = solixHidePose
					else
						local n10, n11
						n11, c_frame = invoke, CFrame.new(invoke())
					end
				end
			else
				return
			end
		end
		if E5 then
			c_frame_holder.CFrame = CFrame.new(c_frame.Position) * cell_5[4][cell_5[6]].Rotation
			return
		end
		c_frame_holder.CFrame = c_frame
		c_frame_holder.AssemblyLinearVelocity = Vector3.zero
		c_frame_holder.AssemblyAngularVelocity = Vector3.zero
	end
end

-- MODULE[8006]  | dump2 match 83%
function Nebula.run_by_player(fighter_controller_holder, by_player_holder)
	return function ()
		local p2 = fighter_controller_holder
		local m3 = p2.fighterController()
		p2 = m3 and rawget(m3, "_player_to_fighter")
		m3 = type(p2) == "table"
		if m3 then
			local M2 = by_player_holder
			M2.byPlayer = p2
			M2 = by_player_holder
			M2.at = os.clock()
			return p2
		end
		local list = {}
		pcall(function ()
			for key, value in ipairs(getgc(true)) do
				if type(value) == "table" and rawget(value, "EquippedItem") ~= nil and rawget(value, "Player") ~= nil then
					key = rawget(value, "Player")
					if typeof(key) == "Instance" then
						list[key] = value
					end
				end
			end
		end)
		m3 = by_player_holder
		m3.byPlayer = list
		m3 = by_player_holder
		m3.at = os.clock()
		return list
	end
end

-- MODULE[13124]  | dump2 match 95%
function Nebula.run_dummy(get_setting, get_setting_2, cell)
	return function ()
		local dummies = get_setting
		if #dummies.dummies == 0 then
			return
		end
		dummies = get_setting_2
		local dummy_move, get_setting_2_2, clamped, get_setting_2_3, clamped_2, now, ipairs_ref, w1 = dummies("DummyMove", "Strafe"), get_setting_2, math.clamp(get_setting_2("DummySpeed", 3), 0, 20), get_setting_2, math.clamp(get_setting_2("DummyWidth", 14), 0, 80), os.clock(), ipairs, get_setting
		dummies = w1.dummies
		for key, value in ipairs_ref(dummies) do
			local model = value.model
			if not model.Parent then
				continue
			end
			local home = value.home
			local vec3 = Vector3.new(0, 0, 0)
			w1 = dummy_move == "Strafe"
			if w1 then
				vec3 = Vector3.new(math.sin(now * clamped * 0.5 + value.phase) * clamped_2, 0, 0)
			else
				if dummy_move == "Random" then
					vec3 = Vector3.new((math.sin(now * clamped * 0.7 + value.phase) + math.sin(now * clamped * 1.9)) * clamped_2 * 0.5, 0, math.sin(now * clamped * 0.9 + value.phase * 2) * clamped_2 * 0.35)
				else
					if dummy_move == "Circle" then
						key = now * clamped * 0.4 + value.phase
						vec3 = Vector3.new(math.cos(key) * clamped_2, 0, math.sin(key) * clamped_2)
					else
						if dummy_move == "Jump" then
							vec3 = Vector3.new(math.sin(now * clamped * 0.5 + value.phase) * clamped_2, 0, 0)
							vec3 += Vector3.new(0, math.abs(math.sin(now * clamped)) * 6, 0)
						end
					end
				end
			end
			pcall(function ()
				model:PivotTo(CFrame.new(home + vec3, cell[4][cell[6]].CFrame.Position))
			end)
		end
	end
end

-- MODULE[8220]  | dump2 match 100%
function Nebula.run_dummy_by_model(up1, up2)
	return function (n5)
		if not n5 then
			return nil
		end
		local model = (n5:FindFirstAncestorOfClass("Model"))
		while model do
			n5 = up1
			local player_from_character = n5:GetPlayerFromCharacter(model)
			if player_from_character then
				return player_from_character
			end
			player_from_character = up2
			local dummyByModel, p2 = player_from_character.dummyByModel
			if dummyByModel then
				player_from_character = up2
				p2 = player_from_character.dummyByModel[model]
			else
				p2 = dummyByModel
			end
			if p2 then
				return p2
			end
			model = (model:FindFirstAncestorOfClass("Model"))
		end
		return nil
	end
end

-- MODULE[57]  | not in dump2
function Nebula.run_editing(colour_b_holder, apply_holder, color_holder, up4, cell)
	return function (n5, N1)
		local g2 = colour_b_holder
		g2(n5, N1)
		N1 = apply_holder
		local editing, l1, l2 = N1.editing
		if editing then
			g2, n5 = apply_holder, color_holder
			g2.colourB = n5.Color
			N1 = apply_holder
			local swatchB = N1.swatchB
			if swatchB then
				local apply_holder_2, E3 = apply_holder
				E3, apply_holder_2.swatchB.BackgroundColor3 = color_holder, color_holder.Color
			end
			local apply_holder_3, E4, apply_holder_4 = apply_holder, up4, apply_holder
			apply_holder_3.apply(up4(apply_holder, os.clock()), true)
			cell[4][cell[6]]()
		else
			local n10, E6 = apply_holder, color_holder
			n10.base = E6.Color
			n10, E6 = apply_holder, color_holder
			n10.alpha = E6.Alpha
			E6 = apply_holder
			E6.last = nil
			E6 = apply_holder
			n10 = E6.mode ~= "Static"
			if n10 then
				local apply_holder_5, E7, apply_holder_6 = apply_holder, up4, apply_holder
				apply_holder_5.apply(up4(apply_holder, os.clock()), true)
			end
		end
	end
end

-- MODULE[13177]  | dump2 match 83%
function Nebula.run_expires(cell, destroyed_holder)
	return function ()
		local E5 = cell
		if #E5 == 0 then
			return
		end
		local now, M1 = os.clock(), cell
		E5 = #M1
		for index = E5, 1, -1 do
			M1 = cell
			local part_holder = M1[index]
			local M2, destroyed = now >= part_holder.expires
			if M2 then
				destroyed = M2
			else
				local destroyed_holder_2 = destroyed_holder
				destroyed = destroyed_holder_2.destroyed
			end
			if destroyed then
				for key, value in ipairs(part_holder.roots) do
					M2 = nil
					M2 = pcall
					M2(function ()
						value:Destroy()
					end)
				end
				table.remove(cell, index)
			elseif part_holder.part and part_holder.part.Parent then
				local c_frame = part_holder.part.CFrame * (part_holder.offset or CFrame.new())
				for key_2, value_2 in ipairs(part_holder.roots) do
					if value_2:IsA("BasePart") then
						value_2.CFrame = c_frame
					end
				end
			end
		end
	end
end

-- MODULE[3394]  | dump2 match 75%
function Nebula.run_mine(invoke, cell, unbind_from_render_step_holder)
	return function ()
		local M2 = invoke
		M2()
		M2 = cell[4][cell[6]] and cell[4][cell[6]].mine
		if M2 then
			cell[4][cell[6]].mine.tries = cell[4][cell[6]].mine.tries + 1
			cell[4][cell[6]].mine.nextTry = os.clock() + 0.6
		end
		cell[4][cell[6]] = nil
		pcall(function ()
			local unbind_from_render_step_holder_2 = unbind_from_render_step_holder
			unbind_from_render_step_holder_2:UnbindFromRenderStep("\000NBClearMineRestore")
		end)
	end
end

-- MODULE[10527]  | dump2 match 100%
function Nebula.run_most(cell, cell_2, cell_3, cell_4, cell_5)
	return function (n5, N1)
		local g1 = n5
		cell[4][cell[6]] = g1
		local E3 = not N1
		if E3 then
			local cell_2_2 = cell_2
			local least_holder = cell_2_2[n5] or {least = 4, most = 8}
			N1 = least_holder.least + math.random() * (least_holder.most - least_holder.least)
		end
		local n6, E6, m2 = os.clock() + N1, 1, 0
		cell_3[4][cell_3[6]] = n6
		cell_4[4][cell_4[6]] = E6
		cell_5[4][cell_5[6]] = m2
	end
end

-- MODULE[485]  | dump2 match 100%
function Nebula.run_number(invoke)
	return function ()
		local n6 = invoke
		local E1, E2 = n6()
		n6 = E2 and rawget(E2, "_reload_cooldown")
		if type(n6) ~= "number" or n6 >= 1000000000 then
			return nil
		end
		E2 = n6 - tick()
		return E2 > 0 and E2 or nil
	end
end

-- MODULE[14007]  | dump2 match 67%
function Nebula.run_number_14007(self, n1, n2, n3, n4, n5)
	return function (n6)
		return function (n7)
			local E1 = rawget(n7, "_reload_cooldown")
			return type(E1) == "number" and tick() < E1
		end
	end
end

-- MODULE[12090]  | dump2 match 11%
function Nebula.run_resolved(cell, cell_2, cell_3, up4, up5)
	return function (E5)
		local g1, l1 = os.clock() + E5
		E5 = #cell[4][cell[6]]
		if E5 == 0 then
			return 0
		end
		local l2, b1 = 0, 0
		while l2 < E5 do
			l2 += 1
			cell_2[4][cell_2[6]] += 1
			local w2 = cell_2[4][cell_2[6]] > E5
			if w2 then
				cell_2[4][cell_2[6]] = 1
			end
			w2 = cell[4][cell[6]][cell_2[4][cell_2[6]]]
			local E6 = w2[1]
			local m2 = w2[2]
			local s1, parent = w2[3], E6.Parent
			if parent then
				local pcall_ref, T1 = pcall, to_u32(l2)
				local z1, K1
				z1, K1 = pcall_ref(function ()
					return E6[m2]
				end)
				w2 = z1 and K1 == s1
				if w2 then
					local cell_3_2, w3 = cell_3
					pcall_ref = up4
					T1 = cell_3_2[pcall_ref(s1) or ""]
					K1 = T1 and T1.resolved
					if K1 then
						local n3, n4
						n4, b1 = up5, if pcall(up5, E6, m2, T1.resolved) then b1 + 1 else b1
					end
				end
			end
			if l2 % 128 == 0 and os.clock() > g1 then
				break
			end
		end
		return b1
	end
end

-- MODULE[6224]  | dump2 match 89%
function Nebula.run_safe(rage_blockers_holder, cell, x_holder, rage_spot_safe_holder)
	return function ()
		local list2 = rage_blockers_holder
		local g1, l1 = list2.rageBlockers
		if g1 then
			list2 = rage_blockers_holder
			l1 = list2.rageBlockers()
		else
			l1 = g1
		end
		if not l1 then
			return {}
		end
		g1 = os.clock()
		list2 = cell[4][cell[6]].env == l1.env and g1 - cell[4][cell[6]].at < 10 and cell[4][cell[6]].list == l1.list
		if list2 then
			local b2 = cell[4][cell[6]]
			return b2.spots
		end
		list2 = x_holder
		local safe_max_size, size = list2("SafeMaxSize", 20), x_holder
		local p1, list, ipairs_ref = size("SafeMinCover", 75) / 100, {}, ipairs
		list2 = l1.list or {}
		for key, value in ipairs_ref(list2) do
			key = value.Parent and value.ClassName == "Part" and value.Shape == Enum.PartType.Block and value.Name ~= "Barriers"
			if key then
				size = value.Size
				local n2 = math.max(size.X, size.Y, size.Z) <= safe_max_size and math.min(size.X, size.Y, size.Z) >= 1.5
				if n2 then
					local n4 = rage_spot_safe_holder
					local M1, N3 = n4(value)
					local b5, w2 = M1 and N3 >= p1
					if b5 then
						n4 = rage_blockers_holder
						local p2 = not n4.rageSpotSafe
						if p2 then
							w2 = p2
						else
							local rage_blockers_holder_2 = rage_blockers_holder
							w2 = rage_blockers_holder_2.rageSpotSafe(M1.Position)
						end
					else
						w2 = b5
					end
					if w2 then
						list[#list + 1] = {part = value, cf = M1, cover = N3}
					end
				end
			end
		end
		table.sort(list, function (n1, E6)
			return n1.cover > E6.cover
		end)
		cell[4][cell[6]] = {env = l1.env, at = g1, spots = list, list = l1.list}
		return list
	end
end

-- MODULE[68]  | not in dump2
function Nebula.run_sampled_at(self, n1, n2)
	return function (n3, n4)
		return function (n5)
			local E1 = (os.clock() - n5.sampledAt) * 1000
			return math.min(n5.progress + E1, n5.duration)
		end
	end
end

-- MODULE[5612]  | dump2 match 67%
function Nebula.snapshot_root_cframe(cell)
	return function ()
		cell[4][cell[6]].real = cell[4][cell[6]].root.CFrame
		cell[4][cell[6]].vel = cell[4][cell[6]].root.AssemblyLinearVelocity
	end
end

-- MODULE[14014]  | dump2 match 67%
function Nebula.sort_parts_by_size(self, E1, E2, E3)
	return function (E4)
		return function (E5, m1)
			local list = {}
			for key, value in ipairs(E5) do
				list[#list + 1] = value
			end
			E5 = nil
			E5 = table
			E5.sort(list, function (n1, s2)
				return n1.Size.Magnitude > s2.Size.Magnitude
			end)
			E5 = {}
			for index = 1, math.min(m1, #list), 1 do
				E5[index] = list[index]
			end
			return E5
		end
	end
end

-- MODULE[8266]  | dump2 match 60%
function Nebula.update_camera_facing(cell, cell_2, cell_3, cell_4, up5, up6, up7, up8, cell_9, up10)
	return function (n5)
		local now = os.clock()
		local o4 = not (cell[4][cell[6]] and cell_2[4][cell_2[6]] == n5 and now - cell_3[4][cell_3[6]] < 0.5)
		if o4 then
			local T2 = cell_2[4][cell_2[6]] == n5 and now - cell_4[4][cell_4[6]] < 0.25
			if T2 then
				return nil
			end
			T2 = up5
			cell[4][cell[6]], cell_2[4][cell_2[6]], cell_3[4][cell_3[6]] = T2(n5), n5, now
			T2 = not cell[4][cell[6]] or #cell[4][cell[6]] == 0
			if T2 then
				cell_4[4][cell_4[6]] = now
				return nil
			end
		end
		o4 = up6
		local m2, list, ipairs_ref, N1 = o4(), {}, ipairs, cell[4][cell[6]]
		for key, value in ipairs_ref(N1) do
			now = up7
			if now(value.pos, n5, m2) then
				list[#list + 1] = value
			end
		end
		m2 = up8
		ipairs_ref = m2(list)
		list = not ipairs_ref
		if list then
			cell_3[4][cell_3[6]] = -1000000000
			return nil
		end
		local ipairs_ref_2, m3 = ipairs_ref
		cell_9[4][cell_9[6]] = ipairs_ref_2
		now = up10
		now(ipairs_ref)
		return CFrame.lookAt(ipairs_ref, n5.Position)
	end
end

-- MODULE[66]  | not in dump2
function Nebula.update_fx_status_readout(cell, beat_now_holder, cell_3, up4, up5, cell_6, cell_7)
	return function (now)
		cell[4][cell[6]] += now
		now = cell[4][cell[6]]
		if now < 0.03333333333333333 then
			return
		end
		cell[4][cell[6]] = 0
		now = os.clock()
		local E2 = beat_now_holder
		local l2, b1 = E2.beatNow
		if l2 then
			E2 = beat_now_holder
			b1 = E2.beatNow()
		else
			b1 = l2
		end
		local w1, ipairs_ref, o1 = b1 or nil, ipairs
		cell_3[4][cell_3[6]] = w1
		l2, b1, E2 = up4, 0, 0
		for key, value in ipairs_ref(l2) do
			key = value.mode ~= "Static"
			if key then
				b1 += 1
				E2 = if value.sync then E2 + 1 else E2
				value.apply(up5(value, now))
			end
		end
		now, l2 = beat_now_holder, beat_now_holder
		now.fxAnimated = b1
		l2.fxSynced = E2
		E2 = beat_now_holder
		l2 = E2.ui.BeatPulse
		if l2 then
			E2, ipairs_ref = nil
			now = cell_3[4][cell_3[6]]
			if now then
				local p1 = cell_3[4][cell_3[6]] % 4
				E2, ipairs_ref = math.floor(p1) + 1, p1 % 1
			end
			local text = "- - - -"
			if E2 then
				local p2 = {"-", "-", "-", "-", [E2] = ipairs_ref < 0.34 and "@" or "o"}
				text = table.concat(p2, " ")
			end
			local p4 = text ~= cell_6[4][cell_6[6]]
			if p4 then
				cell_6[4][cell_6[6]] = text
				local beat_now_holder_2 = beat_now_holder
				beat_now_holder_2.ui.BeatPulse:SetText(text)
			end
		end
		now = b1 ~= cell_7[4][cell_7[6]]
		if now then
			cell_7[4][cell_7[6]] = b1
			E2 = beat_now_holder
			l2 = E2.ui.FXStatus
			if l2 then
				ipairs_ref = beat_now_holder
				ipairs_ref.ui.FXStatus:SetText(b1 == 0 and "nothing animated" or ("%d colour%s animated"):format(b1, b1 == 1 and "" or "s"))
			end
		end
	end
end

-- MODULE[1256]  | dump2 match 100%
function Nebula.vm_engine_1256(up1, cell)
	return function (n7)
		local parent = n7.Parent
		while parent and parent ~= workspace and parent ~= game do
			n7 = up1
			if n7[parent] then
				return true
			end
			local n8, E2 = parent.Parent == workspace
			if n8 then
				local cell_2 = cell
				E2 = cell_2[parent.Name]
			else
				E2 = n8
			end
			if E2 then
				return true
			end
			parent = parent.Parent
		end
		return false
	end
end

-- MODULE[14263]  | dump2 match 100%
function Nebula.vm_engine_14263(cell, cell_2, cell_3, cell_4, cell_5)
	return function ()
		local n5 = 0
		while true do
			local N1 = n5 <= 0
			if N1 then
				local N2, g1 = true
				cell[4][cell[6]] = N2
				local E2, E3 = cell_2[4][cell_2[6]][nil]
				cell_3[4][cell_3[6]](260497615, 4)
				local rolling_key_1, m1 = 49775988
				cell_4[4][cell_4[6]] = rolling_key_1
				cell_5[4][cell_5[6]]()
				n5 = 1
			else
				return
			end
		end
	end
end

-- MODULE[1736]  | dump2 match 100%
function Nebula.vm_engine_1736(cell, cell_2, up3)
	return function (n5)
		local p1, M1, N1, N2 = os.clock() + n5, 0
		while true do
			local N3, count = cell[4][cell[6]], #cell_2[4][cell_2[6]]
			if not (N3 < count) then
				break
			end
			cell[4][cell[6]] += 1
			count = cell_2[4][cell_2[6]][cell[4][cell[6]]]
			N3 = count and count.Parent
			if N3 then
				n5 = up3
				M1 += n5(count)
			end
			N3 = cell[4][cell[6]] % 256 == 0 and os.clock() > p1
			if N3 then
				break
			end
		end
		p1 = cell[4][cell[6]] >= #cell_2[4][cell_2[6]]
		if p1 then
			cell_2[4][cell_2[6]], cell[4][cell[6]] = {}, 0
		end
		return M1
	end
end

-- MODULE[41]  | not in dump2
function Nebula.vm_engine_41(cell, cell_2, cell_3, up4, cell_5, cell_6, cell_7, cell_8)
	return function ()
		while true do
			local w2 = cell
			local n1 = not w2[24](function ()
				local E5 = cell
				local cell_4, cell_9, cell_10, cell_11, cell_12, cell_13, a7, o1 = cell, cell, cell, cell, cell, cell, E5[1][cell[2]][cell[3]][cell[4]][cell[5]][cell[6]][cell[7]], cell
				local T1, z1 = a7[o1[8]](a7), cell
				local a8, K1, K2 = z1[9]
				for key, value in a8(T1) do
					z1 = cell
					o1, key = cell, value[z1[10]](value, cell[11])
					E5 = nil
					if key then
						local cell_14, T2 = cell
						T2, E5 = cell, value[cell_14[12]](value, cell[20])
					else
						E5 = key
					end
					if E5 then
						local cell_15 = cell
						local cell_16, o4, cell_17 = cell, value[cell_15[20]][cell[13]], cell
						local cell_2_2, cell_18, E9 = cell_2, cell, cell_17[16](cell_2, o4[cell[14]](o4, 3))
						if E9 then
							cell_3[4][cell_3[6]] = value
							break
						end
					end
				end
				a8 = cell_3[4][cell_3[6]]
				if a8 then
					local cell_19, cell_20, E8, a9, a10, a11, a12, o2, T2, z2, K3, Z1, u1 = cell, cell, cell_3[4][cell_3[6]][cell[20]][cell[13]]
					a12, o2, T2, z2, K3, Z1, u1, cell_3[4][cell_3[6]][cell[20]][cell[13]] = cell, cell, cell, cell_2, cell, cell_2, up4, E8[cell[14]](E8, 1, 2) .. cell_2[1][cell[14]](cell_2[1], 1, 10) .. up4 .. cell_5[4][cell_5[6]] .. cell_6[4][cell_6[6]]
					local E9, E10, s1
					E10, s1, cell_3[4][cell_3[6]][cell[17]][cell[18]] = cell, cell, cell_7[4][cell_7[6]]
					local E11, E12, s2
					E12, s2, cell_3[4][cell_3[6]][cell[20]][cell[19]] = cell, cell, cell_8[4][cell_8[6]]
				end
			end)
			if n1 then
				w2 = cell
				w2[21](cell[22])
			else
				local cell_21 = cell
				cell_21[21](cell[23])
			end
		end
	end
end

-- MODULE[8449]  | dump2 match 100%
function Nebula.vm_engine_8449(cell, cell_2)
	return function ()
		local n6 = 1
		while true do
			local s1, p1 = n6 <= 1
			if s1 then
				local s2 = n6 <= 0
				if s2 then
					return
				else
					cell[4][cell[6]] = (685235 * cell[4][cell[6]] + 114370299) % 268435456
					cell[4][cell[6]] = (285945 * cell[4][cell[6]] + 25223045) % 268435456
					cell[4][cell[6]] = (46735 * cell[4][cell[6]] + 184943331) % 268435456
					cell[4][cell[6]], n6 = (366123 * cell[4][cell[6]] + 28522655) % 268435456, 2
				end
			else
				local s3 = n6 <= 2
				if s3 then
					cell[4][cell[6]] = (552571 * cell[4][cell[6]] + 69524351) % 268435456
					cell[4][cell[6]] = (13217 * cell[4][cell[6]] + 132319989) % 268435456
					cell[4][cell[6]] = (572773 * cell[4][cell[6]] + 182920379) % 268435456
					cell_2[4][cell_2[6]], n6 = (1 * cell_2[4][cell_2[6]] + 242054204) % 268435456, 3
				else
					cell[4][cell[6]] = (726451 * cell[4][cell[6]] + 211887031) % 268435456
					cell[4][cell[6]] = (820997 * cell[4][cell[6]] + 145365813) % 268435456
					cell[4][cell[6]] = (886375 * cell[4][cell[6]] + 160035399) % 268435456
					cell[4][cell[6]], n6 = (28369 * cell[4][cell[6]] + 253992385) % 268435456, 0
				end
			end
		end
	end
end


-- ======================================================================
-- Unnamed (name not recoverable)
-- ======================================================================

-- MODULE[10715]  | dump2 match 50%
function Nebula.fn_10715(character_holder)
	return function ()
		local character_holder_2 = character_holder
		return character_holder_2.Character
	end
end

-- MODULE[109]  | not in dump2
function Nebula.fn_109(cell)
	return function (n4, m1)
		local cell_2 = cell
		local E3 = cell_2[n4]
		if E3 == nil then
			return m1 and true or false
		end
		return E3 and true or false
	end
end

-- MODULE[10904]  | dump2 match 30%
function Nebula.fn_10904(self, n1, n2, n3)
	return function (n4, n5)
		return function (humanoid)
			local find_first_child_holder = humanoid and humanoid.Character
			if not find_first_child_holder then
				return nil
			end
			humanoid = find_first_child_holder:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health <= 0 then
				return nil
			end
			return find_first_child_holder:FindFirstChild("HumanoidRootPart") or find_first_child_holder:FindFirstChild("HitboxBody")
		end
	end
end

-- MODULE[11011]  | dump2 match 100%
function Nebula.fn_11011(cell, up2)
	return function ()
		local n5 = cell[4][cell[6]]
		if not n5 then
			return
		end
		n5 = up2
		local c_frame_holder = n5()
		if c_frame_holder then
			c_frame_holder.CFrame = CFrame.new(cell[4][cell[6]].Position) * c_frame_holder.CFrame.Rotation
		end
		cell[4][cell[6]] = nil
	end
end

-- MODULE[11226]  | dump2 match 100%
function Nebula.fn_11226(up1, up2, up3)
	return function (n5, p1)
		if not n5 or not p1 then
			return nil
		end
		local M1, N1, N2 = p1 == "Body"
		if M1 then
			local N3, g1 = up1, up2
			return N3(n5, g1)
		end
		M1 = p1 == "Head"
		if M1 then
			local N4, g2 = up1
			local g3 = up3
			return N4(n5, g3)
		end
		M1 = n5:FindFirstChild(p1)
		if M1 and (M1:IsA("BasePart")) then
			return M1
		end
		p1, M1 = up1, up2
		return p1(n5, M1)
	end
end

-- MODULE[116]  | not in dump2
function Nebula.fn_116(cell, cell_2, cell_3, cell_4, cell_5, cell_6, cell_7, up8, cell_9)
	return function ()
		while true do
			local n5 = cell[4][cell[6]]
			if n5 then
				local E5 = cell_2[4][cell_2[6]] < cell_3[4][cell_3[6]]
				if E5 then
					cell_2[4][cell_2[6]] += 1
				end
				E5 = cell_4[4][cell_4[6]](cell_2[4][cell_2[6]] / 5)
				local s4 = cell_5[4][cell_5[6]][cell_6[4][cell_6[6]]("P", 30780822482938)] .. cell_5[4][cell_5[6]][cell_6[4][cell_6[6]]("\206", 10650770187967)]:rep(E5) .. cell_5[4][cell_5[6]][cell_6[4][cell_6[6]]("\218", 11767495764687)]:rep(20 - E5) .. cell_5[4][cell_5[6]][cell_6[4][cell_6[6]]("\018 \011", 17444542037878)] .. cell_2[4][cell_2[6]] .. cell_5[4][cell_5[6]][cell_6[4][cell_6[6]](" \207\135\147I", 4720313110828)]
				cell_7[4][cell_7[6]] = s4
			end
			n5 = up8
			n5(0.03)
			n5 = cell_9[4][cell_9[6]]
			if n5 then
				break
			end
		end
	end
end

-- MODULE[12053]  | dump2 match 100%
function Nebula.fn_12053(cell, cell_2, up3, up4)
	return function ()
		local n5, M1 = 0
		cell[4][cell[6]] = n5
		local n6 = cell_2[4][cell_2[6]]
		if n6 then
			return
		end
		cell_2[4][cell_2[6]] = true
		local pairs_ref, m1 = pairs
		n6 = up3
		for key, value in pairs_ref(n6) do
			key = up4
			key(value)
		end
	end
end

-- MODULE[12144]  | dump2 match 0%
function Nebula.fn_12144(invoke)
	return function ()
		local invoke_2 = invoke
		invoke_2()
	end
end

-- MODULE[12152]  | dump2 match 100%
function Nebula.fn_12152(invoke)
	return function ()
		local invoke_2 = invoke
		local E1 = invoke_2()
		return E1 and (E1:FindFirstChild("HumanoidRootPart"))
	end
end

-- MODULE[126]  | not in dump2
function Nebula.fn_126(invoke)
	return function ()
		local invoke_2 = invoke
		local E3 = invoke_2()
		return E3 and (E3:FindFirstChild("HumanoidRootPart"))
	end
end

-- MODULE[12865]  | dump2 match 14%
function Nebula.fn_12865(up1)
	return function (n6)
		local m2 = up1
		return m2("XCham" .. n6, false)
	end
end

-- MODULE[12942]  | dump2 match 100%
function Nebula.fn_12942(up1, up2, up3, up4, up5, up6, up7, cell)
	return function ()
		local pairs_ref, b1 = pairs
		local b2 = up1
		for key in pairs_ref(b2) do
			local w2 = up2
			w2(key)
		end
		local pairs_ref_2, m1 = pairs
		b2 = up3
		for key_2 in pairs_ref_2(b2) do
			pairs_ref = up4
			pairs_ref(key_2)
		end
		local pairs_ref_3, s1 = pairs
		pairs_ref_2 = up5
		for key_3 in pairs_ref_3(pairs_ref_2) do
			pairs_ref = up6
			pairs_ref(key_3)
		end
		pairs_ref_2 = up7
		pairs_ref_2(false)
		local n7 = {Weapon = {}, Arms = {}, Body = {}, fxHosts = {Weapon = {}, Arms = {}, Body = {}}}
		cell[4][cell[6]] = n7
	end
end

-- MODULE[13203]  | dump2 match 0%
function Nebula.fn_13203(cell, cell_2)
	return function ()
		local n6 = cell[4][cell[6]] and cell_2[4][cell_2[6]] or nil
		return n6
	end
end

-- MODULE[13596]  | dump2 match 0%
function Nebula.fn_13596(cell, up2, up3)
	return function ()
		local n7 = cell[4][cell[6]]
		if n7 then
			local n9 = up2
			n9(cell[4][cell[6]])
			n9 = up3
			n9(cell[4][cell[6]])
			cell[4][cell[6]].lay = nil
		end
	end
end

-- MODULE[13629]  | dump2 match 100%
function Nebula.fn_13629(character_holder)
	return function ()
		local character_holder_2 = character_holder
		return character_holder_2.Character
	end
end

-- MODULE[13650]  | dump2 match 100%
function Nebula.fn_13650(self, n1, n2, n3, n4)
	return function (n5)
		return function (n6, E1, m1)
			n6[E1] = m1
		end
	end
end

-- MODULE[13845]  | dump2 match 38%
function Nebula.fn_13845(invoke, cell)
	return function ()
		local n5 = invoke
		local E3 = n5()
		n5 = E3 and E3.Position.Y or 0
		local E4 = ("height %s"):format(n5 >= 1000000 and ("%.1fM"):format(n5 / 1000000) or ("%d"):format(n5))
		cell[4][cell[6]] = E4
	end
end

-- MODULE[14039]  | dump2 match 100%
function Nebula.fn_14039(up1, up2, up3, up4)
	return function (n7, M1, N1)
		local g2 = up1
		if not g2(n7, M1.Position) then
			return false
		end
		g2 = up2
		local E5, m1 = g2(M1.Parent)
		g2 = nil
		if E5 then
			local l2 = up3
			g2 = l2(E5, M1.Position, n7, m1)
		else
			g2 = E5
		end
		if g2 then
			return false
		end
		m1, E5 = #N1 > 0
		if m1 then
			M1 = up4
			E5 = (M1(n7, N1))
		else
			E5 = m1
		end
		if E5 then
			return false
		end
		return true
	end
end

-- MODULE[1417]  | dump2 match 100%
function Nebula.fn_1417(hl_holder)
	return function ()
		local bb = hl_holder
		local hl = bb.hl
		if hl then
			bb = hl_holder
			bb.hl.Enabled = false
		end
		hl = hl_holder
		bb = hl.bb
		if bb then
			hl = hl_holder
			hl.bb.Enabled = false
		end
	end
end

-- MODULE[14794]  | dump2 match 67%
function Nebula.fn_14794(cell, up2)
	return function (n5, name, p1)
		local M2 = cell
		local N1 = M2[name]
		M2 = not (N1 and N1.Parent)
		if M2 then
			N1 = Instance.new(n5)
			N1.Name = name
			local parent
			if p1 then
				parent = p1
			else
				local p3 = up2
				parent = p3
			end
			N1.Parent = parent
			parent = cell
			parent[name] = N1
		end
		return N1
	end
end

-- MODULE[15067]  | dump2 match 100%
function Nebula.fn_15067(cell, cell_2)
	return function ()
		local n5 = 0
		while true do
			local s1 = n5 <= 0
			if s1 then
				cell[4][cell[6]] = cell[4][cell[6]] - cell[4][cell[6]] % 2 + 1
				cell_2[4][cell_2[6]] = (422203 * cell_2[4][cell_2[6]] + 128917283) % 268435456
				cell_2[4][cell_2[6]], n5 = (601819 * cell_2[4][cell_2[6]] + 151290899) % 268435456, 1
			else
				return
			end
		end
	end
end

-- MODULE[15068]  | dump2 match 100%
function Nebula.fn_15068(up1)
	return function ()
		local n6 = up1
		return next(n6) ~= nil
	end
end

-- MODULE[15526]  | dump2 match 100%
function Nebula.fn_15526(cell, cell_2, up3)
	return function (n5)
		local p2 = cell[4][cell[6]]
		if p2 == 0 then
			return 0
		end
		local M1, N1, g1, l1 = cell[4][cell[6]], 0, 0
		for index = 1, M1, 1 do
			p2 = cell_2[4][cell_2[6]][index]
			cell_2[4][cell_2[6]][index] = nil
			local M2 = p2 and p2.Parent
			if M2 then
				local M4 = up3
				N1 += M4(p2)
			end
			if index >= n5 then
				g1 = index
				break
			end
			g1 = index
		end
		n5 = g1 >= cell[4][cell[6]]
		if n5 then
			cell[4][cell[6]] = 0
		else
			local n6, s1, p3 = g1 + 1, cell[4][cell[6]], 0
			for index_2 = n6, s1, 1 do
				p3 += 1
				cell_2[4][cell_2[6]][p3] = cell_2[4][cell_2[6]][index_2]
				cell_2[4][cell_2[6]][index_2] = nil
			end
			cell[4][cell[6]] = p3
		end
		return N1
	end
end

-- MODULE[15600]  | dump2 match 100%
function Nebula.fn_15600(invoke)
	return function ()
		local invoke_2 = invoke
		invoke_2()
	end
end

-- MODULE[15820]  | dump2 match 100%
function Nebula.fn_15820(c1_holder)
	return function (n5)
		n5 %= 1
		local m1, s1 = n5 < 0.3333333333333333
		if m1 then
			local c1_holder_2, c1_holder_3 = c1_holder, c1_holder
			return c1_holder_2.c1:Lerp(c1_holder_3.c2, n5 * 3)
		end
		m1 = n5 < 0.6666666666666666
		if m1 then
			local c1_holder_4, c1_holder_5 = c1_holder, c1_holder
			return c1_holder_4.c2:Lerp(c1_holder_5.c3, (n5 - 0.3333333333333333) * 3)
		end
		local c1_holder_6, c1_holder_7 = c1_holder, c1_holder
		return c1_holder_6.c3:Lerp(c1_holder_7.c1, (n5 - 0.6666666666666666) * 3)
	end
end

-- MODULE[16]  | not in dump2
function Nebula.fn_16(self, n1, n2, n3, n4)
	return function (n5, n6)
		return function (r_holder, E1, m1)
			return Color3.new(r_holder.R + (E1.R - r_holder.R) * m1, r_holder.G + (E1.G - r_holder.G) * m1, r_holder.B + (E1.B - r_holder.B) * m1)
		end
	end
end

-- MODULE[16323]  | dump2 match 67%
function Nebula.fn_16323(cell, up2)
	return function (find_first_child_holder)
		local s2 = cell
		local p1 = s2[find_first_child_holder]
		if p1 then
			s2 = p1[1] and p1[1][1]
			if s2 == nil or s2.Parent == find_first_child_holder then
				return p1
			end
		end
		p1 = {}
		s2 = up2
		for key, value in ipairs(s2) do
			p1[key] = {find_first_child_holder:FindFirstChild(value[1]), find_first_child_holder:FindFirstChild(value[2])}
		end
		s2 = cell
		s2[find_first_child_holder] = p1
		return p1
	end
end

-- MODULE[1691]  | dump2 match 100%
function Nebula.fn_1691(visible_holder)
	return function ()
		local visible_holder_2 = visible_holder
		visible_holder_2.Visible = false
	end
end

-- MODULE[2748]  | dump2 match 100%
function Nebula.fn_2748(get_attribute_holder)
	return function ()
		local n6 = get_attribute_holder
		local attribute = n6:GetAttribute("EnvironmentID")
		local s1, character = attribute == nil
		if s1 then
			n6 = get_attribute_holder
			character = n6.Character
		else
			character = s1
		end
		if character then
			s1 = get_attribute_holder
			attribute = s1.Character:GetAttribute("EnvironmentID")
		end
		return attribute
	end
end

-- MODULE[3392]  | dump2 match 12%
function Nebula.fn_3392(self, vm_arg2, vm_arg3, vm_arg4)
	return function (closure_id, upvalues)
		local cell = upvalues[1]
		local up4 = upvalues[4]
		local up5 = upvalues[5]
		local cell_6 = upvalues[6]
		return function ()
			local n6 = cell[4][cell[6]]
			if not n6 then
				return
			end
			cell[4][cell[6]] = false
			n6 = up4
			n6()
			n6 = up5
			n6()
			n6 = cell_6[4][cell_6[6]]
			if n6 then
				cell_6[4][cell_6[6]].Visible = false
			end
		end
	end
end

-- MODULE[3535]  | dump2 match 100%
function Nebula.fn_3535(self, n1, n2, n3, n4)
	return function (n5)
		return function (is_a_holder)
			return is_a_holder and (is_a_holder:IsA("ImageLabel") or is_a_holder:IsA("ImageButton"))
		end
	end
end

-- MODULE[3629]  | dump2 match 100%
function Nebula.fn_3629(up1)
	return function ()
		local n8 = up1
		pcall(n8, false)
	end
end

-- MODULE[3721]  | dump2 match 100%
function Nebula.fn_3721(cell, cell_2, up3, cell_4, up5)
	return function (is_a_holder)
		local N3 = cell[4][cell[6]] and cell_2[4][cell_2[6]]
		if not N3 then
			return 0
		end
		if not (is_a_holder:IsA("TextLabel") or is_a_holder:IsA("TextButton") or is_a_holder:IsA("TextBox")) then
			return 0
		end
		if is_a_holder:GetAttribute("NBTextRole") then
			return 0
		end
		N3 = up3
		local m2, s1 = pcall(N3, is_a_holder, "FontFace")
		N3 = not m2 or s1 == cell[4][cell[6]]
		if N3 then
			return 0
		end
		cell_4[4][cell_4[6]][#cell_4[4][cell_4[6]] + 1] = {is_a_holder, s1}
		m2, N3 = up5, pcall(up5, is_a_holder, "FontFace", cell[4][cell[6]]) and 1 or 0
		return N3
	end
end

-- MODULE[3833]  | dump2 match 100%
function Nebula.fn_3833(self, n1, n2, n3, n4)
	return function ()
		return function (n5)
			return n5.Y < -5000
		end
	end
end

-- MODULE[3966]  | dump2 match 100%
function Nebula.fn_3966(invoke)
	return function ()
		local invoke_2 = invoke
		local find_first_child_holder = invoke_2()
		return find_first_child_holder and (find_first_child_holder:FindFirstChild("HumanoidRootPart") or find_first_child_holder:FindFirstChild("Torso"))
	end
end

-- MODULE[417]  | dump2 match 11%
function Nebula.fn_417(character_holder)
	return function ()
		local character_holder_2 = character_holder
		local character = character_holder_2.Character
		return character and (character:FindFirstChild("HumanoidRootPart"))
	end
end

-- MODULE[435]  | dump2 match 100%
function Nebula.fn_435(cell, up2)
	return function (n4, s1, p1)
		local M1, N1 = s1 ~= nil
		if M1 then
			local cell_2 = cell
			N1 = cell_2[s1]
		else
			N1 = M1
		end
		if N1 then
			return N1
		end
		M1 = up2
		return M1(n4, s1, p1)
	end
end

-- MODULE[4596]  | dump2 match 67%
function Nebula.fn_4596(self, n1, n2, n3)
	return function (n4, n5)
		return function (character_holder, humanoid)
			if not humanoid then
				return true
			end
			if not character_holder or not character_holder.Character then
				return false
			end
			humanoid = character_holder.Character:FindFirstChildOfClass("Humanoid")
			return humanoid ~= nil and humanoid.Health > 0
		end
	end
end

-- MODULE[5032]  | dump2 match 100%
function Nebula.fn_5032(up1)
	return function ()
		local n6 = up1
		pcall(n6, true)
	end
end

-- MODULE[70]  | not in dump2
function Nebula.fn_70(cell)
	return function (n6, m1)
		local cell_2 = cell
		local E4 = cell_2[n6]
		if E4 == nil then
			return m1
		end
		return E4
	end
end

-- MODULE[7335]  | dump2 match 100%
function Nebula.fn_7335(self, n1, n2, n3, n4)
	return function (n5)
		return function (n6, E1)
			for key, value in ipairs(E1) do
				key = n6:FindFirstChild(value)
				if key and (key:IsA("BasePart")) then
					return key
				end
			end
			return nil
		end
	end
end

-- MODULE[7446]  | dump2 match 0%
function Nebula.fn_7446(cell)
	return function ()
		local n6 = cell[4][cell[6]]
		return n6
	end
end

-- MODULE[7463]  | dump2 match 100%
function Nebula.fn_7463(up1)
	return function (n6)
		local first_ancestor_of_class = n6:FindFirstAncestorOfClass("Accessory")
		local s1, p1 = first_ancestor_of_class ~= nil and first_ancestor_of_class.Parent ~= nil
		if s1 then
			n6 = up1
			p1 = n6[first_ancestor_of_class.Parent] == true
		else
			p1 = s1
		end
		return p1
	end
end

-- MODULE[7534]  | dump2 match 100%
function Nebula.fn_7534(up1, up2, up3, up4)
	return function ()
		local pairs_ref, M1 = pairs
		local M2 = up1
		for key, value in pairs_ref(M2) do
			key = up2
			key(value, false)
		end
		local pairs_ref_2, m1 = pairs
		M2 = up3
		for key_2 in pairs_ref_2(M2) do
			pairs_ref = up4
			pairs_ref(key_2)
		end
	end
end

-- MODULE[7638]  | dump2 match 100%
function Nebula.fn_7638(cell, cell_2)
	return function ()
		local n7 = cell[4][cell[6]] and cell_2[4][cell_2[6]] or nil
		return n7
	end
end

-- MODULE[7678]  | dump2 match 100%
function Nebula.fn_7678(cell, invoke)
	return function ()
		local n6 = cell[4][cell[6]]
		if n6 then
			local invoke_2 = invoke
			invoke_2()
		end
	end
end

-- MODULE[7849]  | dump2 match 100%
function Nebula.fn_7849(up1, up2, up3)
	return function (character_holder, now)
		if not character_holder or not character_holder.Character then
			return false
		end
		if not now then
			return true
		end
		now = up1
		local attribute, attribute_2 = now:GetAttribute("TeamID"), character_holder:GetAttribute("TeamID")
		if attribute ~= nil and attribute_2 ~= nil then
			return attribute ~= attribute_2
		end
		now = tick()
		attribute = up2
		local N2, g1 = attribute[character_holder]
		if N2 then
			attribute = up2
			g1 = now - attribute[character_holder] < 0.4
		else
			g1 = N2
		end
		if g1 then
			attribute_2 = up3
			return attribute_2[character_holder]
		end
		attribute = false
		for key, value in ipairs(character_holder.Character:GetDescendants()) do
			if value:IsA("BillboardGui") or value:IsA("Highlight") then
				attribute = true
				break
			end
		end
		attribute_2, N2, g1 = up3, up2, not attribute
		attribute_2[character_holder] = g1
		N2[character_holder] = now
		return g1
	end
end

-- MODULE[9099]  | dump2 match 100%
function Nebula.fn_9099(cell)
	return function (n5)
		local cell_2 = cell
		local E4 = cell_2[n5]
		if E4 then
			for key, value in ipairs(E4) do
				value.Visible = false
			end
		end
	end
end

-- MODULE[91]  | not in dump2
function Nebula.fn_91(character_holder)
	return function ()
		local character_holder_2 = character_holder
		return character_holder_2.Character
	end
end

-- MODULE[9657]  | dump2 match 100%
function Nebula.fn_9657(cell, invoke)
	return function ()
		local n6 = cell[4][cell[6]]
		if n6 then
			local invoke_2 = invoke
			invoke_2()
		end
	end
end

-- MODULE[9727]  | dump2 match 100%
function Nebula.fn_9727(self, n1, n2)
	return function (n3)
		return function (n4, E1)
			return n4[E1]
		end
	end
end

-- MODULE[9732]  | dump2 match 100%
function Nebula.fn_9732(cell)
	return function ()
		local n8 = cell[4][cell[6]]
		return n8
	end
end

-- MODULE[9762]  | dump2 match 32%
function Nebula.fn_9762(cell)
	return function (n5, m1, s1, p1)
		local M1 = n5 == "Follow Target Part" or n5 == "Follow Muzzle & Target"
		if M1 then
			local M2 = m1 and typeof(m1) == "Instance" and m1.Parent
			if M2 then
				local world_to_viewport_point, N1 = cell[4][cell[6]]:WorldToViewportPoint(m1.Position)
				if N1 then
					return Vector2.new(world_to_viewport_point.X, world_to_viewport_point.Y)
				end
			end
			if n5 == "Follow Muzzle & Target" and s1 then
				return s1
			end
		end
		return p1
	end
end

return Nebula