-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_warp_main__c_shockwave01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20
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
			K[11] = f2i(r4)
		else
			K[11] = 0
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
			r12 = fma(r7, r5, r13)
			r13 = fma(r7, r6, r11)
			r7 = (r9 * 0.5)
			r11 = (r7 * (-1))
			r7 = (r9 * 0.5)
			r14 = (r7 * 0)
			r7 = (r9 * 0.5)
			r9 = (r7 * 0)
			r7 = fma(r1, r5, r11)
			r11 = fma(r1, r6, r14)
			r14 = fma(r1, r2, r9)
			r1 = r14
			r14 = r7
			r7 = r11
			if r8 then
				r8 = (r2 * r2)
				r11 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r11)
				r11 = rsq(r8)
				r8 = (r11 * r2)
				r2 = (r11 * r5)
				r5 = (r11 * r6)
				r6 = fma(r8, (-0.0010000000474974513), r10)
				r8 = fma(r2, (-0.0010000000474974513), r12)
				r2 = fma(r5, (-0.0010000000474974513), r13)
				r1 = r6
				r14 = r8
				r7 = r2
			end
			r2 = (0.0 - r1)
			r1 = (r10 + r2)
			r2 = (0.0 - r14)
			r14 = (r12 + r2)
			r2 = (0.0 - r7)
			r7 = (r13 + r2)
			r2 = (r1 * D[4][1])
			r8 = (r1 * D[5][1])
			r6 = (r1 * D[6][1])
			r1 = fma(r14, D[4][2], r2)
			r2 = fma(r14, D[5][2], r8)
			r8 = fma(r14, D[6][2], r6)
			r14 = fma(r7, D[4][3], r1)
			r1 = fma(r7, D[5][3], r2)
			r2 = fma(r7, D[6][3], r8)
			r8 = (0.0 + r14)
			r14 = (0.0 + r1)
			r1 = (0.0 + r2)
			r2 = (r8 * r8)
			r7 = fma(r14, r14, r2)
			r2 = fma(r1, r1, r7)
			r7 = sqrt(r2)
			r2 = (r7 < 0.0010000000474974513)
			r7 = r8
			r8 = r14
			r14 = r1
			if r2 then
				r2 = (r10 * D[6][1])
				r1 = (r10 * D[5][1])
				r6 = (r10 * D[4][1])
				r5 = fma(r12, D[6][2], r2)
				r2 = fma(r12, D[5][2], r1)
				r1 = fma(r12, D[4][2], r6)
				r6 = fma(r13, D[6][3], r5)
				r5 = fma(r13, D[5][3], r2)
				r2 = fma(r13, D[4][3], r1)
				r1 = (0.0 + r6)
				r6 = (0.0 + r5)
				r5 = (0.0 + r2)
				r7 = r5
				r8 = r6
				r14 = r1
			end
			r1 = (r7 * r7)
			r6 = A.ScaleAttr[2]
			r5 = (r3 >= 0)
			r2 = (r5 and 1.0 or 0.0)
			r5 = fma(r8, r8, r1)
			r1 = (r3 >= 0.23999999463558197)
			r11 = (r1 and 1.0 or 0.0)
			r1 = A.ScaleAttr[4]
			r9 = fma(r14, r14, r5)
			r5 = rsq(r9)
			r9 = (r3 + 0)
			r3 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r15 = A.LocalPosAttr[1]
			r16 = A.LocalPosAttr[2]
			r17 = A.LocalPosAttr[3]
			r18 = fma(r2, (-0.80000001192092896), 0.80000001192092896)
			r19 = (0.0 - r2)
			r20 = fma(r11, r19, r2)
			r2 = fma(r9, 0.83333330228924685, 0.80000001192092896)
			r19 = fma(r9, 3.3333334575096796, 0.80000001192092896)
			K[7] = (r5 * r8)
			K[13] = (r5 * r14)
			K[14] = (r5 * r7)
			r5 = fma(r2, r20, r3)
			r3 = fma(r19, r20, r18)
			r18 = (0.0 - W[16][3])
			r19 = (K[7] * r18)
			r18 = (0.0 - W[16][1])
			r20 = (K[13] * r18)
			r18 = (0.0 - W[16][2])
			r2 = (K[14] * r18)
			r18 = fma(r11, 1.6000000238418579, r3)
			r3 = (0.0 - W[16][2])
			r7 = (0.0 - r19)
			r19 = fma(K[13], r3, r7)
			r7 = (0.0 - W[16][3])
			r3 = (0.0 - r20)
			r20 = fma(K[14], r7, r3)
			r3 = fma(r11, 1, r5)
			r5 = (0.0 - W[16][1])
			r11 = (0.0 - r2)
			r2 = fma(K[7], r5, r11)
			r5 = (r18 * r6)
			r6 = (r19 * r19)
			r18 = fma(r12, r1, r16)
			r12 = (r4 * r3)
			r3 = fma(r10, r1, r15)
			r10 = fma(r20, r20, r6)
			K[17] = (r5 * D[3][3])
			K[16] = (r12 * D[3][2])
			r12 = (r3 * D[4][1])
			r5 = fma(r13, r1, r17)
			r13 = (r3 * D[5][1])
			r17 = fma(r2, r2, r10)
			r10 = rsq(r17)
			r17 = fma(r18, D[4][2], r12)
			r12 = (r3 * D[6][1])
			r3 = fma(r18, D[5][2], r13)
			r13 = fma(r5, D[4][3], r17)
			r17 = fma(r18, D[6][2], r12)
			r12 = fma(r5, D[5][3], r3)
			K[15] = (r19 * r10)
			K[8] = (r13 + D[4][4])
			K[12] = (r20 * r10)
			K[9] = (r2 * r10)
			r10 = fma(r5, D[6][3], r17)
			K[10] = (r12 + D[5][4])
			K[6] = (r10 + D[6][4])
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
		if K[4] then
			r1 = i2f(K[11])
		end
		if (not K[5]) then
			r2 = 0
			r3 = 1
			r4 = 0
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
			r8 = fma(0.5, 1, r9)
			r9 = (K[17] * r8)
			r8 = (K[16] * r5)
			r5 = (K[14] * r9)
			r7 = (K[7] * r9)
			r6 = (K[13] * r9)
			r9 = fma(r8, K[15], r5)
			r5 = fma(r8, K[12], r7)
			r7 = fma(r8, K[9], r6)
			r6 = (r9 + K[8])
			r9 = (r5 + K[10])
			r5 = (r7 + K[6])
			r7 = (0.0 + r6)
			r6 = (0.0 + r9)
			r9 = (0.0 + r5)
			r5 = (r7 * W[11][1])
			r8 = (r7 * W[10][1])
			r10 = (r7 * W[9][1])
			r11 = (r7 * W[8][1])
			r7 = fma(r6, W[11][2], r5)
			r5 = fma(r6, W[10][2], r8)
			r8 = fma(r6, W[9][2], r10)
			r10 = fma(r6, W[8][2], r11)
			r6 = fma(r9, W[11][3], r7)
			r7 = fma(r9, W[10][3], r5)
			r5 = fma(r9, W[9][3], r8)
			r8 = fma(r9, W[8][3], r10)
			r10 = (r6 + W[11][4])
			r6 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r8 + W[8][4])
			r2 = r5
			r4 = r7
			r1 = r6
			r3 = r10
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

