-- oink.industries
-- lua source: lua/zarev/vp/za0058/ew0058_impact__splash.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19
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
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[4] = (r1 >= r3)
		K[5] = (not K[4])
		if K[4] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[4] then
			r4 = (r2 * 5.0)
			K[12] = f2i(r4)
		else
			K[12] = 0
		end
		if (not K[5]) then
		else
			r4 = A.RandomAttr[1]
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.LocalVecAttr[1]
			r5 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = (r1 < 0.0010000000474974513)
			r9 = (r7 * r7)
			r10 = (r1 * r1)
			r11 = (r9 * 0)
			r9 = (r10 * 0)
			r10 = (r11 * 0.5)
			r12 = (r10 * 0)
			r10 = (r11 * 0.5)
			r13 = (r10 * (-1))
			r10 = (r11 * 0.5)
			r11 = (r10 * 0)
			r10 = fma(r7, r2, r12)
			r12 = (r9 * 0.5)
			r14 = (r12 * 0)
			r12 = (r9 * 0.5)
			r15 = (r12 * (-1))
			r12 = fma(r7, r5, r13)
			r13 = fma(r7, r6, r11)
			r7 = (r9 * 0.5)
			r9 = (r7 * 0)
			r7 = fma(r1, r2, r14)
			r14 = fma(r1, r5, r15)
			r15 = fma(r1, r6, r9)
			r9 = r7
			r7 = r14
			r14 = r15
			if r8 then
				r8 = (r2 * r2)
				r15 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r15)
				r15 = rsq(r8)
				r8 = (r15 * r2)
				r2 = (r15 * r5)
				r5 = (r15 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r10)
				r8 = fma(r2, (-0.0010000000474974513), r12)
				r2 = fma(r5, (-0.0010000000474974513), r13)
				r9 = r6
				r7 = r8
				r14 = r2
			end
			r2 = (0.0 - r9)
			r9 = (r10 + r2)
			r2 = (0.0 - r7)
			r7 = (r12 + r2)
			r2 = (0.0 - r14)
			r14 = (r13 + r2)
			r2 = (r9 * D[4][1])
			r8 = (r9 * D[5][1])
			r6 = (r9 * D[6][1])
			r9 = fma(r7, D[4][2], r2)
			r2 = fma(r7, D[5][2], r8)
			r8 = fma(r7, D[6][2], r6)
			r7 = fma(r14, D[4][3], r9)
			r9 = fma(r14, D[5][3], r2)
			r2 = fma(r14, D[6][3], r8)
			r14 = (0.0 + r7)
			r7 = (0.0 + r9)
			r9 = (0.0 + r2)
			r2 = (r14 * r14)
			r8 = fma(r7, r7, r2)
			r2 = fma(r9, r9, r8)
			r8 = sqrt(r2)
			r2 = (r8 < 0.0010000000474974513)
			r8 = r14
			r14 = r7
			r7 = r9
			if r2 then
				r2 = (r10 * D[6][1])
				r9 = (r10 * D[5][1])
				r6 = (r10 * D[4][1])
				r5 = fma(r12, D[6][2], r2)
				r2 = fma(r12, D[5][2], r9)
				r9 = fma(r12, D[4][2], r6)
				r6 = fma(r13, D[6][3], r5)
				r5 = fma(r13, D[5][3], r2)
				r2 = fma(r13, D[4][3], r9)
				r9 = (0.0 + r6)
				r6 = (0.0 + r5)
				r5 = (0.0 + r2)
				r8 = r5
				r14 = r6
				r7 = r9
			end
			r9 = (r8 * r8)
			r6 = A.ScaleAttr[2]
			r5 = (r3 >= 0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = fma(r14, r14, r9)
			r9 = (r3 >= 1)
			r15 = (r9 and 1.0 or 0.0)
			r9 = fma(r7, r7, r5)
			r5 = A.ScaleAttr[4]
			r1 = fma(r2, (-0.51999998092651367), 0.51999998092651367)
			r11 = rsq(r9)
			r9 = (0.0 - r15)
			r16 = fma(r2, r9, r2)
			r9 = fma(r2, (-0.51999998092651367), 0.51999998092651367)
			r2 = A.LocalPosAttr[1]
			r17 = A.LocalPosAttr[2]
			r18 = A.LocalPosAttr[3]
			K[9] = (r11 * r14)
			r14 = (r3 + 0)
			K[10] = (r11 * r7)
			r7 = (0.0 - W[16][3])
			r3 = (K[9] * r7)
			r7 = fma(r14, 0.5, 0.51999998092651367)
			r19 = fma(r14, 0, 0.51999998092651367)
			K[15] = (r11 * r8)
			r11 = (0.0 - W[16][1])
			r8 = (K[10] * r11)
			r11 = (0.0 - W[16][2])
			r14 = (0.0 - r3)
			r3 = fma(K[10], r11, r14)
			r14 = fma(r7, r16, r1)
			r1 = fma(r19, r16, r9)
			r19 = (0.0 - W[16][2])
			r9 = (K[15] * r19)
			r19 = (0.0 - W[16][3])
			r16 = (0.0 - r8)
			r8 = fma(K[15], r19, r16)
			r16 = (r3 * r3)
			r19 = fma(r15, 1.0199999809265137, r14)
			r14 = fma(r15, 0.51999998092651367, r1)
			r1 = (0.0 - W[16][1])
			r15 = (0.0 - r9)
			r9 = fma(K[9], r1, r15)
			r1 = fma(r10, r5, r2)
			r2 = fma(r8, r8, r16)
			r16 = (r19 * r6)
			r19 = (r4 * r14)
			r14 = fma(r9, r9, r2)
			K[6] = (r16 * D[3][3])
			r16 = rsq(r14)
			K[16] = (r19 * D[3][2])
			r19 = fma(r12, r5, r17)
			r17 = (r1 * D[4][1])
			r12 = fma(r13, r5, r18)
			r18 = (r1 * D[5][1])
			r5 = fma(r19, D[4][2], r17)
			r17 = (r1 * D[6][1])
			K[8] = (r3 * r16)
			r3 = fma(r19, D[5][2], r18)
			r18 = fma(r12, D[4][3], r5)
			r5 = fma(r19, D[6][2], r17)
			K[13] = (r8 * r16)
			K[17] = (r9 * r16)
			r16 = fma(r12, D[5][3], r3)
			K[14] = (r18 + D[4][4])
			r18 = fma(r12, D[6][3], r5)
			K[11] = (r16 + D[5][4])
			K[7] = (r18 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
		if K[4] then
			r1 = i2f(K[12])
		end
		if (not K[5]) then
			r2 = 0
			r4 = 0
			r3 = 1
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, 0, r8)
			r8 = fma(0.5, 0.89999997615814209, r9)
			r9 = (K[6] * r8)
			r8 = (K[16] * r5)
			r5 = (K[15] * r9)
			r7 = fma(K[8], r8, r5)
			r5 = (K[9] * r9)
			r6 = (K[10] * r9)
			r9 = fma(K[13], r8, r5)
			r5 = (r7 + K[14])
			r7 = fma(K[17], r8, r6)
			r6 = (r9 + K[11])
			r9 = (0.0 + r5)
			r5 = (r7 + K[7])
			r7 = (0.0 + r6)
			r6 = (r9 * W[0][1])
			r8 = (r9 * W[1][1])
			r10 = (0.0 + r5)
			r5 = (r9 * W[2][1])
			r11 = fma(r7, W[0][2], r6)
			r6 = fma(r7, W[1][2], r8)
			r8 = (r9 * W[3][1])
			r12 = fma(r7, W[2][2], r5)
			r5 = fma(r10, W[0][3], r11)
			r11 = fma(r10, W[1][3], r6)
			r6 = fma(r7, W[3][2], r8)
			r8 = fma(r10, W[2][3], r12)
			r12 = (r5 + W[0][4])
			r5 = (r11 + W[1][4])
			r11 = fma(r10, W[3][3], r6)
			r6 = (r8 + W[2][4])
			r8 = (r12 * W[7][1])
			r13 = (r12 * W[6][1])
			r12 = (r11 + W[3][4])
			r11 = (r6 + 0.10000000149011612)
			r6 = fma(r5, W[7][2], r8)
			r8 = fma(r5, W[6][2], r13)
			r13 = (r9 * W[11][1])
			r5 = (r9 * W[8][1])
			r14 = (r9 * W[9][1])
			r9 = fma(r11, W[7][3], r6)
			r6 = fma(r11, W[6][3], r8)
			r11 = fma(r7, W[11][2], r13)
			r13 = fma(r7, W[8][2], r5)
			r5 = fma(r7, W[9][2], r14)
			r14 = fma(r12, W[7][4], r9)
			r9 = fma(r12, W[6][4], r6)
			r12 = (1.0 / r14)
			r14 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[8][3], r13)
			r13 = fma(r10, W[9][3], r5)
			r5 = (r14 + W[11][4])
			r14 = (r11 + W[8][4])
			r11 = (r13 + W[9][4])
			r13 = (r9 * r12)
			r12 = (r13 * r5)
			r2 = r14
			r4 = r11
			r1 = r12
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

