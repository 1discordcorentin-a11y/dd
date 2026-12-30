-- oink.industries
-- lua source: lua/zarev/vp/za0370/ew0370_warp_main__sand01.lua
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
			r12 = (r10 * (-1))
			r10 = (r11 * 0.5)
			r13 = (r10 * 0)
			r10 = (r11 * 0.5)
			r11 = (r10 * 0)
			r10 = fma(r7, r2, r11)
			r11 = fma(r7, r5, r12)
			r12 = fma(r7, r6, r13)
			r7 = (r9 * 0.5)
			r13 = (r7 * (-1))
			r7 = (r9 * 0.5)
			r14 = (r7 * 0)
			r7 = (r9 * 0.5)
			r9 = (r7 * 0)
			r7 = fma(r1, r6, r14)
			r14 = fma(r1, r5, r13)
			r13 = fma(r1, r2, r9)
			r1 = r13
			r13 = r14
			r14 = r7
			if r8 then
				r8 = (r2 * r2)
				r7 = fma(r5, r5, r8)
				r8 = fma(r6, r6, r7)
				r7 = rsq(r8)
				r8 = (r7 * r2)
				r2 = (r7 * r5)
				r5 = (r7 * r6)
				r7 = fma(r8, (-0.0010000000474974513), r10)
				r8 = fma(r2, (-0.0010000000474974513), r11)
				r2 = fma(r5, (-0.0010000000474974513), r12)
				r1 = r7
				r13 = r8
				r14 = r2
			end
			r2 = (0.0 - r1)
			r1 = (r10 + r2)
			r2 = (0.0 - r13)
			r13 = (r11 + r2)
			r2 = (0.0 - r14)
			r14 = (r12 + r2)
			r2 = (r1 * D[4][1])
			r8 = (r1 * D[5][1])
			r7 = (r1 * D[6][1])
			r1 = (r3 >= 0.23999999463558197)
			r5 = (r1 and 1.0 or 0.0)
			r1 = fma(r13, D[4][2], r2)
			r2 = fma(r13, D[5][2], r8)
			r8 = A.ScaleAttr[4]
			r6 = fma(r13, D[6][2], r7)
			r13 = fma(r14, D[4][3], r1)
			r1 = fma(r14, D[5][3], r2)
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r9 = A.LocalPosAttr[3]
			r15 = fma(r14, D[6][3], r6)
			r14 = (r3 >= 0)
			r6 = (r14 and 1.0 or 0.0)
			r14 = (0.0 + r13)
			r13 = (0.0 + r1)
			r1 = (r3 + 0)
			r3 = (0.0 + r15)
			r15 = fma(r6, (-0.80000001192092896), 0.80000001192092896)
			r16 = fma(r6, (-0.80000001192092896), 0.80000001192092896)
			r17 = (r14 * r14)
			r18 = (0.0 - r6)
			r19 = fma(r5, r18, r6)
			r18 = fma(r1, 3.3333334575096796, 0.80000001192092896)
			r6 = fma(r13, r13, r17)
			r17 = fma(r1, 0.83333330228924685, 0.80000001192092896)
			r1 = A.ScaleAttr[2]
			r20 = fma(r18, r19, r15)
			r18 = fma(r3, r3, r6)
			r6 = fma(r17, r19, r16)
			r16 = sqrt(r18)
			r18 = fma(r10, r8, r2)
			r2 = fma(r11, r8, r7)
			r7 = fma(r5, 1.6000000238418579, r20)
			r20 = fma(r12, r8, r9)
			r9 = fma(r5, 1, r6)
			r6 = (r18 * D[6][1])
			r5 = (r18 * D[5][1])
			r8 = (r18 * D[4][1])
			r18 = (r16 < 0.0010000000474974513)
			r16 = fma(r2, D[6][2], r6)
			r6 = fma(r2, D[5][2], r5)
			r5 = fma(r2, D[4][2], r8)
			r2 = (r4 * r9)
			r9 = (r7 * r1)
			r7 = fma(r20, D[6][3], r16)
			r16 = fma(r20, D[5][3], r6)
			r6 = fma(r20, D[4][3], r5)
			r20 = r14
			r14 = r13
			r13 = r3
			if r18 then
				r18 = (r10 * D[6][1])
				r3 = (r10 * D[5][1])
				r5 = (r10 * D[4][1])
				r10 = fma(r11, D[6][2], r18)
				r18 = fma(r11, D[5][2], r3)
				r3 = fma(r11, D[4][2], r5)
				r5 = fma(r12, D[6][3], r10)
				r10 = fma(r12, D[5][3], r18)
				r18 = fma(r12, D[4][3], r3)
				r12 = (0.0 + r5)
				r5 = (0.0 + r10)
				r10 = (0.0 + r18)
				r20 = r10
				r14 = r5
				r13 = r12
			end
			K[18] = (r2 * D[3][2])
			K[21] = (r9 * D[3][3])
			K[11] = (r7 + D[6][4])
			K[12] = (r16 + D[5][4])
			K[15] = (r6 + D[4][4])
			r6 = (0.0 - K[15])
			r16 = (r6 + W[17][1])
			r6 = (0.0 - K[12])
			r7 = (r6 + W[17][2])
			r6 = (0.0 - K[11])
			r9 = (r6 + W[17][3])
			r6 = (r16 * r16)
			r2 = fma(r7, r7, r6)
			r6 = fma(r9, r9, r2)
			r2 = rsq(r6)
			r6 = (r16 * r2)
			r16 = (r7 * r2)
			r7 = (r9 * r2)
			K[10] = (r6 * 0)
			K[9] = (r16 * 0)
			K[8] = (r7 * 0)
			r7 = (r20 * r20)
			r16 = fma(r14, r14, r7)
			r7 = fma(r13, r13, r16)
			r16 = rsq(r7)
			K[16] = (r16 * r14)
			K[14] = (r16 * r13)
			K[13] = (r16 * r20)
			r16 = (0.0 - W[16][3])
			r20 = (K[16] * r16)
			r16 = (0.0 - W[16][1])
			r13 = (K[14] * r16)
			r16 = (0.0 - W[16][2])
			r14 = (K[13] * r16)
			r16 = (0.0 - W[16][2])
			r7 = (0.0 - r20)
			r20 = fma(K[14], r16, r7)
			r16 = (0.0 - W[16][3])
			r7 = (0.0 - r13)
			r13 = fma(K[13], r16, r7)
			r7 = (0.0 - W[16][1])
			r16 = (0.0 - r14)
			r14 = fma(K[16], r7, r16)
			r7 = (r20 * r20)
			r16 = fma(r13, r13, r7)
			r7 = fma(r14, r14, r16)
			r16 = rsq(r7)
			K[19] = (r20 * r16)
			K[20] = (r13 * r16)
			K[17] = (r14 * r16)
			K[7] = (0.0 - W[19][3])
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
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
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
			r5 = fma(0.5, 1, r9)
			r9 = (K[21] * r5)
			r5 = (K[16] * r9)
			r7 = fma(0.5, 0, r8)
			r8 = (K[13] * r9)
			r6 = (K[14] * r9)
			r9 = (K[18] * r7)
			r7 = fma(r9, K[19], r8)
			r8 = fma(r9, K[20], r5)
			r5 = fma(r9, K[17], r6)
			r6 = (K[15] + r7)
			r7 = (K[12] + r8)
			r8 = (K[11] + r5)
			r5 = (r6 + K[10])
			r6 = (r7 + K[9])
			r7 = (r8 + K[8])
			r8 = (0.0 + r5)
			r5 = (0.0 + r6)
			r6 = (0.0 + r7)
			r7 = (r8 * W[10][1])
			r9 = (r8 * W[11][1])
			r10 = (r8 * W[9][1])
			r11 = (r8 * W[8][1])
			r8 = fma(r5, W[10][2], r7)
			r7 = fma(r5, W[11][2], r9)
			r9 = fma(r5, W[9][2], r10)
			r10 = fma(r5, W[8][2], r11)
			r5 = fma(r6, W[10][3], r8)
			r8 = fma(r6, W[11][3], r7)
			r7 = fma(r6, W[9][3], r9)
			r9 = fma(r6, W[8][3], r10)
			r10 = (r5 + W[10][4])
			r5 = (r8 + W[11][4])
			r8 = (r7 + W[9][4])
			r7 = (r9 + W[8][4])
			r9 = (r10 + K[7])
			r3 = r7
			r2 = r8
			r1 = r9
			r4 = r5
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

