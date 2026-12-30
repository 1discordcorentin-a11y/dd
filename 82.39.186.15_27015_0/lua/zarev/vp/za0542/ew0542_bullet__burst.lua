-- oink.industries
-- lua source: lua/zarev/vp/za0542/ew0542_bullet__burst.lua
local H = ...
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36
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
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = sqrt(r2)
			r8 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r9)
			r10 = (r7 > 0.0)
			r7 = A.ScaleAttr[1]
			r11 = (r6 > 0.0)
			r6 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r12 = rsq(r2)
				r2 = r12
			else
				r2 = 0
			end
			r12 = mn(0.0, r4)
			r13 = r2
			if r11 then
				r2 = rsq(r8)
				r8 = r2
			else
				r8 = 0
			end
			r2 = r8
			if (not r10) then
				r13 = 0
			end
			K[30] = r13
			if r6 then
				r14 = rsq(r9)
				r9 = r14
			else
				r9 = 0
			end
			r14 = (r12 + (-0.0))
			r12 = clamp(r14, 0.0, 1.0)
			r14 = r9
			if r10 then
				r15 = (r13 * D[9][1])
				K[24] = r15
			else
				K[24] = 0
			end
			if r11 then
				r15 = (r8 * D[8][2])
				r16 = r15
			else
				r16 = 0
			end
			K[27] = r16
			if r11 then
				r16 = (r8 * D[9][2])
				r15 = r16
			else
				r15 = 0
			end
			K[28] = r15
			if r11 then
				r15 = (r8 * D[10][2])
				r2 = r15
			end
			K[26] = r2
			if (not r11) then
				K[26] = 0
			end
			r2 = (r12 + r7)
			if r10 then
				r7 = (r13 * D[8][1])
				r5 = r7
			end
			K[14] = r5
			if r10 then
				r5 = (r13 * D[10][1])
				K[30] = r5
			end
			if (not r10) then
				K[14] = 0
			end
			if (not r11) then
				K[28] = 0
			end
			if (not r11) then
				K[27] = 0
			end
			if r6 then
				r11 = (r9 * D[8][3])
				r10 = r11
			else
				r10 = 0
			end
			K[20] = r10
			if r6 then
				r10 = (r9 * D[9][3])
				r11 = r10
			else
				r11 = 0
			end
			K[11] = r11
			if r6 then
				r11 = (r9 * D[10][3])
				r14 = r11
			end
			K[25] = r14
			if (not r6) then
				K[25] = 0
			end
			if (not r6) then
				K[11] = 0
			end
			if (not r6) then
				K[20] = 0
			end
			r6 = (1.0 / r3)
			r3 = (r1 * r6)
			r6 = A.RandomAttr[2]
			r14 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r14 * 2.0)
			r10 = floor(r11)
			r11 = (r6 * 2.0)
			r5 = floor(r11)
			r11 = (r3 + (-0.18000000715255737))
			r13 = (r3 + 0)
			r7 = (r10 < 0.0)
			r12 = (r7 and 1.0 or 0.0)
			r7 = (r10 > 0.0)
			r10 = (r7 and 1.0 or 0.0)
			r7 = fma(2.521739434655101, r11, 1.0399999618530273)
			r15 = fma(r13, 5.7777773362619085, 0)
			r8 = fma(r13, 1.4444443340654771, 0.18000000715255737)
			r16 = fma(r13, 5.7777773362619085, 0)
			r13 = (r3 + (-0.40999999642372131))
			r17 = (r5 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(0.12108697108487844, r11, 0.43999999761581421)
			r19 = (r5 > 0.0)
			r5 = (r19 and 1.0 or 0.0)
			r19 = fma(2.521739434655101, r11, 1.0399999618530273)
			r11 = (0.0 - r12)
			r12 = (r11 + r10)
			r11 = fma(0.74074088791269732, r13, 1.6200000047683716)
			r10 = fma(0.071444442347244064, r13, 0.46784999966621399)
			r20 = fma(0.74074088791269732, r13, 1.6200000047683716)
			r13 = (0.0 - r18)
			r18 = (r13 + r5)
			r13 = (r4 + r6)
			r5 = (r6 + r14)
			r21 = (r4 + r14)
			r22 = (r9 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (r18 * 0)
			r18 = fma(r13, 0.5, (-0.5))
			r13 = fma(r5, 0.5, (-0.5))
			r5 = fma(r21, 0.5, (-0.5))
			r21 = (r9 > 0.0)
			r9 = (r21 and 1.0 or 0.0)
			r21 = (r18 * 0)
			r18 = (r13 * 0)
			r13 = (r5 * 0)
			r5 = (r3 >= 0)
			r24 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r23)
			r23 = (r5 + r9)
			r5 = (r3 + (-0.68000000715255737))
			r9 = fma(r21, 2.0, 0)
			r21 = (r3 >= 0.18000000715255737)
			r25 = (r21 and 1.0 or 0.0)
			r21 = fma(r18, 2.0, 0)
			r18 = fma(r13, 2.0, 0)
			r13 = A.InitRotateAttr[1]
			r26 = A.InitRotateAttr[2]
			r27 = A.InitRotateAttr[3]
			r28 = fma(r24, 0, 0)
			r29 = fma(0.31249970896168894, r5, 1.8200000524520874)
			r30 = fma(0.071437472211662065, r5, 0.4871399998664856)
			r31 = fma(0.31249970896168894, r5, 1.8200000524520874)
			r5 = fma(r24, (-0.18000000715255737), 0.18000000715255737)
			r32 = (r3 >= 0.40999999642372131)
			r33 = (r32 and 1.0 or 0.0)
			r32 = fma(r24, 0, 0)
			r34 = (0.0 - r25)
			r35 = fma(r24, r34, r24)
			r34 = (r23 * 0)
			r23 = (r9 * r22)
			r24 = (0.0 - r33)
			r36 = fma(r25, r24, r25)
			r24 = (r3 >= 0.68000000715255737)
			r25 = (r24 and 1.0 or 0.0)
			r24 = fma(r8, r35, r5)
			r8 = fma(r15, r35, r28)
			r28 = fma(r16, r35, r32)
			r35 = fma(r23, (-2.0), r9)
			r9 = (0.0 - r25)
			r23 = fma(r33, r9, r33)
			r9 = fma(r17, r36, r24)
			r24 = (r12 * 1)
			r12 = (r22 * r13)
			r22 = fma(r10, r23, r9)
			r10 = (r18 * r34)
			r9 = (r34 * r27)
			r34 = fma(r7, r36, r8)
			r8 = (r21 * r24)
			r7 = (r24 * r26)
			r24 = fma(r12, (-2.0), r13)
			r13 = fma(r19, r36, r28)
			r28 = fma(r9, (-2.0), r27)
			r9 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = fma(r11, r23, r34)
			r11 = A.ScaleAttr[3]
			r34 = fma(r7, (-2.0), r26)
			r7 = (r3 >= 1)
			r3 = (r7 and 1.0 or 0.0)
			r7 = fma(r20, r23, r13)
			r23 = fma(r10, (-2.0), r18)
			r18 = (r6 + (-0.5))
			r6 = fma(r9, 0.087266460061073303, r24)
			r24 = fma(r4, 6.2831854820251465, r28)
			r28 = A.ScaleAttr[4]
			r4 = (0.0 - r3)
			r9 = fma(r25, r4, r25)
			r25 = fma(r8, (-2.0), r21)
			r21 = fma(r18, 0, r34)
			r18 = fma(r35, r1, r6)
			r35 = fma(r23, r1, r24)
			r24 = fma(r29, r9, r14)
			r29 = fma(r31, r9, r7)
			r31 = fma(r30, r9, r22)
			r22 = A.ScaleAttr[2]
			r9 = fma(r25, r1, r21)
			r25 = fma(r3, 1.9199999570846558, r24)
			r24 = sin(r18)
			r21 = cos(r18)
			r18 = (r1 + D[2][4])
			r1 = cos(r35)
			r30 = fma(r3, 1.9199999570846558, r29)
			r29 = sin(r35)
			r35 = fma(r3, 0.50999999046325684, r31)
			K[29] = sin(r9)
			r3 = (r2 * r25)
			r25 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r31 = A.LocalVecAttr[3]
			r7 = cos(r9)
			r9 = (r30 * r11)
			r30 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			K[15] = (r3 * D[3][2])
			r3 = (r29 * r21)
			K[17] = (r9 * D[3][4])
			r9 = (r24 * r1)
			r23 = (r35 * r22)
			r35 = (r1 * r21)
			r22 = (0.0 - r3)
			K[19] = fma(K[29], r9, r22)
			K[18] = (r7 * r1)
			r1 = (r24 * r29)
			r22 = (r18 * (-0.10469736757103847))
			r6 = exp2(r22)
			r22 = fma((-13.779668519565341), r6, 13.779668519565341)
			r6 = (0.0 - r22)
			r22 = (r18 + r6)
			r6 = (r22 * 14.285715745420021)
			r22 = (r6 * 0)
			r6 = (r22 * 0)
			r34 = (r22 * 0)
			r8 = (r22 * 1)
			r22 = (r18 * (-0.10469736757103847))
			r18 = exp2(r22)
			r22 = fma(r18, (-14.285715745420021), 14.285715745420021)
			K[9] = fma(K[29], r1, r35)
			K[8] = (r23 * D[3][3])
			r23 = fma(r22, r25, r6)
			r6 = fma(K[29], r35, r1)
			K[10] = (r7 * r29)
			K[12] = (r7 * r24)
			r24 = fma(r22, r2, r34)
			r2 = fma(r22, r31, r8)
			r22 = (0.0 - r9)
			r9 = fma(K[29], r3, r22)
			K[13] = (0.0 - r6)
			r6 = fma(r23, r28, r30)
			r23 = fma(r24, r28, r11)
			K[23] = (0.0 - r9)
			r9 = (r7 * r21)
			r7 = (r6 * D[4][1])
			r21 = (r6 * D[6][1])
			r24 = (r6 * D[5][1])
			r6 = fma(r2, r28, r14)
			K[7] = (0.0 - r9)
			r9 = fma(r23, D[4][2], r7)
			r7 = fma(r23, D[5][2], r24)
			r24 = fma(r23, D[6][2], r21)
			r23 = fma(r6, D[4][3], r9)
			r9 = fma(r6, D[5][3], r7)
			K[16] = (r23 + D[4][4])
			r23 = fma(r6, D[6][3], r24)
			K[22] = (r9 + D[5][4])
			K[21] = (r23 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[15] * r8)
			r8 = (K[17] * r7)
			r7 = (K[19] * r8)
			r9 = fma(r6, K[18], r7)
			r7 = (K[9] * r8)
			r10 = (K[8] * r5)
			r5 = fma(r6, K[10], r7)
			r7 = fma(r10, K[13], r9)
			r9 = (K[12] * r8)
			r11 = (0.0 * r8)
			r8 = fma(r10, K[23], r5)
			r5 = (0.0 + r7)
			r7 = (0.0 - r6)
			r12 = fma(K[29], r7, r9)
			r7 = (0.0 + r8)
			r8 = (r5 * K[14])
			r9 = fma(0.0, r6, r11)
			r6 = fma(r10, K[7], r12)
			r12 = (r5 * K[24])
			r11 = fma(r7, K[27], r8)
			r8 = (r5 * K[30])
			r5 = (0.0 + r6)
			r6 = (0.0 - r10)
			r10 = fma(0.0, r6, r9)
			r6 = fma(r7, K[28], r12)
			r12 = fma(r7, K[26], r8)
			r7 = fma(r5, K[20], r11)
			r11 = (r10 + 1.0)
			r10 = fma(r5, K[11], r6)
			r6 = fma(r5, K[25], r12)
			r5 = fma(K[16], r11, r7)
			r7 = fma(K[22], r11, r10)
			r10 = (r5 * W[10][1])
			r12 = fma(K[21], r11, r6)
			r6 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r8 = (r5 * W[11][1])
			r5 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r6)
			r6 = fma(r7, W[8][2], r11)
			r11 = fma(r7, W[11][2], r8)
			r7 = fma(r12, W[10][3], r5)
			r5 = fma(r12, W[9][3], r10)
			r10 = fma(r12, W[8][3], r6)
			r6 = fma(r12, W[11][3], r11)
			r11 = (r7 + W[10][4])
			r7 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r10 = (r6 + W[11][4])
			r2 = r5
			r3 = r7
			r1 = r11
			r4 = r10
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

