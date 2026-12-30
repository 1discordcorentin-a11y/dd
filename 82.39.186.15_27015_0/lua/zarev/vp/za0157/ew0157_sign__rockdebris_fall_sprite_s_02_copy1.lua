-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__rockdebris_fall_sprite_s_02_copy1.lua
local H = ...
local band = H.band
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27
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
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = (r4 * 2.0)
			r2 = floor(r5)
			r5 = A.RandomAttr[2]
			r7 = A.RandomAttr[3]
			r8 = (r2 > 0.0)
			r9 = (r8 and 1.0 or 0.0)
			r8 = (r2 < 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r5 * 2.0)
			r10 = floor(r8)
			r8 = (r7 * 2.0)
			r11 = (r3 + 0)
			r12 = floor(r8)
			r8 = (r3 + (-0.82999998331069946))
			r13 = (0.0 - r2)
			r2 = (r9 + r13)
			r9 = (r4 + r7)
			r13 = (r3 + (-0.51999998092651367))
			r14 = fma(r11, 0.69230774521122507, 0.5899999737739563)
			r15 = (r10 > 0.0)
			r16 = (r15 and 1.0 or 0.0)
			r15 = fma(r11, 0.69230774521122507, 0.5899999737739563)
			r11 = (r10 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r12 > 0.0)
			r17 = (r11 and 1.0 or 0.0)
			r11 = fma((-1.4516128536069557), r13, 0.94999998807907104)
			r18 = (r12 < 0.0)
			r12 = (r18 and 1.0 or 0.0)
			r18 = fma((-1.4516128536069557), r13, 0.94999998807907104)
			r13 = fma((-2.94117618184604), r8, 0.5)
			r19 = (0.0 - r10)
			r10 = (r16 + r19)
			r16 = (r4 + r5)
			r19 = (0.0 - r12)
			r12 = (r17 + r19)
			r19 = (r5 + r7)
			r17 = (r3 >= 0)
			r20 = (r17 and 1.0 or 0.0)
			r17 = fma((-2.94117618184604), r8, 0.5)
			r8 = (r3 >= 0.51999998092651367)
			r21 = (r8 and 1.0 or 0.0)
			r8 = fma(r9, 0.5, (-0.5))
			r9 = (r1 * (-0.014499555797527194))
			r1 = fma(r16, 0.5, (-0.5))
			r16 = fma(r20, (-0.5899999737739563), 0.5899999737739563)
			r22 = fma(r19, 0.5, (-0.5))
			r19 = fma(r20, (-0.5899999737739563), 0.5899999737739563)
			r23 = (0.0 - r21)
			r24 = fma(r20, r23, r20)
			r23 = A.InitRotateAttr[1]
			r20 = A.InitRotateAttr[2]
			r25 = A.InitRotateAttr[3]
			r26 = (r3 >= 0.82999998331069946)
			r27 = (r26 and 1.0 or 0.0)
			r26 = (r10 * 1)
			r10 = (r2 * 1)
			r2 = exp2(r9)
			r9 = fma(r14, r24, r16)
			r16 = (0.0 - r27)
			r14 = fma(r21, r16, r21)
			r16 = (r1 * 0)
			r1 = (r22 * 0)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (r8 * 0)
			r8 = fma(r11, r14, r9)
			r9 = fma(r15, r24, r19)
			r19 = (r12 * 1)
			r12 = fma(r16, 2.0, 0)
			r16 = (0.0 - r3)
			r24 = fma(r27, r16, r27)
			r27 = fma(r1, 2.0, 0)
			r1 = fma(r22, 2.0, 0.087266460061073303)
			r22 = fma(r18, r14, r9)
			r18 = fma(r13, r24, r8)
			r13 = A.ScaleAttr[2]
			r8 = (r26 * r23)
			r14 = (r10 * r25)
			r9 = (r19 * r20)
			r16 = (r1 * r10)
			r10 = (r27 * r19)
			r19 = (r12 * r26)
			r26 = fma(r8, (-2.0), r23)
			r8 = fma(r14, (-2.0), r25)
			r14 = fma(r9, (-2.0), r20)
			r20 = (r7 + (-0.5))
			r7 = (r5 + (-0.5))
			r5 = (r4 + (-0.5))
			r4 = fma(r17, r24, r22)
			r17 = fma(r2, (-100.00009536752259), 100.00009536752259)
			r2 = fma(r16, (-2.0), r1)
			r1 = fma(r20, 6.2831854820251465, r8)
			r20 = fma(r10, (-2.0), r27)
			r10 = fma(r7, 0, r14)
			r7 = fma(r19, (-2.0), r12)
			r19 = fma(r5, 0, r26)
			r26 = fma(r3, 0, r4)
			r4 = fma(r2, r17, r1)
			r1 = fma(r3, 0, r18)
			r3 = fma(r20, r17, r10)
			r10 = fma(r7, r17, r19)
			r17 = (r26 * r13)
			r13 = (r6 * r1)
			r6 = cos(r4)
			r1 = cos(r3)
			r26 = sin(r3)
			K[26] = (r17 * D[3][3])
			r17 = sin(r4)
			K[24] = (r13 * D[3][2])
			r13 = sin(r10)
			r4 = cos(r10)
			K[9] = (r6 * r1)
			r10 = (r13 * r26)
			K[13] = (0.0 - r17)
			r3 = (r1 * r4)
			K[7] = (r6 * r4)
			r7 = (r4 * r26)
			r26 = (r13 * r1)
			K[23] = (r6 * r13)
			K[18] = fma(r17, r3, r10)
			r3 = (0.0 - r7)
			K[14] = fma(r17, r26, r3)
			r17 = A.LocalPosAttr[1]
			K[25] = A.LocalPosAttr[2]
			r3 = A.LocalPosAttr[3]
			r26 = A.LocalDiffAttr[1]
			r7 = A.LocalDiffAttr[2]
			r10 = A.LocalDiffAttr[3]
			r6 = (r17 * D[6][1])
			r13 = (r17 * D[5][1])
			r1 = (r17 * D[4][1])
			r17 = (r26 * D[6][1])
			r4 = (r26 * D[5][1])
			r19 = (r26 * D[4][1])
			K[12] = fma(K[25], D[6][2], r6)
			r6 = fma(K[25], D[4][2], r1)
			r1 = fma(K[25], D[5][2], r13)
			r13 = fma(r7, D[6][2], r17)
			r17 = fma(r7, D[5][2], r4)
			r4 = fma(r7, D[4][2], r19)
			r7 = fma(r3, D[6][3], K[12])
			r19 = fma(r3, D[4][3], r6)
			r6 = fma(r3, D[5][3], r1)
			r3 = fma(r10, D[6][3], r13)
			r13 = fma(r10, D[5][3], r17)
			r17 = fma(r10, D[4][3], r4)
			K[22] = (r7 + D[6][4])
			K[21] = (r19 + D[4][4])
			K[20] = (r6 + D[5][4])
			K[19] = (0.0 + r3)
			K[17] = (0.0 + r13)
			K[16] = (0.0 + r17)
			K[11] = (0.0 - K[21])
			K[15] = (0.0 - K[22])
			K[8] = (0.0 - K[20])
			r17 = (0.0 - W[17][1])
			r13 = (K[21] + r17)
			r17 = (0.0 - W[17][2])
			r3 = (K[20] + r17)
			r17 = (r13 * r13)
			r13 = fma(r3, r3, r17)
			r17 = (0.0 - W[17][3])
			r3 = (K[22] + r17)
			r17 = fma(r3, r3, r13)
			r3 = sqrt(r17)
			r17 = mn(r3, 2)
			K[10] = (r17 * 0.5)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26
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
			r8 = fma(0.5, 0, r9)
			r9 = (K[26] * r8)
			r8 = (K[24] * r5)
			r5 = (r9 * K[13])
			r7 = fma(r8, K[9], r5)
			r5 = (r9 * K[7])
			r6 = (r9 * K[23])
			r9 = (0.0 + r7)
			r7 = fma(r8, K[18], r5)
			r5 = fma(r8, K[14], r6)
			r6 = (r9 * W[12][1])
			r8 = (r9 * W[13][1])
			r10 = (0.0 + r7)
			r7 = (r9 * W[14][1])
			r9 = (0.0 + r5)
			r5 = fma(r10, W[12][2], r6)
			r6 = fma(r10, W[13][2], r8)
			r8 = fma(r10, W[14][2], r7)
			r7 = fma(r9, W[12][3], r5)
			r5 = fma(r9, W[13][3], r6)
			r6 = fma(r9, W[14][3], r8)
			r8 = (r7 + W[12][4])
			r7 = (r5 + W[13][4])
			r5 = (r6 + W[14][4])
			r6 = (r8 * r8)
			r9 = fma(r7, r7, r6)
			r6 = fma(r5, r5, r9)
			r9 = sqrt(r6)
			r10 = (r9 > 0.0)
			r9 = (K[21] + r8)
			r11 = (K[20] + r7)
			r12 = (K[22] + r5)
			r13 = K[25]
			r14 = K[12]
			r15 = r9
			r16 = r12
			r17 = r11
			if r10 then
				r10 = (K[16] * K[16])
				r18 = rsq(r6)
				r6 = (K[19] + 9.99999997E-07)
				r19 = (0.0 < D[2][4])
				r20 = fma(K[17], K[17], r10)
				r10 = fma(r6, r6, r20)
				r20 = (r8 * r18)
				r8 = sqrt(r10)
				r21 = (r7 * r18)
				r7 = (r5 * r18)
				r5 = r8
				if r19 then
					r13 = K[17]
				end
				r18 = r13
				if r19 then
					r14 = r6
				end
				r13 = (r8 > 0.0)
				r8 = r14
				if r19 then
					r5 = K[16]
				end
				r14 = r5
				if (not r19) then
					r19 = (K[16] * K[16])
					r5 = A.LocalVecAttr[1]
					r22 = A.LocalVecAttr[2]
					r23 = A.LocalVecAttr[3]
					r24 = fma(K[17], K[17], r19)
					r19 = fma(r6, r6, r24)
					r24 = rsq(r19)
					r19 = (r5 * r5)
					r5 = (K[16] * r24)
					r25 = (K[17] * r24)
					r26 = (r6 * r24)
					r24 = fma(r22, r22, r19)
					r22 = fma(r23, r23, r24)
					r23 = sqrt(r22)
					r22 = (r5 * r23)
					r5 = (r25 * r23)
					r25 = (r26 * r23)
					r14 = r22
					r8 = r25
					r18 = r5
				end
				if r13 then
					r13 = (r14 * 0.10000000149011612)
					r14 = rsq(r10)
					r10 = (r8 * 0.10000000149011612)
					r8 = (K[16] * r14)
					r5 = (K[17] * r14)
					r25 = (r8 * r20)
					r8 = (r6 * r14)
					r6 = (r18 * 0.10000000149011612)
					r18 = fma(r5, r21, r25)
					r25 = fma(r8, r7, r18)
					r7 = fma(r25, r13, r9)
					r9 = fma(r25, r6, r11)
					r11 = fma(r25, r10, r12)
					r15 = r7
					r16 = r11
					r17 = r9
				end
			end
			r9 = (K[11] + r15)
			r15 = (K[15] + r16)
			r16 = (K[8] + r17)
			r17 = fma(r9, K[10], K[21])
			r9 = fma(r16, K[10], K[20])
			r16 = fma(r15, K[10], K[22])
			r15 = (r17 * W[11][1])
			r11 = (r17 * W[10][1])
			r7 = (r17 * W[9][1])
			r25 = (r17 * W[8][1])
			r17 = fma(r9, W[11][2], r15)
			r15 = fma(r9, W[10][2], r11)
			r11 = fma(r9, W[9][2], r7)
			r7 = fma(r9, W[8][2], r25)
			r25 = fma(r16, W[10][3], r15)
			r15 = fma(r16, W[9][3], r11)
			r11 = fma(r16, W[11][3], r17)
			r17 = fma(r16, W[8][3], r7)
			r7 = (r25 + W[10][4])
			r25 = (r17 + W[8][4])
			r17 = (r11 + W[11][4])
			r11 = (r15 + W[9][4])
			r2 = r25
			r4 = r11
			r1 = r7
			r3 = r17
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

