-- oink.industries
-- lua source: lua/zarev/vp/za0585/ew0585_muzzle__ring.lua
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.ScaleAttr[1]
			r8 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r9 = mn(0.0, r4)
			r10 = sqrt(r8)
			r11 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r11)
			r12 = (r9 + (-0.0))
			r9 = clamp(r12, 0.0, 1.0)
			r12 = (r7 > 0.0)
			r13 = (r10 > 0.0)
			r14 = (r6 > 0.0)
			r15 = r7
			r7 = r6
			r6 = r10
			if r12 then
				r10 = rsq(r5)
				r15 = r10
			end
			r10 = (r9 + r2)
			r9 = r15
			if r13 then
				r15 = rsq(r8)
				r8 = r15
			else
				r8 = 0
			end
			r15 = r8
			if (not r12) then
				r9 = 0
			end
			K[24] = r9
			if (not r12) then
				r7 = 0
			end
			K[30] = r7
			if r14 then
				r7 = rsq(r11)
				r11 = r7
			else
				r11 = 0
			end
			r7 = r11
			if r12 then
				r11 = (r9 * D[8][1])
				r6 = r11
			end
			K[25] = r6
			if r12 then
				r6 = (r9 * D[9][1])
				K[30] = r6
			end
			if r13 then
				r6 = (r8 * D[8][2])
				r11 = r6
			else
				r11 = 0
			end
			K[13] = r11
			if r13 then
				r11 = (r8 * D[9][2])
				r6 = r11
			else
				r6 = 0
			end
			K[22] = r6
			if r12 then
				r6 = (r9 * D[10][1])
				K[24] = r6
			end
			if r13 then
				r6 = (r8 * D[10][2])
				r15 = r6
			end
			K[20] = r15
			if (not r12) then
				K[25] = 0
			end
			if (not r13) then
				K[20] = 0
			end
			if (not r13) then
				K[22] = 0
			end
			if (not r13) then
				K[13] = 0
			end
			if (not r14) then
				r7 = 0
			end
			K[14] = r7
			if r14 then
				r13 = (r7 * D[8][3])
				r12 = r13
			else
				r12 = 0
			end
			K[21] = r12
			if r14 then
				r12 = (r7 * D[9][3])
				K[7] = r12
			else
				K[7] = 0
			end
			if r14 then
				r12 = (r7 * D[10][3])
				K[14] = r12
			end
			if (not r14) then
				K[21] = 0
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[3]
			r12 = A.RandomAttr[2]
			r7 = (r4 * 2.0)
			r13 = floor(r7)
			r7 = (r3 + 0)
			r15 = (r13 < 0.0)
			r6 = (r15 and 1.0 or 0.0)
			r15 = (r13 > 0.0)
			r13 = (r15 and 1.0 or 0.0)
			r15 = (r14 * 2.0)
			r8 = (r12 * 2.0)
			r9 = floor(r15)
			r15 = floor(r8)
			r8 = fma(r7, 7.1250008149072714, 0.5)
			r11 = (r3 + (-0.37000000476837158))
			r2 = fma(r7, 7.1250008149072714, 0.5)
			r5 = fma(r7, 7.1250008149072714, 0.5)
			r7 = (r3 + (-0.079999998211860657))
			r16 = (r9 < 0.0)
			r17 = (r16 and 1.0 or 0.0)
			r16 = (0.0 - r6)
			r6 = (r16 + r13)
			r16 = (r15 < 0.0)
			r13 = (r16 and 1.0 or 0.0)
			r16 = fma(r11, 0.70833312637276946, 1.7400000095367432)
			r18 = (r15 > 0.0)
			r15 = (r18 and 1.0 or 0.0)
			r18 = fma(r11, 0.70833312637276946, 1.7400000095367432)
			r19 = (r9 > 0.0)
			r9 = (r19 and 1.0 or 0.0)
			r19 = fma(r11, 0.70833312637276946, 1.7400000095367432)
			r11 = (r3 + (-0.18999999761581421))
			r20 = fma(4.0909084628436156, r7, 1.0700000524520874)
			r21 = fma(4.0909084628436156, r7, 1.0700000524520874)
			r22 = fma(4.0909084628436156, r7, 1.0700000524520874)
			r7 = (0.0 - r13)
			r13 = (r7 + r15)
			r7 = (0.0 - r17)
			r17 = (r7 + r9)
			r9 = (r3 + (-0.61000001430511475))
			r7 = fma(1.2222223326011896, r11, 1.5199999809265137)
			r15 = fma(1.2222223326011896, r11, 1.5199999809265137)
			r23 = fma(1.2222223326011896, r11, 1.5199999809265137)
			r11 = (r12 + r14)
			r24 = (r4 + r12)
			r25 = (r4 + r14)
			r26 = fma(0.23076932481995577, r9, 1.9099999666213989)
			r27 = fma(0.23076932481995577, r9, 1.9099999666213989)
			r28 = fma(0.23076932481995577, r9, 1.9099999666213989)
			r9 = fma(r11, 0.5, (-0.5))
			r11 = (r3 >= 0)
			r29 = (r11 and 1.0 or 0.0)
			r11 = fma(r24, 0.5, (-0.5))
			r24 = (r3 >= 0.079999998211860657)
			r30 = (r24 and 1.0 or 0.0)
			r24 = fma(r25, 0.5, (-0.5))
			r25 = (r9 * 0)
			r9 = fma(r29, (-0.5), 0.5)
			r31 = fma(r29, (-0.5), 0.5)
			r32 = fma(r29, (-0.5), 0.5)
			r33 = (r11 * 0)
			r11 = (r24 * 0)
			r24 = (0.0 - r30)
			r34 = fma(r29, r24, r29)
			r29 = fma(r33, 2.0, 0)
			r33 = fma(r25, 2.0, 0)
			r25 = fma(r11, 2.0, 0)
			r11 = fma(r8, r34, r9)
			r8 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r24 = A.InitRotateAttr[3]
			r35 = (r3 >= 0.18999999761581421)
			r36 = (r35 and 1.0 or 0.0)
			r35 = fma(r2, r34, r31)
			r2 = fma(r5, r34, r32)
			r32 = (r13 * 0)
			r13 = (r6 * 0)
			r6 = (r17 * 0)
			r17 = (0.0 - r36)
			r5 = fma(r30, r17, r30)
			r30 = (r3 >= 0.37000000476837158)
			r17 = (r30 and 1.0 or 0.0)
			r30 = (r29 * r32)
			r34 = (r25 * r13)
			r31 = fma(r20, r5, r11)
			r11 = fma(r21, r5, r35)
			r21 = (0.0 - r17)
			r35 = fma(r36, r21, r36)
			r21 = fma(r22, r5, r2)
			r22 = fma(r34, (-2.0), r25)
			r25 = (r12 + (-0.5))
			r12 = fma(r7, r35, r31)
			r31 = fma(r15, r35, r11)
			r11 = fma(r23, r35, r21)
			r35 = (r3 >= 0.61000001430511475)
			r21 = (r35 and 1.0 or 0.0)
			r35 = fma(r30, (-2.0), r29)
			r29 = (r32 * r8)
			r32 = (r13 * r24)
			r13 = (r33 * r6)
			r30 = (r6 * r9)
			r6 = (0.0 - r21)
			r23 = fma(r17, r6, r17)
			r17 = fma(r29, (-2.0), r8)
			r29 = fma(r32, (-2.0), r24)
			r24 = fma(r13, (-2.0), r33)
			r33 = fma(r30, (-2.0), r9)
			r9 = fma(r16, r23, r12)
			r16 = A.ScaleAttr[2]
			r12 = fma(r18, r23, r31)
			r18 = (r3 >= 1)
			r3 = (r18 and 1.0 or 0.0)
			r18 = (r14 + (-0.5))
			r14 = (r4 + (-0.5))
			r4 = fma(r19, r23, r11)
			r19 = fma(r25, 0, r33)
			r33 = (0.0 - r3)
			r25 = fma(r21, r33, r21)
			r21 = fma(r18, 0, r29)
			r18 = A.ScaleAttr[3]
			r29 = fma(r14, 0, r17)
			r17 = (r1 + D[2][4])
			r14 = fma(r24, r1, r19)
			r19 = fma(r26, r25, r9)
			r9 = A.ScaleAttr[4]
			r26 = fma(r27, r25, r12)
			r12 = fma(r28, r25, r4)
			r4 = fma(r35, r1, r29)
			r29 = fma(r22, r1, r21)
			r22 = (r17 * r17)
			r1 = fma(r3, 2, r19)
			r19 = fma(r3, 2, r26)
			r26 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r35 = A.LocalVecAttr[3]
			r25 = fma(r3, 2, r12)
			r3 = A.LocalPosAttr[1]
			r12 = A.LocalPosAttr[2]
			r28 = A.LocalPosAttr[3]
			r27 = (r19 * r16)
			r19 = sin(r29)
			r16 = cos(r29)
			r29 = sin(r4)
			r24 = (r22 * 0)
			r22 = cos(r4)
			r4 = (r10 * r1)
			r10 = sin(r14)
			K[26] = (r27 * D[3][3])
			r27 = cos(r14)
			r14 = (r25 * r18)
			r25 = (r24 * 0.5)
			r18 = (r25 * 0)
			K[9] = (r4 * D[3][2])
			r4 = (r24 * 0.5)
			r25 = (r4 * (-1))
			r4 = (r24 * 0.5)
			r24 = (r4 * 0)
			r4 = fma(r17, r26, r24)
			K[18] = (r14 * D[3][4])
			K[17] = (r16 * r27)
			K[29] = (0.0 - r19)
			r14 = (r29 * r10)
			r26 = (r22 * r27)
			K[28] = (r16 * r22)
			r24 = (r22 * r10)
			K[8] = (r16 * r10)
			r10 = (r29 * r27)
			K[23] = fma(r19, r26, r14)
			K[10] = (r16 * r29)
			r16 = fma(r17, r21, r25)
			r21 = fma(r17, r35, r18)
			r35 = (0.0 - r10)
			K[12] = fma(r19, r24, r35)
			r35 = fma(r4, r9, r3)
			r4 = (0.0 - r24)
			K[27] = fma(r19, r10, r4)
			r10 = fma(r16, r9, r12)
			K[15] = fma(r19, r14, r26)
			r19 = (r35 * D[4][1])
			r14 = (r35 * D[6][1])
			r26 = (r35 * D[5][1])
			r35 = fma(r21, r9, r28)
			r9 = fma(r10, D[4][2], r19)
			r19 = fma(r10, D[6][2], r14)
			r14 = fma(r10, D[5][2], r26)
			r10 = fma(r35, D[4][3], r9)
			r9 = fma(r35, D[5][3], r14)
			K[11] = (r10 + D[4][4])
			r10 = fma(r35, D[6][3], r19)
			K[19] = (r9 + D[5][4])
			K[16] = (r10 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r4 = 1
			r3 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[26] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[29])
			r9 = (K[18] * r7)
			r7 = fma(r8, K[17], r6)
			r6 = (r5 * K[28])
			r10 = fma(K[8], r9, r7)
			r7 = fma(r8, K[23], r6)
			r6 = (r5 * K[10])
			r11 = (0.0 + r10)
			r10 = (0.0 * r5)
			r5 = fma(K[12], r9, r7)
			r7 = fma(r8, K[27], r6)
			r6 = (r11 * K[25])
			r12 = fma(0.0, r8, r10)
			r10 = (0.0 + r5)
			r5 = fma(K[15], r9, r7)
			r7 = (r11 * K[30])
			r8 = fma(r10, K[13], r6)
			r6 = (0.0 + r5)
			r5 = fma(0.0, r9, r12)
			r9 = (r11 * K[24])
			r11 = fma(r10, K[22], r7)
			r7 = fma(r6, K[21], r8)
			r8 = (r5 + 1.0)
			r5 = fma(r10, K[20], r9)
			r10 = fma(r6, K[7], r11)
			r11 = fma(K[11], r8, r7)
			r7 = fma(r6, K[14], r5)
			r6 = fma(K[19], r8, r10)
			r10 = (r11 * W[0][1])
			r5 = (r11 * W[1][1])
			r9 = fma(K[16], r8, r7)
			r7 = (r11 * W[2][1])
			r8 = (r11 * W[9][1])
			r12 = (r11 * W[8][1])
			r13 = fma(r6, W[0][2], r10)
			r10 = fma(r6, W[1][2], r5)
			r5 = (r11 * W[3][1])
			r14 = fma(r6, W[2][2], r7)
			r7 = fma(r6, W[9][2], r8)
			r8 = fma(r6, W[8][2], r12)
			r12 = fma(r9, W[0][3], r13)
			r13 = fma(r9, W[1][3], r10)
			r10 = fma(r6, W[3][2], r5)
			r5 = fma(r9, W[2][3], r14)
			r14 = fma(r9, W[9][3], r7)
			r7 = fma(r9, W[8][3], r8)
			r8 = (r12 + W[0][4])
			r12 = (r13 + W[1][4])
			r13 = fma(r9, W[3][3], r10)
			r10 = (r5 + W[2][4])
			r5 = (r14 + W[9][4])
			r14 = (r7 + W[8][4])
			r7 = (r8 * W[7][1])
			r15 = (r8 * W[6][1])
			r8 = (r13 + W[3][4])
			r13 = (r10 + 0)
			r10 = fma(r12, W[7][2], r7)
			r7 = fma(r12, W[6][2], r15)
			r15 = (r11 * W[11][1])
			r11 = fma(r13, W[7][3], r10)
			r10 = fma(r13, W[6][3], r7)
			r7 = fma(r6, W[11][2], r15)
			r6 = fma(r8, W[7][4], r11)
			r11 = fma(r8, W[6][4], r10)
			r8 = (1.0 / r6)
			r6 = fma(r9, W[11][3], r7)
			r7 = (r6 + W[11][4])
			r6 = (r11 * r8)
			r8 = (r6 * r7)
			r3 = r14
			r2 = r5
			r1 = r8
			r4 = r7
		end
	end
	return r3, r2, r1, r4
end
return {pre = pre, vert = vert}

