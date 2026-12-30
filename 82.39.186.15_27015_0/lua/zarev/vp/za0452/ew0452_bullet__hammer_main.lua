-- oink.industries
-- lua source: lua/zarev/vp/za0452/ew0452_bullet__hammer_main.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
		r2 = r3
		if K[5] then
			r2 = W[18][2]
		end
		if K[5] then
			r3 = (r2 * 5.0)
			K[4] = f2i(r3)
		end
		if (not K[6]) then
		else
			r3 = A.ScaleAttr[4]
			r2 = (r1 + D[2][4])
			r4 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = A.LocalPosAttr[1]
			r8 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r10 = (r2 * r2)
			r11 = (r10 * 0)
			r10 = (r11 * 0.5)
			r12 = (r10 * 0)
			r10 = (r11 * 0.5)
			r13 = (r10 * 0)
			r10 = (r11 * 0.5)
			r11 = (r10 * 0)
			r10 = fma(r2, r4, r12)
			r12 = A.RandomAttr[1]
			r4 = fma(r2, r5, r13)
			r5 = fma(r2, r6, r11)
			r6 = fma(r10, r3, r7)
			r7 = fma(r4, r3, r8)
			r4 = fma(r5, r3, r9)
			r9 = (r6 * D[4][1])
			r3 = (r6 * D[5][1])
			r5 = (D[9][1] * D[9][1])
			r8 = fma(r7, D[4][2], r9)
			r9 = (r6 * D[6][1])
			r6 = fma(r7, D[5][2], r3)
			r3 = (D[10][1] * D[10][1])
			r10 = fma(D[9][2], D[9][2], r5)
			r5 = fma(r4, D[4][3], r8)
			r8 = fma(r7, D[6][2], r9)
			r9 = fma(r4, D[5][3], r6)
			r6 = fma(D[10][2], D[10][2], r3)
			K[16] = (r5 + D[4][4])
			r5 = fma(r4, D[6][3], r8)
			K[21] = (r9 + D[5][4])
			r9 = (0.0 - W[17][1])
			r4 = (K[16] + r9)
			K[14] = (r5 + D[6][4])
			r5 = (0.0 - W[17][2])
			r9 = (K[21] + r5)
			r5 = mn(0.0, r12)
			r12 = (r4 * r4)
			r8 = (0.0 - W[17][3])
			r3 = (K[14] + r8)
			r8 = fma(r9, r9, r12)
			r12 = fma(r3, r3, r8)
			r8 = rsq(r12)
			r12 = (D[8][1] * D[8][1])
			r7 = fma(D[8][2], D[8][2], r12)
			r12 = (0.0 - r8)
			K[18] = (r4 * r12)
			r12 = (0.0 - r8)
			K[13] = (r9 * r12)
			r12 = fma(D[9][3], D[9][3], r10)
			r10 = (0.0 - r8)
			K[24] = (r3 * r10)
			r10 = sqrt(r12)
			r11 = fma(K[18], 0, r4)
			r4 = fma(K[13], 0, r9)
			r9 = fma(D[8][3], D[8][3], r7)
			r7 = fma(K[24], 0, r3)
			r3 = sqrt(r9)
			r2 = (r11 * r11)
			r11 = (A.ScaleAttr[1] * mn(1.0, (0.5 + (r1 * 0.08))))
			r13 = (A.ScaleAttr[2] * mn(1.0, (0.5 + (r1 * 0.08))))
			r14 = (A.ScaleAttr[3] * mn(1.0, (0.5 + (r1 * 0.08))))
			r1 = (r5 + (-0.0))
			r5 = clamp(r1, 0.0, 1.0)
			r1 = fma(r4, r4, r2)
			r4 = (r10 > 0.0)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = fma(r7, r7, r1)
			r1 = sqrt(r10)
			r2 = (r3 > 0.0)
			r3 = sqrt(r6)
			r6 = (r14 * 1.2450000047683716)
			r14 = (r5 + r11)
			r5 = (r13 * 1.2450000047683716)
			r13 = (r8 * r3)
			r3 = (r6 * D[3][4])
			r6 = r3
			r8 = r7
			r7 = (r5 * D[3][3])
			r5 = (r14 * 1.2450000047683716)
			K[19] = (r3 * r13)
			if r2 then
				r3 = rsq(r9)
				r6 = r3
			end
			r3 = f2i(r6)
			K[12] = (r7 * r13)
			r7 = (r5 * D[3][2])
			K[23] = (r7 * r13)
			r13 = (r1 > 0.0)
			r1 = K[23]
			if r13 then
				r7 = rsq(r10)
				r8 = r7
			end
			r7 = r8
			if r4 then
				r10 = rsq(r12)
				r1 = r10
			end
			r10 = f2i(r1)
			if r2 then
				r12 = (r6 * D[9][1])
				r5 = f2i(r12)
			else
				r5 = 1065353216
			end
			K[17] = r5
			if (not r2) then
				K[17] = 0
			end
			if r2 then
				r5 = (r6 * D[8][1])
				r12 = r5
			else
				r12 = 1
			end
			K[15] = r12
			if (not r2) then
				K[15] = 0
			end
			if r4 then
				r12 = (r1 * D[8][2])
				r5 = r12
			else
				r5 = 1
			end
			K[10] = r5
			if (not r4) then
				K[10] = 0
			end
			if r13 then
				r5 = (r8 * D[8][3])
				r12 = r5
			else
				r12 = 0
			end
			K[22] = r12
			if r2 then
				r12 = (r6 * D[10][1])
				r3 = f2i(r12)
			end
			K[7] = r3
			if r4 then
				r3 = (r1 * D[9][2])
				r12 = f2i(r3)
			else
				r12 = 1065353216
			end
			K[8] = r12
			if (not r2) then
				K[7] = 0
			end
			if (not r4) then
				K[8] = 0
			end
			if (not r13) then
				K[22] = 0
			end
			if r13 then
				r2 = (r8 * D[9][3])
				r12 = r2
			else
				r12 = 0
			end
			K[11] = r12
			if r4 then
				r12 = (r1 * D[10][2])
				r10 = f2i(r12)
			end
			K[9] = r10
			if (not r4) then
				K[9] = 0
			end
			if (not r13) then
				K[11] = 0
			end
			if r13 then
				r4 = (r8 * D[10][3])
				r7 = r4
			end
			K[20] = r7
			if (not r13) then
				K[20] = 0
			end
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[19] * r7)
			r7 = (K[12] * r5)
			r5 = (K[23] * r8)
			r8 = (r5 * K[15])
			r9 = (r5 * i2f(K[17]))
			r10 = fma(r7, K[10], r8)
			r8 = fma(r6, K[22], r10)
			r10 = (r5 * i2f(K[7]))
			r5 = fma(r7, i2f(K[8]), r9)
			r9 = fma(r7, i2f(K[9]), r10)
			r7 = fma(r6, K[11], r5)
			r5 = (K[16] + r8)
			r8 = (K[21] + r7)
			r7 = fma(r6, K[20], r9)
			r6 = fma(K[18], 0, r5)
			r5 = fma(K[13], 0, r8)
			r8 = (K[14] + r7)
			r7 = (r6 * W[10][1])
			r9 = (r6 * W[11][1])
			r10 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = fma(K[24], 0, r8)
			r8 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r11)
			r5 = fma(r6, W[10][3], r8)
			r8 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r10)
			r6 = (r8 + W[11][4])
			r8 = (r5 + W[10][4])
			r5 = (r7 + W[9][4])
			r7 = (r9 + W[8][4])
			r4 = r7
			r2 = r5
			r1 = r8
			r3 = r6
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

