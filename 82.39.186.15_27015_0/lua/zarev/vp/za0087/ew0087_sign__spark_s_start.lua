-- oink.industries
-- lua source: lua/zarev/vp/za0087/ew0087_sign__spark_s_start.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local sin = H.sin
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24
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
			r6 = (r5 + (-0.0))
			r5 = clamp(r6, 0.0, 1.0)
			r6 = (r5 + r2)
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = (r4 * 2.0)
			r5 = floor(r2)
			r2 = A.LocalPosAttr[1]
			r7 = A.LocalPosAttr[2]
			r8 = A.LocalPosAttr[3]
			r9 = A.RandomAttr[2]
			r10 = (r2 * D[5][1])
			r11 = (r2 * D[6][1])
			r12 = (r2 * D[4][1])
			r2 = A.RandomAttr[3]
			r13 = fma(r7, D[5][2], r10)
			r10 = fma(r7, D[6][2], r11)
			r11 = fma(r7, D[4][2], r12)
			r7 = fma(r8, D[6][3], r10)
			r10 = (r9 * 2.0)
			r12 = floor(r10)
			r10 = fma(r8, D[5][3], r13)
			r13 = fma(r8, D[4][3], r11)
			r11 = (r3 + 0)
			r8 = (r5 < 0.0)
			r14 = (r8 and 1.0 or 0.0)
			r8 = (r5 > 0.0)
			r5 = (r8 and 1.0 or 0.0)
			r8 = fma((-1.7083334807927442), r11, 1)
			r15 = (r2 * 2.0)
			r16 = fma((-1.7083334807927442), r11, 1)
			r11 = floor(r15)
			r15 = (0.0 - r14)
			r14 = (r15 + r5)
			r15 = (r3 + (-0.23999999463558197))
			K[7] = (r10 + D[5][4])
			r10 = fma((-0.9999999486166814), r15, 0.5899999737739563)
			r5 = fma((-0.9999999486166814), r15, 0.5899999737739563)
			r15 = (r14 * 0)
			K[14] = (r7 + D[6][4])
			r7 = (r12 < 0.0)
			r14 = (r7 and 1.0 or 0.0)
			K[8] = (r13 + D[4][4])
			r13 = (r12 > 0.0)
			r12 = (r13 and 1.0 or 0.0)
			r13 = (r11 < 0.0)
			r7 = (r13 and 1.0 or 0.0)
			r13 = (0.0 - r14)
			r14 = (r13 + r12)
			r12 = (r11 > 0.0)
			r11 = (r12 and 1.0 or 0.0)
			r12 = (r3 + (-0.52999997138977051))
			r13 = (0.0 - r7)
			r7 = (r13 + r11)
			r11 = fma((-0.63829785884910795), r12, 0.30000001192092896)
			r13 = fma((-0.63829785884910795), r12, 0.30000001192092896)
			r12 = (r4 + r9)
			r17 = (r9 + r2)
			r18 = (r4 + r2)
			r19 = (r3 >= 0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r3 >= 0.23999999463558197)
			r21 = (r19 and 1.0 or 0.0)
			r19 = fma(r12, 0.5, (-0.5))
			r12 = fma(r17, 0.5, (-0.5))
			r17 = fma(r18, 0.5, (-0.5))
			r18 = fma(r20, (-1), 1)
			r22 = fma(r20, (-1), 1)
			r23 = (r19 * 0)
			r19 = (r12 * 0)
			r12 = (r17 * 0)
			r17 = (0.0 - r21)
			r24 = fma(r20, r17, r20)
			r17 = fma(r23, 2.0, 0)
			r23 = fma(r19, 2.0, 0)
			r19 = fma(r12, 2.0, 0)
			r12 = fma(r8, r24, r22)
			r22 = fma(r16, r24, r18)
			r24 = (r14 * 0)
			r14 = (r3 >= 0.52999997138977051)
			r18 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r18)
			r16 = fma(r21, r14, r21)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			r14 = fma(r10, r16, r12)
			r10 = fma(r5, r16, r22)
			r5 = (r7 * 0)
			r7 = (r2 + (-0.5))
			r2 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r22 = A.InitRotateAttr[3]
			r12 = (r4 + (-0.5))
			r4 = (r9 + (-0.5))
			r9 = (0.0 - r3)
			r21 = fma(r18, r9, r18)
			r18 = (r23 * r5)
			r9 = (r19 * r15)
			r8 = (r17 * r24)
			r20 = fma(r13, r21, r14)
			r13 = fma(r11, r21, r10)
			r10 = fma(r18, (-2.0), r23)
			r18 = fma(r9, (-2.0), r19)
			r19 = (r15 * r22)
			r15 = (r24 * r2)
			r24 = fma(r8, (-2.0), r17)
			r8 = A.ScaleAttr[2]
			r17 = (r5 * r16)
			r5 = fma(r19, (-2.0), r22)
			r19 = fma(r15, (-2.0), r2)
			r2 = fma(r3, 0, r13)
			r13 = fma(r3, 0, r20)
			r3 = fma(r17, (-2.0), r16)
			r17 = fma(r7, 6.2831854820251465, r5)
			r5 = fma(r12, 0, r19)
			r19 = fma(r4, 0, r3)
			r3 = fma(r18, r1, r17)
			r17 = fma(r24, r1, r5)
			r5 = (r6 * r13)
			r6 = fma(r10, r1, r19)
			r10 = (r2 * r8)
			r2 = cos(r3)
			r8 = sin(r3)
			r3 = cos(r17)
			K[12] = (r10 * D[3][3])
			r10 = sin(r17)
			K[13] = (r5 * D[3][2])
			r5 = sin(r6)
			r17 = cos(r6)
			r6 = (r3 * r5)
			r1 = (r10 * r5)
			r5 = (r10 * r17)
			r19 = (r3 * r17)
			K[9] = (r2 * r10)
			K[10] = (r2 * r3)
			K[15] = (r2 * r17)
			K[11] = (0.0 - r8)
			r2 = (0.0 - r6)
			K[17] = fma(r8, r5, r2)
			K[16] = fma(r8, r19, r1)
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
			r8 = fma(0.5, 0, r9)
			r9 = (K[12] * r8)
			r8 = (K[13] * r5)
			r5 = (r9 * K[11])
			r7 = fma(r8, K[15], r5)
			r5 = (r9 * K[10])
			r6 = (r9 * K[9])
			r9 = (0.0 + r7)
			r7 = fma(r8, K[16], r5)
			r5 = fma(r8, K[17], r6)
			r6 = (r9 * W[14][1])
			r8 = (r9 * W[12][1])
			r10 = (0.0 + r7)
			r7 = (r9 * W[13][1])
			r9 = (0.0 + r5)
			r5 = fma(r10, W[14][2], r6)
			r6 = fma(r10, W[12][2], r8)
			r8 = fma(r10, W[13][2], r7)
			r10 = fma(r9, W[14][3], r5)
			r5 = fma(r9, W[12][3], r6)
			r6 = fma(r9, W[13][3], r8)
			r9 = (r10 + W[14][4])
			r10 = (r5 + W[12][4])
			r5 = (r6 + W[13][4])
			r6 = (K[14] + r9)
			r9 = (K[8] + r10)
			r10 = (K[7] + r5)
			r5 = (r9 * W[11][1])
			r8 = (r9 * W[10][1])
			r7 = (r9 * W[8][1])
			r11 = (r9 * W[9][1])
			r9 = fma(r10, W[11][2], r5)
			r5 = fma(r10, W[10][2], r8)
			r8 = fma(r10, W[8][2], r7)
			r7 = fma(r10, W[9][2], r11)
			r10 = fma(r6, W[11][3], r9)
			r9 = fma(r6, W[10][3], r5)
			r5 = fma(r6, W[8][3], r8)
			r8 = fma(r6, W[9][3], r7)
			r6 = (r9 + W[10][4])
			r9 = (r5 + W[8][4])
			r5 = (r10 + W[11][4])
			r10 = (r8 + W[9][4])
			r2 = r9
			r4 = r10
			r1 = r6
			r3 = r5
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

