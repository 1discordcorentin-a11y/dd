-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__hammer_ctrl.lua
local H = ...
local band = H.band
local clamp = H.clamp
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[8][3], D[8][3], r6)
			r6 = A.RandomAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			K[18] = sqrt(r2)
			r7 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r8)
			r9 = (K[18] > 0.0)
			K[24] = sqrt(r7)
			r10 = (r5 > 0.0)
			r11 = mn(0.0, r6)
			r6 = r5
			r5 = r2
			r12 = r8
			r13 = D[10][3]
			r14 = r7
			r15 = r4
			if r9 then
				r16 = rsq(r2)
				r6 = r16
			end
			if (not r9) then
				r5 = 0
			end
			K[26] = r5
			if r10 then
				r5 = rsq(r8)
				r12 = r5
			end
			if (not r9) then
				r13 = 0
			end
			K[17] = (K[24] > 0.0)
			r5 = (r11 + (-0.0))
			r11 = clamp(r5, 0.0, 1.0)
			K[10] = r13
			if K[17] then
				r13 = rsq(r7)
				r14 = r13
			end
			r13 = (r11 + r4)
			r11 = r14
			if r9 then
				r4 = (r6 * D[8][1])
				K[7] = r4
			else
				K[7] = 0
			end
			if r9 then
				r4 = (r6 * D[9][1])
				K[10] = r4
			end
			if r9 then
				r9 = (r6 * D[10][1])
				K[26] = r9
			end
			if r10 then
				r9 = (r12 * D[8][2])
				r15 = r9
			end
			K[25] = r15
			if r10 then
				r15 = (r12 * D[9][2])
				K[9] = r15
			else
				K[9] = 0
			end
			if r10 then
				r15 = (r12 * D[10][2])
				K[15] = r15
			else
				K[15] = 0
			end
			if (not r10) then
				K[25] = 0
			end
			if K[17] then
				r10 = (r14 * D[8][3])
				r15 = r10
			else
				r15 = 0
			end
			K[21] = r15
			if K[17] then
				K[19] = (r14 * D[9][3])
			end
			if K[17] then
				r15 = (r14 * D[10][3])
				r11 = r15
			end
			K[16] = r11
			if (not K[17]) then
				K[16] = 0
			end
			if (not K[17]) then
				K[21] = 0
			end
			r11 = (1.0 / r3)
			r3 = (r1 * r11)
			r11 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r15 = A.LocalPosAttr[3]
			r14 = (r3 >= 0)
			r10 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, (-0.99800002574920654), 0.99800002574920654)
			r12 = fma(r10, (-0.99800002574920654), 0.99800002574920654)
			r9 = (r11 * D[4][1])
			r6 = (r11 * D[5][1])
			r4 = (r11 * D[6][1])
			r11 = fma(r1, D[4][2], r9)
			r9 = fma(r1, D[5][2], r6)
			r6 = fma(r1, D[6][2], r4)
			r1 = fma(r15, D[4][3], r11)
			r11 = fma(r15, D[5][3], r9)
			r9 = fma(r15, D[6][3], r6)
			K[12] = (r1 + D[4][4])
			K[11] = (r11 + D[5][4])
			K[23] = (r9 + D[6][4])
			r9 = (0.0 - W[17][1])
			r11 = (K[12] + r9)
			r9 = (0.0 - W[17][2])
			r1 = (K[11] + r9)
			r9 = (0.0 - W[17][3])
			r15 = (K[23] + r9)
			r9 = (r11 * r11)
			r6 = fma(r1, r1, r9)
			r9 = fma(r15, r15, r6)
			r6 = rsq(r9)
			r9 = (0.0 - r6)
			K[14] = (r11 * r9)
			r9 = (0.0 - r6)
			K[22] = (r1 * r9)
			r9 = fma(K[14], (-1), r11)
			r11 = fma(K[22], (-1), r1)
			r1 = (r3 >= 0.20000000298023224)
			r4 = (r1 and 1.0 or 0.0)
			r1 = (r3 + 0)
			r3 = (0.0 - r6)
			K[20] = (r15 * r3)
			r3 = (r9 * r9)
			r9 = (0.0 - r4)
			r7 = fma(r10, r9, r10)
			r10 = fma(r1, 0, 0.99800002574920654)
			r9 = fma(K[20], (-1), r15)
			r15 = fma(r11, r11, r3)
			r3 = A.ScaleAttr[2]
			r11 = fma(r1, 0, 0.99800002574920654)
			r1 = fma(r10, r7, r14)
			r10 = fma(r9, r9, r15)
			r9 = fma(r11, r7, r12)
			r12 = sqrt(r10)
			r10 = fma(r4, 0.99800002574920654, r1)
			r1 = fma(r4, 0.99800002574920654, r9)
			r4 = (r13 * r10)
			r10 = (r6 * r12)
			r6 = (r4 * D[3][2])
			r4 = (r1 * r3)
			K[13] = (r10 * r6)
			r6 = (r4 * D[3][3])
			K[8] = (r10 * r6)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = K[18]
			r7 = K[24]
			r8 = r5
			r9 = band(f2i(r5), 1)
			r10 = (r9 ~= 0)
			r9 = band(f2i(r5), 2)
			r5 = (r9 ~= 0)
			if r10 then
				r6 = 0.5
			end
			r9 = r6
			if r5 then
				r7 = 0.5
			end
			r6 = r7
			if (not r10) then
				r9 = (-0.5)
			end
			if (not r5) then
				r6 = (-0.5)
			end
			if K[17] then
				r8 = K[19]
			end
			r5 = r8
			if (not K[17]) then
				r5 = 0
			end
			r8 = fma(0.5, 0, r9)
			r9 = (K[13] * r8)
			r8 = fma(0.5, 0, r6)
			r6 = (r9 * K[10])
			r10 = (K[8] * r8)
			r8 = (r9 * K[7])
			r7 = fma(r10, K[9], r6)
			r6 = fma(r10, K[25], r8)
			r8 = (r9 * K[26])
			r9 = fma(0.0, r5, r7)
			r7 = fma(r10, K[15], r8)
			r8 = fma(0.0, K[21], r6)
			r6 = fma(0.0, K[16], r7)
			r7 = (K[12] + r8)
			r8 = (K[11] + r9)
			r9 = (K[23] + r6)
			r6 = fma(K[14], (-1), r7)
			r7 = fma(K[22], (-1), r8)
			r8 = fma(K[20], (-1), r9)
			r9 = (r6 * W[10][1])
			r10 = (r6 * W[8][1])
			r5 = (r6 * W[11][1])
			r11 = (r6 * W[9][1])
			r6 = fma(r7, W[10][2], r9)
			r9 = fma(r7, W[8][2], r10)
			r10 = fma(r7, W[11][2], r5)
			r5 = fma(r7, W[9][2], r11)
			r7 = fma(r8, W[10][3], r6)
			r6 = fma(r8, W[8][3], r9)
			r9 = fma(r8, W[11][3], r10)
			r10 = fma(r8, W[9][3], r5)
			r8 = (r7 + W[10][4])
			r7 = (r6 + W[8][4])
			r6 = (r9 + W[11][4])
			r9 = (r10 + W[9][4])
			r4 = r7
			r2 = r9
			r1 = r8
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

