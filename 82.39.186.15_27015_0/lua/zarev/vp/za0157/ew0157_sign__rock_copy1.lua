-- oink.industries
-- lua source: lua/zarev/vp/za0157/ew0157_sign__rock_copy1.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r2 = A.RandomAttr[1]
			r8 = fma(D[8][3], D[8][3], r6)
			r6 = sqrt(r8)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r5)
			r5 = sqrt(r10)
			r11 = (r6 > 0.0)
			r6 = (r7 > 0.0)
			r7 = (r5 > 0.0)
			if r11 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = mn(0.0, r2)
			r12 = r8
			if r6 then
				r8 = rsq(r9)
				r9 = r8
			else
				r9 = 0
			end
			r8 = r9
			if (not r11) then
				r12 = 0
			end
			K[25] = r12
			if r7 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r5 + (-0.0))
			r5 = clamp(r13, 0.0, 1.0)
			r13 = r10
			if r11 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[21] = r15
			if r11 then
				r15 = (r12 * D[9][1])
				K[8] = r15
			else
				K[8] = 0
			end
			if r6 then
				r15 = (r9 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[23] = r14
			if r6 then
				r14 = (r9 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[10] = r15
			if r11 then
				r15 = (r12 * D[10][1])
				K[25] = r15
			end
			r15 = (r5 + r4)
			if r6 then
				r4 = (r9 * D[10][2])
				r8 = r4
			end
			K[26] = r8
			if (not r11) then
				K[21] = 0
			end
			if (not r6) then
				K[26] = 0
			end
			if (not r6) then
				K[10] = 0
			end
			if (not r6) then
				K[23] = 0
			end
			if r7 then
				r6 = (r10 * D[8][3])
				r11 = r6
			else
				r11 = 0
			end
			K[24] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r6 = r11
			else
				r6 = 0
			end
			K[11] = r6
			if r7 then
				r6 = (r10 * D[10][3])
				r13 = r6
			end
			K[18] = r13
			if (not r7) then
				K[18] = 0
			end
			if (not r7) then
				K[11] = 0
			end
			if (not r7) then
				K[24] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.RandomAttr[2]
			r13 = A.RandomAttr[3]
			r6 = (r2 + r7)
			r10 = (r3 >= 0.10000000149011612)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r7 + r13)
			r8 = (r2 + r13)
			r4 = fma(r6, 0.5, (-0.5))
			r6 = fma(r10, 0.5, (-0.5))
			r10 = fma(r8, 0.5, (-0.5))
			r8 = (r4 * 0)
			r4 = (r6 * 0.052359879016876221)
			r6 = (r2 * 2.0)
			r9 = floor(r6)
			r6 = fma(r4, 2.0, 0.13962633907794952)
			r4 = (r9 < 0.0)
			r5 = (r4 and 1.0 or 0.0)
			r4 = (r9 > 0.0)
			r9 = (r4 and 1.0 or 0.0)
			r4 = (r3 + (-0.10000000149011612))
			r12 = (0.0 - r5)
			r5 = (r12 + r9)
			r12 = (r7 * 2.0)
			r9 = (r3 + 0)
			r14 = floor(r12)
			r12 = fma(0.20000005364418189, r4, 0.94999998807907104)
			r16 = (r13 * 2.0)
			r17 = (r5 * 0)
			r5 = floor(r16)
			r16 = (r3 >= 0)
			r18 = (r16 and 1.0 or 0.0)
			r16 = fma(9.4999997392296827, r9, 0)
			r19 = fma(9.4999997392296827, r9, 0)
			r20 = fma(9.4999997392296827, r9, 0)
			r9 = fma(0.20000005364418189, r4, 0.94999998807907104)
			r21 = fma(0.20000005364418189, r4, 0.94999998807907104)
			r4 = (r3 + (-0.34999999403953552))
			r22 = (r14 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = fma(r18, 0, 0)
			r24 = (r14 > 0.0)
			r14 = (r24 and 1.0 or 0.0)
			r24 = fma(r18, 0, 0)
			r25 = (r5 < 0.0)
			r26 = (r25 and 1.0 or 0.0)
			r25 = fma(r18, 0, 0)
			r27 = (r5 > 0.0)
			r5 = (r27 and 1.0 or 0.0)
			r27 = (0.0 - r11)
			r28 = fma(r18, r27, r18)
			r18 = fma((-0.61538457306179106), r4, 1)
			r27 = fma((-0.61538457306179106), r4, 1)
			r29 = fma((-0.61538457306179106), r4, 1)
			r4 = (0.0 - r23)
			r23 = (r4 + r14)
			r14 = (r3 >= 0.34999999403953552)
			r4 = (r14 and 1.0 or 0.0)
			r14 = (0.0 - r26)
			r26 = (r14 + r5)
			r14 = fma(r16, r28, r22)
			r22 = fma(r8, 2.0, 0)
			r8 = (r3 >= 1)
			r3 = (r8 and 1.0 or 0.0)
			r8 = A.InitRotateAttr[1]
			r16 = A.InitRotateAttr[2]
			r5 = A.InitRotateAttr[3]
			r30 = (r23 * 1)
			r23 = (0.0 - r4)
			r31 = fma(r11, r23, r11)
			r11 = (r26 * 1)
			r26 = (r10 * 0.0087266461923718452)
			r10 = fma(r19, r28, r24)
			r19 = fma(r20, r28, r25)
			r25 = A.ScaleAttr[3]
			r20 = (r22 * r30)
			r28 = fma(r12, r31, r14)
			r12 = A.ScaleAttr[2]
			r14 = fma(r26, 2.0, 0.02617993950843811)
			r26 = (0.0 - r3)
			r24 = fma(r4, r26, r4)
			r4 = fma(r9, r31, r10)
			r9 = fma(r21, r31, r19)
			r21 = fma(r20, (-2.0), r22)
			r20 = fma(r18, r24, r28)
			r28 = fma(r27, r24, r4)
			r27 = fma(r29, r24, r9)
			r24 = (r17 * r5)
			r29 = (r30 * r8)
			r30 = (r11 * r16)
			r9 = (r14 * r17)
			r17 = (r6 * r11)
			r11 = fma(r3, 0.60000002384185791, r20)
			r20 = fma(r24, (-2.0), r5)
			r5 = fma(r29, (-2.0), r8)
			r8 = (r13 + (-0.5))
			r13 = fma(r30, (-2.0), r16)
			r30 = (r2 + (-0.5))
			r2 = (r7 + (-0.5))
			r7 = fma(r9, (-2.0), r14)
			r14 = fma(r17, (-2.0), r6)
			r6 = fma(r8, 0.34906584024429321, r20)
			r8 = fma(r3, 0.60000002384185791, r28)
			r28 = fma(r30, 0, r5)
			r30 = fma(r2, 6.2831854820251465, r13)
			r13 = fma(r3, 0.60000002384185791, r27)
			r27 = (r15 * r11)
			r15 = fma(r7, r1, r6)
			r7 = (r8 * r12)
			r12 = fma(r21, r1, r28)
			r28 = fma(r14, r1, r30)
			r1 = (r13 * r25)
			K[9] = (r27 * D[3][2])
			K[27] = (r7 * D[3][3])
			r7 = cos(r15)
			r27 = sin(r15)
			K[29] = (r1 * D[3][4])
			r1 = A.LocalPosAttr[1]
			r15 = A.LocalPosAttr[2]
			r13 = A.LocalPosAttr[3]
			r25 = cos(r12)
			r30 = sin(r12)
			r12 = sin(r28)
			r14 = cos(r28)
			K[16] = (0.0 - r27)
			K[14] = (r7 * r25)
			r28 = (r12 * r25)
			r21 = (r30 * r12)
			r8 = (r14 * r25)
			K[12] = (r7 * r12)
			K[13] = (r7 * r14)
			r12 = (r30 * r14)
			K[15] = (r7 * r30)
			K[30] = fma(r27, r8, r21)
			K[20] = fma(r27, r21, r8)
			r8 = (0.0 - r28)
			K[22] = fma(r27, r12, r8)
			r8 = (0.0 - r12)
			K[7] = fma(r27, r28, r8)
			r27 = (r1 * D[4][1])
			r8 = (r1 * D[6][1])
			r28 = (r1 * D[5][1])
			r1 = fma(r15, D[4][2], r27)
			r27 = fma(r15, D[5][2], r28)
			r28 = fma(r13, D[4][3], r1)
			r1 = fma(r15, D[6][2], r8)
			r8 = fma(r13, D[5][3], r27)
			K[19] = (r28 + D[4][4])
			r28 = fma(r13, D[6][3], r1)
			K[17] = (r8 + D[5][4])
			K[28] = (r28 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[9] * r8)
			r8 = (K[27] * r5)
			r5 = (K[29] * r7)
			r7 = (r8 * K[16])
			r9 = (r8 * K[14])
			r10 = fma(r6, K[13], r7)
			r7 = (0.0 * r8)
			r11 = (r8 * K[15])
			r8 = fma(r6, K[30], r9)
			r9 = fma(K[12], r5, r10)
			r10 = fma(0.0, r6, r7)
			r7 = fma(r6, K[22], r11)
			r6 = fma(K[7], r5, r8)
			r8 = (0.0 + r9)
			r9 = fma(K[20], r5, r7)
			r7 = fma(0.0, r5, r10)
			r10 = (0.0 + r6)
			r6 = (r8 * K[21])
			r5 = (0.0 + r9)
			r9 = (r8 * K[8])
			r11 = (r8 * K[25])
			r8 = fma(r10, K[23], r6)
			r6 = fma(r10, K[10], r9)
			r9 = (r7 + 1.0)
			r7 = fma(r5, K[24], r8)
			r8 = fma(r10, K[26], r11)
			r11 = fma(r5, K[11], r6)
			r6 = fma(K[19], r9, r7)
			r7 = fma(r5, K[18], r8)
			r5 = fma(K[17], r9, r11)
			r11 = (r6 * W[0][1])
			r8 = (r6 * W[2][1])
			r10 = fma(K[28], r9, r7)
			r7 = (r6 * W[1][1])
			r9 = fma(r5, W[0][2], r11)
			r11 = fma(r5, W[2][2], r8)
			r8 = fma(r5, W[1][2], r7)
			r7 = (r6 * W[3][1])
			r12 = fma(r10, W[0][3], r9)
			r9 = fma(r10, W[2][3], r11)
			r11 = fma(r10, W[1][3], r8)
			r8 = (r12 + W[0][4])
			r12 = fma(r5, W[3][2], r7)
			r7 = (r9 + W[2][4])
			r9 = (r11 + W[1][4])
			r11 = (r8 * W[7][1])
			r13 = (r8 * W[6][1])
			r8 = fma(r10, W[3][3], r12)
			r12 = (r7 + 0)
			r7 = fma(r9, W[7][2], r11)
			r11 = fma(r9, W[6][2], r13)
			r9 = (r8 + W[3][4])
			r8 = fma(r12, W[7][3], r7)
			r7 = fma(r12, W[6][3], r11)
			r11 = (r6 * W[11][1])
			r12 = fma(r9, W[7][4], r8)
			r8 = (r6 * W[9][1])
			r13 = (1.0 / r12)
			r12 = fma(r5, W[11][2], r11)
			r11 = (r6 * W[8][1])
			r6 = fma(r9, W[6][4], r7)
			r9 = fma(r5, W[9][2], r8)
			r8 = fma(r10, W[11][3], r12)
			r12 = fma(r5, W[8][2], r11)
			r11 = (r6 * r13)
			r6 = fma(r10, W[9][3], r9)
			r9 = (r8 + W[11][4])
			r8 = fma(r10, W[8][3], r12)
			r3 = r9
			r10 = (r6 + W[9][4])
			r6 = (r11 * r9)
			r9 = (r8 + W[8][4])
			r2 = r9
			r4 = r10
			r1 = r6
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

